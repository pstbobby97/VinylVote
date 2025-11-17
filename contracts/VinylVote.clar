;; VinylVote: Fan-Governed Record Label with STX Holder Voting
;; STX holders vote on artists to sign and songs to promote

;; Define constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u401))
(define-constant ERR_NOT_FOUND (err u404))
(define-constant ERR_ALREADY_EXISTS (err u409))
(define-constant ERR_INVALID_INPUT (err u400))
(define-constant ERR_VOTING_CLOSED (err u410))
(define-constant ERR_ALREADY_VOTED (err u411))
(define-constant MIN_VOTING_PERIOD u10)
(define-constant MAX_VOTING_PERIOD u52560)

;; Define data structures for artist proposals
(define-map artist-proposals
  { proposal-id: uint }
  {
    artist-name: (string-utf8 256),
    genre: (string-utf8 128),
    description: (string-utf8 512),
    proposer: principal,
    created-at: uint,
    voting-ends-at: uint,
    status: (string-utf8 20)
  }
)

;; Define data structures for song proposals
(define-map song-proposals
  { proposal-id: uint }
  {
    song-title: (string-utf8 256),
    artist: (string-utf8 128),
    description: (string-utf8 512),
    proposer: principal,
    created-at: uint,
    voting-ends-at: uint,
    status: (string-utf8 20)
  }
)

;; Track votes for artist proposals
(define-map artist-votes
  { proposal-id: uint, voter: principal }
  { vote: bool }
)

;; Track votes for song proposals
(define-map song-votes
  { proposal-id: uint, voter: principal }
  { vote: bool }
)

;; Vote counts for artists
(define-map artist-vote-counts
  { proposal-id: uint }
  { yes-votes: uint, no-votes: uint, total-voters: uint }
)

;; Vote counts for songs
(define-map song-vote-counts
  { proposal-id: uint }
  { yes-votes: uint, no-votes: uint, total-voters: uint }
)

;; Approved artists
(define-map approved-artists
  { artist-id: uint }
  {
    artist-name: (string-utf8 256),
    genre: (string-utf8 128),
    approved-at: uint,
    approval-votes: uint
  }
)

;; Promoted songs
(define-map promoted-songs
  { song-id: uint }
  {
    song-title: (string-utf8 256),
    artist: (string-utf8 128),
    promoted-at: uint,
    promotion-votes: uint
  }
)

;; Data variables
(define-data-var next-artist-proposal-id uint u0)
(define-data-var next-song-proposal-id uint u0)
(define-data-var total-approved-artists uint u0)
(define-data-var total-promoted-songs uint u0)

;; <CHANGE> Propose a new artist with direct input validation
(define-public (propose-artist
  (artist-name (string-utf8 256))
  (genre (string-utf8 128))
  (description (string-utf8 512))
  (voting-period uint))
  (begin
    ;; <CHANGE> Validate all inputs upfront
    (asserts! (> (len artist-name) u0) ERR_INVALID_INPUT)
    (asserts! (> (len genre) u0) ERR_INVALID_INPUT)
    (asserts! (> (len description) u0) ERR_INVALID_INPUT)
    (asserts! (>= voting-period MIN_VOTING_PERIOD) ERR_INVALID_INPUT)
    (asserts! (<= voting-period MAX_VOTING_PERIOD) ERR_INVALID_INPUT)
    (let
      (
        (proposal-id (var-get next-artist-proposal-id))
        (voting-ends (+ block-height voting-period))
      )
      (map-set artist-proposals
        { proposal-id: proposal-id }
        {
          artist-name: artist-name,
          genre: genre,
          description: description,
          proposer: tx-sender,
          created-at: block-height,
          voting-ends-at: voting-ends,
          status: u"active"
        }
      )
      (map-set artist-vote-counts
        { proposal-id: proposal-id }
        { yes-votes: u0, no-votes: u0, total-voters: u0 }
      )
      (var-set next-artist-proposal-id (+ proposal-id u1))
      (ok { proposal-id: proposal-id, voting-ends-at: voting-ends })
    )
  )
)

