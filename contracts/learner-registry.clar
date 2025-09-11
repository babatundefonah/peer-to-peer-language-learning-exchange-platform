;; Learner Registry Contract
;; Comprehensive user registration and profile management for language learning platform

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u500))
(define-constant err-not-found (err u501))
(define-constant err-already-exists (err u502))
(define-constant err-unauthorized (err u503))
(define-constant err-invalid-data (err u504))
(define-constant err-insufficient-reputation (err u505))
(define-constant err-profile-not-verified (err u506))
(define-constant err-language-not-supported (err u507))
(define-constant err-invalid-proficiency-level (err u508))

;; Proficiency level constants
(define-constant proficiency-beginner u1)
(define-constant proficiency-elementary u2)
(define-constant proficiency-intermediate u3)
(define-constant proficiency-upper-intermediate u4)
(define-constant proficiency-advanced u5)
(define-constant proficiency-native u6)

;; User status constants
(define-constant status-pending u1)
(define-constant status-active u2)
(define-constant status-suspended u3)
(define-constant status-banned u4)
(define-constant status-inactive u5)

;; Language verification status constants
(define-constant verification-unverified u1)
(define-constant verification-pending u2)
(define-constant verification-verified u3)
(define-constant verification-rejected u4)

;; Data Variables
(define-data-var total-users uint u0)
(define-data-var active-users uint u0)
(define-data-var total-languages-supported uint u50) ;; Start with 50 languages
(define-data-var min-reputation-for-teaching uint u50)
(define-data-var profile-verification-fee uint u100) ;; Fee in platform tokens

;; Data Maps
(define-map user-profiles
    principal
    {
        user-id: uint,
        display-name: (string-ascii 100),
        bio: (string-ascii 500),
        avatar-hash: (optional (buff 32)),
        country: (string-ascii 50),
        timezone: (string-ascii 50),
        registration-date: uint,
        last-active: uint,
        status: uint,
        reputation-score: uint,
        total-sessions: uint,
        total-hours-taught: uint,
        total-hours-learned: uint,
        preferred-session-length: uint, ;; in minutes
        age-range: (string-ascii 10), ;; "18-25", "26-35", etc.
        learning-style: (string-ascii 50),
        interests: (list 10 (string-ascii 50)),
        availability-score: uint, ;; 0-100 based on responsiveness
        verification-level: uint, ;; higher = more verified credentials
        emergency-contact: (optional (string-ascii 100))
    }
)

(define-map user-languages
    { user: principal, language: (string-ascii 30) }
    {
        language-code: (string-ascii 10), ;; ISO language codes
        proficiency-level: uint,
        is-native: bool,
        can-teach: bool,
        wants-to-learn: bool,
        verification-status: uint,
        verified-by: (optional principal),
        verification-date: (optional uint),
        certificates: (list 5 (buff 32)), ;; Certificate hashes
        years-of-experience: uint,
        specializations: (list 5 (string-ascii 50)), ;; business, academic, casual, etc.
        preferred-topics: (list 10 (string-ascii 50))
    }
)

(define-map user-availability
    principal
    {
        weekly-schedule: (list 7 { day: uint, hours: (list 24 bool) }), ;; 24-hour availability per day
        timezone-offset: int, ;; UTC offset in hours
        flexible-scheduling: bool,
        advance-booking-days: uint, ;; how many days ahead bookings allowed
        minimum-notice-hours: uint,
        maximum-sessions-per-day: uint,
        preferred-session-times: (list 5 { start-hour: uint, end-hour: uint }),
        break-between-sessions: uint, ;; minutes
        weekend-availability: bool,
        holiday-mode: bool, ;; temporarily unavailable
        auto-accept-sessions: bool
    }
)

