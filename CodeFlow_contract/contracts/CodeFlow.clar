;; title: CodeFlow
;; version: 1.0.0
;; summary: Mints safety and competence tokens for contract upgrade managers
;; description: This contract provides on-chain transparency for protocol evolution
;;              by issuing SIP-009 compliant NFTs to authorized upgrade managers,
;;              tracking their competence and safety credentials.

;; traits
;; SIP-009 NFT trait implementation (trait defined externally)
;; This contract implements the standard NFT interface

;; token definitions
(define-non-fungible-token codeflow-credential uint)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-exists (err u102))
(define-constant err-token-not-found (err u103))
(define-constant err-invalid-level (err u104))
(define-constant err-manager-not-found (err u105))

;; Competence levels
(define-constant level-trainee u1)
(define-constant level-intermediate u2)
(define-constant level-advanced u3)
(define-constant level-expert u4)

;; data vars
(define-data-var last-token-id uint u0)
(define-data-var total-managers uint u0)

;; data maps
;; Track manager credentials
(define-map manager-credentials
  principal
  {
    token-id: uint,
    competence-level: uint,
    safety-score: uint,
    upgrades-performed: uint,
    last-review: uint,
    is-active: bool
  }
)

;; Track token metadata
(define-map token-metadata
  uint
  {
    manager: principal,
    issue-date: uint,
    credential-type: (string-ascii 50)
  }
)

;; Track upgrade history
(define-map upgrade-history
  uint  ;; upgrade-id
  {
    manager: principal,
    block-height: uint,
    success: bool
  }
)

(define-data-var upgrade-counter uint u0)

;; public functions

;; Mint a new credential token for an upgrade manager
(define-public (mint-credential (manager principal) (competence-level uint) (safety-score uint))
  (let
    (
      (token-id (+ (var-get last-token-id) u1))
    )
    ;; Only contract owner can mint credentials
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)

    ;; Validate competence level
    (asserts! (and (>= competence-level level-trainee) (<= competence-level level-expert)) err-invalid-level)

    ;; Validate safety score (0-100)
    (asserts! (<= safety-score u100) err-invalid-level)

    ;; Check manager doesn't already have a credential
    (asserts! (is-none (map-get? manager-credentials manager)) err-token-exists)

    ;; Mint the NFT
    (try! (nft-mint? codeflow-credential token-id manager))

    ;; Store manager credentials
    (map-set manager-credentials
      manager
      {
        token-id: token-id,
        competence-level: competence-level,
        safety-score: safety-score,
        upgrades-performed: u0,
        last-review: stacks-block-height,
        is-active: true
      }
    )

    ;; Store token metadata
    (map-set token-metadata
      token-id
      {
        manager: manager,
        issue-date: stacks-block-height,
        credential-type: "upgrade-manager"
      }
    )

    ;; Update counters
    (var-set last-token-id token-id)
    (var-set total-managers (+ (var-get total-managers) u1))

    (ok token-id)
  )
)

;; Update manager competence level
(define-public (update-competence (manager principal) (new-level uint))
  (let
    (
      (credentials (unwrap! (map-get? manager-credentials manager) err-manager-not-found))
    )
    ;; Only contract owner can update competence
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)

    ;; Validate new level
    (asserts! (and (>= new-level level-trainee) (<= new-level level-expert)) err-invalid-level)

    ;; Update credentials
    (map-set manager-credentials
      manager
      (merge credentials { competence-level: new-level, last-review: stacks-block-height })
    )

    (ok true)
  )
)

;; Update safety score
(define-public (update-safety-score (manager principal) (new-score uint))
  (let
    (
      (credentials (unwrap! (map-get? manager-credentials manager) err-manager-not-found))
    )
    ;; Only contract owner can update safety score
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)

    ;; Validate score
    (asserts! (<= new-score u100) err-invalid-level)

    ;; Update credentials
    (map-set manager-credentials
      manager
      (merge credentials { safety-score: new-score, last-review: stacks-block-height })
    )

    (ok true)
  )
)

