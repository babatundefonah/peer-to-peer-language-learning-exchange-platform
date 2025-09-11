;; Session Management Contract
;; Comprehensive session lifecycle management for language learning platform

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u600))
(define-constant err-not-found (err u601))
(define-constant err-already-exists (err u602))
(define-constant err-unauthorized (err u603))
(define-constant err-invalid-data (err u604))
(define-constant err-session-not-available (err u605))
(define-constant err-insufficient-tokens (err u606))
(define-constant err-session-already-completed (err u607))
(define-constant err-session-not-started (err u608))
(define-constant err-cancellation-too-late (err u609))

;; Session status constants
(define-constant status-requested u1)
(define-constant status-pending u2)
(define-constant status-confirmed u3)
(define-constant status-in-progress u4)
(define-constant status-completed u5)
(define-constant status-cancelled u6)
(define-constant status-no-show u7)
(define-constant status-disputed u8)

;; Session type constants
(define-constant type-conversation u1)
(define-constant type-structured-lesson u2)
(define-constant type-cultural-exchange u3)
(define-constant type-business-language u4)
(define-constant type-exam-preparation u5)
(define-constant type-writing-practice u6)

;; Payment status constants
(define-constant payment-pending u1)
(define-constant payment-escrowed u2)
(define-constant payment-released u3)
(define-constant payment-refunded u4)

;; Data Variables
(define-data-var next-session-id uint u1)
(define-data-var total-sessions uint u0)
(define-data-var completed-sessions uint u0)
(define-data-var total-session-hours uint u0)
(define-data-var platform-fee-percentage uint u500) ;; 5%
(define-data-var cancellation-deadline-hours uint u2) ;; 2 hours before session
(define-data-var max-session-duration uint u180) ;; 3 hours maximum
(define-data-var min-session-duration uint u30) ;; 30 minutes minimum

;; Data Maps
(define-map learning-sessions
    uint
    {
        session-id: uint,
        learner: principal,
        teacher: principal,
        session-type: uint,
        target-language: (string-ascii 30),
        learning-language: (string-ascii 30),
        scheduled-start: uint,
        scheduled-end: uint,
        actual-start: (optional uint),
        actual-end: (optional uint),
        duration-minutes: uint,
        session-title: (string-ascii 100),
        session-description: (string-ascii 500),
        learning-objectives: (list 5 (string-ascii 100)),
        materials-needed: (list 10 (string-ascii 100)),
        session-notes: (optional (string-ascii 1000)),
        status: uint,
        created-at: uint,
        last-updated: uint,
        session-room-url: (optional (string-ascii 200)),
        recording-url: (optional (string-ascii 200)),
        recording-consent: bool
    }
)

(define-map session-payments
    uint
    {
        session-id: uint,
        learner-payment: uint,
        teacher-earnings: uint,
        platform-fee: uint,
        total-cost: uint,
        payment-status: uint,
        escrow-date: (optional uint),
        release-date: (optional uint),
        refund-date: (optional uint),
        payment-method: (string-ascii 20), ;; tokens, stx, etc.
        currency: (string-ascii 10)
    }
)

(define-map session-feedback
    { session-id: uint, reviewer: principal }
    {
        overall-rating: uint, ;; 1-5 stars
        teaching-quality: uint,
        communication-clarity: uint,
        preparation-level: uint,
        punctuality: uint,
        engagement-level: uint,
        cultural-sensitivity: uint,
        would-recommend: bool,
        written-feedback: (optional (string-ascii 500)),
        improvement-suggestions: (list 3 (string-ascii 200)),
        positive-highlights: (list 3 (string-ascii 200)),
        submission-date: uint,
        verified-participant: bool
    }
)

(define-map session-progress
    uint
    {
        session-id: uint,
        objectives-completed: uint,
        comprehension-level: uint, ;; 1-10 scale
        participation-score: uint, ;; 1-10 scale
        pronunciation-improvement: uint,
        grammar-focus-areas: (list 5 (string-ascii 50)),
        vocabulary-learned: (list 20 (string-ascii 50)),
        mistakes-corrected: uint,
        conversation-fluency: uint,
        homework-assigned: (optional (string-ascii 300)),
        next-session-recommendations: (optional (string-ascii 300)),
        learner-confidence: uint, ;; before/after session
        teacher-assessment: (optional (string-ascii 500))
    }
)