(define-map user-preferences
    principal
    {
        preferred-partner-age-range: (optional (string-ascii 10)),
        preferred-partner-gender: (optional (string-ascii 10)),
        preferred-countries: (list 10 (string-ascii 50)),
        avoided-countries: (list 5 (string-ascii 50)),
        session-recording-consent: bool,
        feedback-sharing-consent: bool,
        public-profile: bool,
        match-notification-frequency: uint, ;; hours between notifications
        communication-preferences: (list 5 (string-ascii 20)), ;; text, video, voice
        learning-goals: (list 5 (string-ascii 100)),
        cultural-exchange-interest: bool,
        business-language-focus: bool
    }
)

(define-map user-achievements
    { user: principal, achievement-type: (string-ascii 50) }
    {
        achievement-name: (string-ascii 100),
        description: (string-ascii 300),
        earned-date: uint,
        verification-hash: (buff 32),
        points-awarded: uint,
        badge-level: uint, ;; 1=bronze, 2=silver, 3=gold, 4=platinum
        visible-on-profile: bool,
        certified-by: (optional principal)
    }
)

(define-map language-certifications
    { user: principal, language: (string-ascii 30), level: uint }
    {
        certification-body: (string-ascii 100),
        certificate-name: (string-ascii 100),
        issue-date: uint,
        expiry-date: (optional uint),
        certificate-hash: (buff 32),
        score-achieved: (optional uint),
        verified-on-platform: bool,
        recognition-level: uint ;; platform recognition of certificate value
    }
)

(define-map user-learning-goals
    { user: principal, goal-id: uint }
    {
        goal-description: (string-ascii 200),
        target-language: (string-ascii 30),
        target-proficiency: uint,
        target-date: uint,
        progress-percentage: uint,
        milestones: (list 10 (string-ascii 100)),
        completed-milestones: uint,
        sessions-planned: uint,
        hours-committed: uint,
        accountability-partner: (optional principal)
    }
)

(define-map user-feedback-summary
    principal
    {
        total-feedback-received: uint,
        average-teaching-rating: uint, ;; out of 100
        average-learning-rating: uint, ;; out of 100
        communication-score: uint,
        punctuality-score: uint,
        preparation-score: uint,
        engagement-score: uint,
        cultural-sensitivity-score: uint,
        total-positive-reviews: uint,
        total-negative-reviews: uint,
        improvement-suggestions: (list 5 (string-ascii 100))
    }
)

(define-map supported-languages
    (string-ascii 30)
    {
        language-code: (string-ascii 10),
        language-family: (string-ascii 30),
        native-speakers: uint,
        learning-difficulty: uint, ;; 1-5 scale
        cultural-regions: (list 10 (string-ascii 50)),
        writing-system: (string-ascii 30),
        active-teachers: uint,
        active-learners: uint,
        average-session-price: uint
    }
)

(define-map verification-requests
    { user: principal, request-id: uint }
    {
        verification-type: (string-ascii 50), ;; language, identity, credential
        language: (optional (string-ascii 30)),
        evidence-hashes: (list 10 (buff 32)),
        submission-date: uint,
        review-deadline: uint,
        reviewer: (optional principal),
        status: uint,
        review-notes: (optional (string-ascii 500)),
        verification-result: (optional bool)
    }
)

;; Private Functions
(define-private (is-owner)
    (is-eq tx-sender contract-owner)
)

(define-private (is-valid-proficiency (level uint))
    (and (>= level proficiency-beginner) (<= level proficiency-native))
)

(define-private (is-valid-status (status uint))
    (and (>= status status-pending) (<= status status-inactive))
)

(define-private (generate-user-id)
    (let (
        (id (+ (var-get total-users) u1))
    )
        (var-set total-users id)
        id
    )
)

(define-private (is-user-registered (user principal))
    (is-some (map-get? user-profiles user))
)

(define-private (calculate-verification-level (user principal))
    ;; Simplified calculation - in full implementation would consider multiple factors
    (match (map-get? user-profiles user)
        profile (let (
            (base-score (get reputation-score profile))
            ;; Add verification bonuses
            (verified-languages u0) ;; Would count verified languages
            (certificates u0) ;; Would count certificates
        )
            (/ (+ base-score (* verified-languages u10) (* certificates u5)) u10)
        )
        u0
    )
)

