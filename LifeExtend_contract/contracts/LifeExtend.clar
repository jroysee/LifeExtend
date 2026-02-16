;; title: LifeExtend
;; version: 1.0.0
;; summary: Longevity research and anti-aging biotech sector synthetic exposure token
;; description: A smart contract that provides synthetic exposure to the longevity research
;; and anti-aging biotech sector through a fungible token with governance capabilities.

;; traits
;;

;; token definitions
(define-fungible-token life-extend-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-already-initialized (err u104))
(define-constant err-not-initialized (err u105))
(define-constant err-invalid-research-id (err u106))
(define-constant err-research-already-exists (err u107))

;; Token configuration
(define-constant token-name "LifeExtend Token")
(define-constant token-symbol "LEXT")
(define-constant token-decimals u6)
(define-constant initial-supply u1000000000000) ;; 1M tokens with 6 decimals

;; data vars
(define-data-var contract-initialized bool false)
(define-data-var total-research-projects uint u0)
(define-data-var total-funding-allocated uint u0)

;; data maps
;; Track research projects in the longevity sector
(define-map research-projects
  { project-id: uint }
  {
    name: (string-ascii 100),
    description: (string-ascii 500),
    funding-allocated: uint,
    researcher: principal,
    active: bool,
    timestamp: uint
  }
)

;; Track token holder voting power for governance
(define-map governance-votes
  { voter: principal, proposal-id: uint }
  { vote-weight: uint, vote-for: bool }
)

;; Track research funding contributions
(define-map funding-contributions
  { contributor: principal, project-id: uint }
  { amount: uint }
)

;; public functions

;; Initialize the contract and mint initial supply
(define-public (initialize)
  (begin
    (asserts! (not (var-get contract-initialized)) err-already-initialized)
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (try! (ft-mint? life-extend-token initial-supply contract-owner))
    (var-set contract-initialized true)
    (ok true)
  )
)

;; Transfer tokens between addresses
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (is-eq tx-sender sender) err-not-authorized)
    (asserts! (> amount u0) err-invalid-amount)
    (try! (ft-transfer? life-extend-token amount sender recipient))
    (print { type: "transfer", amount: amount, sender: sender, recipient: recipient, memo: memo })
    (ok true)
  )
)

;; Register a new longevity research project
(define-public (register-research-project
    (name (string-ascii 100))
    (description (string-ascii 500)))
  (let
    (
      (project-id (+ (var-get total-research-projects) u1))
    )
    (asserts! (var-get contract-initialized) err-not-initialized)
    (asserts! (is-none (map-get? research-projects { project-id: project-id })) err-research-already-exists)

    (map-set research-projects
      { project-id: project-id }
      {
        name: name,
        description: description,
        funding-allocated: u0,
        researcher: tx-sender,
        active: true,
        timestamp: stacks-block-height
      }
    )
    (var-set total-research-projects project-id)
    (print { type: "research-registered", project-id: project-id, researcher: tx-sender })
    (ok project-id)
  )
)

;; Allocate funding to a research project
(define-public (allocate-funding (project-id uint) (amount uint))
  (let
    (
      (project (unwrap! (map-get? research-projects { project-id: project-id }) err-invalid-research-id))
      (current-contribution (default-to u0 (get amount (map-get? funding-contributions { contributor: tx-sender, project-id: project-id }))))
    )
    (asserts! (var-get contract-initialized) err-not-initialized)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (get active project) err-invalid-research-id)

    ;; Transfer tokens from contributor to contract
    (try! (ft-transfer? life-extend-token amount tx-sender (as-contract tx-sender)))

    ;; Update project funding
    (map-set research-projects
      { project-id: project-id }
      (merge project { funding-allocated: (+ (get funding-allocated project) amount) })
    )

    ;; Record contribution
    (map-set funding-contributions
      { contributor: tx-sender, project-id: project-id }
      { amount: (+ current-contribution amount) }
    )

    (var-set total-funding-allocated (+ (var-get total-funding-allocated) amount))
    (print { type: "funding-allocated", project-id: project-id, amount: amount, contributor: tx-sender })
    (ok true)
  )
)

;; Deactivate a research project (researcher or owner only)
(define-public (deactivate-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? research-projects { project-id: project-id }) err-invalid-research-id))
    )
    (asserts!
      (or
        (is-eq tx-sender (get researcher project))
        (is-eq tx-sender contract-owner)
      )
      err-not-authorized
    )

    (map-set research-projects
      { project-id: project-id }
      (merge project { active: false })
    )
    (print { type: "project-deactivated", project-id: project-id })
    (ok true)
  )
)

;; Mint additional tokens (owner only - for strategic purposes)
(define-public (mint (amount uint) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> amount u0) err-invalid-amount)
    (try! (ft-mint? life-extend-token amount recipient))
    (print { type: "mint", amount: amount, recipient: recipient })
    (ok true)
  )
)

;; Burn tokens to reduce supply
(define-public (burn (amount uint))
  (begin
    (asserts! (> amount u0) err-invalid-amount)
    (try! (ft-burn? life-extend-token amount tx-sender))
    (print { type: "burn", amount: amount, burner: tx-sender })
    (ok true)
  )
)

;; read only functions

;; Get token balance of an address
(define-read-only (get-balance (account principal))
  (ok (ft-get-balance life-extend-token account))
)

;; Get total token supply
(define-read-only (get-total-supply)
  (ok (ft-get-supply life-extend-token))
)

;; Get token metadata
(define-read-only (get-token-info)
  (ok {
    name: token-name,
    symbol: token-symbol,
    decimals: token-decimals,
    total-supply: (ft-get-supply life-extend-token)
  })
)

;; Get research project details
(define-read-only (get-research-project (project-id uint))
  (ok (map-get? research-projects { project-id: project-id }))
)

;; Get total number of research projects
(define-read-only (get-total-projects)
  (ok (var-get total-research-projects))
)

;; Get total funding allocated across all projects
(define-read-only (get-total-funding)
  (ok (var-get total-funding-allocated))
)

;; Get contribution amount for a specific contributor and project
(define-read-only (get-contribution (contributor principal) (project-id uint))
  (ok (map-get? funding-contributions { contributor: contributor, project-id: project-id }))
)

;; Check if contract is initialized
(define-read-only (is-initialized)
  (ok (var-get contract-initialized))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; private functions
;;