(define-map session-requests
    uint
    {
        request-id: uint,
        learner: principal,
        target-language: (string-ascii 30),
        learning-objectives: (list 5 (string-ascii 100)),
        preferred-session-type: uint,
        preferred-duration: uint,
        preferred-times: (list 3 { start-time: uint, end-time: uint }),
        budget-range: { min: uint, max: uint },
        teacher-requirements: (list 5 (string-ascii 100)),
        special-requests: (optional (string-ascii 300)),
        urgency-level: uint, ;; 1-5, 5 being most urgent
        created-at: uint,
        expires-at: uint,
        status: (string-ascii 20), ;; open, matched, expired, fulfilled
        matched-teachers: (list 5 principal)
    }
)

(define-map teacher-availability
    { teacher: principal, date: uint }
    {
        available-slots: (list 20 { start-hour: uint, end-hour: uint, available: bool }),
        hourly-rates: (list 5 { session-type: uint, rate: uint }),
        maximum-students-per-day: uint,
        break-time-minutes: uint,
        auto-accept-requests: bool,
        preferred-student-levels: (list 6 uint),
        language-specializations: (list 5 (string-ascii 30)),
        teaching-materials-available: bool,
        video-call-platform: (string-ascii 30),
        last-updated: uint
    }
)

(define-map session-materials
    uint
    {
        session-id: uint,
        pre-session-materials: (list 10 { title: (string-ascii 100), url: (string-ascii 200), type: (string-ascii 20) }),
        during-session-materials: (list 10 { title: (string-ascii 100), content-hash: (buff 32) }),
        post-session-materials: (list 10 { title: (string-ascii 100), url: (string-ascii 200) }),
        shared-documents: (list 5 (buff 32)),
        homework-assignments: (list 3 { assignment: (string-ascii 300), due-date: uint }),
        reference-materials: (list 10 (string-ascii 200)),
        custom-exercises: (list 5 { exercise: (string-ascii 200), solution: (string-ascii 200) })
    }
)

(define-map session-analytics
    uint
    {
        session-id: uint,
        speaking-time-learner: uint, ;; seconds
        speaking-time-teacher: uint, ;; seconds
        interruptions-count: uint,
        questions-asked: uint,
        corrections-made: uint,
        new-vocabulary-introduced: uint,
        conversation-topics: (list 10 (string-ascii 50)),
        difficulty-level: uint, ;; 1-10
        engagement-score: uint, ;; calculated metric
        technical-issues: uint, ;; count of issues
        session-quality-score: uint ;; overall calculated score
    }
)

(define-map recurring-sessions
    uint
    {
        series-id: uint,
        learner: principal,
        teacher: principal,
        frequency: (string-ascii 20), ;; weekly, biweekly, monthly
        total-sessions: uint,
        completed-sessions: uint,
        next-session-date: uint,
        session-template: {
            duration: uint,
            session-type: uint,
            learning-objectives: (list 5 (string-ascii 100))
        },
        active: bool,
        created-at: uint,
        last-session-id: (optional uint)
    }
)

;; Private Functions
(define-private (is-owner)
    (is-eq tx-sender contract-owner)
)

(define-private (generate-session-id)
    (let (
        (id (var-get next-session-id))
    )
        (var-set next-session-id (+ id u1))
        id
    )
)

(define-private (is-valid-session-type (session-type uint))
    (and (>= session-type type-conversation) (<= session-type type-writing-practice))
)

(define-private (is-valid-duration (duration uint))
    (and (>= duration (var-get min-session-duration)) (<= duration (var-get max-session-duration)))
)

(define-private (calculate-platform-fee (amount uint))
    (/ (* amount (var-get platform-fee-percentage)) u10000)
)

(define-private (is-session-participant (session-id uint) (user principal))
    (match (map-get? learning-sessions session-id)
        session (or
            (is-eq user (get learner session))
            (is-eq user (get teacher session))
        )
        false
    )
)