(define-private (update-user-activity (user principal))
    (match (map-get? user-profiles user)
        profile
        (map-set user-profiles user (merge profile {
            last-active: burn-block-height
        }))
        false
    )
)

;; Public Functions

;; Register new user
(define-public (register-user
    (display-name (string-ascii 100))
    (bio (string-ascii 500))
    (country (string-ascii 50))
    (timezone (string-ascii 50))
    (age-range (string-ascii 10))
    (learning-style (string-ascii 50))
    (interests (list 10 (string-ascii 50)))
)
    (let (
        (user-id (generate-user-id))
        (profile-record {
            user-id: user-id,
            display-name: display-name,
            bio: bio,
            avatar-hash: none,
            country: country,
            timezone: timezone,
            registration-date: burn-block-height,
            last-active: burn-block-height,
            status: status-pending,
            reputation-score: u100, ;; Starting reputation
            total-sessions: u0,
            total-hours-taught: u0,
            total-hours-learned: u0,
            preferred-session-length: u60, ;; Default 60 minutes
            age-range: age-range,
            learning-style: learning-style,
            interests: interests,
            availability-score: u50, ;; Neutral starting score
            verification-level: u1,
            emergency-contact: none
        })
    )
        (asserts! (not (is-user-registered tx-sender)) err-already-exists)
        
        (map-set user-profiles tx-sender profile-record)
        
        ;; Initialize default preferences
        (map-set user-preferences tx-sender {
            preferred-partner-age-range: none,
            preferred-partner-gender: none,
            preferred-countries: (list),
            avoided-countries: (list),
            session-recording-consent: false,
            feedback-sharing-consent: true,
            public-profile: true,
            match-notification-frequency: u24,
            communication-preferences: (list "video" "voice"),
            learning-goals: (list),
            cultural-exchange-interest: true,
            business-language-focus: false
        })
        
        ;; Initialize availability (default: weekday evenings)
        (map-set user-availability tx-sender {
            weekly-schedule: (list),
            timezone-offset: 0,
            flexible-scheduling: true,
            advance-booking-days: u7,
            minimum-notice-hours: u2,
            maximum-sessions-per-day: u3,
            preferred-session-times: (list),
            break-between-sessions: u15,
            weekend-availability: true,
            holiday-mode: false,
            auto-accept-sessions: false
        })
        
        (print { action: "user-registered", user-id: user-id, user: tx-sender })
        (ok user-id)
    )
)

;; Add language to user profile
(define-public (add-user-language
    (language (string-ascii 30))
    (language-code (string-ascii 10))
    (proficiency-level uint)
    (is-native bool)
    (can-teach bool)
    (wants-to-learn bool)
    (specializations (list 5 (string-ascii 50)))
)
    (let (
        (language-record {
            language-code: language-code,
            proficiency-level: proficiency-level,
            is-native: is-native,
            can-teach: can-teach,
            wants-to-learn: wants-to-learn,
            verification-status: verification-unverified,
            verified-by: none,
            verification-date: none,
            certificates: (list),
            years-of-experience: u0,
            specializations: specializations,
            preferred-topics: (list)
        })
    )
        (asserts! (is-user-registered tx-sender) err-not-found)
        (asserts! (is-valid-proficiency proficiency-level) err-invalid-proficiency-level)
        (asserts! (is-some (map-get? supported-languages language)) err-language-not-supported)
        
        (map-set user-languages { user: tx-sender, language: language } language-record)
        (update-user-activity tx-sender)
        
        (print { action: "language-added", user: tx-sender, language: language, proficiency: proficiency-level })
        (ok true)
    )
)

;; Update user profile
(define-public (update-profile
    (display-name (optional (string-ascii 100)))
    (bio (optional (string-ascii 500)))
    (timezone (optional (string-ascii 50)))
    (preferred-session-length (optional uint))
    (learning-style (optional (string-ascii 50)))
)
    (let (
        (current-profile (unwrap! (map-get? user-profiles tx-sender) err-not-found))
        (updated-profile (merge current-profile {
            display-name: (default-to (get display-name current-profile) display-name),
            bio: (default-to (get bio current-profile) bio),
            timezone: (default-to (get timezone current-profile) timezone),
            preferred-session-length: (default-to (get preferred-session-length current-profile) preferred-session-length),
            learning-style: (default-to (get learning-style current-profile) learning-style),
            last-active: burn-block-height
        }))
    )
        (map-set user-profiles tx-sender updated-profile)
        
        (print { action: "profile-updated", user: tx-sender })
        (ok true)
    )
)