;; <CHANGE> Propose a new song for promotion with direct input validation
(define-public (propose-song
  (song-title (string-utf8 256))
  (artist (string-utf8 128))
  (description (string-utf8 512))
  (voting-period uint))
  (begin
    ;; <CHANGE> Validate all inputs upfront
    (asserts! (> (len song-title) u0) ERR_INVALID_INPUT)
    (asserts! (> (len artist) u0) ERR_INVALID_INPUT)
    (asserts! (> (len description) u0) ERR_INVALID_INPUT)
    (asserts! (>= voting-period MIN_VOTING_PERIOD) ERR_INVALID_INPUT)
    (asserts! (<= voting-period MAX_VOTING_PERIOD) ERR_INVALID_INPUT)
    (let
      (
        (proposal-id (var-get next-song-proposal-id))
        (voting-ends (+ block-height voting-period))
      )
      (map-set song-proposals
        { proposal-id: proposal-id }
        {
          song-title: song-title,
          artist: artist,
          description: description,
          proposer: tx-sender,
          created-at: block-height,
          voting-ends-at: voting-ends,
          status: u"active"
        }
      )
      (map-set song-vote-counts
        { proposal-id: proposal-id }
        { yes-votes: u0, no-votes: u0, total-voters: u0 }
      )
      (var-set next-song-proposal-id (+ proposal-id u1))
      (ok { proposal-id: proposal-id, voting-ends-at: voting-ends })
    )
  )
)

;; <CHANGE> Vote on an artist proposal - check existence before using proposal-id
(define-public (vote-artist (proposal-id uint) (vote bool))
  (match (map-get? artist-proposals { proposal-id: proposal-id })
    proposal
      (let
        (
          (voting-ends (get voting-ends-at proposal))
          (current-votes (map-get? artist-vote-counts { proposal-id: proposal-id }))
        )
        (asserts! (<= block-height voting-ends) ERR_VOTING_CLOSED)
        (asserts! (is-none (map-get? artist-votes { proposal-id: proposal-id, voter: tx-sender }))
          ERR_ALREADY_VOTED)
        (map-set artist-votes
          { proposal-id: proposal-id, voter: tx-sender }
          { vote: vote }
        )
        (match current-votes
          votes (map-set artist-vote-counts
            { proposal-id: proposal-id }
            {
              yes-votes: (if vote (+ (get yes-votes votes) u1) (get yes-votes votes)),
              no-votes: (if vote (get no-votes votes) (+ (get no-votes votes) u1)),
              total-voters: (+ (get total-voters votes) u1)
            }
          )
          (map-set artist-vote-counts
            { proposal-id: proposal-id }
            {
              yes-votes: (if vote u1 u0),
              no-votes: (if vote u0 u1),
              total-voters: u1
            }
          )
        )
        (ok { proposal-id: proposal-id, vote: vote })
      )
    ERR_NOT_FOUND
  )
)

;; <CHANGE> Vote on a song proposal - check existence before using proposal-id
(define-public (vote-song (proposal-id uint) (vote bool))
  (match (map-get? song-proposals { proposal-id: proposal-id })
    proposal
      (let
        (
          (voting-ends (get voting-ends-at proposal))
          (current-votes (map-get? song-vote-counts { proposal-id: proposal-id }))
        )
        (asserts! (<= block-height voting-ends) ERR_VOTING_CLOSED)
        (asserts! (is-none (map-get? song-votes { proposal-id: proposal-id, voter: tx-sender }))
          ERR_ALREADY_VOTED)
        (map-set song-votes
          { proposal-id: proposal-id, voter: tx-sender }
          { vote: vote }
        )
        (match current-votes
          votes (map-set song-vote-counts
            { proposal-id: proposal-id }
            {
              yes-votes: (if vote (+ (get yes-votes votes) u1) (get yes-votes votes)),
              no-votes: (if vote (get no-votes votes) (+ (get no-votes votes) u1)),
              total-voters: (+ (get total-voters votes) u1)
            }
          )
          (map-set song-vote-counts
            { proposal-id: proposal-id }
            {
              yes-votes: (if vote u1 u0),
              no-votes: (if vote u0 u1),
              total-voters: u1
            }
          )
        )
        (ok { proposal-id: proposal-id, vote: vote })
      )
    ERR_NOT_FOUND
  )
)

