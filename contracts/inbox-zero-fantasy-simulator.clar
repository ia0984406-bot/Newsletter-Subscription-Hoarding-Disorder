;; title: inbox-zero-fantasy-simulator
;; version: 1.0.0
;; summary: Simulates the fantasy of achieving inbox zero by calculating realistic timelines
;; description: A smart contract that tracks newsletter backlogs and calculates the harsh
;;              reality of how long it would take to actually read all accumulated newsletters.
;;              Provides metrics on reading velocity, backlog accumulation, and time-to-zero estimates.

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INVALID_AMOUNT (err u101))
(define-constant ERR_NO_DATA (err u102))
(define-constant ERR_OVERFLOW (err u103))
(define-constant ERR_DIVISION_BY_ZERO (err u104))

;; Default values
(define-constant DEFAULT_READING_RATE u5) ;; newsletters per day
(define-constant DAYS_PER_YEAR u365)
(define-constant MAX_NEWSLETTERS u10000)
(define-constant BLOCKS_PER_DAY u144) ;; Approximate blocks per day on Stacks

;; Data Variables
(define-data-var total-newsletters-tracked uint u0)
(define-data-var total-users uint u0)
(define-data-var global-backlog uint u0)

;; Data Maps
;; Store user backlog information
(define-map user-backlog
  principal
  {
    unread-count: uint,
    reading-rate: uint,
    last-updated: uint,
    total-added: uint,
    total-read: uint,
    first-interaction: uint
  }
)

;; Store historical snapshots for trend analysis
(define-map backlog-history
  { user: principal, timestamp: uint }
  { backlog: uint, rate: uint }
)

;; Track daily reading statistics
(define-map daily-stats
  { user: principal, day: uint }
  { newsletters-read: uint, newsletters-added: uint }
)

;; Public Functions

;; Initialize user account with starting backlog
(define-public (initialize-account (starting-backlog uint))
  (let
    (
      (caller tx-sender)
      (current-block stacks-block-height)
    )
    (asserts! (<= starting-backlog MAX_NEWSLETTERS) ERR_INVALID_AMOUNT)
    (asserts! (is-none (map-get? user-backlog caller)) ERR_UNAUTHORIZED)
    
    ;; Create user record
    (map-set user-backlog caller {
      unread-count: starting-backlog,
      reading-rate: DEFAULT_READING_RATE,
      last-updated: current-block,
      total-added: starting-backlog,
      total-read: u0,
      first-interaction: current-block
    })
    
    ;; Update global stats
    (var-set total-users (+ (var-get total-users) u1))
    (var-set global-backlog (+ (var-get global-backlog) starting-backlog))
    (var-set total-newsletters-tracked (+ (var-get total-newsletters-tracked) starting-backlog))
    
    (ok true)
  )
)

;; Add newsletters to backlog
(define-public (add-newsletters (amount uint))
  (let
    (
      (caller tx-sender)
      (user-data (unwrap! (map-get? user-backlog caller) ERR_NO_DATA))
      (current-block stacks-block-height)
      (new-unread (+ (get unread-count user-data) amount))
      (current-day (/ current-block BLOCKS_PER_DAY))
    )
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (<= new-unread MAX_NEWSLETTERS) ERR_OVERFLOW)
    
    ;; Update user backlog
    (map-set user-backlog caller (merge user-data {
      unread-count: new-unread,
      last-updated: current-block,
      total-added: (+ (get total-added user-data) amount)
    }))
    
    ;; Update daily stats
    (update-daily-stats caller current-day u0 amount)
    
    ;; Update global stats
    (var-set global-backlog (+ (var-get global-backlog) amount))
    (var-set total-newsletters-tracked (+ (var-get total-newsletters-tracked) amount))
    
    (ok new-unread)
  )
)