;; Update user availability
(define-public (update-availability
    (timezone-offset (optional int))
    (flexible-scheduling (optional bool))
    (advance-booking-days (optional uint))
    (minimum-notice-hours (optional uint))
    (maximum-sessions-per-day (optional uint))
    (weekend-availability (optional bool))
)
    (let (
        (current-availability (unwrap! (map-get? user-availability tx-sender) err-not-found))
        (updated-availability (merge current-availability {
            timezone-offset: (default-to (get timezone-offset current-availability) timezone-offset),
            flexible-scheduling: (default-to (get flexible-scheduling current-availability) flexible-scheduling),
            advance-booking-days: (default-to (get advance-booking-days current-availability) advance-booking-days),
            minimum-notice-hours: (default-to (get minimum-notice-hours current-availability) minimum-notice-hours),
            maximum-sessions-per-day: (default-to (get maximum-sessions-per-day current-availability) maximum-sessions-per-day),
            weekend-availability: (default-to (get weekend-availability current-availability) weekend-availability)
        }))
    )
        (asserts! (is-user-registered tx-sender) err-not-found)
        
        (map-set user-availability tx-sender updated-availability)
        (update-user-activity tx-sender)
        
        (print { action: "availability-updated", user: tx-sender })
        (ok true)
    )
)

;; Submit language verification request
(define-public (submit-verification-request
    (request-id uint)
    (verification-type (string-ascii 50))
    (language (optional (string-ascii 30)))
    (evidence-hashes (list 10 (buff 32)))
)
    (let (
        (verification-record {
            verification-type: verification-type,
            language: language,
            evidence-hashes: evidence-hashes,
            submission-date: burn-block-height,
            review-deadline: (+ burn-block-height u1008), ;; ~1 week
            reviewer: none,
            status: verification-pending,
            review-notes: none,
            verification-result: none
        })
    )
        (asserts! (is-user-registered tx-sender) err-not-found)
        
        (map-set verification-requests { user: tx-sender, request-id: request-id } verification-record)
        (update-user-activity tx-sender)
        
        (print { action: "verification-submitted", user: tx-sender, type: verification-type })
        (ok true)
    )
)

;; Add learning goal
(define-public (add-learning-goal
    (goal-id uint)
    (goal-description (string-ascii 200))
    (target-language (string-ascii 30))
    (target-proficiency uint)
    (target-date uint)
    (hours-committed uint)
)
    (let (
        (goal-record {
            goal-description: goal-description,
            target-language: target-language,
            target-proficiency: target-proficiency,
            target-date: target-date,
            progress-percentage: u0,
            milestones: (list),
            completed-milestones: u0,
            sessions-planned: u0,
            hours-committed: hours-committed,
            accountability-partner: none
        })
    )
        (asserts! (is-user-registered tx-sender) err-not-found)
        (asserts! (is-valid-proficiency target-proficiency) err-invalid-proficiency-level)
        (asserts! (> target-date burn-block-height) err-invalid-data)
        
        (map-set user-learning-goals { user: tx-sender, goal-id: goal-id } goal-record)
        (update-user-activity tx-sender)
        
        (print { action: "goal-added", user: tx-sender, language: target-language, goal-id: goal-id })
        (ok true)
    )
)

;; Update user status (admin only)
(define-public (update-user-status (user principal) (new-status uint))
    (let (
        (profile (unwrap! (map-get? user-profiles user) err-not-found))
        (updated-profile (merge profile { status: new-status }))
    )
        (asserts! (is-owner) err-unauthorized)
        (asserts! (is-valid-status new-status) err-invalid-data)
        
        (map-set user-profiles user updated-profile)
        
        (print { action: "status-updated", user: user, new-status: new-status })
        (ok true)
    )
)

