;; Session Booking Contract
;; Handles session creation, booking, cancellation, and completion

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u401))
(define-constant ERR_SESSION_NOT_FOUND (err u404))
(define-constant ERR_INVALID_TIME_SLOT (err u400))
(define-constant ERR_SESSION_ALREADY_BOOKED (err u409))
(define-constant ERR_INSUFFICIENT_BALANCE (err u402))
(define-constant ERR_INVALID_STATUS (err u403))
(define-constant ERR_CANNOT_BOOK_OWN_SESSION (err u405))
(define-constant ERR_SESSION_NOT_ACTIVE (err u406))

;; Session status constants
(define-constant STATUS_AVAILABLE u1)
(define-constant STATUS_BOOKED u2)
(define-constant STATUS_COMPLETED u3)
(define-constant STATUS_CANCELLED u4)
(define-constant STATUS_CONFIRMED u5)

;; Data Variables
(define-data-var next-session-id uint u1)
(define-data-var platform-fee-percent uint u5) ;; 5% platform fee

;; Data Maps
(define-map sessions
  { session-id: uint }
  {
    teacher: principal,
    student: (optional principal),
    language: (string-ascii 20),
    skill-level: uint,
    start-time: uint,
    duration: uint, ;; in minutes
    price: uint, ;; in microSTX
    description: (string-utf8 300),
    status: uint,
    created-at: uint,
    updated-at: uint,
    meeting-link: (optional (string-utf8 200))
  }
)

(define-map user-sessions
  { user: principal }
  {
    teaching-sessions: (list 50 uint),
    learning-sessions: (list 50 uint),
    total-earnings: uint,
    total-spent: uint
  }
)

(define-map session-payments
  { session-id: uint }
  {
    amount: uint,
    platform-fee: uint,
    teacher-payout: uint,
    payment-block: uint,
    is-refunded: bool
  }
)

(define-map session-feedback
  { session-id: uint }
  {
    teacher-rating: (optional uint),
    student-rating: (optional uint),
    teacher-feedback: (optional (string-utf8 500)),
    student-feedback: (optional (string-utf8 500))
  }
)

;; Private Functions
(define-private (is-valid-status (status uint))
  (or (is-eq status STATUS_AVAILABLE)
      (is-eq status STATUS_BOOKED)
      (is-eq status STATUS_COMPLETED)
      (is-eq status STATUS_CANCELLED)
      (is-eq status STATUS_CONFIRMED))
)

(define-private (calculate-platform-fee (amount uint))
  (/ (* amount (var-get platform-fee-percent)) u100)
)

(define-private (calculate-teacher-payout (amount uint))
  (- amount (calculate-platform-fee amount))
)

(define-private (add-session-to-user (user principal) (session-id uint) (is-teacher bool))
  (let 
    (
      (current-data (default-to 
        { teaching-sessions: (list), learning-sessions: (list), total-earnings: u0, total-spent: u0 }
        (map-get? user-sessions { user: user })
      ))
    )
    (if is-teacher
      (map-set user-sessions { user: user }
        (merge current-data
          {
            teaching-sessions: (unwrap! (as-max-len? (append (get teaching-sessions current-data) session-id) u50) (err u999))
          }
        )
      )
      (map-set user-sessions { user: user }
        (merge current-data
          {
            learning-sessions: (unwrap! (as-max-len? (append (get learning-sessions current-data) session-id) u50) (err u999))
          }
        )
      )
    )
    (ok true)
  )
)

;; Public Functions

;; Create new session
(define-public (create-session 
  (language (string-ascii 20))
  (skill-level uint)
  (start-time uint)
  (duration uint)
  (price uint)
  (description (string-utf8 300))
)
  (let 
    (
      (session-id (var-get next-session-id))
      (teacher tx-sender)
    )
    (asserts! (and (>= skill-level u1) (<= skill-level u5)) ERR_INVALID_TIME_SLOT)
    (asserts! (> duration u0) ERR_INVALID_TIME_SLOT)
    (asserts! (> start-time block-height) ERR_INVALID_TIME_SLOT)
    
    (map-set sessions { session-id: session-id }
      {
        teacher: teacher,
        student: none,
        language: language,
        skill-level: skill-level,
        start-time: start-time,
        duration: duration,
        price: price,
        description: description,
        status: STATUS_AVAILABLE,
        created-at: block-height,
        updated-at: block-height,
        meeting-link: none
      }
    )
    
    (try! (add-session-to-user teacher session-id true))
    (var-set next-session-id (+ session-id u1))
    (ok session-id)
  )
)

