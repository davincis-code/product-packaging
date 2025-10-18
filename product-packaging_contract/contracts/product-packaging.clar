
;; title: product-packaging
;; version: 1.0.0
;; summary: IP registry smart contract for product packaging design and trade dress protection
;; description: This contract allows creators to register and manage intellectual property rights
;;              for product packaging designs and trade dress, providing on-chain proof of ownership
;;              and registration timestamps.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-registered (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-transfer-failed (err u105))

;; data vars
;;
(define-data-var registry-counter uint u0)

;; data maps
;;
;; Main registry mapping: registry-id -> registration details
(define-map registrations
    uint
    {
        owner: principal,
        design-hash: (string-ascii 64),
        product-name: (string-utf8 100),
        description: (string-utf8 500),
        registration-height: uint,
        status: (string-ascii 20)
    }
)

;; Owner index: allows lookup of all registrations by owner
(define-map owner-registrations
    { owner: principal, index: uint }
    uint
)

;; Owner registration count
(define-map owner-registry-count
    principal
    uint
)

;; Design hash lookup: prevents duplicate registrations
(define-map design-hash-to-id
    (string-ascii 64)
    uint
)

;; public functions
;;

;; Register a new product packaging design
(define-public (register-design (design-hash (string-ascii 64))
                                (product-name (string-utf8 100))
                                (description (string-utf8 500)))
    (let
        (
            (registry-id (+ (var-get registry-counter) u1))
            (owner-count (default-to u0 (map-get? owner-registry-count tx-sender)))
        )
        ;; Validate input
        (asserts! (> (len design-hash) u0) err-invalid-input)
        (asserts! (> (len product-name) u0) err-invalid-input)

        ;; Check if design hash already exists
        (asserts! (is-none (map-get? design-hash-to-id design-hash)) err-already-registered)

        ;; Create registration
        (map-set registrations registry-id {
            owner: tx-sender,
            design-hash: design-hash,
            product-name: product-name,
            description: description,
            registration-height: block-height,
            status: "active"
        })

        ;; Update design hash lookup
        (map-set design-hash-to-id design-hash registry-id)

        ;; Update owner index
        (map-set owner-registrations { owner: tx-sender, index: owner-count } registry-id)
        (map-set owner-registry-count tx-sender (+ owner-count u1))

        ;; Update counter
        (var-set registry-counter registry-id)

        (ok registry-id)
    )
)

;; Update registration description (owner only)
(define-public (update-description (registry-id uint) (new-description (string-utf8 500)))
    (let
        (
            (registration (unwrap! (map-get? registrations registry-id) err-not-found))
        )
        ;; Only owner can update
        (asserts! (is-eq tx-sender (get owner registration)) err-unauthorized)

        ;; Update registration
        (map-set registrations registry-id (merge registration { description: new-description }))

        (ok true)
    )
)

;; Transfer ownership of a registration
(define-public (transfer-ownership (registry-id uint) (new-owner principal))
    (let
        (
            (registration (unwrap! (map-get? registrations registry-id) err-not-found))
            (old-owner (get owner registration))
            (new-owner-count (default-to u0 (map-get? owner-registry-count new-owner)))
        )
        ;; Only current owner can transfer
        (asserts! (is-eq tx-sender old-owner) err-unauthorized)

        ;; Update registration owner
        (map-set registrations registry-id (merge registration { owner: new-owner }))

        ;; Add to new owner's index
        (map-set owner-registrations { owner: new-owner, index: new-owner-count } registry-id)
        (map-set owner-registry-count new-owner (+ new-owner-count u1))

        (ok true)
    )
)

;; Revoke a registration (owner only)
(define-public (revoke-registration (registry-id uint))
    (let
        (
            (registration (unwrap! (map-get? registrations registry-id) err-not-found))
        )
        ;; Only owner can revoke
        (asserts! (is-eq tx-sender (get owner registration)) err-unauthorized)

        ;; Update status to revoked
        (map-set registrations registry-id (merge registration { status: "revoked" }))

        (ok true)
    )
)

;; read only functions
;;

;; Get registration details by ID
(define-read-only (get-registration (registry-id uint))
    (ok (map-get? registrations registry-id))
)

;; Get registration by design hash
(define-read-only (get-registration-by-hash (design-hash (string-ascii 64)))
    (match (map-get? design-hash-to-id design-hash)
        registry-id (ok (map-get? registrations registry-id))
        (ok none)
    )
)

;; Get registration ID for owner at specific index
(define-read-only (get-owner-registration-at-index (owner principal) (index uint))
    (ok (map-get? owner-registrations { owner: owner, index: index }))
)

;; Get total number of registrations for an owner
(define-read-only (get-owner-registration-count (owner principal))
    (ok (default-to u0 (map-get? owner-registry-count owner)))
)

;; Get total number of registrations in the system
(define-read-only (get-total-registrations)
    (ok (var-get registry-counter))
)

;; Check if a design hash is already registered
(define-read-only (is-design-registered (design-hash (string-ascii 64)))
    (ok (is-some (map-get? design-hash-to-id design-hash)))
)

;; Verify ownership of a registration
(define-read-only (verify-ownership (registry-id uint) (claimed-owner principal))
    (match (map-get? registrations registry-id)
        registration (ok (is-eq claimed-owner (get owner registration)))
        (ok false)
    )
)

;; private functions
;;

