;; Police Investigation Coordination Contract
;; Facilitates law enforcement access to pawn shop records

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u500))
(define-constant ERR-NOT-FOUND (err u501))
(define-constant ERR-INVALID-INPUT (err u502))
(define-constant ERR-REQUEST-EXPIRED (err u503))
(define-constant ERR-ALREADY-PROCESSED (err u504))

;; Data Variables
(define-data-var next-request-id uint u1)
(define-data-var next-warrant-id uint u1)

;; Data Maps
(define-map investigation-requests
  { request-id: uint }
  {
    requesting-officer: principal,
    case-number: (string-ascii 30),
    investigation-type: (string-ascii 50),
    target-business: (optional principal),
    search-criteria: (string-ascii 200),
    date-range-start: uint,
    date-range-end: uint,
    request-date: uint,
    status: (string-ascii 20),
    approval-date: (optional uint),
    approving-authority: (optional principal)
  }
)

(define-map search-warrants
  { warrant-id: uint }
  {
    court-order-number: (string-ascii 50),
    issuing-court: (string-ascii 100),
    target-businesses: (list 10 principal),
    scope: (string-ascii 200),
    issue-date: uint,
    expiry-date: uint,
    executing-officer: principal,
    status: (string-ascii 20)
  }
)

(define-map access-logs
  { log-id: uint }
  {
    officer: principal,
    request-id: (optional uint),
    warrant-id: (optional uint),
    accessed-data: (string-ascii 100),
    access-date: uint,
    business-accessed: principal
  }
)

(define-map authorized-officers
  { officer: principal }
  {
    authorized: bool,
    rank: (string-ascii 30),
    department: (string-ascii 50),
    badge-number: (string-ascii 20)
  }
)

(define-map authorized-judges
  { judge: principal }
  { authorized: bool }
)

(define-data-var next-log-id uint u1)

;; Authorization Functions
(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (is-authorized-officer)
  (default-to false (get authorized (map-get? authorized-officers { officer: tx-sender })))
)

(define-private (is-authorized-judge)
  (default-to false (get authorized (map-get? authorized-judges { judge: tx-sender })))
)

;; Public Functions

;; Add authorized officer
(define-public (add-officer
  (officer principal)
  (rank (string-ascii 30))
  (department (string-ascii 50))
  (badge-number (string-ascii 20)))
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (> (len rank) u0) ERR-INVALID-INPUT)
    (asserts! (> (len department) u0) ERR-INVALID-INPUT)
    (asserts! (> (len badge-number) u0) ERR-INVALID-INPUT)

    (ok (map-set authorized-officers
      { officer: officer }
      {
        authorized: true,
        rank: rank,
        department: department,
        badge-number: badge-number
      }))
  )
)

;; Add authorized judge
(define-public (add-judge (judge principal))
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-judges { judge: judge } { authorized: true }))
  )
)

;; Submit investigation request
(define-public (submit-investigation-request
  (case-number (string-ascii 30))
  (investigation-type (string-ascii 50))
  (target-business (optional principal))
  (search-criteria (string-ascii 200))
  (date-range-start uint)
  (date-range-end uint))
  (let
    (
      (request-id (var-get next-request-id))
      (current-block block-height)
    )
    (begin
      (asserts! (is-authorized-officer) ERR-NOT-AUTHORIZED)
      (asserts! (> (len case-number) u0) ERR-INVALID-INPUT)
      (asserts! (> (len investigation-type) u0) ERR-INVALID-INPUT)
      (asserts! (> (len search-criteria) u0) ERR-INVALID-INPUT)
      (asserts! (<= date-range-start date-range-end) ERR-INVALID-INPUT)

      (map-set investigation-requests
        { request-id: request-id }
        {
          requesting-officer: tx-sender,
          case-number: case-number,
          investigation-type: investigation-type,
          target-business: target-business,
          search-criteria: search-criteria,
          date-range-start: date-range-start,
          date-range-end: date-range-end,
          request-date: current-block,
          status: "pending",
          approval-date: none,
          approving-authority: none
        }
      )

      (var-set next-request-id (+ request-id u1))
      (ok request-id)
    )
  )
)