;; Book session
(define-public (book-session (session-id uint))
  (let 
    (
      (session-data (unwrap! (map-get? sessions { session-id: session-id }) ERR_SESSION_NOT_FOUND))
      (student tx-sender)
      (price (get price session-data))
      (teacher (get teacher session-data))
      (platform-fee (calculate-platform-fee price))
      (teacher-payout (calculate-teacher-payout price))
    )
    (asserts! (is-eq (get status session-data) STATUS_AVAILABLE) ERR_SESSION_ALREADY_BOOKED)
    (asserts! (not (is-eq student teacher)) ERR_CANNOT_BOOK_OWN_SESSION)
    (asserts! (> (stx-get-balance student) price) ERR_INSUFFICIENT_BALANCE)
    
    ;; Transfer payment from student
    (try! (stx-transfer? price student (as-contract tx-sender)))
    
    ;; Update session status
    (map-set sessions { session-id: session-id }
      (merge session-data
        {
          student: (some student),
          status: STATUS_BOOKED,
          updated-at: block-height
        }
      )
    )
    
    ;; Record payment
    (map-set session-payments { session-id: session-id }
      {
        amount: price,
        platform-fee: platform-fee,
        teacher-payout: teacher-payout,
        payment-block: block-height,
        is-refunded: false
      }
    )
    
    ;; Add to student's sessions
    (try! (add-session-to-user student session-id false))
    (ok true)
  )
)

;; Confirm session (by teacher)
(define-public (confirm-session (session-id uint) (meeting-link (string-utf8 200)))
  (let 
    (
      (session-data (unwrap! (map-get? sessions { session-id: session-id }) ERR_SESSION_NOT_FOUND))
    )
    (asserts! (is-eq tx-sender (get teacher session-data)) ERR_NOT_AUTHORIZED)
    (asserts! (is-eq (get status session-data) STATUS_BOOKED) ERR_INVALID_STATUS)
    
    (map-set sessions { session-id: session-id }
      (merge session-data
        {
          status: STATUS_CONFIRMED,
          meeting-link: (some meeting-link),
          updated-at: block-height
        }
      )
    )
    (ok true)
  )
)

;; Complete session
(define-public (complete-session (session-id uint))
  (let 
    (
      (session-data (unwrap! (map-get? sessions { session-id: session-id }) ERR_SESSION_NOT_FOUND))
      (payment-data (unwrap! (map-get? session-payments { session-id: session-id }) ERR_SESSION_NOT_FOUND))
      (teacher (get teacher session-data))
      (teacher-payout (get teacher-payout payment-data))
    )
    (asserts! (or (is-eq tx-sender teacher) 
                  (is-eq tx-sender (unwrap! (get student session-data) ERR_NOT_AUTHORIZED)))
              ERR_NOT_AUTHORIZED)
    (asserts! (is-eq (get status session-data) STATUS_CONFIRMED) ERR_INVALID_STATUS)
    
    ;; Pay teacher
    (try! (as-contract (stx-transfer? teacher-payout tx-sender teacher)))
    
    ;; Update session status
    (map-set sessions { session-id: session-id }
      (merge session-data
        {
          status: STATUS_COMPLETED,
          updated-at: block-height
        }
      )
    )
    
    ;; Update user earnings/spending
    (let 
      (
        (teacher-data (default-to 
          { teaching-sessions: (list), learning-sessions: (list), total-earnings: u0, total-spent: u0 }
          (map-get? user-sessions { user: teacher })
        ))
        (student (unwrap! (get student session-data) ERR_NOT_AUTHORIZED))
        (student-data (default-to 
          { teaching-sessions: (list), learning-sessions: (list), total-earnings: u0, total-spent: u0 }
          (map-get? user-sessions { user: student })
        ))
      )
      
      (map-set user-sessions { user: teacher }
        (merge teacher-data { total-earnings: (+ (get total-earnings teacher-data) teacher-payout) })
      )
      
      (map-set user-sessions { user: student }
        (merge student-data { total-spent: (+ (get total-spent student-data) (get amount payment-data)) })
      )
    )
    
    (ok true)
  )
)

