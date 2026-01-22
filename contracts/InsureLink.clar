;; InsureLink - Decentralized Insurance Marketplace for Crypto Assets and Smart Contract Coverage

;; Data Maps for Policy Management
(define-map policies
  { policy-id: uint }
  {
    issuer: principal,
    policy-type: (string-ascii 32),
    coverage-amount: uint,
    premium-amount: uint,
    duration-blocks: uint,
    created-at: uint,
    active: bool,
    claims-paid: uint
  }
)

;; Data Maps for Policy Holders
(define-map policy-holders
  { policy-id: uint, holder: principal }
  {
    purchase-date: uint,
    expiration-block: uint,
    active: bool,
    claimed: bool
  }
)

;; Data Maps for Claims
(define-map claims
  { claim-id: uint }
  {
    policy-id: uint,
    claimant: principal,
    amount-requested: uint,
    status: (string-ascii 16),
    created-at: uint,
    resolved-at: uint
  }
)

;; Counter Variables
(define-data-var policy-counter uint u0)
(define-data-var claim-counter uint u0)
(define-data-var total-coverage-locked uint u0)

;; Error Constants
(define-constant ERR-UNAUTHORIZED (err u401))
(define-constant ERR-INVALID-AMOUNT (err u402))
(define-constant ERR-POLICY-NOT-FOUND (err u403))
(define-constant ERR-POLICY-INACTIVE (err u404))
(define-constant ERR-INVALID-CLAIM (err u405))
(define-constant ERR-CLAIM-NOT-FOUND (err u406))
(define-constant ERR-ALREADY-CLAIMED (err u407))
(define-constant ERR-INSUFFICIENT-FUNDS (err u408))

;; Create a new insurance policy
(define-public (create-policy
  (policy-type (string-ascii 32))
  (coverage-amount uint)
  (premium-amount uint)
  (duration-blocks uint))
  (let
    ((policy-id (var-get policy-counter)))
    (asserts! (> coverage-amount u0) ERR-INVALID-AMOUNT)
    (asserts! (> premium-amount u0) ERR-INVALID-AMOUNT)
    (map-set policies
      { policy-id: policy-id }
      {
        issuer: tx-sender,
        policy-type: policy-type,
        coverage-amount: coverage-amount,
        premium-amount: premium-amount,
        duration-blocks: duration-blocks,
        created-at: block-height,
        active: true,
        claims-paid: u0
      }
    )
    (var-set policy-counter (+ policy-id u1))
    (ok policy-id)
  )
)

;; Purchase an insurance policy
(define-public (purchase-policy (policy-id uint))
  (let
    ((policy (map-get? policies { policy-id: policy-id })))
    (asserts! (is-some policy) ERR-POLICY-NOT-FOUND)
    (asserts! (get active (unwrap-panic policy)) ERR-POLICY-INACTIVE)
    (map-set policy-holders
      { policy-id: policy-id, holder: tx-sender }
      {
        purchase-date: block-height,
        expiration-block: (+ block-height (get duration-blocks (unwrap-panic policy))),
        active: true,
        claimed: false
      }
    )
    (var-set total-coverage-locked
      (+ (var-get total-coverage-locked) (get coverage-amount (unwrap-panic policy)))
    )
    (ok policy-id)
  )
)

;; File a claim for insurance coverage
(define-public (file-claim (policy-id uint) (amount-requested uint))
  (let
    ((policy (map-get? policies { policy-id: policy-id }))
     (holder (map-get? policy-holders { policy-id: policy-id, holder: tx-sender }))
     (claim-id (var-get claim-counter)))
    (asserts! (is-some policy) ERR-POLICY-NOT-FOUND)
    (asserts! (is-some holder) ERR-UNAUTHORIZED)
    (asserts! (get active (unwrap-panic holder)) ERR-POLICY-INACTIVE)
    (asserts! (not (get claimed (unwrap-panic holder))) ERR-ALREADY-CLAIMED)
    (asserts! (<= amount-requested (get coverage-amount (unwrap-panic policy))) ERR-INVALID-AMOUNT)
    (map-set claims
      { claim-id: claim-id }
      {
        policy-id: policy-id,
        claimant: tx-sender,
        amount-requested: amount-requested,
        status: "pending",
        created-at: block-height,
        resolved-at: u0
      }
    )
    (var-set claim-counter (+ claim-id u1))
    (ok claim-id)
  )
)