;; Record reading newsletters
(define-public (record-reading (amount uint))
  (let
    (
      (caller tx-sender)
      (user-data (unwrap! (map-get? user-backlog caller) ERR_NO_DATA))
      (current-block stacks-block-height)
      (current-unread (get unread-count user-data))
      (actual-read (if (<= amount current-unread) amount current-unread))
      (new-unread (- current-unread actual-read))
      (current-day (/ current-block BLOCKS_PER_DAY))
    )
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    
    ;; Update user backlog
    (map-set user-backlog caller (merge user-data {
      unread-count: new-unread,
      last-updated: current-block,
      total-read: (+ (get total-read user-data) actual-read)
    }))
    
    ;; Update daily stats
    (update-daily-stats caller current-day actual-read u0)
    
    ;; Update global backlog
    (var-set global-backlog (- (var-get global-backlog) actual-read))
    
    (ok new-unread)
  )
)

;; Update reading rate based on user behavior
(define-public (set-reading-rate (new-rate uint))
  (let
    (
      (caller tx-sender)
      (user-data (unwrap! (map-get? user-backlog caller) ERR_NO_DATA))
    )
    (asserts! (and (> new-rate u0) (<= new-rate u100)) ERR_INVALID_AMOUNT)
    
    (map-set user-backlog caller (merge user-data {
      reading-rate: new-rate,
      last-updated: stacks-block-height
    }))
    
    (ok true)
  )
)

;; Save current state to history
(define-public (snapshot-backlog)
  (let
    (
      (caller tx-sender)
      (user-data (unwrap! (map-get? user-backlog caller) ERR_NO_DATA))
      (current-block stacks-block-height)
    )
    (map-set backlog-history 
      { user: caller, timestamp: current-block }
      { backlog: (get unread-count user-data), rate: (get reading-rate user-data) }
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Calculate days to reach inbox zero
(define-read-only (get-time-to-zero (user principal))
  (let
    (
      (user-data (unwrap! (map-get? user-backlog user) ERR_NO_DATA))
      (unread (get unread-count user-data))
      (rate (get reading-rate user-data))
    )
    (if (is-eq rate u0)
      ERR_DIVISION_BY_ZERO
      (ok (/ unread rate))
    )
  )
)

;; Calculate years to reach inbox zero
(define-read-only (get-years-to-zero (user principal))
  (match (get-time-to-zero user)
    days-to-zero (ok (/ days-to-zero DAYS_PER_YEAR))
    error (err error)
  )
)

;; Get user's complete backlog data
(define-read-only (get-user-data (user principal))
  (ok (unwrap! (map-get? user-backlog user) ERR_NO_DATA))
)

;; Get backlog efficiency percentage (read vs added)
(define-read-only (get-efficiency-rate (user principal))
  (let
    (
      (user-data (unwrap! (map-get? user-backlog user) ERR_NO_DATA))
      (total-added (get total-added user-data))
      (total-read (get total-read user-data))
    )
    (if (is-eq total-added u0)
      (ok u0)
      (ok (/ (* total-read u100) total-added))
    )
  )
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-users: (var-get total-users),
    global-backlog: (var-get global-backlog),
    total-tracked: (var-get total-newsletters-tracked)
  })
)

;; Get historical snapshot
(define-read-only (get-backlog-snapshot (user principal) (timestamp uint))
  (ok (map-get? backlog-history { user: user, timestamp: timestamp }))
)

;; Get daily statistics
(define-read-only (get-daily-stats (user principal) (day uint))
  (ok (map-get? daily-stats { user: user, day: day }))
)

;; Calculate shame score (higher unread count relative to rate)
(define-read-only (get-shame-score (user principal))
  (let
    (
      (user-data (unwrap! (map-get? user-backlog user) ERR_NO_DATA))
      (unread (get unread-count user-data))
      (rate (get reading-rate user-data))
    )
    ;; Score is ratio of backlog to daily rate, capped at 1000
    (if (is-eq rate u0)
      (ok u1000)
      (let ((score (/ unread rate)))
        (ok (if (> score u1000) u1000 score))
      )
    )
  )
)

;; Private Functions

;; Update daily statistics helper
(define-private (update-daily-stats (user principal) (day uint) (read uint) (added uint))
  (let
    (
      (existing-stats (default-to 
        { newsletters-read: u0, newsletters-added: u0 }
        (map-get? daily-stats { user: user, day: day })
      ))
    )
    (map-set daily-stats
      { user: user, day: day }
      {
        newsletters-read: (+ (get newsletters-read existing-stats) read),
        newsletters-added: (+ (get newsletters-added existing-stats) added)
      }
    )
  )
)

