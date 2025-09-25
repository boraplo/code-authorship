
;; title: code-authorship
;; version: 1.0.0
;; summary: IP registry smart contract for software code authorship verification and license management
;; description: This contract allows developers to register code authorship, manage licenses, and verify intellectual property ownership on the Stacks blockchain.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-license (err u104))
(define-constant err-invalid-input (err u105))

;; License types
(define-constant license-mit u1)
(define-constant license-apache u2)
(define-constant license-gpl u3)
(define-constant license-bsd u4)
(define-constant license-proprietary u5)

;; data vars
;;
(define-data-var next-code-id uint u1)

;; data maps
;;

;; Main registry for code authorship records
(define-map code-registry
    { code-id: uint }
    {
        author: principal,
        title: (string-ascii 100),
        description: (string-ascii 500),
        code-hash: (buff 32),
        license-type: uint,
        registration-block: uint,
        is-active: bool
    }
)

;; Map code hash to code ID for quick lookup
(define-map hash-to-id
    { code-hash: (buff 32) }
    { code-id: uint }
)

;; License details for each code entry
(define-map license-details
    { code-id: uint }
    {
        license-text: (string-ascii 1000),
        commercial-use: bool,
        modification-allowed: bool,
        distribution-allowed: bool,
        attribution-required: bool
    }
)

;; Transfer permissions and ownership changes
(define-map ownership-transfers
    { code-id: uint, from: principal, to: principal }
    {
        approved: bool,
        transfer-block: uint
    }
)

;; Access permissions for specific principals
(define-map access-permissions
    { code-id: uint, grantee: principal }
    {
        can-read: bool,
        can-modify: bool,
        granted-by: principal,
        granted-block: uint
    }
)

;; public functions
;;

;; Register new code authorship
(define-public (register-code
    (title (string-ascii 100))
    (description (string-ascii 500))
    (code-hash (buff 32))
    (license-type uint)
    (license-text (string-ascii 1000))
    (commercial-use bool)
    (modification-allowed bool)
    (distribution-allowed bool)
    (attribution-required bool))
    (let
        (
            (code-id (var-get next-code-id))
        )
        ;; Validate inputs
        (asserts! (> (len title) u0) err-invalid-input)
        (asserts! (> (len description) u0) err-invalid-input)
        (asserts! (and (>= license-type u1) (<= license-type u5)) err-invalid-license)
        (asserts! (is-none (map-get? hash-to-id { code-hash: code-hash })) err-already-exists)

        ;; Register the code
        (map-set code-registry
            { code-id: code-id }
            {
                author: tx-sender,
                title: title,
                description: description,
                code-hash: code-hash,
                license-type: license-type,
                registration-block: block-height,
                is-active: true
            }
        )

        ;; Map hash to ID
        (map-set hash-to-id
            { code-hash: code-hash }
            { code-id: code-id }
        )

        ;; Set license details
        (map-set license-details
            { code-id: code-id }
            {
                license-text: license-text,
                commercial-use: commercial-use,
                modification-allowed: modification-allowed,
                distribution-allowed: distribution-allowed,
                attribution-required: attribution-required
            }
        )

        ;; Increment next ID
        (var-set next-code-id (+ code-id u1))

        (ok code-id)
    )
)

;; Update code information (only by author)
(define-public (update-code
    (code-id uint)
    (title (string-ascii 100))
    (description (string-ascii 500))
    (is-active bool))
    (let
        (
            (code-info (unwrap! (map-get? code-registry { code-id: code-id }) err-not-found))
        )
        ;; Check authorization
        (asserts! (is-eq (get author code-info) tx-sender) err-unauthorized)
        (asserts! (> (len title) u0) err-invalid-input)
        (asserts! (> (len description) u0) err-invalid-input)

        ;; Update the code registry
        (map-set code-registry
            { code-id: code-id }
            (merge code-info {
                title: title,
                description: description,
                is-active: is-active
            })
        )

        (ok true)
    )
)

;; Transfer ownership (requires approval from both parties)
(define-public (initiate-ownership-transfer (code-id uint) (new-owner principal))
    (let
        (
            (code-info (unwrap! (map-get? code-registry { code-id: code-id }) err-not-found))
        )
        ;; Check authorization
        (asserts! (is-eq (get author code-info) tx-sender) err-unauthorized)
        (asserts! (not (is-eq tx-sender new-owner)) err-invalid-input)

        ;; Record transfer intention
        (map-set ownership-transfers
            { code-id: code-id, from: tx-sender, to: new-owner }
            {
                approved: false,
                transfer-block: block-height
            }
        )

        (ok true)
    )
)