;; Record an upgrade performed by a manager
(define-public (record-upgrade (manager principal) (success bool))
  (let
    (
      (credentials (unwrap! (map-get? manager-credentials manager) err-manager-not-found))
      (upgrade-id (+ (var-get upgrade-counter) u1))
    )
    ;; Only contract owner can record upgrades
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)

    ;; Verify manager is active
    (asserts! (get is-active credentials) err-manager-not-found)

    ;; Record upgrade history
    (map-set upgrade-history
      upgrade-id
      {
        manager: manager,
        block-height: stacks-block-height,
        success: success
      }
    )

    ;; Update manager's upgrade count
    (map-set manager-credentials
      manager
      (merge credentials {
        upgrades-performed: (+ (get upgrades-performed credentials) u1),
        last-review: stacks-block-height
      })
    )

    (var-set upgrade-counter upgrade-id)

    (ok upgrade-id)
  )
)

;; Deactivate a manager's credential
(define-public (deactivate-manager (manager principal))
  (let
    (
      (credentials (unwrap! (map-get? manager-credentials manager) err-manager-not-found))
    )
    ;; Only contract owner can deactivate
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)

    ;; Update active status
    (map-set manager-credentials
      manager
      (merge credentials { is-active: false, last-review: stacks-block-height })
    )

    (ok true)
  )
)

;; Reactivate a manager's credential
(define-public (reactivate-manager (manager principal))
  (let
    (
      (credentials (unwrap! (map-get? manager-credentials manager) err-manager-not-found))
    )
    ;; Only contract owner can reactivate
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)

    ;; Update active status
    (map-set manager-credentials
      manager
      (merge credentials { is-active: true, last-review: stacks-block-height })
    )

    (ok true)
  )
)

;; Transfer credential (restricted - must be owner)
(define-public (transfer (token-id uint) (sender principal) (recipient principal))
  (begin
    ;; Verify token owner
    (asserts! (is-eq tx-sender sender) err-not-token-owner)

    ;; Transfer the NFT
    (try! (nft-transfer? codeflow-credential token-id sender recipient))

    ;; Get old credentials
    (let
      (
        (old-credentials (unwrap! (map-get? manager-credentials sender) err-manager-not-found))
      )
      ;; Remove old mapping
      (map-delete manager-credentials sender)

      ;; Create new mapping for recipient
      (map-set manager-credentials
        recipient
        old-credentials
      )

      ;; Update token metadata
      (map-set token-metadata
        token-id
        (merge (unwrap! (map-get? token-metadata token-id) err-token-not-found)
               { manager: recipient })
      )
    )

    (ok true)
  )
)

;; read only functions

;; Get last token ID
(define-read-only (get-last-token-id)
  (ok (var-get last-token-id))
)

;; Get total managers
(define-read-only (get-total-managers)
  (ok (var-get total-managers))
)

;; Get token owner
(define-read-only (get-owner (token-id uint))
  (ok (nft-get-owner? codeflow-credential token-id))
)

;; Get token URI (required by SIP-009)
(define-read-only (get-token-uri (token-id uint))
  (ok (some "https://codeflow.protocol/metadata/{id}"))
)

;; Get manager credentials
(define-read-only (get-manager-credentials (manager principal))
  (ok (map-get? manager-credentials manager))
)

;; Get token metadata
(define-read-only (get-token-metadata (token-id uint))
  (ok (map-get? token-metadata token-id))
)

;; Get upgrade details
(define-read-only (get-upgrade-details (upgrade-id uint))
  (ok (map-get? upgrade-history upgrade-id))
)

;; Check if manager is active
(define-read-only (is-manager-active (manager principal))
  (match (map-get? manager-credentials manager)
    credentials (ok (get is-active credentials))
    (ok false)
  )
)

;; Get manager's competence level
(define-read-only (get-competence-level (manager principal))
  (match (map-get? manager-credentials manager)
    credentials (ok (some (get competence-level credentials)))
    (ok none)
  )
)

;; Get manager's safety score
(define-read-only (get-safety-score (manager principal))
  (match (map-get? manager-credentials manager)
    credentials (ok (some (get safety-score credentials)))
    (ok none)
  )
)

;; Get manager's upgrade count
(define-read-only (get-upgrade-count (manager principal))
  (match (map-get? manager-credentials manager)
    credentials (ok (some (get upgrades-performed credentials)))
    (ok none)
  )
)

;; Verify if a manager meets minimum requirements
(define-read-only (meets-minimum-requirements (manager principal) (min-level uint) (min-score uint))
  (match (map-get? manager-credentials manager)
    credentials
      (ok (and
        (get is-active credentials)
        (>= (get competence-level credentials) min-level)
        (>= (get safety-score credentials) min-score)
      ))
    (ok false)
  )
)

;; private functions
;; (none needed for this implementation)
