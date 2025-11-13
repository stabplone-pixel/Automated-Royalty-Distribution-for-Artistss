(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-percentage (err u103))
(define-constant err-insufficient-balance (err u104))
(define-constant err-no-royalties (err u105))
(define-constant err-unauthorized (err u106))
(define-constant err-invalid-amount (err u107))

(define-map artists principal {
    name: (string-ascii 50),
    total-earned: uint,
    withdrawn: uint,
    registered-at: uint,
    active: bool
})

(define-map royalty-splits uint {
    artist: principal,
    percentage: uint,
    track-id: uint,
    created-at: uint
})

(define-map tracks uint {
    title: (string-ascii 100),
    artist: principal,
    total-revenue: uint,
    royalty-pool: uint,
    created-at: uint,
    active: bool
})

(define-map artist-balances principal uint)

(define-map collaborators {track-id: uint, collaborator: principal} {
    percentage: uint,
    earnings: uint
})

(define-data-var next-track-id uint u1)
(define-data-var next-split-id uint u1)
(define-data-var platform-fee-percentage uint u5)
(define-data-var total-platform-fees uint u0)

(define-read-only (get-artist (artist-address principal))
    (map-get? artists artist-address)
)

(define-read-only (get-track (track-id uint))
    (map-get? tracks track-id)
)

(define-read-only (get-royalty-split (split-id uint))
    (map-get? royalty-splits split-id)
)

(define-read-only (get-artist-balance (artist-address principal))
    (default-to u0 (map-get? artist-balances artist-address))
)

(define-read-only (get-collaborator-info (track-id uint) (collaborator principal))
    (map-get? collaborators {track-id: track-id, collaborator: collaborator})
)

(define-read-only (get-platform-fee-percentage)
    (ok (var-get platform-fee-percentage))
)

(define-read-only (get-total-platform-fees)
    (ok (var-get total-platform-fees))
)

(define-read-only (get-next-track-id)
    (ok (var-get next-track-id))
)

(define-public (register-artist (name (string-ascii 50)))
    (let
        (
            (caller tx-sender)
        )
        (asserts! (is-none (map-get? artists caller)) err-already-exists)
        (ok (map-set artists caller {
            name: name,
            total-earned: u0,
            withdrawn: u0,
            registered-at: stacks-block-height,
            active: true
        }))
    )
)

(define-public (create-track (title (string-ascii 100)))
    (let
        (
            (caller tx-sender)
            (track-id (var-get next-track-id))
        )
        (asserts! (is-some (map-get? artists caller)) err-not-found)
        (map-set tracks track-id {
            title: title,
            artist: caller,
            total-revenue: u0,
            royalty-pool: u0,
            created-at: stacks-block-height,
            active: true
        })
        (var-set next-track-id (+ track-id u1))
        (ok track-id)
    )
)

(define-public (add-collaborator (track-id uint) (collaborator principal) (percentage uint))
    (let
        (
            (track (unwrap! (map-get? tracks track-id) err-not-found))
            (caller tx-sender)
        )
        (asserts! (is-eq caller (get artist track)) err-unauthorized)
        (asserts! (<= percentage u100) err-invalid-percentage)
        (asserts! (is-some (map-get? artists collaborator)) err-not-found)
        (ok (map-set collaborators {track-id: track-id, collaborator: collaborator} {
            percentage: percentage,
            earnings: u0
        }))
    )
)

(define-public (add-revenue (track-id uint) (amount uint))
    (let
        (
            (track (unwrap! (map-get? tracks track-id) err-not-found))
            (platform-fee (/ (* amount (var-get platform-fee-percentage)) u100))
            (net-amount (- amount platform-fee))
        )
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (get active track) err-not-found)
        
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        
        (map-set tracks track-id (merge track {
            total-revenue: (+ (get total-revenue track) amount),
            royalty-pool: (+ (get royalty-pool track) net-amount)
        }))
        
        (var-set total-platform-fees (+ (var-get total-platform-fees) platform-fee))
        (ok true)
    )
)

(define-public (distribute-royalties (track-id uint))
    (let
        (
            (track (unwrap! (map-get? tracks track-id) err-not-found))
            (artist-address (get artist track))
            (royalty-pool (get royalty-pool track))
        )
        (asserts! (> royalty-pool u0) err-no-royalties)
        (asserts! (is-eq tx-sender artist-address) err-unauthorized)
        
        (map-set tracks track-id (merge track {
            royalty-pool: u0
        }))
        
        (let
            (
                (artist-balance (get-artist-balance artist-address))
            )
            (map-set artist-balances artist-address (+ artist-balance royalty-pool))
        )
        
        (ok royalty-pool)
    )
)

(define-public (distribute-with-collaborators (track-id uint))
    (let
        (
            (track (unwrap! (map-get? tracks track-id) err-not-found))
            (artist-address (get artist track))
            (royalty-pool (get royalty-pool track))
        )
        (asserts! (> royalty-pool u0) err-no-royalties)
        (asserts! (is-eq tx-sender artist-address) err-unauthorized)
        
        (map-set tracks track-id (merge track {
            royalty-pool: u0
        }))
        
        (ok true)
    )
)

(define-public (withdraw-earnings)
    (let
        (
            (caller tx-sender)
            (balance (get-artist-balance caller))
            (artist (unwrap! (map-get? artists caller) err-not-found))
        )
        (asserts! (> balance u0) err-insufficient-balance)
        
        (try! (as-contract (stx-transfer? balance tx-sender caller)))
        
        (map-set artist-balances caller u0)
        (map-set artists caller (merge artist {
            total-earned: (+ (get total-earned artist) balance),
            withdrawn: (+ (get withdrawn artist) balance)
        }))
        
        (ok balance)
    )
)

(define-public (set-platform-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-fee u20) err-invalid-percentage)
        (ok (var-set platform-fee-percentage new-fee))
    )
)

(define-public (withdraw-platform-fees (recipient principal))
    (let
        (
            (fees (var-get total-platform-fees))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> fees u0) err-insufficient-balance)
        
        (try! (as-contract (stx-transfer? fees tx-sender recipient)))
        (var-set total-platform-fees u0)
        (ok fees)
    )
)

(define-public (deactivate-track (track-id uint))
    (let
        (
            (track (unwrap! (map-get? tracks track-id) err-not-found))
            (caller tx-sender)
        )
        (asserts! (is-eq caller (get artist track)) err-unauthorized)
        (ok (map-set tracks track-id (merge track {active: false})))
    )
)

(define-public (deactivate-artist)
    (let
        (
            (caller tx-sender)
            (artist (unwrap! (map-get? artists caller) err-not-found))
        )
        (ok (map-set artists caller (merge artist {active: false})))
    )
)

