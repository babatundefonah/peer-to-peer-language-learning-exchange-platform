;; Language Profiles Contract
;; Manages user profiles, language preferences, and reputation

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u401))
(define-constant ERR_PROFILE_NOT_FOUND (err u404))
(define-constant ERR_INVALID_SKILL_LEVEL (err u400))
(define-constant ERR_LANGUAGE_NOT_FOUND (err u405))

;; Data Variables
(define-data-var next-profile-id uint u1)

;; Data Maps
(define-map profiles
  { user: principal }
  {
    profile-id: uint,
    native-languages: (list 5 (string-ascii 20)),
    learning-languages: (list 10 (string-ascii 20)),
    teaching-languages: (list 10 (string-ascii 20)),
    bio: (string-utf8 500),
    hourly-rate: uint,
    reputation-score: uint,
    total-sessions: uint,
    created-at: uint,
    is-active: bool
  }
)

(define-map language-skills
  { user: principal, language: (string-ascii 20) }
  {
    skill-level: uint, ;; 1-5 scale
    is-native: bool,
    can-teach: bool,
    wants-to-learn: bool
  }
)

(define-map user-ratings
  { user: principal }
  {
    total-rating: uint,
    rating-count: uint,
    average-rating: uint
  }
)

;; Private Functions
(define-private (is-valid-skill-level (level uint))
  (and (>= level u1) (<= level u5))
)

(define-private (calculate-average-rating (total uint) (count uint))
  (if (> count u0)
    (/ total count)
    u0
  )
)

;; Public Functions

;; Create user profile
(define-public (create-profile 
  (native-langs (list 5 (string-ascii 20)))
  (learning-langs (list 10 (string-ascii 20)))
  (teaching-langs (list 10 (string-ascii 20)))
  (bio (string-utf8 500))
  (hourly-rate uint)
)
  (let 
    (
      (profile-id (var-get next-profile-id))
      (user tx-sender)
    )
    (asserts! (is-none (map-get? profiles { user: user })) ERR_NOT_AUTHORIZED)
    
    (map-set profiles { user: user }
      {
        profile-id: profile-id,
        native-languages: native-langs,
        learning-languages: learning-langs,
        teaching-languages: teaching-langs,
        bio: bio,
        hourly-rate: hourly-rate,
        reputation-score: u100, ;; Start with base reputation
        total-sessions: u0,
        created-at: block-height,
        is-active: true
      }
    )
    
    (var-set next-profile-id (+ profile-id u1))
    (ok profile-id)
  )
)

;; Update profile
(define-public (update-profile
  (native-langs (list 5 (string-ascii 20)))
  (learning-langs (list 10 (string-ascii 20)))
  (teaching-langs (list 10 (string-ascii 20)))
  (bio (string-utf8 500))
  (hourly-rate uint)
)
  (let 
    (
      (user tx-sender)
      (current-profile (unwrap! (map-get? profiles { user: user }) ERR_PROFILE_NOT_FOUND))
    )
    
    (map-set profiles { user: user }
      (merge current-profile
        {
          native-languages: native-langs,
          learning-languages: learning-langs,
          teaching-languages: teaching-langs,
          bio: bio,
          hourly-rate: hourly-rate
        }
      )
    )
    (ok true)
  )
)

;; Set language skill
(define-public (set-language-skill 
  (language (string-ascii 20))
  (skill-level uint)
  (is-native bool)
  (can-teach bool)
  (wants-to-learn bool)
)
  (begin
    (asserts! (is-valid-skill-level skill-level) ERR_INVALID_SKILL_LEVEL)
    (asserts! (is-some (map-get? profiles { user: tx-sender })) ERR_PROFILE_NOT_FOUND)
    
    (map-set language-skills 
      { user: tx-sender, language: language }
      {
        skill-level: skill-level,
        is-native: is-native,
        can-teach: can-teach,
        wants-to-learn: wants-to-learn
      }
    )
    (ok true)
  )
)

;; Rate user after session
(define-public (rate-user (rated-user principal) (rating uint))
  (let 
    (
      (current-ratings (default-to 
        { total-rating: u0, rating-count: u0, average-rating: u0 }
        (map-get? user-ratings { user: rated-user })
      ))
      (new-total (+ (get total-rating current-ratings) rating))
      (new-count (+ (get rating-count current-ratings) u1))
    )
    (asserts! (and (>= rating u1) (<= rating u5)) ERR_INVALID_SKILL_LEVEL)
    (asserts! (is-some (map-get? profiles { user: rated-user })) ERR_PROFILE_NOT_FOUND)
    
    (map-set user-ratings { user: rated-user }
      {
        total-rating: new-total,
        rating-count: new-count,
        average-rating: (calculate-average-rating new-total new-count)
      }
    )
    (ok true)
  )
)

;; Increment session count
(define-public (increment-session-count (user principal))
  (let 
    (
      (current-profile (unwrap! (map-get? profiles { user: user }) ERR_PROFILE_NOT_FOUND))
    )
    (map-set profiles { user: user }
      (merge current-profile
        {
          total-sessions: (+ (get total-sessions current-profile) u1)
        }
      )
    )
    (ok true)
  )
)

;; Toggle profile active status
(define-public (toggle-profile-status)
  (let 
    (
      (user tx-sender)
      (current-profile (unwrap! (map-get? profiles { user: user }) ERR_PROFILE_NOT_FOUND))
    )
    (map-set profiles { user: user }
      (merge current-profile
        {
          is-active: (not (get is-active current-profile))
        }
      )
    )
    (ok (not (get is-active current-profile)))
  )
)

;; Read-only Functions

;; Get profile
(define-read-only (get-profile (user principal))
  (map-get? profiles { user: user })
)

;; Get language skill
(define-read-only (get-language-skill (user principal) (language (string-ascii 20)))
  (map-get? language-skills { user: user, language: language })
)

;; Get user ratings
(define-read-only (get-user-ratings (user principal))
  (map-get? user-ratings { user: user })
)

;; Check if user has profile
(define-read-only (has-profile (user principal))
  (is-some (map-get? profiles { user: user }))
)

;; Get next profile ID
(define-read-only (get-next-profile-id)
  (var-get next-profile-id)
)

;; Get profile by ID
(define-read-only (get-profile-by-id (profile-id uint))
  (let 
    (
      (profiles-list (map get-profile-data (list tx-sender))) ;; Simplified for demo
    )
    (filter is-matching-profile profiles-list)
  )
)

(define-private (get-profile-data (user principal))
  (map-get? profiles { user: user })
)

(define-private (is-matching-profile (profile-opt (optional {profile-id: uint, native-languages: (list 5 (string-ascii 20)), learning-languages: (list 10 (string-ascii 20)), teaching-languages: (list 10 (string-ascii 20)), bio: (string-utf8 500), hourly-rate: uint, reputation-score: uint, total-sessions: uint, created-at: uint, is-active: bool})))
  (match profile-opt
    profile true
    false
  )
)