;; Approve investigation request
(define-public (approve-request (request-id uint))
  (let
    (
      (request-data (unwrap! (map-get? investigation-requests { request-id: request-id }) ERR-NOT-FOUND))
      (current-block block-height)
    )
    (begin
      (asserts! (is-authorized-judge) ERR-NOT-AUTHORIZED)
      (asserts! (is-eq (get status request-data) "pending") ERR-ALREADY-PROCESSED)

      (map-set investigation-requests
        { request-id: request-id }
        (merge request-data {
          status: "approved",
          approval-date: (some current-block),
          approving-authority: (some tx-sender)
        })
      )
      (ok true)
    )
  )
)

;; Issue search warrant
(define-public (issue-warrant
  (court-order-number (string-ascii 50))
  (issuing-court (string-ascii 100))
  (target-businesses (list 10 principal))
  (scope (string-ascii 200))
  (validity-period uint)
  (executing-officer principal))
  (let
    (
      (warrant-id (var-get next-warrant-id))
      (current-block block-height)
      (expiry-date (+ current-block validity-period))
    )
    (begin
      (asserts! (is-authorized-judge) ERR-NOT-AUTHORIZED)
      (asserts! (> (len court-order-number) u0) ERR-INVALID-INPUT)
      (asserts! (> (len issuing-court) u0) ERR-INVALID-INPUT)
      (asserts! (> (len scope) u0) ERR-INVALID-INPUT)
      (asserts! (> validity-period u0) ERR-INVALID-INPUT)

      (map-set search-warrants
        { warrant-id: warrant-id }
        {
          court-order-number: court-order-number,
          issuing-court: issuing-court,
          target-businesses: target-businesses,
          scope: scope,
          issue-date: current-block,
          expiry-date: expiry-date,
          executing-officer: executing-officer,
          status: "active"
        }
      )

      (var-set next-warrant-id (+ warrant-id u1))
      (ok warrant-id)
    )
  )
)

;; Log data access
(define-public (log-access
  (request-id (optional uint))
  (warrant-id (optional uint))
  (accessed-data (string-ascii 100))
  (business-accessed principal))
  (let
    (
      (log-id (var-get next-log-id))
      (current-block block-height)
    )
    (begin
      (asserts! (is-authorized-officer) ERR-NOT-AUTHORIZED)
      (asserts! (> (len accessed-data) u0) ERR-INVALID-INPUT)

      (map-set access-logs
        { log-id: log-id }
        {
          officer: tx-sender,
          request-id: request-id,
          warrant-id: warrant-id,
          accessed-data: accessed-data,
          access-date: current-block,
          business-accessed: business-accessed
        }
      )

      (var-set next-log-id (+ log-id u1))
      (ok log-id)
    )
  )
)

;; Read-only Functions

;; Get investigation request
(define-read-only (get-investigation-request (request-id uint))
  (map-get? investigation-requests { request-id: request-id })
)

;; Get search warrant
(define-read-only (get-search-warrant (warrant-id uint))
  (map-get? search-warrants { warrant-id: warrant-id })
)

;; Get access log
(define-read-only (get-access-log (log-id uint))
  (map-get? access-logs { log-id: log-id })
)

;; Check if officer can access data
(define-read-only (can-officer-access-data (officer principal) (business principal))
  (and
    (is-some (map-get? authorized-officers { officer: officer }))
    (get authorized (unwrap-panic (map-get? authorized-officers { officer: officer })))
  )
)

;; Verify warrant validity
(define-read-only (is-warrant-valid (warrant-id uint))
  (match (map-get? search-warrants { warrant-id: warrant-id })
    warrant-data
      (and
        (is-eq (get status warrant-data) "active")
        (> (get expiry-date warrant-data) block-height)
      )
    false
  )
)
