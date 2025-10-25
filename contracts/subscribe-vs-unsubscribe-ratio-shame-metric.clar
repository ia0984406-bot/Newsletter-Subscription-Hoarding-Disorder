;; title: subscribe-vs-unsubscribe-ratio-shame-metric
;; version: 1.0.0
;; summary: Tracks the shameful ratio between newsletter subscriptions and unsubscriptions
;; description: A smart contract that monitors newsletter subscription behavior, calculating
;;              the disparity between subscribing and unsubscribing. Provides a "shame metric"
;;              to quantify the reality of perpetual newsletter accumulation habits.

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u200))
(define-constant ERR_INVALID_INPUT (err u201))
(define-constant ERR_NO_DATA (err u202))
(define-constant ERR_OVERFLOW (err u203))
(define-constant ERR_DIVISION_BY_ZERO (err u204))
(define-constant ERR_ALREADY_EXISTS (err u205))

;; Thresholds for shame levels
(define-constant SHAME_THRESHOLD_LOW u5)
(define-constant SHAME_THRESHOLD_MEDIUM u20)
(define-constant SHAME_THRESHOLD_HIGH u50)
(define-constant MAX_SUBSCRIPTIONS u1000)
(define-constant BLOCKS_PER_MONTH u4320) ;; Approximate blocks per month

;; Data Variables
(define-data-var total-subscriptions uint u0)
(define-data-var total-unsubscriptions uint u0)
(define-data-var total-participants uint u0)
(define-data-var global-shame-score uint u0)

;; Data Maps
;; Store user subscription behavior
(define-map user-subscriptions
  principal
  {
    subscribe-count: uint,
    unsubscribe-count: uint,
    last-subscribe: uint,
    last-unsubscribe: uint,
    first-interaction: uint,
    net-subscriptions: uint,
    shame-level: uint
  }
)

;; Store subscription events with timestamps
(define-map subscription-events
  { user: principal, event-id: uint }
  {
    action: (string-ascii 12),
    timestamp: uint,
    newsletter-name: (string-ascii 64)
  }
)

;; Track monthly statistics
(define-map monthly-stats
  { user: principal, month: uint }
  {
    subscribes: uint,
    unsubscribes: uint,
    net-change: int
  }
)

;; Store newsletter catalog per user
(define-map user-newsletters
  { user: principal, newsletter-id: uint }
  {
    name: (string-ascii 64),
    subscribed-at: uint,
    is-active: bool
  }
)

;; Public Functions

;; Initialize user account
(define-public (initialize-user)
  (let
    (
      (caller tx-sender)
      (current-block stacks-block-height)
    )
    (asserts! (is-none (map-get? user-subscriptions caller)) ERR_ALREADY_EXISTS)
    
    ;; Create user record
    (map-set user-subscriptions caller {
      subscribe-count: u0,
      unsubscribe-count: u0,
      last-subscribe: u0,
      last-unsubscribe: u0,
      first-interaction: current-block,
      net-subscriptions: u0,
      shame-level: u0
    })
    
    ;; Update global stats
    (var-set total-participants (+ (var-get total-participants) u1))
    
    (ok true)
  )
)

;; Record a new subscription
(define-public (record-subscription (newsletter-name (string-ascii 64)))
  (let
    (
      (caller tx-sender)
      (user-data (unwrap! (map-get? user-subscriptions caller) ERR_NO_DATA))
      (current-block stacks-block-height)
      (new-count (+ (get subscribe-count user-data) u1))
      (event-id (get subscribe-count user-data))
      (current-month (/ current-block BLOCKS_PER_MONTH))
      (new-net (+ (get net-subscriptions user-data) u1))
    )
    (asserts! (< new-count MAX_SUBSCRIPTIONS) ERR_OVERFLOW)
    
    ;; Update user data
    (map-set user-subscriptions caller (merge user-data {
      subscribe-count: new-count,
      last-subscribe: current-block,
      net-subscriptions: new-net,
      shame-level: (calculate-shame-level new-count (get unsubscribe-count user-data))
    }))
    
    ;; Record event
    (map-set subscription-events
      { user: caller, event-id: event-id }
      {
        action: "subscribe",
        timestamp: current-block,
        newsletter-name: newsletter-name
      }
    )
    
    ;; Update monthly stats
    (update-monthly-stats caller current-month true)
    
    ;; Update global stats
    (var-set total-subscriptions (+ (var-get total-subscriptions) u1))
    (update-global-shame)
    
    (ok new-count)
  )
)

;; Record an unsubscription (rare event!)
(define-public (record-unsubscription (newsletter-name (string-ascii 64)))
  (let
    (
      (caller tx-sender)
      (user-data (unwrap! (map-get? user-subscriptions caller) ERR_NO_DATA))
      (current-block stacks-block-height)
      (new-count (+ (get unsubscribe-count user-data) u1))
      (event-id (+ (get subscribe-count user-data) (get unsubscribe-count user-data)))
      (current-month (/ current-block BLOCKS_PER_MONTH))
      (current-net (get net-subscriptions user-data))
      (new-net (if (> current-net u0) (- current-net u1) u0))
    )
    ;; Update user data
    (map-set user-subscriptions caller (merge user-data {
      unsubscribe-count: new-count,
      last-unsubscribe: current-block,
      net-subscriptions: new-net,
      shame-level: (calculate-shame-level (get subscribe-count user-data) new-count)
    }))
    
    ;; Record event
    (map-set subscription-events
      { user: caller, event-id: event-id }
      {
        action: "unsubscribe",
        timestamp: current-block,
        newsletter-name: newsletter-name
      }
    )
    
    ;; Update monthly stats
    (update-monthly-stats caller current-month false)
    
    ;; Update global stats
    (var-set total-unsubscriptions (+ (var-get total-unsubscriptions) u1))
    (update-global-shame)
    
    (ok new-count)
  )
)

