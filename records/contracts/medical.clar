;; Define a data structure for a medical record entry
(define-map medical-records-database
  {record-identifier: uint}
  {
    owner: principal,
    medical-data: (buff 1000)
  }
)

;; Define a data structure for physician permissions
(define-map physician-permissions-database
  {record-identifier: uint, medical-provider: principal}
  {
    permission-status: bool,
    permission-deadline: (optional uint)
  }
)

;; Define a data structure for the audit trail
(define-data-var audit-trail-sequence uint u0)
(define-map audit-trail-database
  {audit-identifier: uint}
  {
    record-identifier: uint,
    user: principal,
    action-type: (string-ascii 50),
    timestamp: uint
  }
)

;; Function to log operations to the audit trail
(define-private (log-action (record-identifier uint) (action-type (string-ascii 50)))
  (let ((current-audit-id (var-get audit-trail-sequence)))
    (map-insert audit-trail-database
      {audit-identifier: current-audit-id}
      {
        record-identifier: record-identifier,
        user: tx-sender,
        action-type: action-type,
        timestamp: block-height
      }
    )
    (var-set audit-trail-sequence (+ current-audit-id u1))
    (ok true)
  )
)

;; Function to create a new medical record entry
(define-public (store-medical-record (record-identifier uint) (encrypted-medical-data (buff 1000)))
  (let ((caller tx-sender))
    (asserts! (> record-identifier u0) (err u15)) ;; Validate record-identifier
    (asserts! (> (len encrypted-medical-data) u0) (err u24)) ;; Validate encrypted-medical-data is not empty
    (if (map-insert medical-records-database
          {record-identifier: record-identifier}
          {
            owner: caller,
            medical-data: encrypted-medical-data
          })
      (begin
        (asserts! (is-ok (log-action record-identifier "Record Created")) (err u20))
        (ok true))
      (err u2)) ;; Failed to create data record
  )
)

;; Function to grant or update access to a medical record entry
(define-public (authorize-physician-access (record-identifier uint) (physician principal) (deadline (optional uint)))
  (let ((caller tx-sender))
    (asserts! (> record-identifier u0) (err u16)) ;; Validate record-identifier
    (asserts! (not (is-eq physician caller)) (err u26)) ;; Validate physician is not the caller
    (match (map-get? medical-records-database {record-identifier: record-identifier})
      entry 
        (if (is-eq caller (get owner entry))
          (begin
            (asserts! (match deadline 
                        some-deadline (> some-deadline block-height)
                        true)
                      (err u17)) ;; Validate deadline if provided
            (if (map-insert physician-permissions-database
                  {record-identifier: record-identifier, medical-provider: physician}
                  {
                    permission-status: true,
                    permission-deadline: deadline
                  })
              (begin
                (asserts! (is-ok (log-action record-identifier "Access Authorized")) (err u21))
                (ok true))
              (err u4))) ;; Failed to grant access
          (err u5)) ;; Not Authorized to Grant Access
      (err u6)) ;; Record Not Found
  )
)

;; Function to revoke access to a medical record entry
(define-public (revoke-physician-access (record-identifier uint) (physician principal))
  (let ((caller tx-sender))
    (asserts! (> record-identifier u0) (err u18)) ;; Validate record-identifier
    (asserts! (not (is-eq physician caller)) (err u27)) ;; Validate physician is not the caller
    (match (map-get? medical-records-database {record-identifier: record-identifier})
      entry (if (is-eq caller (get owner entry))
        (if (map-insert physician-permissions-database
              {record-identifier: record-identifier, medical-provider: physician}
              {
                permission-status: false,
                permission-deadline: none
              })
          (begin
            (asserts! (is-ok (log-action record-identifier "Access Revoked")) (err u22))
            (ok true))
          (err u8)) ;; Failed to revoke access
        (err u9)) ;; Not Authorized to Revoke Access
      (err u10)) ;; Record Not Found
  )
)

;; Function to access a medical record entry
(define-public (fetch-medical-record (record-identifier uint))
  (let ((caller tx-sender)
        (current-timestamp block-height))
    (asserts! (> record-identifier u0) (err u19)) ;; Validate record-identifier
    (match (map-get? physician-permissions-database {record-identifier: record-identifier, medical-provider: caller})
      authorization (if (and (get permission-status authorization)
                          (or (is-none (get permission-deadline authorization))
                              (>= (default-to u0 (get permission-deadline authorization)) current-timestamp)))
        (match (map-get? medical-records-database {record-identifier: record-identifier})
          entry (begin
                   (asserts! (is-ok (log-action record-identifier "Record Retrieved")) (err u23))
                   (ok (get medical-data entry)))
          (err u12)) ;; Record Not Found
        (err u13)) ;; Access Denied or Expired
      (err u14)) ;; No Permission
  )
)