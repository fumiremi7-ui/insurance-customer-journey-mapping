;; Insurance Customer Journey Mapping Platform
;; Experience platform with touchpoint analysis, pain point identification, improvement design, and implementation

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-score (err u103))
(define-constant err-unauthorized (err u104))

;; Data Variables
(define-data-var platform-enabled bool true)
(define-data-var total-journeys uint u0)

;; Data Maps
(define-map customer-journeys
    { journey-id: uint }
    {
        insurance-type: (string-ascii 50),
        customer-segment: (string-ascii 50),
        start-phase: (string-ascii 50),
        end-phase: (string-ascii 50),
        mapped-by: principal,
        mapping-date: uint
    }
)

(define-map touchpoint-analysis
    { touchpoint-id: uint }
    {
        journey-id: uint,
        touchpoint-name: (string-ascii 100),
        channel: (string-ascii 50),
        interaction-type: (string-ascii 50),
        satisfaction-score: uint,
        analyzed-by: principal,
        analysis-date: uint
    }
)

(define-map pain-points
    { pain-point-id: uint }
    {
        journey-id: uint,
        touchpoint-id: uint,
        description: (string-ascii 200),
        severity: (string-ascii 20),
        frequency: (string-ascii 20),
        impact-score: uint,
        identified-by: principal
    }
)

(define-map improvement-designs
    { design-id: uint }
    {
        pain-point-id: uint,
        proposed-solution: (string-ascii 200),
        expected-impact: uint,
        implementation-effort: (string-ascii 20),
        priority: (string-ascii 20),
        designed-by: principal,
        design-date: uint
    }
)

(define-map implementations
    { implementation-id: uint }
    {
        design-id: uint,
        implementation-status: (string-ascii 20),
        start-date: uint,
        completion-date: uint,
        actual-impact: uint,
        implemented-by: principal
    }
)

;; Read-only functions
(define-read-only (get-journey (journey-id uint))
    (ok (map-get? customer-journeys { journey-id: journey-id }))
)

(define-read-only (get-touchpoint (touchpoint-id uint))
    (ok (map-get? touchpoint-analysis { touchpoint-id: touchpoint-id }))
)

(define-read-only (get-pain-point (pain-point-id uint))
    (ok (map-get? pain-points { pain-point-id: pain-point-id }))
)

(define-read-only (get-design (design-id uint))
    (ok (map-get? improvement-designs { design-id: design-id }))
)

(define-read-only (get-implementation (implementation-id uint))
    (ok (map-get? implementations { implementation-id: implementation-id }))
)

(define-read-only (get-total-journeys)
    (ok (var-get total-journeys))
)

(define-read-only (is-platform-enabled)
    (ok (var-get platform-enabled))
)

;; Public functions
(define-public (create-journey (journey-id uint) (insurance-type (string-ascii 50)) (customer-segment (string-ascii 50)) (start-phase (string-ascii 50)) (end-phase (string-ascii 50)))
    (let ((existing (map-get? customer-journeys { journey-id: journey-id })))
        (asserts! (is-none existing) err-already-exists)
        (var-set total-journeys (+ (var-get total-journeys) u1))
        (ok (map-set customer-journeys
            { journey-id: journey-id }
            {
                insurance-type: insurance-type,
                customer-segment: customer-segment,
                start-phase: start-phase,
                end-phase: end-phase,
                mapped-by: tx-sender,
                mapping-date: stacks-block-height
            }
        ))
    )
)

(define-public (analyze-touchpoint (touchpoint-id uint) (journey-id uint) (touchpoint-name (string-ascii 100)) (channel (string-ascii 50)) (interaction-type (string-ascii 50)) (satisfaction-score uint))
    (begin
        (asserts! (is-some (map-get? customer-journeys { journey-id: journey-id })) err-not-found)
        (asserts! (<= satisfaction-score u100) err-invalid-score)
        (ok (map-set touchpoint-analysis
            { touchpoint-id: touchpoint-id }
            {
                journey-id: journey-id,
                touchpoint-name: touchpoint-name,
                channel: channel,
                interaction-type: interaction-type,
                satisfaction-score: satisfaction-score,
                analyzed-by: tx-sender,
                analysis-date: stacks-block-height
            }
        ))
    )
)

(define-public (identify-pain-point (pain-point-id uint) (journey-id uint) (touchpoint-id uint) (description (string-ascii 200)) (severity (string-ascii 20)) (frequency (string-ascii 20)) (impact-score uint))
    (begin
        (asserts! (is-some (map-get? customer-journeys { journey-id: journey-id })) err-not-found)
        (asserts! (<= impact-score u100) err-invalid-score)
        (ok (map-set pain-points
            { pain-point-id: pain-point-id }
            {
                journey-id: journey-id,
                touchpoint-id: touchpoint-id,
                description: description,
                severity: severity,
                frequency: frequency,
                impact-score: impact-score,
                identified-by: tx-sender
            }
        ))
    )
)

(define-public (design-improvement (design-id uint) (pain-point-id uint) (proposed-solution (string-ascii 200)) (expected-impact uint) (implementation-effort (string-ascii 20)) (priority (string-ascii 20)))
    (begin
        (asserts! (is-some (map-get? pain-points { pain-point-id: pain-point-id })) err-not-found)
        (asserts! (<= expected-impact u100) err-invalid-score)
        (ok (map-set improvement-designs
            { design-id: design-id }
            {
                pain-point-id: pain-point-id,
                proposed-solution: proposed-solution,
                expected-impact: expected-impact,
                implementation-effort: implementation-effort,
                priority: priority,
                designed-by: tx-sender,
                design-date: stacks-block-height
            }
        ))
    )
)

(define-public (start-implementation (implementation-id uint) (design-id uint))
    (begin
        (asserts! (is-some (map-get? improvement-designs { design-id: design-id })) err-not-found)
        (ok (map-set implementations
            { implementation-id: implementation-id }
            {
                design-id: design-id,
                implementation-status: "in-progress",
                start-date: stacks-block-height,
                completion-date: u0,
                actual-impact: u0,
                implemented-by: tx-sender
            }
        ))
    )
)

(define-public (complete-implementation (implementation-id uint) (actual-impact uint))
    (let ((implementation (unwrap! (map-get? implementations { implementation-id: implementation-id }) err-not-found)))
        (asserts! (is-eq tx-sender (get implemented-by implementation)) err-unauthorized)
        (asserts! (<= actual-impact u100) err-invalid-score)
        (ok (map-set implementations
            { implementation-id: implementation-id }
            (merge implementation {
                implementation-status: "completed",
                completion-date: stacks-block-height,
                actual-impact: actual-impact
            })
        ))
    )
)

(define-public (toggle-platform)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (var-set platform-enabled (not (var-get platform-enabled))))
    )
)