;; Batch record multiple subscriptions
(define-public (batch-subscribe (count uint))
  (let
    (
      (caller tx-sender)
      (user-data (unwrap! (map-get? user-subscriptions caller) ERR_NO_DATA))
      (current-block stacks-block-height)
      (new-count (+ (get subscribe-count user-data) count))
      (new-net (+ (get net-subscriptions user-data) count))
    )
    (asserts! (and (> count u0) (<= count u100)) ERR_INVALID_INPUT)
    (asserts! (< new-count MAX_SUBSCRIPTIONS) ERR_OVERFLOW)
    
    ;; Update user data
    (map-set user-subscriptions caller (merge user-data {
      subscribe-count: new-count,
      last-subscribe: current-block,
      net-subscriptions: new-net,
      shame-level: (calculate-shame-level new-count (get unsubscribe-count user-data))
    }))
    
    ;; Update global stats
    (var-set total-subscriptions (+ (var-get total-subscriptions) count))
    (update-global-shame)
    
    (ok new-count)
  )
)

;; Read-Only Functions

;; Get the shame ratio for a user
(define-read-only (get-shame-ratio (user principal))
  (let
    (
      (user-data (unwrap! (map-get? user-subscriptions user) ERR_NO_DATA))
      (subscribes (get subscribe-count user-data))
      (unsubscribes (get unsubscribe-count user-data))
    )
    (if (is-eq unsubscribes u0)
      (ok subscribes) ;; If never unsubscribed, ratio is just subscribe count
      (ok (/ subscribes unsubscribes))
    )
  )
)

;; Get complete user subscription data
(define-read-only (get-user-data (user principal))
  (ok (unwrap! (map-get? user-subscriptions user) ERR_NO_DATA))
)

;; Get subscription event details
(define-read-only (get-event (user principal) (event-id uint))
  (ok (map-get? subscription-events { user: user, event-id: event-id }))
)

;; Get monthly statistics for a user
(define-read-only (get-monthly-stats (user principal) (month uint))
  (ok (map-get? monthly-stats { user: user, month: month }))
)

;; Calculate shame score (0-100)
(define-read-only (get-shame-score (user principal))
  (match (get-shame-ratio user)
    ratio (ok (if (> ratio u100) u100 ratio))
    error (err error)
  )
)

;; Get shame level description
(define-read-only (get-shame-description (user principal))
  (let
    (
      (user-data (unwrap! (map-get? user-subscriptions user) ERR_NO_DATA))
      (level (get shame-level user-data))
    )
    (ok 
      (if (<= level SHAME_THRESHOLD_LOW)
        "Responsible"
        (if (<= level SHAME_THRESHOLD_MEDIUM)
          "Concerning"
          (if (<= level SHAME_THRESHOLD_HIGH)
            "Problematic"
            "Critical"
          )
        )
      )
    )
  )
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-subscriptions: (var-get total-subscriptions),
    total-unsubscriptions: (var-get total-unsubscriptions),
    total-participants: (var-get total-participants),
    global-shame-score: (var-get global-shame-score)
  })
)

;; Calculate the net subscription count
(define-read-only (get-net-subscriptions (user principal))
  (let
    (
      (user-data (unwrap! (map-get? user-subscriptions user) ERR_NO_DATA))
    )
    (ok (get net-subscriptions user-data))
  )
)

;; Check if user is a serial subscriber
(define-read-only (is-serial-subscriber (user principal))
  (match (get-shame-ratio user)
    ratio (ok (>= ratio SHAME_THRESHOLD_HIGH))
    error (err error)
  )
)

;; Get unsubscribe rate percentage
(define-read-only (get-unsubscribe-rate (user principal))
  (let
    (
      (user-data (unwrap! (map-get? user-subscriptions user) ERR_NO_DATA))
      (subscribes (get subscribe-count user-data))
      (unsubscribes (get unsubscribe-count user-data))
    )
    (if (is-eq subscribes u0)
      (ok u0)
      (ok (/ (* unsubscribes u100) subscribes))
    )
  )
)

;; Private Functions

;; Calculate shame level based on ratio
(define-private (calculate-shame-level (subscribes uint) (unsubscribes uint))
  (if (is-eq unsubscribes u0)
    subscribes
    (let ((ratio (/ subscribes unsubscribes)))
      (if (> ratio u100) u100 ratio)
    )
  )
)

;; Update monthly statistics
(define-private (update-monthly-stats (user principal) (month uint) (is-subscribe bool))
  (let
    (
      (existing-stats (default-to
        { subscribes: u0, unsubscribes: u0, net-change: 0 }
        (map-get? monthly-stats { user: user, month: month })
      ))
      (new-subscribes (if is-subscribe (+ (get subscribes existing-stats) u1) (get subscribes existing-stats)))
      (new-unsubscribes (if is-subscribe (get unsubscribes existing-stats) (+ (get unsubscribes existing-stats) u1)))
      (net-change (- (to-int new-subscribes) (to-int new-unsubscribes)))
    )
    (map-set monthly-stats
      { user: user, month: month }
      {
        subscribes: new-subscribes,
        unsubscribes: new-unsubscribes,
        net-change: net-change
      }
    )
  )
)

;; Update global shame score
(define-private (update-global-shame)
  (let
    (
      (total-subs (var-get total-subscriptions))
      (total-unsubs (var-get total-unsubscriptions))
    )
    (if (is-eq total-unsubs u0)
      (var-set global-shame-score total-subs)
      (var-set global-shame-score (/ total-subs total-unsubs))
    )
  )
)

