;; Uniform Compliance Monitor Contract
;; Manages transit bus operator uniform compliance verification and violation tracking

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-invalid-severity (err u105))

;; Data Variables
(define-data-var operator-counter uint u0)
(define-data-var inspection-counter uint u0)
(define-data-var violation-counter uint u0)
(define-data-var correction-counter uint u0)

;; Data Maps

;; Bus Operators
(define-map operators
  { operator-id: uint }
  {
    name: (string-ascii 100),
    badge-number: (string-ascii 20),
    hire-date: uint,
    status: (string-ascii 20),
    compliance-score: uint,
    total-inspections: uint,
    violations-count: uint,
    last-inspection-date: uint,
    is-compliant: bool
  }
)

;; Daily Inspections
(define-map inspections
  { inspection-id: uint }
  {
    operator-id: uint,
    inspector: principal,
    inspection-date: uint,
    passed: bool,
    notes: (string-ascii 500),
    uniform-complete: bool,
    badge-visible: bool,
    appearance-professional: bool,
    created-at: uint
  }
)

;; Violations
(define-map violations
  { violation-id: uint }
  {
    inspection-id: uint,
    operator-id: uint,
    violation-type: (string-ascii 50),
    severity: (string-ascii 20),
    description: (string-ascii 500),
    documented-by: principal,
    documented-at: uint,
    resolved: bool
  }
)

;; Corrections
(define-map corrections
  { correction-id: uint }
  {
    violation-id: uint,
    operator-id: uint,
    action-taken: (string-ascii 500),
    coordinator: principal,
    correction-date: uint,
    verified: bool,
    verifier: (optional principal),
    verification-date: uint
  }
)

;; Inspector Authorization
(define-map authorized-inspectors
  { inspector: principal }
  { authorized: bool, authorized-at: uint }
)

;; Operator Statistics
(define-map operator-stats
  { operator-id: uint }
  {
    compliant-days: uint,
    non-compliant-days: uint,
    minor-violations: uint,
    major-violations: uint,
    critical-violations: uint,
    corrections-completed: uint,
    last-violation-date: uint
  }
)

;; Read-only functions

(define-read-only (get-operator (operator-id uint))
  (map-get? operators { operator-id: operator-id })
)

(define-read-only (get-inspection (inspection-id uint))
  (map-get? inspections { inspection-id: inspection-id })
)

(define-read-only (get-violation (violation-id uint))
  (map-get? violations { violation-id: violation-id })
)

(define-read-only (get-correction (correction-id uint))
  (map-get? corrections { correction-id: correction-id })
)

(define-read-only (get-operator-stats (operator-id uint))
  (map-get? operator-stats { operator-id: operator-id })
)

(define-read-only (is-authorized-inspector (inspector principal))
  (default-to false 
    (get authorized (map-get? authorized-inspectors { inspector: inspector }))
  )
)

(define-read-only (get-operator-counter)
  (ok (var-get operator-counter))
)

(define-read-only (get-inspection-counter)
  (ok (var-get inspection-counter))
)

(define-read-only (get-violation-counter)
  (ok (var-get violation-counter))
)

(define-read-only (get-correction-counter)
  (ok (var-get correction-counter))
)

;; Private functions

(define-private (calculate-compliance-score (total-inspections uint) (violation-count uint))
  (if (is-eq total-inspections u0)
    u100
    (let
      (
        (compliant-inspections (if (>= total-inspections violation-count)
          (- total-inspections violation-count)
          u0
        ))
      )
      (/ (* compliant-inspections u100) total-inspections)
    )
  )
)