(define-private (can-cancel-session (session-id uint) (current-time uint))
    (match (map-get? learning-sessions session-id)
        session (let (
            (cancellation-deadline (- (get scheduled-start session) 
                (* (var-get cancellation-deadline-hours) u3600)))
        )
            (< current-time cancellation-deadline)
        )
        false
    )
)

;; Public Functions

;; Create a new learning session
(define-public (create-session
    (teacher principal)
    (session-type uint)
    (target-language (string-ascii 30))
    (learning-language (string-ascii 30))
    (scheduled-start uint)
    (duration-minutes uint)
    (session-title (string-ascii 100))
    (session-description (string-ascii 500))
    (learning-objectives (list 5 (string-ascii 100)))
    (cost uint)
)
    (let (
        (session-id (generate-session-id))
        (scheduled-end (+ scheduled-start (* duration-minutes u60)))
        (platform-fee (calculate-platform-fee cost))
        (teacher-earnings (- cost platform-fee))
        (session-record {
            session-id: session-id,
            learner: tx-sender,
            teacher: teacher,
            session-type: session-type,
            target-language: target-language,
            learning-language: learning-language,
            scheduled-start: scheduled-start,
            scheduled-end: scheduled-end,
            actual-start: none,
            actual-end: none,
            duration-minutes: duration-minutes,
            session-title: session-title,
            session-description: session-description,
            learning-objectives: learning-objectives,
            materials-needed: (list),
            session-notes: none,
            status: status-requested,
            created-at: burn-block-height,
            last-updated: burn-block-height,
            session-room-url: none,
            recording-url: none,
            recording-consent: false
        })
        (payment-record {
            session-id: session-id,
            learner-payment: cost,
            teacher-earnings: teacher-earnings,
            platform-fee: platform-fee,
            total-cost: cost,
            payment-status: payment-pending,
            escrow-date: none,
            release-date: none,
            refund-date: none,
            payment-method: "tokens",
            currency: "LEARN"
        })
    )
        (asserts! (is-valid-session-type session-type) err-invalid-data)
        (asserts! (is-valid-duration duration-minutes) err-invalid-data)
        (asserts! (> scheduled-start burn-block-height) err-invalid-data)
        (asserts! (> cost u0) err-invalid-data)
        
        (map-set learning-sessions session-id session-record)
        (map-set session-payments session-id payment-record)
        (var-set total-sessions (+ (var-get total-sessions) u1))
        
        (print { action: "session-created", session-id: session-id, learner: tx-sender, teacher: teacher })
        (ok session-id)
    )
)

;; Accept a session request (teacher)
(define-public (accept-session (session-id uint))
    (let (
        (session (unwrap! (map-get? learning-sessions session-id) err-not-found))
        (updated-session (merge session {
            status: status-confirmed,
            last-updated: burn-block-height
        }))
    )
        (asserts! (is-eq tx-sender (get teacher session)) err-unauthorized)
        (asserts! (is-eq (get status session) status-requested) err-invalid-data)
        
        (map-set learning-sessions session-id updated-session)
        
        ;; Update payment status to escrowed
        (match (map-get? session-payments session-id)
            payment (map-set session-payments session-id (merge payment {
                payment-status: payment-escrowed,
                escrow-date: (some burn-block-height)
            }))
            false
        )
        
        (print { action: "session-accepted", session-id: session-id, teacher: tx-sender })
        (ok true)
    )
)

;; Start a session
(define-public (start-session (session-id uint) (session-room-url (string-ascii 200)))
    (let (
        (session (unwrap! (map-get? learning-sessions session-id) err-not-found))
        (updated-session (merge session {
            status: status-in-progress,
            actual-start: (some burn-block-height),
            session-room-url: (some session-room-url),
            last-updated: burn-block-height
        }))
    )
        (asserts! (is-session-participant session-id tx-sender) err-unauthorized)
        (asserts! (is-eq (get status session) status-confirmed) err-invalid-data)
        
        (map-set learning-sessions session-id updated-session)
        
        (print { action: "session-started", session-id: session-id, participant: tx-sender })
        (ok true)
    )
)

