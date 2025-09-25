;; StackSocial - Bitcoin Social Network Smart Contract
;; A decentralized social network where reputation is tied to Bitcoin/Stacks activity

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-already-exists (err u104))

;; Data Variables
(define-data-var next-stack-id uint u1)
(define-data-var network-fee uint u1000000) ;; 1 STX in microSTX

;; Data Maps
(define-map social-members 
  { member-address: principal }
  {
    username: (string-ascii 50),
    bio: (string-utf8 500),
    social-score: uint,
    stacks-count: uint,
    followers-count: uint,
    following-count: uint,
    joined-at: uint,
    is-verified: bool
  }
)

(define-map stacks
  { stack-id: uint }
  {
    author: principal,
    content: (string-utf8 2000),
    upvotes-count: uint,
    restacks-count: uint,
    posted-at: uint,
    rewards-amount: uint,
    is-pinned: bool
  }
)

(define-map social-follows
  { follower: principal, followed: principal }
  { followed-at: uint }
)

(define-map stack-upvotes
  { stack-id: uint, voter: principal }
  { voted-at: uint }
)

(define-map stack-rewards
  { stack-id: uint, rewarder: principal }
  { amount: uint, sent-at: uint }
)

(define-map member-stats
  { member-address: principal }
  {
    total-rewards-received: uint,
    total-rewards-sent: uint,
    stx-balance-score: uint,
    bitcoin-blocks-since-join: uint
  }
)

;; Helper Functions
(define-private (is-valid-username (username (string-ascii 50)))
  (and 
    (> (len username) u2)
    (< (len username) u51)
  )
)

(define-private (calculate-social-score (member principal))
  (let (
    (member-data (unwrap! (map-get? social-members { member-address: member }) u0))
    (stats (default-to 
      { total-rewards-received: u0, total-rewards-sent: u0, stx-balance-score: u0, bitcoin-blocks-since-join: u0 }
      (map-get? member-stats { member-address: member })
    ))
  )
  (+
    ;; Base score from stacks and social activity
    (* (get stacks-count member-data) u10)
    (* (get followers-count member-data) u5)
    ;; Rewards received add to reputation
    (/ (get total-rewards-received stats) u1000000)
    ;; STX balance contributes to reputation
    (/ (get stx-balance-score stats) u10000000)
    ;; Time on platform bonus
    (/ (get bitcoin-blocks-since-join stats) u1000)
  ))
)

;; Public Functions

;; Join StackSocial
(define-public (join-social (username (string-ascii 50)) (bio (string-utf8 500)))
  (let (
    (current-block burn-block-height)
  )
    (asserts! (is-valid-username username) err-invalid-input)
    (asserts! (is-none (map-get? social-members { member-address: tx-sender })) err-already-exists)
    
    (map-set social-members 
      { member-address: tx-sender }
      {
        username: username,
        bio: bio,
        social-score: u0,
        stacks-count: u0,
        followers-count: u0,
        following-count: u0,
        joined-at: current-block,
        is-verified: false
      }
    )
    
    (map-set member-stats
      { member-address: tx-sender }
      {
        total-rewards-received: u0,
        total-rewards-sent: u0,
        stx-balance-score: (stx-get-balance tx-sender),
        bitcoin-blocks-since-join: u0
      }
    )
    
    (ok true)
  )
)

;; Create a new stack (post)
(define-public (create-stack (content (string-utf8 2000)))
  (let (
    (stack-id (var-get next-stack-id))
    (current-block burn-block-height)
    (member-data (unwrap! (map-get? social-members { member-address: tx-sender }) err-not-found))
  )
    (asserts! (> (len content) u0) err-invalid-input)
    (asserts! (<= (len content) u2000) err-invalid-input)
    
    ;; Create the stack
    (map-set stacks
      { stack-id: stack-id }
      {
        author: tx-sender,
        content: content,
        upvotes-count: u0,
        restacks-count: u0,
        posted-at: current-block,
        rewards-amount: u0,
        is-pinned: false
      }
    )
    
    ;; Update member stack count
    (map-set social-members
      { member-address: tx-sender }
      (merge member-data { stacks-count: (+ (get stacks-count member-data) u1) })
    )
    
    ;; Increment stack ID counter
    (var-set next-stack-id (+ stack-id u1))
    
    ;; Update reputation score
    (try! (update-social-score tx-sender))
    
    (ok stack-id)
  )
)