(define-private (update-operator-stats-on-inspection 
  (operator-id uint) 
  (passed bool)
  (severity (optional (string-ascii 20)))
)
  (let
    (
      (current-stats (default-to 
        { 
          compliant-days: u0, 
          non-compliant-days: u0, 
          minor-violations: u0,
          major-violations: u0,
          critical-violations: u0,
          corrections-completed: u0,
          last-violation-date: u0
        }
        (map-get? operator-stats { operator-id: operator-id })
      ))
      (new-compliant (if passed 
        (+ (get compliant-days current-stats) u1)
        (get compliant-days current-stats)
      ))
      (new-non-compliant (if (not passed)
        (+ (get non-compliant-days current-stats) u1)
        (get non-compliant-days current-stats)
      ))
      (new-minor (if (is-eq severity (some "minor"))
        (+ (get minor-violations current-stats) u1)
        (get minor-violations current-stats)
      ))
      (new-major (if (is-eq severity (some "major"))
        (+ (get major-violations current-stats) u1)
        (get major-violations current-stats)
      ))
      (new-critical (if (is-eq severity (some "critical"))
        (+ (get critical-violations current-stats) u1)
        (get critical-violations current-stats)
      ))
    )
    (map-set operator-stats
      { operator-id: operator-id }
      {
        compliant-days: new-compliant,
        non-compliant-days: new-non-compliant,
        minor-violations: new-minor,
        major-violations: new-major,
        critical-violations: new-critical,
        corrections-completed: (get corrections-completed current-stats),
        last-violation-date: (if (not passed) block-height (get last-violation-date current-stats))
      }
    )
  )
)

;; Public functions

;; Authorize an inspector
(define-public (authorize-inspector (inspector principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-inspectors
      { inspector: inspector }
      { authorized: true, authorized-at: block-height }
    ))
  )
)

;; Revoke inspector authorization
(define-public (revoke-inspector (inspector principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-inspectors
      { inspector: inspector }
      { authorized: false, authorized-at: block-height }
    ))
  )
)

;; Register a new operator
(define-public (register-operator
  (name (string-ascii 100))
  (badge-number (string-ascii 20))
  (hire-date uint)
)
  (let
    (
      (new-operator-id (+ (var-get operator-counter) u1))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-authorized-inspector tx-sender)) err-unauthorized)
    (asserts! (is-none (map-get? operators { operator-id: new-operator-id })) err-already-exists)
    
    (map-set operators
      { operator-id: new-operator-id }
      {
        name: name,
        badge-number: badge-number,
        hire-date: hire-date,
        status: "active",
        compliance-score: u100,
        total-inspections: u0,
        violations-count: u0,
        last-inspection-date: u0,
        is-compliant: true
      }
    )
    
    (var-set operator-counter new-operator-id)
    (ok new-operator-id)
  )
)

;; Record a daily inspection
(define-public (record-inspection
  (operator-id uint)
  (uniform-complete bool)
  (badge-visible bool)
  (appearance-professional bool)
  (notes (string-ascii 500))
)
  (let
    (
      (operator (unwrap! (map-get? operators { operator-id: operator-id }) err-not-found))
      (new-inspection-id (+ (var-get inspection-counter) u1))
      (passed (and uniform-complete (and badge-visible appearance-professional)))
      (new-total-inspections (+ (get total-inspections operator) u1))
      (new-violations-count (if passed 
        (get violations-count operator)
        (+ (get violations-count operator) u1)
      ))
      (new-compliance-score (calculate-compliance-score new-total-inspections new-violations-count))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-authorized-inspector tx-sender)) err-unauthorized)
    
    ;; Create inspection record
    (map-set inspections
      { inspection-id: new-inspection-id }
      {
        operator-id: operator-id,
        inspector: tx-sender,
        inspection-date: block-height,
        passed: passed,
        notes: notes,
        uniform-complete: uniform-complete,
        badge-visible: badge-visible,
        appearance-professional: appearance-professional,
        created-at: block-height
      }
    )
    
    ;; Update operator record
    (map-set operators
      { operator-id: operator-id }
      (merge operator {
        total-inspections: new-total-inspections,
        violations-count: new-violations-count,
        compliance-score: new-compliance-score,
        last-inspection-date: block-height,
        is-compliant: passed
      })
    )
    
    ;; Update stats
    (update-operator-stats-on-inspection operator-id passed none)
    
    (var-set inspection-counter new-inspection-id)
    (ok new-inspection-id)
  )
)