;; <CHANGE> Finalize artist proposal - check existence before using proposal-id
(define-public (finalize-artist-proposal (proposal-id uint))
  (match (map-get? artist-proposals { proposal-id: proposal-id })
    proposal
      (let
        (
          (votes (unwrap! (map-get? artist-vote-counts { proposal-id: proposal-id }) ERR_NOT_FOUND))
          (yes-count (get yes-votes votes))
          (total (get total-voters votes))
          (artist-id (var-get total-approved-artists))
        )
        (asserts! (> block-height (get voting-ends-at proposal)) ERR_VOTING_CLOSED)
        (asserts! (> yes-count (/ total u2)) ERR_INVALID_INPUT)
        (map-set approved-artists
          { artist-id: artist-id }
          {
            artist-name: (get artist-name proposal),
            genre: (get genre proposal),
            approved-at: block-height,
            approval-votes: yes-count
          }
        )
        (var-set total-approved-artists (+ artist-id u1))
        (map-set artist-proposals
          { proposal-id: proposal-id }
          (merge proposal { status: u"approved" })
        )
        (ok { artist-id: artist-id, votes: yes-count })
      )
    ERR_NOT_FOUND
  )
)

;; <CHANGE> Finalize song proposal - check existence before using proposal-id
(define-public (finalize-song-proposal (proposal-id uint))
  (match (map-get? song-proposals { proposal-id: proposal-id })
    proposal
      (let
        (
          (votes (unwrap! (map-get? song-vote-counts { proposal-id: proposal-id }) ERR_NOT_FOUND))
          (yes-count (get yes-votes votes))
          (total (get total-voters votes))
          (song-id (var-get total-promoted-songs))
        )
        (asserts! (> block-height (get voting-ends-at proposal)) ERR_VOTING_CLOSED)
        (asserts! (> yes-count (/ total u2)) ERR_INVALID_INPUT)
        (map-set promoted-songs
          { song-id: song-id }
          {
            song-title: (get song-title proposal),
            artist: (get artist proposal),
            promoted-at: block-height,
            promotion-votes: yes-count
          }
        )
        (var-set total-promoted-songs (+ song-id u1))
        (map-set song-proposals
          { proposal-id: proposal-id }
          (merge proposal { status: u"promoted" })
        )
        (ok { song-id: song-id, votes: yes-count })
      )
    ERR_NOT_FOUND
  )
)

;; ... existing code ...
(define-read-only (get-artist-proposal (proposal-id uint))
  (match (map-get? artist-proposals { proposal-id: proposal-id })
    proposal (ok proposal)
    ERR_NOT_FOUND
  )
)

(define-read-only (get-song-proposal (proposal-id uint))
  (match (map-get? song-proposals { proposal-id: proposal-id })
    proposal (ok proposal)
    ERR_NOT_FOUND
  )
)

(define-read-only (get-artist-vote-count (proposal-id uint))
  (match (map-get? artist-vote-counts { proposal-id: proposal-id })
    votes (ok votes)
    ERR_NOT_FOUND
  )
)

(define-read-only (get-song-vote-count (proposal-id uint))
  (match (map-get? song-vote-counts { proposal-id: proposal-id })
    votes (ok votes)
    ERR_NOT_FOUND
  )
)

(define-read-only (get-approved-artist (artist-id uint))
  (match (map-get? approved-artists { artist-id: artist-id })
    artist (ok artist)
    ERR_NOT_FOUND
  )
)

(define-read-only (get-promoted-song (song-id uint))
  (match (map-get? promoted-songs { song-id: song-id })
    song (ok song)
    ERR_NOT_FOUND
  )
)

(define-read-only (get-total-approved-artists)
  (ok (var-get total-approved-artists))
)

(define-read-only (get-total-promoted-songs)
  (ok (var-get total-promoted-songs))
)

(define-read-only (has-voted-artist (proposal-id uint) (voter principal))
  (is-some (map-get? artist-votes { proposal-id: proposal-id, voter: voter }))
)

(define-read-only (has-voted-song (proposal-id uint) (voter principal))
  (is-some (map-get? song-votes { proposal-id: proposal-id, voter: voter }))
)