;; Add supported language (admin only)
(define-public (add-supported-language
    (language (string-ascii 30))
    (language-code (string-ascii 10))
    (language-family (string-ascii 30))
    (learning-difficulty uint)
    (writing-system (string-ascii 30))
)
    (let (
        (language-record {
            language-code: language-code,
            language-family: language-family,
            native-speakers: u0,
            learning-difficulty: learning-difficulty,
            cultural-regions: (list),
            writing-system: writing-system,
            active-teachers: u0,
            active-learners: u0,
            average-session-price: u0
        })
    )
        (asserts! (is-owner) err-unauthorized)
        (asserts! (<= learning-difficulty u5) err-invalid-data)
        
        (map-set supported-languages language language-record)
        (var-set total-languages-supported (+ (var-get total-languages-supported) u1))
        
        (print { action: "language-added-to-platform", language: language })
        (ok true)
    )
)

;; Read-only Functions

(define-read-only (get-user-profile (user principal))
    (map-get? user-profiles user)
)

(define-read-only (get-user-language (user principal) (language (string-ascii 30)))
    (map-get? user-languages { user: user, language: language })
)

(define-read-only (get-user-availability (user principal))
    (map-get? user-availability user)
)

(define-read-only (get-user-preferences (user principal))
    (map-get? user-preferences user)
)

(define-read-only (get-user-feedback-summary (user principal))
    (map-get? user-feedback-summary user)
)

(define-read-only (get-learning-goal (user principal) (goal-id uint))
    (map-get? user-learning-goals { user: user, goal-id: goal-id })
)

(define-read-only (get-supported-language (language (string-ascii 30)))
    (map-get? supported-languages language)
)

(define-read-only (get-verification-request (user principal) (request-id uint))
    (map-get? verification-requests { user: user, request-id: request-id })
)

(define-read-only (get-platform-stats)
    {
        total-users: (var-get total-users),
        active-users: (var-get active-users),
        supported-languages: (var-get total-languages-supported),
        min-teaching-reputation: (var-get min-reputation-for-teaching)
    }
)

(define-read-only (can-user-teach (user principal) (language (string-ascii 30)))
    (match (map-get? user-languages { user: user, language: language })
        language-data (and
            (get can-teach language-data)
            (>= (get proficiency-level language-data) proficiency-intermediate)
            (match (map-get? user-profiles user)
                profile (and
                    (>= (get reputation-score profile) (var-get min-reputation-for-teaching))
                    (is-eq (get status profile) status-active)
                )
                false
            )
        )
        false
    )
)

(define-read-only (calculate-compatibility-score
    (user1 principal)
    (user2 principal)
    (target-language (string-ascii 30))
)
    ;; Simplified compatibility calculation
    (let (
        (profile1 (map-get? user-profiles user1))
        (profile2 (map-get? user-profiles user2))
        (lang1 (map-get? user-languages { user: user1, language: target-language }))
        (lang2 (map-get? user-languages { user: user2, language: target-language }))
    )
        (match profile1
            p1 (match profile2
                p2 (match lang1
                    l1 (match lang2
                        l2 (let (
                            ;; Basic compatibility factors
                            (reputation-score (/ (+ (get reputation-score p1) (get reputation-score p2)) u2))
                            (availability-score (/ (+ (get availability-score p1) (get availability-score p2)) u2))
                            (language-compatibility (if (and (get can-teach l1) (get wants-to-learn l2)) u50 u0))
                        )
                            (/ (+ reputation-score availability-score language-compatibility) u3)
                        )
                        u0
                    )
                    u0
                )
                u0
            )
            u0
        )
    )
)

(define-read-only (is-user-verified-for-language (user principal) (language (string-ascii 30)))
    (match (map-get? user-languages { user: user, language: language })
        language-data (is-eq (get verification-status language-data) verification-verified)
        false
    )
)


;; title: learner-registry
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