;; Cancel session
(define-public (cancel-session (session-id uint))
  (let 
    (
      (session-data (unwrap! (map-get? sessions { session-id: session-id }) ERR_SESSION_NOT_FOUND))
      (payment-data (map-get? session-payments { session-id: session-id }))
    )
    (asserts! (or (is-eq tx-sender (get teacher session-data))
                  (match (get student session-data) 
                    student-principal (is-eq tx-sender student-principal)
                    false))
              ERR_NOT_AUTHORIZED)
    (asserts! (or (is-eq (get status session-data) STATUS_AVAILABLE)
                  (is-eq (get status session-data) STATUS_BOOKED)
                  (is-eq (get status session-data) STATUS_CONFIRMED))
              ERR_INVALID_STATUS)
    
    ;; Refund if payment was made
    (match payment-data
      payment (begin
        (match (get student session-data)
          student (try! (as-contract (stx-transfer? (get amount payment) tx-sender student)))
          false
        )
        (map-set session-payments { session-id: session-id }
          (merge payment { is-refunded: true })
        )
      )
      true
    )
    
    ;; Update session status
    (map-set sessions { session-id: session-id }
      (merge session-data
        {
          status: STATUS_CANCELLED,
          updated-at: block-height
        }
      )
    )
    (ok true)
  )
)

;; Leave feedback
(define-public (leave-feedback 
  (session-id uint) 
  (rating uint) 
  (feedback (string-utf8 500))
)
  (let 
    (
      (session-data (unwrap! (map-get? sessions { session-id: session-id }) ERR_SESSION_NOT_FOUND))
      (current-feedback (default-to 
        { teacher-rating: none, student-rating: none, teacher-feedback: none, student-feedback: none }
        (map-get? session-feedback { session-id: session-id })
      ))
      (is-teacher (is-eq tx-sender (get teacher session-data)))
      (is-student (match (get student session-data) 
                    student-principal (is-eq tx-sender student-principal)
                    false))
    )
    (asserts! (or is-teacher is-student) ERR_NOT_AUTHORIZED)
    (asserts! (is-eq (get status session-data) STATUS_COMPLETED) ERR_INVALID_STATUS)
    (asserts! (and (>= rating u1) (<= rating u5)) ERR_INVALID_TIME_SLOT)
    
    (if is-teacher
      (map-set session-feedback { session-id: session-id }
        (merge current-feedback
          {
            teacher-rating: (some rating),
            teacher-feedback: (some feedback)
          }
        )
      )
      (map-set session-feedback { session-id: session-id }
        (merge current-feedback
          {
            student-rating: (some rating),
            student-feedback: (some feedback)
          }
        )
      )
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get session
(define-read-only (get-session (session-id uint))
  (map-get? sessions { session-id: session-id })
)

;; Get user sessions
(define-read-only (get-user-sessions (user principal))
  (map-get? user-sessions { user: user })
)

;; Get session payment
(define-read-only (get-session-payment (session-id uint))
  (map-get? session-payments { session-id: session-id })
)

;; Get session feedback
(define-read-only (get-session-feedback (session-id uint))
  (map-get? session-feedback { session-id: session-id })
)

;; Get available sessions (simplified)
(define-read-only (get-available-sessions)
  (var-get next-session-id) ;; Simplified - in production would return filtered list
)

;; Get next session ID
(define-read-only (get-next-session-id)
  (var-get next-session-id)
)

;; Get platform fee percentage
(define-read-only (get-platform-fee-percent)
  (var-get platform-fee-percent)
)