;; Document a violation
(define-public (document-violation
  (inspection-id uint)
  (violation-type (string-ascii 50))
  (severity (string-ascii 20))
  (description (string-ascii 500))
)
  (let
    (
      (inspection (unwrap! (map-get? inspections { inspection-id: inspection-id }) err-not-found))
      (new-violation-id (+ (var-get violation-counter) u1))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-authorized-inspector tx-sender)) err-unauthorized)
    
    (map-set violations
      { violation-id: new-violation-id }
      {
        inspection-id: inspection-id,
        operator-id: (get operator-id inspection),
        violation-type: violation-type,
        severity: severity,
        description: description,
        documented-by: tx-sender,
        documented-at: block-height,
        resolved: false
      }
    )
    
    ;; Update operator stats with severity
    (update-operator-stats-on-inspection (get operator-id inspection) false (some severity))
    
    (var-set violation-counter new-violation-id)
    (ok new-violation-id)
  )
)

;; Coordinate correction for a violation
(define-public (coordinate-correction
  (violation-id uint)
  (action-taken (string-ascii 500))
)
  (let
    (
      (violation (unwrap! (map-get? violations { violation-id: violation-id }) err-not-found))
      (new-correction-id (+ (var-get correction-counter) u1))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-authorized-inspector tx-sender)) err-unauthorized)
    
    (map-set corrections
      { correction-id: new-correction-id }
      {
        violation-id: violation-id,
        operator-id: (get operator-id violation),
        action-taken: action-taken,
        coordinator: tx-sender,
        correction-date: block-height,
        verified: false,
        verifier: none,
        verification-date: u0
      }
    )
    
    ;; Mark violation as resolved
    (map-set violations
      { violation-id: violation-id }
      (merge violation { resolved: true })
    )
    
    (var-set correction-counter new-correction-id)
    (ok new-correction-id)
  )
)

;; Verify a correction
(define-public (verify-correction (correction-id uint))
  (let
    (
      (correction (unwrap! (map-get? corrections { correction-id: correction-id }) err-not-found))
      (operator-id (get operator-id correction))
      (stats (default-to 
        { 
          compliant-days: u0, 
          non-compliant-days: u0, 
          minor-violations: u0,
          major-violations: u0,
          critical-violations: u0,
          corrections-completed: u0,
          last-violation-date: u0
        }
        (map-get? operator-stats { operator-id: operator-id })
      ))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-authorized-inspector tx-sender)) err-unauthorized)
    
    ;; Update correction
    (map-set corrections
      { correction-id: correction-id }
      (merge correction {
        verified: true,
        verifier: (some tx-sender),
        verification-date: block-height
      })
    )
    
    ;; Update operator stats
    (map-set operator-stats
      { operator-id: operator-id }
      (merge stats {
        corrections-completed: (+ (get corrections-completed stats) u1)
      })
    )
    
    (ok true)
  )
)

;; Update operator compliance status
(define-public (update-compliance-status
  (operator-id uint)
  (is-compliant bool)
  (status (string-ascii 20))
)
  (let
    (
      (operator (unwrap! (map-get? operators { operator-id: operator-id }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-authorized-inspector tx-sender)) err-unauthorized)
    
    (ok (map-set operators
      { operator-id: operator-id }
      (merge operator {
        is-compliant: is-compliant,
        status: status
      })
    ))
  )
)

;; Update operator status
(define-public (update-operator-status
  (operator-id uint)
  (status (string-ascii 20))
)
  (let
    (
      (operator (unwrap! (map-get? operators { operator-id: operator-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (ok (map-set operators
      { operator-id: operator-id }
      (merge operator { status: status })
    ))
  )
)


;; title: uniform-compliance-monitor
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