;; Approve a claim (issuer only)
(define-public (approve-claim (claim-id uint))
  (let
    ((claim (map-get? claims { claim-id: claim-id }))
     (policy (map-get? policies { policy-id: (get policy-id (unwrap-panic claim)) })))
    (asserts! (is-some claim) ERR-CLAIM-NOT-FOUND)
    (asserts! (is-some policy) ERR-POLICY-NOT-FOUND)
    (asserts! (is-eq tx-sender (get issuer (unwrap-panic policy))) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get status (unwrap-panic claim)) "pending") ERR-INVALID-CLAIM)
    (map-set claims
      { claim-id: claim-id }
      (merge (unwrap-panic claim) { status: "approved", resolved-at: block-height })
    )
    (map-set policy-holders
      { policy-id: (get policy-id (unwrap-panic claim)), holder: (get claimant (unwrap-panic claim)) }
      (merge (unwrap-panic (map-get? policy-holders { policy-id: (get policy-id (unwrap-panic claim)), holder: (get claimant (unwrap-panic claim)) })) { claimed: true })
    )
    (let ((policy-ref (unwrap-panic policy)))
      (map-set policies
        { policy-id: (get policy-id (unwrap-panic claim)) }
        (merge policy-ref { claims-paid: (+ (get claims-paid policy-ref) (get amount-requested (unwrap-panic claim))) })
      )
    )
    (ok claim-id)
  )
)

;; Reject a claim (issuer only)
(define-public (reject-claim (claim-id uint))
  (let
    ((claim (map-get? claims { claim-id: claim-id }))
     (policy (map-get? policies { policy-id: (get policy-id (unwrap-panic claim)) })))
    (asserts! (is-some claim) ERR-CLAIM-NOT-FOUND)
    (asserts! (is-some policy) ERR-POLICY-NOT-FOUND)
    (asserts! (is-eq tx-sender (get issuer (unwrap-panic policy))) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get status (unwrap-panic claim)) "pending") ERR-INVALID-CLAIM)
    (map-set claims
      { claim-id: claim-id }
      (merge (unwrap-panic claim) { status: "rejected", resolved-at: block-height })
    )
    (ok claim-id)
  )
)

;; Deactivate a policy (issuer only)
(define-public (deactivate-policy (policy-id uint))
  (let
    ((policy (map-get? policies { policy-id: policy-id })))
    (asserts! (is-some policy) ERR-POLICY-NOT-FOUND)
    (asserts! (is-eq tx-sender (get issuer (unwrap-panic policy))) ERR-UNAUTHORIZED)
    (map-set policies
      { policy-id: policy-id }
      (merge (unwrap-panic policy) { active: false })
    )
    (ok policy-id)
  )
)

;; Get policy details
(define-read-only (get-policy (policy-id uint))
  (map-get? policies { policy-id: policy-id })
)

;; Get policy holder details
(define-read-only (get-policy-holder (policy-id uint) (holder principal))
  (map-get? policy-holders { policy-id: policy-id, holder: holder })
)

;; Get claim details
(define-read-only (get-claim (claim-id uint))
  (map-get? claims { claim-id: claim-id })
)

;; Get total coverage locked
(define-read-only (get-total-coverage)
  (var-get total-coverage-locked)
)

;; Get policy counter
(define-read-only (get-policy-count)
  (var-get policy-counter)
)

;; Get claim counter
(define-read-only (get-claim-count)
  (var-get claim-counter)
)
