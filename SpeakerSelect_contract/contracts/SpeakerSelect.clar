
;; title: SpeakerSelect
;; version: 1.0.0
;; summary: A community voting platform for event programming and presentation topic selection
;; description: This contract allows community members to submit presentation topics,
;;              vote on them, and manage voting periods for event programming decisions.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u101))
(define-constant ERR_VOTING_CLOSED (err u102))
(define-constant ERR_ALREADY_VOTED (err u103))
(define-constant ERR_INVALID_PROPOSAL (err u104))
(define-constant ERR_VOTING_PERIOD_ENDED (err u105))

;; data vars
;;
(define-data-var proposal-counter uint u0)
(define-data-var voting-period-end uint u0)

;; data maps
;;
;; Proposals: proposal-id -> {title, description, speaker, votes, submitted-at, submitted-by}
(define-map proposals
  { proposal-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    speaker: (string-ascii 50),
    votes: uint,
    submitted-at: uint,
    submitted-by: principal
  }
)

;; Votes: {proposal-id, voter} -> voted
(define-map votes
  { proposal-id: uint, voter: principal }
  { voted: bool }
)

;; Voter registry: voter -> registered
(define-map registered-voters
  { voter: principal }
  { registered: bool }
)

;; public functions
;;

;; Register as a voter (anyone can register)
(define-public (register-voter)
  (begin
    (map-set registered-voters { voter: tx-sender } { registered: true })
    (ok true)
  )
)

;; Submit a new presentation proposal
(define-public (submit-proposal (title (string-ascii 100)) (description (string-ascii 500)) (speaker (string-ascii 50)))
  (let
    (
      (new-proposal-id (+ (var-get proposal-counter) u1))
    )
    (begin
      ;; Register voter if not already registered
      (map-set registered-voters { voter: tx-sender } { registered: true })

      ;; Create the proposal
      (map-set proposals
        { proposal-id: new-proposal-id }
        {
          title: title,
          description: description,
          speaker: speaker,
          votes: u0,
          submitted-at: block-height,
          submitted-by: tx-sender
        }
      )

      ;; Update proposal counter
      (var-set proposal-counter new-proposal-id)

      (ok new-proposal-id)
    )
  )
)

;; Vote for a proposal
(define-public (vote-for-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR_PROPOSAL_NOT_FOUND))
      (voter-registered (default-to false (get registered (map-get? registered-voters { voter: tx-sender }))))
      (already-voted (default-to false (get voted (map-get? votes { proposal-id: proposal-id, voter: tx-sender }))))
      (voting-active (> (var-get voting-period-end) block-height))
    )
    (begin
      ;; Check if voting period is active (if set)
      (asserts! (or (is-eq (var-get voting-period-end) u0) voting-active) ERR_VOTING_PERIOD_ENDED)

      ;; Check if voter hasn't already voted for this proposal
      (asserts! (not already-voted) ERR_ALREADY_VOTED)

      ;; Register voter if not already registered
      (if (not voter-registered)
        (map-set registered-voters { voter: tx-sender } { registered: true })
        true
      )

      ;; Record the vote
      (map-set votes
        { proposal-id: proposal-id, voter: tx-sender }
        { voted: true }
      )

      ;; Increment vote count
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { votes: (+ (get votes proposal) u1) })
      )

      (ok true)
    )
  )
)

;; Set voting period end (only contract owner)
(define-public (set-voting-period-end (end-block uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (var-set voting-period-end end-block)
    (ok true)
  )
)

;; End voting period early (only contract owner)
(define-public (end-voting-period)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (var-set voting-period-end block-height)
    (ok true)
  )
)

;; read only functions
;;

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals { proposal-id: proposal-id })
)

;; Get total number of proposals
(define-read-only (get-proposal-count)
  (var-get proposal-counter)
)

;; Check if user has voted for a specific proposal
(define-read-only (has-voted (proposal-id uint) (voter principal))
  (default-to false (get voted (map-get? votes { proposal-id: proposal-id, voter: voter })))
)

;; Check if user is registered to vote
(define-read-only (is-registered-voter (voter principal))
  (default-to false (get registered (map-get? registered-voters { voter: voter })))
)

;; Get voting period end block
(define-read-only (get-voting-period-end)
  (var-get voting-period-end)
)

;; Check if voting is currently active
(define-read-only (is-voting-active)
  (let
    (
      (end-block (var-get voting-period-end))
    )
    (or (is-eq end-block u0) (> end-block block-height))
  )
)

;; Get contract owner
(define-read-only (get-contract-owner)
  CONTRACT_OWNER
)

;; Get top proposals by vote count (simplified pagination)
(define-read-only (get-total-proposals)
  (var-get proposal-counter)
)

;; private functions
;;

;; Helper function to check if proposal exists
(define-private (proposal-exists (proposal-id uint))
  (is-some (map-get? proposals { proposal-id: proposal-id }))
)