;; Complete a session
(define-public (complete-session
    (session-id uint)
    (session-notes (string-ascii 1000))
    (recording-url (optional (string-ascii 200)))
)
    (let (
        (session (unwrap! (map-get? learning-sessions session-id) err-not-found))
        (updated-session (merge session {
            status: status-completed,
            actual-end: (some burn-block-height),
            session-notes: (some session-notes),
            recording-url: recording-url,
            last-updated: burn-block-height
        }))
    )
        (asserts! (is-session-participant session-id tx-sender) err-unauthorized)
        (asserts! (is-eq (get status session) status-in-progress) err-invalid-data)
        
        (map-set learning-sessions session-id updated-session)
        (var-set completed-sessions (+ (var-get completed-sessions) u1))
        (var-set total-session-hours (+ (var-get total-session-hours) (get duration-minutes session)))
        
        ;; Release payment to teacher
        (match (map-get? session-payments session-id)
            payment (map-set session-payments session-id (merge payment {
                payment-status: payment-released,
                release-date: (some burn-block-height)
            }))
            false
        )
        
        (print { action: "session-completed", session-id: session-id, participant: tx-sender })
        (ok true)
    )
)

;; Cancel a session
(define-public (cancel-session
    (session-id uint)
    (cancellation-reason (string-ascii 200))
)
    (let (
        (session (unwrap! (map-get? learning-sessions session-id) err-not-found))
        (updated-session (merge session {
            status: status-cancelled,
            last-updated: burn-block-height
        }))
    )
        (asserts! (is-session-participant session-id tx-sender) err-unauthorized)
        (asserts! (or
            (is-eq (get status session) status-requested)
            (is-eq (get status session) status-confirmed)
        ) err-invalid-data)
        (asserts! (can-cancel-session session-id burn-block-height) err-cancellation-too-late)
        
        (map-set learning-sessions session-id updated-session)
        
        ;; Process refund
        (match (map-get? session-payments session-id)
            payment (map-set session-payments session-id (merge payment {
                payment-status: payment-refunded,
                refund-date: (some burn-block-height)
            }))
            false
        )
        
        (print { action: "session-cancelled", session-id: session-id, reason: cancellation-reason })
        (ok true)
    )
)

;; Submit session feedback
(define-public (submit-feedback
    (session-id uint)
    (overall-rating uint)
    (teaching-quality uint)
    (communication-clarity uint)
    (preparation-level uint)
    (written-feedback (optional (string-ascii 500)))
    (would-recommend bool)
)
    (let (
        (session (unwrap! (map-get? learning-sessions session-id) err-not-found))
        (feedback-record {
            overall-rating: overall-rating,
            teaching-quality: teaching-quality,
            communication-clarity: communication-clarity,
            preparation-level: preparation-level,
            punctuality: u5, ;; Default, could be calculated
            engagement-level: u5, ;; Default, could be calculated
            cultural-sensitivity: u5, ;; Default, could be calculated
            would-recommend: would-recommend,
            written-feedback: written-feedback,
            improvement-suggestions: (list),
            positive-highlights: (list),
            submission-date: burn-block-height,
            verified-participant: true
        })
    )
        (asserts! (is-session-participant session-id tx-sender) err-unauthorized)
        (asserts! (is-eq (get status session) status-completed) err-invalid-data)
        (asserts! (and (<= overall-rating u5) (>= overall-rating u1)) err-invalid-data)
        
        (map-set session-feedback { session-id: session-id, reviewer: tx-sender } feedback-record)
        
        (print { action: "feedback-submitted", session-id: session-id, reviewer: tx-sender, rating: overall-rating })
        (ok true)
    )
)

