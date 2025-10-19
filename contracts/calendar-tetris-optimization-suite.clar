;; title: calendar-tetris-optimization-suite
;; version: 1.0.0
;; summary: Measures time spent rearranging calendar blocks to look productive versus time spent actually being productive
;; description: A smart contract that tracks calendar optimization theater and actual productive work time

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-INVALID-USER (err u201))
(define-constant ERR-INVALID-TIME (err u202))
(define-constant ERR-INSUFFICIENT-DATA (err u203))

;; Data maps to store user calendar activity
(define-map user-calendar-stats
  { user-id: uint }
  {
    total-planning-time: uint,
    total-productive-time: uint,
    calendar-sessions: uint,
    work-sessions: uint,
    last-activity: uint,
    optimization-streak: uint
  }
)

;; Map to store individual calendar sessions
(define-map calendar-sessions
  { user-id: uint, session-id: uint }
  {
    planning-duration: uint,
    productive-duration: uint,
    session-date: uint,
    rearrangement-count: uint,
    session-type: (string-ascii 20)
  }
)

;; Map to track calendar patterns
(define-map calendar-patterns
  { user-id: uint, pattern-type: (string-ascii 30) }
  {
    frequency: uint,
    average-duration: uint,
    effectiveness-score: uint
  }
)

;; Counter for session IDs
(define-data-var next-session-id uint u1)

;; Global statistics
(define-data-var total-planning-minutes uint u0)
(define-data-var total-productive-minutes uint u0)
(define-data-var total-active-users uint u0)

;; Optimization thresholds
(define-constant MAX-PLANNING-RATIO u300) ;; 300% planning to work ratio is concerning
(define-constant MIN-PRODUCTIVE-TIME u15) ;; Minimum 15 minutes to count as productive
(define-constant OPTIMIZATION-BONUS-THRESHOLD u50) ;; 50% efficiency gets bonus

;; Private functions
(define-private (is-valid-user (user-id uint))
  (> user-id u0)
)

(define-private (is-valid-time (minutes uint))
  (and (> minutes u0) (<= minutes u480)) ;; Max 8 hours
)

(define-private (calculate-optimization-ratio (planning-time uint) (productive-time uint))
  (if (is-eq productive-time u0)
    u0
    (/ (* planning-time u100) productive-time)
  )
)

(define-private (calculate-efficiency-score (planning-time uint) (productive-time uint))
  (if (is-eq planning-time u0)
    u100
    (let (
      (total-time (+ planning-time productive-time))
    )
      (/ (* productive-time u100) total-time)
    )
  )
)

(define-private (update-global-metrics (planning-delta uint) (productive-delta uint))
  (begin
    (var-set total-planning-minutes (+ (var-get total-planning-minutes) planning-delta))
    (var-set total-productive-minutes (+ (var-get total-productive-minutes) productive-delta))
    true
  )
)

(define-private (calculate-optimization-streak (user-data (tuple (total-planning-time uint) (total-productive-time uint) (calendar-sessions uint) (work-sessions uint) (last-activity uint) (optimization-streak uint))))
  (let (
    (current-ratio (calculate-optimization-ratio 
      (get total-planning-time user-data) 
      (get total-productive-time user-data)
    ))
  )
    (if (<= current-ratio OPTIMIZATION-BONUS-THRESHOLD)
      (+ (get optimization-streak user-data) u1)
      u0
    )
  )
)

;; Public functions

;; Register a new user in the calendar tracking system
(define-public (register-calendar-user (user-id uint))
  (begin
    (asserts! (is-valid-user user-id) ERR-INVALID-USER)
    (asserts! (is-none (map-get? user-calendar-stats { user-id: user-id })) ERR-NOT-AUTHORIZED)
    
    (map-set user-calendar-stats
      { user-id: user-id }
      {
        total-planning-time: u0,
        total-productive-time: u0,
        calendar-sessions: u0,
        work-sessions: u0,
        last-activity: stacks-block-height,
        optimization-streak: u0
      }
    )
    (var-set total-active-users (+ (var-get total-active-users) u1))
    (ok true)
  )
)

;; Record calendar planning/rearrangement activity
(define-public (record-calendar-activity (user-id uint) (planning-minutes uint) (rearrangement-count uint))
  (let (
    (user-data (unwrap! (map-get? user-calendar-stats { user-id: user-id }) ERR-INVALID-USER))
    (session-id (var-get next-session-id))
  )
    (asserts! (is-valid-user user-id) ERR-INVALID-USER)
    (asserts! (is-valid-time planning-minutes) ERR-INVALID-TIME)
    
    ;; Update user statistics
    (map-set user-calendar-stats
      { user-id: user-id }
      (merge user-data {
        total-planning-time: (+ (get total-planning-time user-data) planning-minutes),
        calendar-sessions: (+ (get calendar-sessions user-data) u1),
        last-activity: stacks-block-height
      })
    )
    
    ;; Record session details
    (map-set calendar-sessions
      { user-id: user-id, session-id: session-id }
      {
        planning-duration: planning-minutes,
        productive-duration: u0,
        session-date: stacks-block-height,
        rearrangement-count: rearrangement-count,
        session-type: "planning"
      }
    )
    
    ;; Update global metrics
    (update-global-metrics planning-minutes u0)
    (var-set next-session-id (+ session-id u1))
    (ok session-id)
  )
)