;; Accept ownership transfer
(define-public (accept-ownership-transfer (code-id uint) (from principal))
    (let
        (
            (code-info (unwrap! (map-get? code-registry { code-id: code-id }) err-not-found))
            (transfer-info (unwrap! (map-get? ownership-transfers { code-id: code-id, from: from, to: tx-sender }) err-not-found))
        )
        ;; Verify the transfer is to the caller
        (asserts! (is-eq (get author code-info) from) err-unauthorized)

        ;; Update ownership
        (map-set code-registry
            { code-id: code-id }
            (merge code-info { author: tx-sender })
        )

        ;; Mark transfer as approved
        (map-set ownership-transfers
            { code-id: code-id, from: from, to: tx-sender }
            (merge transfer-info { approved: true })
        )

        (ok true)
    )
)

;; Grant access permissions
(define-public (grant-access
    (code-id uint)
    (grantee principal)
    (can-read bool)
    (can-modify bool))
    (let
        (
            (code-info (unwrap! (map-get? code-registry { code-id: code-id }) err-not-found))
        )
        ;; Check authorization
        (asserts! (is-eq (get author code-info) tx-sender) err-unauthorized)
        (asserts! (not (is-eq tx-sender grantee)) err-invalid-input)

        ;; Grant permissions
        (map-set access-permissions
            { code-id: code-id, grantee: grantee }
            {
                can-read: can-read,
                can-modify: can-modify,
                granted-by: tx-sender,
                granted-block: block-height
            }
        )

        (ok true)
    )
)

;; Revoke access permissions
(define-public (revoke-access (code-id uint) (grantee principal))
    (let
        (
            (code-info (unwrap! (map-get? code-registry { code-id: code-id }) err-not-found))
        )
        ;; Check authorization
        (asserts! (is-eq (get author code-info) tx-sender) err-unauthorized)

        ;; Remove permissions
        (map-delete access-permissions { code-id: code-id, grantee: grantee })

        (ok true)
    )
)

;; read only functions
;;

;; Get code information by ID
(define-read-only (get-code-info (code-id uint))
    (map-get? code-registry { code-id: code-id })
)

;; Get code ID by hash
(define-read-only (get-code-id-by-hash (code-hash (buff 32)))
    (map-get? hash-to-id { code-hash: code-hash })
)

;; Get license details
(define-read-only (get-license-details (code-id uint))
    (map-get? license-details { code-id: code-id })
)

;; Check if principal has access to code
(define-read-only (check-access (code-id uint) (principal-check principal))
    (let
        (
            (code-info (map-get? code-registry { code-id: code-id }))
            (access-info (map-get? access-permissions { code-id: code-id, grantee: principal-check }))
        )
        (match code-info
            info (if (is-eq (get author info) principal-check)
                     { is-author: true, can-read: true, can-modify: true }
                     (match access-info
                         perms { is-author: false, can-read: (get can-read perms), can-modify: (get can-modify perms) }
                         { is-author: false, can-read: false, can-modify: false }
                     ))
            { is-author: false, can-read: false, can-modify: false }
        )
    )
)

;; Verify code authorship
(define-read-only (verify-authorship (code-hash (buff 32)) (claimed-author principal))
    (let
        (
            (code-id-info (map-get? hash-to-id { code-hash: code-hash }))
        )
        (match code-id-info
            id-info (let
                        (
                            (code-info (map-get? code-registry { code-id: (get code-id id-info) }))
                        )
                        (match code-info
                            info {
                                verified: (is-eq (get author info) claimed-author),
                                code-id: (get code-id id-info),
                                registration-block: (get registration-block info),
                                is-active: (get is-active info)
                            }
                            { verified: false, code-id: u0, registration-block: u0, is-active: false }
                        ))
            { verified: false, code-id: u0, registration-block: u0, is-active: false }
        )
    )
)

;; Get total registered codes count
(define-read-only (get-total-codes)
    (- (var-get next-code-id) u1)
)

;; Check pending ownership transfer
(define-read-only (get-pending-transfer (code-id uint) (from principal) (to principal))
    (map-get? ownership-transfers { code-id: code-id, from: from, to: to })
)

;; Get license type name
(define-read-only (get-license-type-name (license-type uint))
    (if (is-eq license-type license-mit)
        (some "MIT")
        (if (is-eq license-type license-apache)
            (some "Apache 2.0")
            (if (is-eq license-type license-gpl)
                (some "GPL")
                (if (is-eq license-type license-bsd)
                    (some "BSD")
                    (if (is-eq license-type license-proprietary)
                        (some "Proprietary")
                        none
                    )
                )
            )
        )
    )
)

;; private functions
;;

;; Helper function to validate license type
(define-private (is-valid-license (license-type uint))
    (and (>= license-type u1) (<= license-type u5))
)