;; Record session progress (teacher only)
(define-public (record-progress
    (session-id uint)
    (objectives-completed uint)
    (comprehension-level uint)
    (vocabulary-learned (list 20 (string-ascii 50)))
    (teacher-assessment (string-ascii 500))
)
    (let (
        (session (unwrap! (map-get? learning-sessions session-id) err-not-found))
        (progress-record {
            session-id: session-id,
            objectives-completed: objectives-completed,
            comprehension-level: comprehension-level,
            participation-score: u8, ;; Default, could be more sophisticated
            pronunciation-improvement: u7, ;; Default
            grammar-focus-areas: (list),
            vocabulary-learned: vocabulary-learned,
            mistakes-corrected: u0,
            conversation-fluency: u7,
            homework-assigned: none,
            next-session-recommendations: none,
            learner-confidence: u7,
            teacher-assessment: (some teacher-assessment)
        })
    )
        (asserts! (is-eq tx-sender (get teacher session)) err-unauthorized)
        (asserts! (is-eq (get status session) status-completed) err-invalid-data)
        (asserts! (<= objectives-completed (len (get learning-objectives session))) err-invalid-data)
        (asserts! (and (<= comprehension-level u10) (>= comprehension-level u1)) err-invalid-data)
        
        (map-set session-progress session-id progress-record)
        
        (print { action: "progress-recorded", session-id: session-id, teacher: tx-sender })
        (ok true)
    )
)

;; Create session request
(define-public (create-session-request
    (target-language (string-ascii 30))
    (learning-objectives (list 5 (string-ascii 100)))
    (preferred-session-type uint)
    (preferred-duration uint)
    (budget-max uint)
    (urgency-level uint)
)
    (let (
        (request-id (generate-session-id)) ;; Reusing the same ID generator
        (request-record {
            request-id: request-id,
            learner: tx-sender,
            target-language: target-language,
            learning-objectives: learning-objectives,
            preferred-session-type: preferred-session-type,
            preferred-duration: preferred-duration,
            preferred-times: (list),
            budget-range: { min: u0, max: budget-max },
            teacher-requirements: (list),
            special-requests: none,
            urgency-level: urgency-level,
            created-at: burn-block-height,
            expires-at: (+ burn-block-height u1008), ;; 1 week
            status: "open",
            matched-teachers: (list)
        })
    )
        (asserts! (is-valid-session-type preferred-session-type) err-invalid-data)
        (asserts! (is-valid-duration preferred-duration) err-invalid-data)
        (asserts! (and (<= urgency-level u5) (>= urgency-level u1)) err-invalid-data)
        
        (map-set session-requests request-id request-record)
        
        (print { action: "session-request-created", request-id: request-id, learner: tx-sender })
        (ok request-id)
    )
)

;; Read-only Functions

(define-read-only (get-session (session-id uint))
    (map-get? learning-sessions session-id)
)

(define-read-only (get-session-payment (session-id uint))
    (map-get? session-payments session-id)
)

(define-read-only (get-session-feedback (session-id uint) (reviewer principal))
    (map-get? session-feedback { session-id: session-id, reviewer: reviewer })
)

(define-read-only (get-session-progress (session-id uint))
    (map-get? session-progress session-id)
)

(define-read-only (get-session-request (request-id uint))
    (map-get? session-requests request-id)
)

(define-read-only (get-platform-stats)
    {
        total-sessions: (var-get total-sessions),
        completed-sessions: (var-get completed-sessions),
        total-hours: (var-get total-session-hours),
        platform-fee: (var-get platform-fee-percentage),
        completion-rate: (if (> (var-get total-sessions) u0)
            (/ (* (var-get completed-sessions) u100) (var-get total-sessions))
            u0
        )
    }
)

(define-read-only (can-user-create-session (user principal) (teacher principal))
    ;; Simplified check - in full implementation would verify reputation, availability, etc.
    (and
        (not (is-eq user teacher))
        true ;; Additional checks would go here
    )
)

(define-read-only (calculate-session-cost
    (teacher principal)
    (session-type uint)
    (duration uint)
)
    ;; Simplified calculation - in full implementation would check teacher rates
    (let (
        (base-rate u25) ;; Base rate per hour
        (type-multiplier (if (is-eq session-type type-business-language) u150 u100)) ;; Percentage
        (hours (/ duration u60))
    )
        (/ (* base-rate hours type-multiplier) u100)
    )
)

(define-read-only (get-user-session-count (user principal))
    ;; Would need to implement proper counting logic
    u0 ;; Placeholder
)


;; title: session-management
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