;; Record actual productive work time
(define-public (record-productive-work (user-id uint) (work-minutes uint))
  (let (
    (user-data (unwrap! (map-get? user-calendar-stats { user-id: user-id }) ERR-INVALID-USER))
    (session-id (var-get next-session-id))
    (new-streak (calculate-optimization-streak user-data))
  )
    (asserts! (is-valid-user user-id) ERR-INVALID-USER)
    (asserts! (is-valid-time work-minutes) ERR-INVALID-TIME)
    
    ;; Update user statistics
    (map-set user-calendar-stats
      { user-id: user-id }
      (merge user-data {
        total-productive-time: (+ (get total-productive-time user-data) work-minutes),
        work-sessions: (+ (get work-sessions user-data) u1),
        last-activity: stacks-block-height,
        optimization-streak: new-streak
      })
    )
    
    ;; Record session details
    (map-set calendar-sessions
      { user-id: user-id, session-id: session-id }
      {
        planning-duration: u0,
        productive-duration: work-minutes,
        session-date: stacks-block-height,
        rearrangement-count: u0,
        session-type: "productive"
      }
    )
    
    ;; Update global metrics
    (update-global-metrics u0 work-minutes)
    (var-set next-session-id (+ session-id u1))
    (ok session-id)
  )
)

;; Record a combined session (planning + work)
(define-public (record-combined-session (user-id uint) (planning-minutes uint) (work-minutes uint) (rearrangements uint))
  (let (
    (user-data (unwrap! (map-get? user-calendar-stats { user-id: user-id }) ERR-INVALID-USER))
    (session-id (var-get next-session-id))
  )
    (asserts! (is-valid-user user-id) ERR-INVALID-USER)
    (asserts! (is-valid-time planning-minutes) ERR-INVALID-TIME)
    (asserts! (is-valid-time work-minutes) ERR-INVALID-TIME)
    
    ;; Update user statistics
    (map-set user-calendar-stats
      { user-id: user-id }
      (merge user-data {
        total-planning-time: (+ (get total-planning-time user-data) planning-minutes),
        total-productive-time: (+ (get total-productive-time user-data) work-minutes),
        calendar-sessions: (+ (get calendar-sessions user-data) u1),
        work-sessions: (+ (get work-sessions user-data) u1),
        last-activity: stacks-block-height,
        optimization-streak: (calculate-optimization-streak user-data)
      })
    )
    
    ;; Record combined session
    (map-set calendar-sessions
      { user-id: user-id, session-id: session-id }
      {
        planning-duration: planning-minutes,
        productive-duration: work-minutes,
        session-date: stacks-block-height,
        rearrangement-count: rearrangements,
        session-type: "combined"
      }
    )
    
    ;; Update global metrics
    (update-global-metrics planning-minutes work-minutes)
    (var-set next-session-id (+ session-id u1))
    (ok session-id)
  )
)

;; read only functions

;; Get user optimization ratio (planning time vs productive time)
(define-read-only (get-optimization-ratio (user-id uint))
  (let (
    (user-data (unwrap! (map-get? user-calendar-stats { user-id: user-id }) ERR-INVALID-USER))
  )
    (ok (calculate-optimization-ratio 
      (get total-planning-time user-data) 
      (get total-productive-time user-data)
    ))
  )
)

;; Get user efficiency score
(define-read-only (get-efficiency-score (user-id uint))
  (let (
    (user-data (unwrap! (map-get? user-calendar-stats { user-id: user-id }) ERR-INVALID-USER))
  )
    (ok (calculate-efficiency-score 
      (get total-planning-time user-data) 
      (get total-productive-time user-data)
    ))
  )
)

;; Get user calendar statistics
(define-read-only (get-user-calendar-stats (user-id uint))
  (map-get? user-calendar-stats { user-id: user-id })
)

;; Get session details
(define-read-only (get-session-details (user-id uint) (session-id uint))
  (map-get? calendar-sessions { user-id: user-id, session-id: session-id })
)

;; Get calendar pattern information
(define-read-only (get-calendar-pattern (user-id uint) (pattern-type (string-ascii 30)))
  (map-get? calendar-patterns { user-id: user-id, pattern-type: pattern-type })
)

;; Get global optimization statistics
(define-read-only (get-global-optimization-stats)
  {
    total-active-users: (var-get total-active-users),
    total-planning-minutes: (var-get total-planning-minutes),
    total-productive-minutes: (var-get total-productive-minutes),
    global-optimization-ratio: (calculate-optimization-ratio 
      (var-get total-planning-minutes) 
      (var-get total-productive-minutes)
    )
  }
)

;; Check if user has concerning optimization habits
(define-read-only (has-optimization-problem (user-id uint))
  (let (
    (user-data (unwrap! (map-get? user-calendar-stats { user-id: user-id }) ERR-INVALID-USER))
    (ratio (calculate-optimization-ratio 
      (get total-planning-time user-data) 
      (get total-productive-time user-data)
    ))
  )
    (ok (> ratio MAX-PLANNING-RATIO))
  )
)

;; Get user's calendar tetris diagnosis
(define-read-only (get-tetris-diagnosis (user-id uint))
  (let (
    (user-data (unwrap! (map-get? user-calendar-stats { user-id: user-id }) ERR-INVALID-USER))
    (ratio (calculate-optimization-ratio 
      (get total-planning-time user-data) 
      (get total-productive-time user-data)
    ))
    (efficiency (calculate-efficiency-score 
      (get total-planning-time user-data) 
      (get total-productive-time user-data)
    ))
  )
    (ok {
      optimization-ratio: ratio,
      efficiency-score: efficiency,
      streak: (get optimization-streak user-data),
      diagnosis: (if (> ratio MAX-PLANNING-RATIO)
        "chronic-calendar-tetris"
        (if (> efficiency OPTIMIZATION-BONUS-THRESHOLD)
          "productivity-champion"
          "moderate-optimizer"
        )
      )
    })
  )
)

;; Check if user exists in calendar system
(define-read-only (calendar-user-exists (user-id uint))
  (is-some (map-get? user-calendar-stats { user-id: user-id }))
)

