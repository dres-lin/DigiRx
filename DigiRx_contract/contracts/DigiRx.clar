;; title: DigiRx
;; version: 1.0.0
;; summary: Digital therapeutics and software-as-medicine protocol
;; description: A smart contract for managing digital therapeutic treatments,
;;              patient enrollment, adherence tracking, and treatment outcomes

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-not-enrolled (err u105))
(define-constant err-treatment-inactive (err u106))

;; data vars
;;
(define-data-var next-treatment-id uint u1)
(define-data-var next-enrollment-id uint u1)

;; data maps
;;

;; Treatment programs
(define-map treatments
    uint
    {
        name: (string-ascii 100),
        description: (string-ascii 500),
        provider: principal,
        duration-days: uint,
        active: bool,
        created-at: uint
    }
)

;; Patient enrollments
(define-map enrollments
    uint
    {
        treatment-id: uint,
        patient: principal,
        enrolled-at: uint,
        completed: bool,
        completion-date: (optional uint),
        adherence-score: uint
    }
)

;; Patient to enrollment mapping
(define-map patient-enrollments
    { patient: principal, treatment-id: uint }
    uint
)

;; Adherence records
(define-map adherence-logs
    { enrollment-id: uint, day: uint }
    {
        completed: bool,
        timestamp: uint,
        notes: (string-ascii 200)
    }
)

;; Treatment outcomes
(define-map treatment-outcomes
    uint
    {
        outcome-score: uint,
        provider-notes: (string-ascii 500),
        recorded-at: uint,
        recorded-by: principal
    }
)

;; Authorized healthcare providers
(define-map authorized-providers
    principal
    bool
)

;; public functions
;;

;; Initialize contract and set owner as authorized provider
(define-public (initialize)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-providers contract-owner true))
    )
)

;; Register a new treatment program
(define-public (register-treatment (name (string-ascii 100)) (description (string-ascii 500)) (duration-days uint))
    (let
        (
            (treatment-id (var-get next-treatment-id))
        )
        (asserts! (is-authorized-provider tx-sender) err-unauthorized)
        (map-set treatments treatment-id
            {
                name: name,
                description: description,
                provider: tx-sender,
                duration-days: duration-days,
                active: true,
                created-at: stacks-block-height
            }
        )
        (var-set next-treatment-id (+ treatment-id u1))
        (ok treatment-id)
    )
)

;; Update treatment status
(define-public (update-treatment-status (treatment-id uint) (active bool))
    (let
        (
            (treatment (unwrap! (map-get? treatments treatment-id) err-not-found))
        )
        (asserts! (is-eq (get provider treatment) tx-sender) err-unauthorized)
        (ok (map-set treatments treatment-id (merge treatment { active: active })))
    )
)

;; Enroll patient in treatment program
(define-public (enroll-patient (treatment-id uint) (patient principal))
    (let
        (
            (treatment (unwrap! (map-get? treatments treatment-id) err-not-found))
            (enrollment-id (var-get next-enrollment-id))
        )
        (asserts! (is-authorized-provider tx-sender) err-unauthorized)
        (asserts! (get active treatment) err-treatment-inactive)
        (asserts! (is-none (map-get? patient-enrollments { patient: patient, treatment-id: treatment-id })) err-already-exists)

        (map-set enrollments enrollment-id
            {
                treatment-id: treatment-id,
                patient: patient,
                enrolled-at: stacks-block-height,
                completed: false,
                completion-date: none,
                adherence-score: u0
            }
        )
        (map-set patient-enrollments { patient: patient, treatment-id: treatment-id } enrollment-id)
        (var-set next-enrollment-id (+ enrollment-id u1))
        (ok enrollment-id)
    )
)

;; Log daily adherence
(define-public (log-adherence (enrollment-id uint) (day uint) (completed bool) (notes (string-ascii 200)))
    (let
        (
            (enrollment (unwrap! (map-get? enrollments enrollment-id) err-not-found))
        )
        (asserts! (or (is-eq tx-sender (get patient enrollment)) (is-authorized-provider tx-sender)) err-unauthorized)
        (ok (map-set adherence-logs { enrollment-id: enrollment-id, day: day }
            {
                completed: completed,
                timestamp: stacks-block-height,
                notes: notes
            }
        ))
    )
)

;; Update adherence score
(define-public (update-adherence-score (enrollment-id uint) (score uint))
    (let
        (
            (enrollment (unwrap! (map-get? enrollments enrollment-id) err-not-found))
        )
        (asserts! (is-authorized-provider tx-sender) err-unauthorized)
        (ok (map-set enrollments enrollment-id (merge enrollment { adherence-score: score })))
    )
)

;; Complete treatment enrollment
(define-public (complete-enrollment (enrollment-id uint))
    (let
        (
            (enrollment (unwrap! (map-get? enrollments enrollment-id) err-not-found))
        )
        (asserts! (is-authorized-provider tx-sender) err-unauthorized)
        (ok (map-set enrollments enrollment-id
            (merge enrollment
                {
                    completed: true,
                    completion-date: (some stacks-block-height)
                }
            )
        ))
    )
)

;; Record treatment outcome
(define-public (record-outcome (enrollment-id uint) (outcome-score uint) (provider-notes (string-ascii 500)))
    (let
        (
            (enrollment (unwrap! (map-get? enrollments enrollment-id) err-not-found))
        )
        (asserts! (is-authorized-provider tx-sender) err-unauthorized)
        (asserts! (get completed enrollment) err-invalid-status)
        (ok (map-set treatment-outcomes enrollment-id
            {
                outcome-score: outcome-score,
                provider-notes: provider-notes,
                recorded-at: stacks-block-height,
                recorded-by: tx-sender
            }
        ))
    )
)

;; Authorize a healthcare provider
(define-public (authorize-provider (provider principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-providers provider true))
    )
)

;; Revoke provider authorization
(define-public (revoke-provider (provider principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-providers provider false))
    )
)

;; read only functions
;;

;; Get treatment details
(define-read-only (get-treatment (treatment-id uint))
    (ok (map-get? treatments treatment-id))
)

;; Get enrollment details
(define-read-only (get-enrollment (enrollment-id uint))
    (ok (map-get? enrollments enrollment-id))
)

;; Get patient enrollment ID
(define-read-only (get-patient-enrollment (patient principal) (treatment-id uint))
    (ok (map-get? patient-enrollments { patient: patient, treatment-id: treatment-id }))
)

;; Get adherence log
(define-read-only (get-adherence-log (enrollment-id uint) (day uint))
    (ok (map-get? adherence-logs { enrollment-id: enrollment-id, day: day }))
)

;; Get treatment outcome
(define-read-only (get-treatment-outcome (enrollment-id uint))
    (ok (map-get? treatment-outcomes enrollment-id))
)

;; Check if provider is authorized
(define-read-only (is-authorized-provider (provider principal))
    (default-to false (map-get? authorized-providers provider))
)

;; Get next treatment ID
(define-read-only (get-next-treatment-id)
    (ok (var-get next-treatment-id))
)

;; Get next enrollment ID
(define-read-only (get-next-enrollment-id)
    (ok (var-get next-enrollment-id))
)

;; private functions
;;
