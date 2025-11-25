;; title: artVault
;; version: 1.0.0
;; summary: Stores cryptographic hashes of design assets in an on-chain registry
;; description: Creates immutable proofs of creation and facilitates intellectual property claims

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-asset-already-registered (err u101))
(define-constant err-asset-not-found (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-hash (err u104))

;; data vars
(define-data-var asset-counter uint u0)

;; data maps
;; Main registry mapping asset-id to asset details
(define-map asset-registry
  uint
  {
    hash: (buff 32),
    creator: principal,
    timestamp: uint,
    metadata-uri: (optional (string-ascii 256)),
    description: (optional (string-utf8 500))
  }
)

;; Reverse lookup: hash to asset-id for duplicate prevention
(define-map hash-to-asset-id
  (buff 32)
  uint
)

;; Track all assets by creator
(define-map creator-assets
  principal
  (list 200 uint)
)

;; public functions

;; Register a new design asset with its cryptographic hash
(define-public (register-asset
    (asset-hash (buff 32))
    (metadata-uri (optional (string-ascii 256)))
    (description (optional (string-utf8 500))))
  (let
    (
      (asset-id (+ (var-get asset-counter) u1))
      (caller tx-sender)
    )
    ;; Validate hash is not empty (at least one non-zero byte)
    (asserts! (> (len asset-hash) u0) err-invalid-hash)

    ;; Check if hash already exists
    (asserts! (is-none (map-get? hash-to-asset-id asset-hash)) err-asset-already-registered)

    ;; Register the asset
    (map-set asset-registry asset-id {
      hash: asset-hash,
      creator: caller,
      timestamp: stacks-block-height,
      metadata-uri: metadata-uri,
      description: description
    })

    ;; Create reverse lookup
    (map-set hash-to-asset-id asset-hash asset-id)

    ;; Track asset for creator
    (map-set creator-assets caller
      (unwrap! (as-max-len?
        (append (default-to (list) (map-get? creator-assets caller)) asset-id)
        u200)
        err-asset-already-registered))

    ;; Increment counter
    (var-set asset-counter asset-id)

    (ok asset-id)
  )
)

;; Update metadata URI for an asset (only by creator)
(define-public (update-metadata-uri (asset-id uint) (new-uri (string-ascii 256)))
  (let
    (
      (asset (unwrap! (map-get? asset-registry asset-id) err-asset-not-found))
    )
    ;; Only creator can update
    (asserts! (is-eq tx-sender (get creator asset)) err-unauthorized)

    ;; Update the metadata URI
    (map-set asset-registry asset-id
      (merge asset { metadata-uri: (some new-uri) }))

    (ok true)
  )
)

;; Update description for an asset (only by creator)
(define-public (update-description (asset-id uint) (new-description (string-utf8 500)))
  (let
    (
      (asset (unwrap! (map-get? asset-registry asset-id) err-asset-not-found))
    )
    ;; Only creator can update
    (asserts! (is-eq tx-sender (get creator asset)) err-unauthorized)

    ;; Update the description
    (map-set asset-registry asset-id
      (merge asset { description: (some new-description) }))

    (ok true)
  )
)

;; read only functions

;; Get asset details by ID
(define-read-only (get-asset (asset-id uint))
  (ok (map-get? asset-registry asset-id))
)

;; Get asset ID by hash
(define-read-only (get-asset-id-by-hash (asset-hash (buff 32)))
  (ok (map-get? hash-to-asset-id asset-hash))
)

;; Verify if a hash is registered
(define-read-only (is-hash-registered (asset-hash (buff 32)))
  (ok (is-some (map-get? hash-to-asset-id asset-hash)))
)

;; Get all assets by creator
(define-read-only (get-assets-by-creator (creator principal))
  (ok (map-get? creator-assets creator))
)

;; Get total number of registered assets
(define-read-only (get-total-assets)
  (ok (var-get asset-counter))
)

;; Verify ownership of an asset
(define-read-only (verify-creator (asset-id uint) (claimed-creator principal))
  (match (map-get? asset-registry asset-id)
    asset (ok (is-eq (get creator asset) claimed-creator))
    (ok false)
  )
)

;; Get asset creation timestamp
(define-read-only (get-asset-timestamp (asset-id uint))
  (match (map-get? asset-registry asset-id)
    asset (ok (some (get timestamp asset)))
    (ok none)
  )
)