;; Follow another member
(define-public (follow-member (member-to-follow principal))
  (let (
    (follower-data (unwrap! (map-get? social-members { member-address: tx-sender }) err-not-found))
    (followed-data (unwrap! (map-get? social-members { member-address: member-to-follow }) err-not-found))
    (current-block burn-block-height)
  )
    (asserts! (not (is-eq tx-sender member-to-follow)) err-invalid-input)
    (asserts! (is-none (map-get? social-follows { follower: tx-sender, followed: member-to-follow })) err-already-exists)
    
    ;; Create follow relationship
    (map-set social-follows
      { follower: tx-sender, followed: member-to-follow }
      { followed-at: current-block }
    )
    
    ;; Update follower's following count
    (map-set social-members
      { member-address: tx-sender }
      (merge follower-data { following-count: (+ (get following-count follower-data) u1) })
    )
    
    ;; Update followed member's followers count
    (map-set social-members
      { member-address: member-to-follow }
      (merge followed-data { followers-count: (+ (get followers-count followed-data) u1) })
    )
    
    ;; Update reputation scores
    (try! (update-social-score tx-sender))
    (try! (update-social-score member-to-follow))
    
    (ok true)
  )
)

;; Upvote a stack
(define-public (upvote-stack (stack-id uint))
  (let (
    (stack-data (unwrap! (map-get? stacks { stack-id: stack-id }) err-not-found))
    (current-block burn-block-height)
  )
    (asserts! (is-some (map-get? social-members { member-address: tx-sender })) err-unauthorized)
    (asserts! (is-none (map-get? stack-upvotes { stack-id: stack-id, voter: tx-sender })) err-already-exists)
    
    ;; Create upvote record
    (map-set stack-upvotes
      { stack-id: stack-id, voter: tx-sender }
      { voted-at: current-block }
    )
    
    ;; Update stack upvote count
    (map-set stacks
      { stack-id: stack-id }
      (merge stack-data { upvotes-count: (+ (get upvotes-count stack-data) u1) })
    )
    
    ;; Update author's reputation
    (try! (update-social-score (get author stack-data)))
    
    (ok true)
  )
)

;; Send rewards to a stack author
(define-public (reward-stack (stack-id uint) (amount uint))
  (let (
    (stack-data (unwrap! (map-get? stacks { stack-id: stack-id }) err-not-found))
    (author (get author stack-data))
    (current-block burn-block-height)
    (sender-stats (default-to 
      { total-rewards-received: u0, total-rewards-sent: u0, stx-balance-score: u0, bitcoin-blocks-since-join: u0 }
      (map-get? member-stats { member-address: tx-sender })
    ))
    (author-stats (default-to 
      { total-rewards-received: u0, total-rewards-sent: u0, stx-balance-score: u0, bitcoin-blocks-since-join: u0 }
      (map-get? member-stats { member-address: author })
    ))
  )
    (asserts! (> amount u0) err-invalid-input)
    (asserts! (not (is-eq tx-sender author)) err-invalid-input)
    
    ;; Transfer STX to author
    (try! (stx-transfer? amount tx-sender author))
    
    ;; Record the reward transfer
    (map-set stack-rewards
      { stack-id: stack-id, rewarder: tx-sender }
      { amount: amount, sent-at: current-block }
    )
    
    ;; Update stack rewards amount
    (map-set stacks
      { stack-id: stack-id }
      (merge stack-data { rewards-amount: (+ (get rewards-amount stack-data) amount) })
    )
    
    ;; Update sender stats
    (map-set member-stats
      { member-address: tx-sender }
      (merge sender-stats { total-rewards-sent: (+ (get total-rewards-sent sender-stats) amount) })
    )
    
    ;; Update author stats
    (map-set member-stats
      { member-address: author }
      (merge author-stats { total-rewards-received: (+ (get total-rewards-received author-stats) amount) })
    )
    
    ;; Update reputation scores
    (try! (update-social-score tx-sender))
    (try! (update-social-score author))
    
    (ok true)
  )
)

;; Update member reputation score
(define-private (update-social-score (member principal))
  (let (
    (member-data (unwrap! (map-get? social-members { member-address: member }) (err u0)))
    (new-score (calculate-social-score member))
  )
    (map-set social-members
      { member-address: member }
      (merge member-data { social-score: new-score })
    )
    (ok new-score)
  )
)

;; Read-only functions

;; Get member profile
(define-read-only (get-member-profile (member principal))
  (map-get? social-members { member-address: member })
)

;; Get stack details
(define-read-only (get-stack (stack-id uint))
  (map-get? stacks { stack-id: stack-id })
)

;; Check if member follows another member
(define-read-only (is-following (follower principal) (followed principal))
  (is-some (map-get? social-follows { follower: follower, followed: followed }))
)

;; Get member stats
(define-read-only (get-member-stats (member principal))
  (map-get? member-stats { member-address: member })
)

;; Check if member upvoted a stack
(define-read-only (has-upvoted-stack (stack-id uint) (member principal))
  (is-some (map-get? stack-upvotes { stack-id: stack-id, voter: member }))
)

;; Get current stack ID counter
(define-read-only (get-next-stack-id)
  (var-get next-stack-id))