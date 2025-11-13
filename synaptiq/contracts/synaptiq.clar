;; Tokenized Data Marketplace
;; Enables the buying, selling, and licensing of data sets with
;; privacy controls and usage tracking

;; Define SIP-010 token trait (using a more generic approach)
(define-trait sip-010-trait
  (
    (transfer (uint principal principal (optional (buff 34))) (response bool uint))
    (get-name () (response (string-ascii 32) uint))
    (get-symbol () (response (string-ascii 32) uint))
    (get-decimals () (response uint uint))
    (get-balance (principal) (response uint uint))
    (get-total-supply () (response uint uint))
    (get-token-uri () (response (optional (string-utf8 256)) uint))
  )
)

;; Constants
(define-constant contract-owner-address tx-sender)
(define-constant error-unauthorized (err u100))
(define-constant error-not-found (err u101))
(define-constant error-invalid-params (err u102))
(define-constant error-already-exists (err u103))
(define-constant error-insufficient-funds (err u104))
(define-constant error-expired (err u105))
(define-constant error-disputed (err u106))
(define-constant error-inactive (err u107))

;; Data asset registry
(define-map data-asset-registry
  { asset-id: uint }
  {
    title: (string-utf8 128),
    description: (string-utf8 1024),
    owner: principal,
    created-at: uint,
    data-type: (string-ascii 32),
    category: (string-ascii 64),
    preview-url: (optional (string-utf8 256)),
    metadata-url: (string-utf8 256),
    sample-data-url: (optional (string-utf8 256)),
    data-schema-url: (optional (string-utf8 256)),
    data-size-bytes: uint,
    content-hash: (buff 64),
    encryption-type: (string-ascii 32),
    update-frequency: (string-ascii 32),
    last-updated: uint,
    quality-score: (optional uint),
    verified: bool,
    active: bool,
    total-sales: uint,
    total-revenue: uint,
    royalty-percentage: uint
  }
)

;; Data use licenses
(define-map license-type-registry
  { license-id: uint }
  {
    name: (string-utf8 64),
    description: (string-utf8 512),
    creator: principal,
    created-at: uint,
    commercial-use: bool,
    derivative-works: bool,
    attribution-required: bool,
    share-alike: bool,
    revocable: bool,
    territory-restricted: bool,
    standard-code: (optional (string-ascii 16)),
    license-url: (string-utf8 256),
    usage-limitations: (string-utf8 512),
    liability-terms: (string-utf8 512),
    privacy-terms: (string-utf8 512),
    active: bool
  }
)

;; Asset marketplace listings
(define-map marketplace-listing-registry
  { listing-id: uint }
  {
    asset-id: uint,
    seller: principal,
    created-at: uint,
    price: uint,
    token-type: (string-ascii 8),
    token-contract: (optional principal),
    license-id: uint,
    access-type: (string-ascii 16),
    subscription-period: (optional uint),
    max-buyers: (optional uint),
    georestrictions: (list 10 (string-ascii 2)),
    active: bool,
    featured: bool,
    min-buyer-reputation: (optional uint),
    escrow-percentage: uint
  }
)

;; Data purchases
(define-map purchase-registry
  { purchase-id: uint }
  {
    listing-id: uint,
    buyer: principal,
    purchased-at: uint,
    amount-paid: uint,
    license-id: uint,
    access-key-hash: (buff 32),
    encrypted-access-key: (buff 256),
    expires-at: (optional uint),
    status: (string-ascii 16),
    last-accessed: (optional uint),
    usage-count: uint,
    subscription-auto-renew: (optional bool),
    revocation-reason: (optional (string-utf8 256))
  }
)

;; Data access logs
(define-map access-log-registry
  { purchase-id: uint, log-id: uint }
  {
    buyer: principal,
    timestamp: uint,
    access-method: (string-ascii 16),
    query-parameters: (optional (string-utf8 256)),
    data-subset: (optional (string-utf8 256)),
    ip-hash: (optional (buff 32)),
    transaction-hash: (buff 32),
    success: bool,
    error-message: (optional (string-utf8 256))
  }
)

;; Reputation scores
(define-map reputation-score-registry
  { user: principal }
  {
    seller-score: uint,
    buyer-score: uint,
    data-quality-score: uint,
    disputes-initiated: uint,
    disputes-lost: uint,
    total-sales: uint,
    total-purchases: uint,
    average-data-quality: uint,
    total-reviews: uint,
    verified-identity: bool
  }
)

;; Reviews
(define-map review-registry
  { reviewer: principal, asset-id: uint }
  {
    rating: uint,
    review-text: (string-utf8 512),
    submitted-at: uint,
    purchase-id: uint,
    data-quality-rating: uint,
    accuracy-rating: uint,
    completeness-rating: uint,
    usefulness-rating: uint,
    verified-purchase: bool,
    upvotes: uint,
    downvotes: uint
  }
)

;; Data disputes
(define-map data-dispute-registry
  { dispute-id: uint }
  {
    purchase-id: uint,
    initiator: principal,
    respondent: principal,
    initiated-at: uint,
    reason: (string-utf8 512),
    evidence-hash: (buff 32),
    status: (string-ascii 16),
    resolution: (optional (string-utf8 512)),
    resolved-at: (optional uint),
    resolver: (optional principal),
    buyer-refund-percentage: (optional uint),
    appeal-deadline: (optional uint),
    appealed: bool
  }
)

;; Escrow funds
(define-map escrow-fund-registry
  { purchase-id: uint }
  {
    amount: uint,
    seller: principal,
    buyer: principal,
    release-conditions: (string-utf8 256),
    release-at: (optional uint),
    released: bool,
    disputed: bool
  }
)

;; Data validators
(define-map data-validator-registry
  { validator: principal }
  {
    name: (string-utf8 64),
    description: (string-utf8 512),
    specialties: (list 10 (string-ascii 32)),
    fee-percentage: uint,
    validations-completed: uint,
    average-rating: uint,
    registered-at: uint,
    active: bool
  }
)

;; Validation reports
(define-map validation-report-registry
  { asset-id: uint, validator: principal }
  {
    report-hash: (buff 32),
    submitted-at: uint,
    quality-score: uint,
    accuracy-score: uint,
    completeness-score: uint,
    consistency-score: uint,
    methodology: (string-utf8 256),
    issues-found: (list 10 (string-utf8 128)),
    recommendations: (string-utf8 512),
    certification-level: (string-ascii 16),
    certification-valid-until: (optional uint)
  }
)

;; Data categories
(define-map data-category-registry
  { category-id: uint }
  {
    name: (string-ascii 64),
    description: (string-utf8 256),
    parent-category: (optional uint),
    created-at: uint,
    asset-count: uint,
    popularity-score: uint,
    trending: bool
  }
)

;; Next available IDs
(define-data-var next-asset-id uint u1)
(define-data-var next-license-id uint u1)
(define-data-var next-listing-id uint u1)
(define-data-var next-purchase-id uint u1)
(define-data-var next-dispute-id uint u1)
(define-data-var next-category-id uint u1)
(define-map next-log-id { purchase-id: uint } { id: uint })

;; Protocol configuration
(define-data-var platform-fee-percentage uint u250)
(define-data-var fee-recipient principal contract-owner-address)
(define-data-var dispute-resolution-fee uint u5000000)
(define-data-var default-escrow-period uint u1440)
(define-data-var min-reputation-for-listing uint u30)

;; Input validation functions
(define-private (validate-string-length (str (string-utf8 1024)) (max-len uint))
  (if (<= (len str) max-len)
    (ok true)
    error-invalid-params
  )
)

(define-private (validate-ascii-length (str (string-ascii 64)) (max-len uint))
  (if (<= (len str) max-len)
    (ok true)
    error-invalid-params
  )
)

(define-private (validate-buffer-length (buf (buff 256)) (max-len uint))
  (if (<= (len buf) max-len)
    (ok true)
    error-invalid-params
  )
)

(define-private (validate-percentage (percentage uint))
  (if (<= percentage u10000)
    (ok true)
    error-invalid-params
  )
)

(define-private (validate-rating (rating uint))
  (if (and (>= rating u1) (<= rating u5))
    (ok true)
    error-invalid-params
  )
)

(define-private (validate-score (score uint))
  (if (<= score u100)
    (ok true)
    error-invalid-params
  )
)

(define-private (validate-uint-range (value uint) (min-val uint) (max-val uint))
  (if (and (>= value min-val) (<= value max-val))
    (ok true)
    error-invalid-params
  )
)

(define-private (validate-non-zero (value uint))
  (if (> value u0)
    (ok true)
    error-invalid-params
  )
)

;; Update reputation based on review
(define-private (update-reputation-from-review (seller principal) (quality-rating uint))
  (let
    ((current-rep (default-to 
                    {
                      seller-score: u50,
                      buyer-score: u50,
                      data-quality-score: u50,
                      disputes-initiated: u0,
                      disputes-lost: u0,
                      total-sales: u0,
                      total-purchases: u0,
                      average-data-quality: u0,
                      total-reviews: u0,
                      verified-identity: false
                    }
                    (map-get? reputation-score-registry { user: seller }))))
    
    (let
      ((total-reviews (+ (get total-reviews current-rep) u1))
       (new-avg-quality (if (> (get total-reviews current-rep) u0)
                          (/ (+ (* (get average-data-quality current-rep) (get total-reviews current-rep)) 
                                (* quality-rating u20))
                             total-reviews)
                          (* quality-rating u20))))
      
      (map-set reputation-score-registry
        { user: seller }
        (merge current-rep
          {
            average-data-quality: new-avg-quality,
            total-reviews: total-reviews,
            data-quality-score: new-avg-quality
          }
        )
      )
      
      (ok true)
    )
  )
)

;; Update reputations based on dispute outcome
(define-private (update-reputation-from-dispute
                 (buyer principal)
                 (seller principal)
                 (buyer-refund-percentage uint))
  (let
    ((buyer-rep (default-to 
                  {
                    seller-score: u50,
                    buyer-score: u50,
                    data-quality-score: u50,
                    disputes-initiated: u0,
                    disputes-lost: u0,
                    total-sales: u0,
                    total-purchases: u0,
                    average-data-quality: u0,
                    total-reviews: u0,
                    verified-identity: false
                  }
                  (map-get? reputation-score-registry { user: buyer })))
     (seller-rep (default-to 
                   {
                     seller-score: u50,
                     buyer-score: u50,
                     data-quality-score: u50,
                     disputes-initiated: u0,
                     disputes-lost: u0,
                     total-sales: u0,
                     total-purchases: u0,
                     average-data-quality: u0,
                     total-reviews: u0,
                     verified-identity: false
                   }
                   (map-get? reputation-score-registry { user: seller }))))
    
    (map-set reputation-score-registry
      { user: buyer }
      (merge buyer-rep
        {
          disputes-initiated: (+ (get disputes-initiated buyer-rep) u1),
          disputes-lost: (if (< buyer-refund-percentage u5000) 
                           (+ (get disputes-lost buyer-rep) u1)
                           (get disputes-lost buyer-rep))
        }
      )
    )
    
    (map-set reputation-score-registry
      { user: seller }
      (merge seller-rep
        {
          disputes-lost: (if (> buyer-refund-percentage u5000)
                           (+ (get disputes-lost seller-rep) u1)
                           (get disputes-lost seller-rep))
        }
      )
    )
    
    (ok true)
  )
)

;; Create an escrow for a purchase
(define-private (create-escrow
                (purchase-id uint)
                (seller principal)
                (buyer principal)
                (amount uint))
  (begin
    (asserts! (> purchase-id u0) error-invalid-params)
    (asserts! (> amount u0) error-invalid-params)
    
    (map-set escrow-fund-registry
      { purchase-id: purchase-id }
      {
        amount: amount,
        seller: seller,
        buyer: buyer,
        release-conditions: u"Automatic release after escrow period if no disputes",
        release-at: (some (+ block-height (var-get default-escrow-period))),
        released: false,
        disputed: false
      }
    )
    
    (ok true)
  )
)

;; Resolve escrow based on dispute resolution
(define-private (resolve-escrow (purchase-id uint) (buyer-refund-percentage uint))
  (let
    ((escrow (unwrap! (map-get? escrow-fund-registry { purchase-id: purchase-id }) error-not-found)))
    
    (asserts! (> purchase-id u0) error-invalid-params)
    (asserts! (<= buyer-refund-percentage u10000) error-invalid-params)
    
    (let
      ((buyer-amount (/ (* (get amount escrow) buyer-refund-percentage) u10000))
       (seller-amount (- (get amount escrow) buyer-amount)))
      
      (if (> buyer-amount u0)
          (unwrap! (as-contract (stx-transfer? buyer-amount tx-sender (get buyer escrow))) error-invalid-params)
          true
      )
      
      (if (> seller-amount u0)
          (unwrap! (as-contract (stx-transfer? seller-amount tx-sender (get seller escrow))) error-invalid-params)
          true
      )
      
      (map-set escrow-fund-registry
        { purchase-id: purchase-id }
        (merge escrow { released: true })
      )
      
      (ok true)
    )
  )
)

;; Register a new data asset
(define-public (register-data-asset
                (title (string-utf8 128))
                (description (string-utf8 1024))
                (data-type (string-ascii 32))
                (category (string-ascii 64))
                (metadata-url (string-utf8 256))
                (preview-url (optional (string-utf8 256)))
                (sample-data-url (optional (string-utf8 256)))
                (data-schema-url (optional (string-utf8 256)))
                (data-size-bytes uint)
                (content-hash (buff 64))
                (encryption-type (string-ascii 32))
                (update-frequency (string-ascii 32))
                (royalty-percentage uint))
  (let
    ((asset-id (var-get next-asset-id))
     (validated-title (begin (try! (validate-string-length title u128)) title))
     (validated-description (begin (try! (validate-string-length description u1024)) description))
     (validated-data-type (begin (try! (validate-ascii-length data-type u32)) data-type))
     (validated-category (begin (try! (validate-ascii-length category u64)) category))
     (validated-metadata-url (begin (try! (validate-string-length metadata-url u256)) metadata-url))
     (validated-content-hash (begin (try! (validate-buffer-length content-hash u64)) content-hash))
     (validated-encryption-type (begin (try! (validate-ascii-length encryption-type u32)) encryption-type))
     (validated-update-frequency (begin (try! (validate-ascii-length update-frequency u32)) update-frequency))
     (validated-royalty-percentage (begin (try! (validate-uint-range royalty-percentage u0 u3000)) royalty-percentage))
     (validated-data-size-bytes (begin (try! (validate-non-zero data-size-bytes)) data-size-bytes)))
    
    (asserts! (is-valid-data-type validated-data-type) error-invalid-params)
    (asserts! (is-valid-encryption-type validated-encryption-type) error-invalid-params)
    (asserts! (is-valid-update-frequency validated-update-frequency) error-invalid-params)
    
    (match preview-url
      url (try! (validate-string-length url u256))
      true
    )
    (match sample-data-url
      url (try! (validate-string-length url u256))
      true
    )
    (match data-schema-url
      url (try! (validate-string-length url u256))
      true
    )
    
    (map-set data-asset-registry
      { asset-id: asset-id }
      {
        title: validated-title,
        description: validated-description,
        owner: tx-sender,
        created-at: block-height,
        data-type: validated-data-type,
        category: validated-category,
        preview-url: preview-url,
        metadata-url: validated-metadata-url,
        sample-data-url: sample-data-url,
        data-schema-url: data-schema-url,
        data-size-bytes: validated-data-size-bytes,
        content-hash: validated-content-hash,
        encryption-type: validated-encryption-type,
        update-frequency: validated-update-frequency,
        last-updated: block-height,
        quality-score: none,
        verified: false,
        active: true,
        total-sales: u0,
        total-revenue: u0,
        royalty-percentage: validated-royalty-percentage
      }
    )
    
    (var-set next-asset-id (+ asset-id u1))
    
    (ok asset-id)
  )
)

(define-private (is-valid-data-type (data-type (string-ascii 32)))
  (or (is-eq data-type "dataset")
      (or (is-eq data-type "api")
          (or (is-eq data-type "stream")
              (or (is-eq data-type "model")
                  (is-eq data-type "algorithm")))))
)

(define-private (is-valid-encryption-type (encryption-type (string-ascii 32)))
  (or (is-eq encryption-type "none")
      (or (is-eq encryption-type "symmetric")
          (or (is-eq encryption-type "asymmetric")
              (is-eq encryption-type "hybrid"))))
)

(define-private (is-valid-update-frequency (update-frequency (string-ascii 32)))
  (or (is-eq update-frequency "static")
      (or (is-eq update-frequency "daily")
          (or (is-eq update-frequency "weekly")
              (or (is-eq update-frequency "monthly")
                  (is-eq update-frequency "realtime")))))
)

;; Create a license type
(define-public (create-license-type
                (name (string-utf8 64))
                (description (string-utf8 512))
                (commercial-use bool)
                (derivative-works bool)
                (attribution-required bool)
                (share-alike bool)
                (revocable bool)
                (territory-restricted bool)
                (standard-code (optional (string-ascii 16)))
                (license-url (string-utf8 256))
                (usage-limitations (string-utf8 512))
                (liability-terms (string-utf8 512))
                (privacy-terms (string-utf8 512)))
  (let
    ((license-id (var-get next-license-id))
     (validated-name (begin (try! (validate-string-length name u64)) name))
     (validated-description (begin (try! (validate-string-length description u512)) description))
     (validated-license-url (begin (try! (validate-string-length license-url u256)) license-url))
     (validated-usage-limitations (begin (try! (validate-string-length usage-limitations u512)) usage-limitations))
     (validated-liability-terms (begin (try! (validate-string-length liability-terms u512)) liability-terms))
     (validated-privacy-terms (begin (try! (validate-string-length privacy-terms u512)) privacy-terms)))
    
    (match standard-code
      code (try! (validate-ascii-length code u16))
      true
    )
    
    (map-set license-type-registry
      { license-id: license-id }
      {
        name: validated-name,
        description: validated-description,
        creator: tx-sender,
        created-at: block-height,
        commercial-use: commercial-use,
        derivative-works: derivative-works,
        attribution-required: attribution-required,
        share-alike: share-alike,
        revocable: revocable,
        territory-restricted: territory-restricted,
        standard-code: standard-code,
        license-url: validated-license-url,
        usage-limitations: validated-usage-limitations,
        liability-terms: validated-liability-terms,
        privacy-terms: validated-privacy-terms,
        active: true
      }
    )
    
    (var-set next-license-id (+ license-id u1))
    
    (ok license-id)
  )
)

;; Create a marketplace listing
(define-public (create-listing
                (asset-id uint)
                (price uint)
                (token-type (string-ascii 8))
                (token-contract (optional principal))
                (license-id uint)
                (access-type (string-ascii 16))
                (subscription-period (optional uint))
                (max-buyers (optional uint))
                (georestrictions (list 10 (string-ascii 2)))
                (min-buyer-reputation (optional uint))
                (escrow-percentage uint))
  (let
    ((asset (unwrap! (map-get? data-asset-registry { asset-id: asset-id }) error-not-found))
     (license (unwrap! (map-get? license-type-registry { license-id: license-id }) error-not-found))
     (listing-id (var-get next-listing-id))
     (seller-reputation (get-seller-reputation tx-sender))
     (validated-asset-id (begin (try! (validate-non-zero asset-id)) asset-id))
     (validated-price (begin (try! (validate-non-zero price)) price))
     (validated-license-id (begin (try! (validate-non-zero license-id)) license-id))
     (validated-escrow-percentage (begin (try! (validate-percentage escrow-percentage)) escrow-percentage)))
    
    (asserts! (is-eq tx-sender (get owner asset)) error-unauthorized)
    (asserts! (get active asset) error-inactive)
    (asserts! (get active license) error-inactive)
    (asserts! (is-valid-token-type token-type) error-invalid-params)
    (asserts! (or (is-eq token-type "STX") (is-some token-contract)) error-invalid-params)
    (asserts! (is-valid-access-type access-type) error-invalid-params)
    (asserts! (>= seller-reputation (var-get min-reputation-for-listing)) error-unauthorized)
    
    (asserts! (<= (len georestrictions) u10) error-invalid-params)
    
    (map-set marketplace-listing-registry
      { listing-id: listing-id }
      {
        asset-id: validated-asset-id,
        seller: tx-sender,
        created-at: block-height,
        price: validated-price,
        token-type: token-type,
        token-contract: token-contract,
        license-id: validated-license-id,
        access-type: access-type,
        subscription-period: subscription-period,
        max-buyers: max-buyers,
        georestrictions: georestrictions,
        active: true,
        featured: false,
        min-buyer-reputation: min-buyer-reputation,
        escrow-percentage: validated-escrow-percentage
      }
    )
    
    (var-set next-listing-id (+ listing-id u1))
    
    (ok listing-id)
  )
)

(define-private (get-seller-reputation (seller principal))
  (default-to u0 (get seller-score (map-get? reputation-score-registry { user: seller })))
)

(define-private (is-valid-token-type (token-type (string-ascii 8)))
  (or (is-eq token-type "STX")
      (is-eq token-type "SIP010"))
)

(define-private (is-valid-access-type (access-type (string-ascii 16)))
  (or (is-eq access-type "direct")
      (or (is-eq access-type "stream")
          (or (is-eq access-type "api")
              (is-eq access-type "compute"))))
)

;; Purchase a data asset with STX
(define-public (purchase-data-stx (listing-id uint) (access-key-hash (buff 32)))
  (let
    ((listing (unwrap! (map-get? marketplace-listing-registry { listing-id: listing-id }) error-not-found))
     (asset (unwrap! (map-get? data-asset-registry { asset-id: (get asset-id listing) }) error-not-found))
     (license (unwrap! (map-get? license-type-registry { license-id: (get license-id listing) }) error-not-found))
     (purchase-id (var-get next-purchase-id))
     (price (get price listing))
     (buyer-reputation (get-buyer-reputation tx-sender))
     (validated-listing-id (begin (try! (validate-non-zero listing-id)) listing-id))
     (validated-access-key-hash (begin (try! (validate-buffer-length access-key-hash u32)) access-key-hash)))
    
    (asserts! (get active listing) error-inactive)
    (asserts! (get active asset) error-inactive)
    (asserts! (is-eq (get token-type listing) "STX") error-invalid-params)
    (asserts! (not (is-eq tx-sender (get seller listing))) error-unauthorized)
    
    (match (get min-buyer-reputation listing)
      min-rep (asserts! (>= buyer-reputation min-rep) error-unauthorized)
      true
    )
    
    (let
      ((platform-fee (/ (* price (var-get platform-fee-percentage)) u10000))
       (escrow-amount (/ (* price (get escrow-percentage listing)) u10000))
       (immediate-release-amount (- (- price platform-fee) escrow-amount)))
      
      (asserts! (>= price (+ platform-fee escrow-amount)) error-insufficient-funds)
      
      (try! (stx-transfer? price tx-sender (as-contract tx-sender)))
      
      (try! (as-contract (stx-transfer? platform-fee tx-sender (var-get fee-recipient))))
      
      (let
        ((expires-at (match (get subscription-period listing)
                       period (some (+ block-height period))
                       none)))
        
        (map-set purchase-registry
          { purchase-id: purchase-id }
          {
            listing-id: validated-listing-id,
            buyer: tx-sender,
            purchased-at: block-height,
            amount-paid: price,
            license-id: (get license-id listing),
            access-key-hash: validated-access-key-hash,
            encrypted-access-key: 0x,
            expires-at: expires-at,
            status: "active",
            last-accessed: none,
            usage-count: u0,
            subscription-auto-renew: none,
            revocation-reason: none
          }
        )
        
        (begin
          (if (> escrow-amount u0)
              (unwrap! (create-escrow purchase-id (get seller listing) tx-sender escrow-amount) error-invalid-params)
              true
          )
          
          (if (> immediate-release-amount u0)
              (unwrap! (as-contract (stx-transfer? immediate-release-amount tx-sender (get seller listing))) error-invalid-params)
              true
          )
          
          (map-set next-log-id { purchase-id: purchase-id } { id: u0 })
          
          (map-set data-asset-registry
            { asset-id: (get asset-id listing) }
            (merge asset 
              {
                total-sales: (+ (get total-sales asset) u1),
                total-revenue: (+ (get total-revenue asset) price)
              }
            )
          )
          
          (var-set next-purchase-id (+ purchase-id u1))
          
          (ok purchase-id)
        )
      )
    )
  )
)

(define-private (get-buyer-reputation (buyer principal))
  (default-to u0 (get buyer-score (map-get? reputation-score-registry { user: buyer })))
)

;; Provide access key for purchased data
(define-public (provide-access-key
                (purchase-id uint)
                (encrypted-access-key (buff 256)))
  (let
    ((purchase (unwrap! (map-get? purchase-registry { purchase-id: purchase-id }) error-not-found))
     (listing (unwrap! (map-get? marketplace-listing-registry { listing-id: (get listing-id purchase) }) error-not-found))
     (validated-purchase-id (begin (try! (validate-non-zero purchase-id)) purchase-id))
     (validated-encrypted-access-key (begin (try! (validate-buffer-length encrypted-access-key u256)) encrypted-access-key)))
    
    (asserts! (is-eq tx-sender (get seller listing)) error-unauthorized)
    (asserts! (is-eq (get status purchase) "active") error-invalid-params)
    
    (map-set purchase-registry
      { purchase-id: validated-purchase-id }
      (merge purchase { encrypted-access-key: validated-encrypted-access-key })
    )
    
    (ok true)
  )
)

;; Log data access
(define-public (log-data-access
                (purchase-id uint)
                (access-method (string-ascii 16))
                (query-parameters (optional (string-utf8 256)))
                (data-subset (optional (string-utf8 256)))
                (ip-hash (optional (buff 32)))
                (transaction-hash (buff 32))
                (success bool)
                (error-message (optional (string-utf8 256))))
  (let
    ((purchase (unwrap! (map-get? purchase-registry { purchase-id: purchase-id }) error-not-found))
     (listing (unwrap! (map-get? marketplace-listing-registry { listing-id: (get listing-id purchase) }) error-not-found))
     (asset (unwrap! (map-get? data-asset-registry { asset-id: (get asset-id listing) }) error-not-found))
     (log-counter (unwrap! (map-get? next-log-id { purchase-id: purchase-id }) error-not-found))
     (log-id (get id log-counter))
     (validated-purchase-id (begin (try! (validate-non-zero purchase-id)) purchase-id))
     (validated-transaction-hash (begin (try! (validate-buffer-length transaction-hash u32)) transaction-hash)))
    
    (asserts! (or (is-eq tx-sender (get buyer purchase))
                 (is-eq tx-sender (get seller listing))) error-unauthorized)
    (asserts! (is-eq (get status purchase) "active") error-invalid-params)
    (asserts! (is-valid-access-method access-method) error-invalid-params)
    
    (match query-parameters
      params (try! (validate-string-length params u256))
      true
    )
    (match data-subset
      subset (try! (validate-string-length subset u256))
      true
    )
    (match ip-hash
      hash (try! (validate-buffer-length hash u32))
      true
    )
    (match error-message
      msg (try! (validate-string-length msg u256))
      true
    )
    
    (match (get expires-at purchase)
      expiry (asserts! (< block-height expiry) error-expired)
      true
    )
    
    (map-set access-log-registry
      { purchase-id: validated-purchase-id, log-id: log-id }
      {
        buyer: (get buyer purchase),
        timestamp: block-height,
        access-method: access-method,
        query-parameters: query-parameters,
        data-subset: data-subset,
        ip-hash: ip-hash,
        transaction-hash: validated-transaction-hash,
        success: success,
        error-message: error-message
      }
    )
    
    (map-set purchase-registry
      { purchase-id: validated-purchase-id }
      (merge purchase 
        {
          last-accessed: (some block-height),
          usage-count: (+ (get usage-count purchase) u1)
        }
      )
    )
    
    (map-set next-log-id
      { purchase-id: validated-purchase-id }
      { id: (+ log-id u1) }
    )
    
    (ok log-id)
  )
)

(define-private (is-valid-access-method (access-method (string-ascii 16)))
  (or (is-eq access-method "download")
      (or (is-eq access-method "api")
          (or (is-eq access-method "stream")
              (is-eq access-method "compute"))))
)

;; Submit a review for a data asset
(define-public (submit-review
                (asset-id uint)
                (rating uint)
                (review-text (string-utf8 512))
                (purchase-id uint)
                (data-quality-rating uint)
                (accuracy-rating uint)
                (completeness-rating uint)
                (usefulness-rating uint))
  (let
    ((asset (unwrap! (map-get? data-asset-registry { asset-id: asset-id }) error-not-found))
     (purchase (unwrap! (map-get? purchase-registry { purchase-id: purchase-id }) error-not-found))
     (validated-asset-id (begin (try! (validate-non-zero asset-id)) asset-id))
     (validated-rating (begin (try! (validate-rating rating)) rating))
     (validated-review-text (begin (try! (validate-string-length review-text u512)) review-text))
     (validated-purchase-id (begin (try! (validate-non-zero purchase-id)) purchase-id))
     (validated-data-quality-rating (begin (try! (validate-rating data-quality-rating)) data-quality-rating))
     (validated-accuracy-rating (begin (try! (validate-rating accuracy-rating)) accuracy-rating))
     (validated-completeness-rating (begin (try! (validate-rating completeness-rating)) completeness-rating))
     (validated-usefulness-rating (begin (try! (validate-rating usefulness-rating)) usefulness-rating)))
    
    (asserts! (is-eq tx-sender (get buyer purchase)) error-unauthorized)
    
    (asserts! (is-none (map-get? review-registry { reviewer: tx-sender, asset-id: validated-asset-id })) error-already-exists)
    
    (map-set review-registry
      { reviewer: tx-sender, asset-id: validated-asset-id }
      {
        rating: validated-rating,
        review-text: validated-review-text,
        submitted-at: block-height,
        purchase-id: validated-purchase-id,
        data-quality-rating: validated-data-quality-rating,
        accuracy-rating: validated-accuracy-rating,
        completeness-rating: validated-completeness-rating,
        usefulness-rating: validated-usefulness-rating,
        verified-purchase: true,
        upvotes: u0,
        downvotes: u0
      }
    )
    
    (unwrap! (update-reputation-from-review (get owner asset) validated-data-quality-rating) error-invalid-params)
    
    (ok true)
  )
)

;; Register as a data validator
(define-public (register-validator
                (name (string-utf8 64))
                (description (string-utf8 512))
                (specialties (list 10 (string-ascii 32)))
                (fee-percentage uint))
  (let
    (
     (validated-name (begin (try! (validate-string-length name u64)) name))
     (validated-description (begin (try! (validate-string-length description u512)) description))
     (validated-fee-percentage (begin (try! (validate-uint-range fee-percentage u0 u3000)) fee-percentage)))
    
    (asserts! (> (len specialties) u0) error-invalid-params)
    (asserts! (<= (len specialties) u10) error-invalid-params)
    
    (asserts! (is-none (map-get? data-validator-registry { validator: tx-sender })) error-already-exists)
    
    (map-set data-validator-registry
      { validator: tx-sender }
      {
        name: validated-name,
        description: validated-description,
        specialties: specialties,
        fee-percentage: validated-fee-percentage,
        validations-completed: u0,
        average-rating: u0,
        registered-at: block-height,
        active: true
      }
    )
    
    (ok true)
  )
)

;; Submit validation report
(define-public (submit-validation-report
                (asset-id uint)
                (report-hash (buff 32))
                (quality-score uint)
                (accuracy-score uint)
                (completeness-score uint)
                (consistency-score uint)
                (methodology (string-utf8 256))
                (issues-found (list 10 (string-utf8 128)))
                (recommendations (string-utf8 512))
                (certification-level (string-ascii 16))
                (certification-valid-until (optional uint)))
  (let
    ((asset (unwrap! (map-get? data-asset-registry { asset-id: asset-id }) error-not-found))
     (validator-data (unwrap! (map-get? data-validator-registry { validator: tx-sender }) error-unauthorized))
     (validated-asset-id (begin (try! (validate-non-zero asset-id)) asset-id))
     (validated-report-hash (begin (try! (validate-buffer-length report-hash u32)) report-hash))
     (validated-quality-score (begin (try! (validate-score quality-score)) quality-score))
     (validated-accuracy-score (begin (try! (validate-score accuracy-score)) accuracy-score))
     (validated-completeness-score (begin (try! (validate-score completeness-score)) completeness-score))
     (validated-consistency-score (begin (try! (validate-score consistency-score)) consistency-score))
     (validated-methodology (begin (try! (validate-string-length methodology u256)) methodology))
     (validated-recommendations (begin (try! (validate-string-length recommendations u512)) recommendations)))
    
    (asserts! (get active validator-data) error-inactive)
    (asserts! (is-valid-certification-level certification-level) error-invalid-params)
    (asserts! (<= (len issues-found) u10) error-invalid-params)
    
    (map-set validation-report-registry
      { asset-id: validated-asset-id, validator: tx-sender }
      {
        report-hash: validated-report-hash,
        submitted-at: block-height,
        quality-score: validated-quality-score,
        accuracy-score: validated-accuracy-score,
        completeness-score: validated-completeness-score,
        consistency-score: validated-consistency-score,
        methodology: validated-methodology,
        issues-found: issues-found,
        recommendations: validated-recommendations,
        certification-level: certification-level,
        certification-valid-until: certification-valid-until
      }
    )
    
    (map-set data-asset-registry
      { asset-id: validated-asset-id }
      (merge asset 
        {
          quality-score: (some validated-quality-score),
          verified: true
        }
      )
    )
    
    (map-set data-validator-registry
      { validator: tx-sender }
      (merge validator-data 
        { validations-completed: (+ (get validations-completed validator-data) u1) }
      )
    )
    
    (ok true)
  )
)

(define-private (is-valid-certification-level (level (string-ascii 16)))
  (or (is-eq level "basic")
      (or (is-eq level "standard")
          (is-eq level "premium")))
)

;; File a dispute for a data purchase
(define-public (file-dispute
                (purchase-id uint)
                (reason (string-utf8 512))
                (evidence-hash (buff 32)))
  (let
    ((purchase (unwrap! (map-get? purchase-registry { purchase-id: purchase-id }) error-not-found))
     (listing (unwrap! (map-get? marketplace-listing-registry { listing-id: (get listing-id purchase) }) error-not-found))
     (dispute-id (var-get next-dispute-id))
     (escrow (map-get? escrow-fund-registry { purchase-id: purchase-id }))
     (validated-purchase-id (begin (try! (validate-non-zero purchase-id)) purchase-id))
     (validated-reason (begin (try! (validate-string-length reason u512)) reason))
     (validated-evidence-hash (begin (try! (validate-buffer-length evidence-hash u32)) evidence-hash)))
    
    (asserts! (is-eq tx-sender (get buyer purchase)) error-unauthorized)
    (asserts! (is-eq (get status purchase) "active") error-invalid-params)
    
    (try! (stx-transfer? (var-get dispute-resolution-fee) tx-sender (var-get fee-recipient)))
    
    (map-set data-dispute-registry
      { dispute-id: dispute-id }
      {
        purchase-id: validated-purchase-id,
        initiator: tx-sender,
        respondent: (get seller listing),
        initiated-at: block-height,
        reason: validated-reason,
        evidence-hash: validated-evidence-hash,
        status: "open",
        resolution: none,
        resolved-at: none,
        resolver: none,
        buyer-refund-percentage: none,
        appeal-deadline: none,
        appealed: false
      }
    )
    
    (match escrow
      escrow-data (map-set escrow-fund-registry
                    { purchase-id: validated-purchase-id }
                    (merge escrow-data { disputed: true })
                  )
      true
    )
    
    (map-set purchase-registry
      { purchase-id: validated-purchase-id }
      (merge purchase { status: "disputed" })
    )
    
    (var-set next-dispute-id (+ dispute-id u1))
    
    (ok dispute-id)
  )
)

;; Resolve a dispute (simplified arbitration)
(define-public (resolve-dispute
                (dispute-id uint)
                (resolution (string-utf8 512))
                (buyer-refund-percentage uint))
  (let
    ((dispute (unwrap! (map-get? data-dispute-registry { dispute-id: dispute-id }) error-not-found))
     (purchase-id (get purchase-id dispute))
     (purchase (unwrap! (map-get? purchase-registry { purchase-id: purchase-id }) error-not-found))
     (escrow (map-get? escrow-fund-registry { purchase-id: purchase-id }))
     (validated-dispute-id (begin (try! (validate-non-zero dispute-id)) dispute-id))
     (validated-resolution (begin (try! (validate-string-length resolution u512)) resolution))
     (validated-buyer-refund-percentage (begin (try! (validate-percentage buyer-refund-percentage)) buyer-refund-percentage)))
    
    (asserts! (is-eq tx-sender contract-owner-address) error-unauthorized)
    (asserts! (is-eq (get status dispute) "open") error-invalid-params)
    
    (map-set data-dispute-registry
      { dispute-id: validated-dispute-id }
      (merge dispute 
        {
          status: "resolved",
          resolution: (some validated-resolution),
          resolved-at: (some block-height),
          resolver: (some tx-sender),
          buyer-refund-percentage: (some validated-buyer-refund-percentage),
          appeal-deadline: (some (+ block-height u1440))
        }
      )
    )
    
    (match escrow
      escrow-data (unwrap! (resolve-escrow purchase-id validated-buyer-refund-percentage) error-invalid-params)
      true
    )
    
    (map-set purchase-registry
      { purchase-id: purchase-id }
      (merge purchase 
        { status: (if (is-eq validated-buyer-refund-percentage u10000) "revoked" "active") }
      )
    )
    
    (unwrap! (update-reputation-from-dispute 
             (get initiator dispute)
             (get respondent dispute)
             validated-buyer-refund-percentage) error-invalid-params)
    
    (ok true)
  )
)

;; Release escrow funds (after deadline if no disputes)
(define-public (release-escrow (purchase-id uint))
  (let
    ((escrow (unwrap! (map-get? escrow-fund-registry { purchase-id: purchase-id }) error-not-found))
     (validated-purchase-id (begin (try! (validate-non-zero purchase-id)) purchase-id)))
    
    (asserts! (not (get released escrow)) error-invalid-params)
    (asserts! (not (get disputed escrow)) error-disputed)
    (asserts! (is-some (get release-at escrow)) error-invalid-params)
    (asserts! (>= block-height (unwrap-panic (get release-at escrow))) error-invalid-params)
    
    (try! (as-contract (stx-transfer? (get amount escrow) tx-sender (get seller escrow))))
    
    (map-set escrow-fund-registry
      { purchase-id: validated-purchase-id }
      (merge escrow { released: true })
    )
    
    (ok true)
  )
)

;; Update a data asset
(define-public (update-data-asset
                (asset-id uint)
                (title (string-utf8 128))
                (description (string-utf8 1024))
                (metadata-url (string-utf8 256))
                (content-hash (buff 64))
                (data-size-bytes uint))
  (let
    ((asset (unwrap! (map-get? data-asset-registry { asset-id: asset-id }) error-not-found))
     (validated-asset-id (begin (try! (validate-non-zero asset-id)) asset-id))
     (validated-title (begin (try! (validate-string-length title u128)) title))
     (validated-description (begin (try! (validate-string-length description u1024)) description))
     (validated-metadata-url (begin (try! (validate-string-length metadata-url u256)) metadata-url))
     (validated-content-hash (begin (try! (validate-buffer-length content-hash u64)) content-hash))
     (validated-data-size-bytes (begin (try! (validate-non-zero data-size-bytes)) data-size-bytes)))
    
    (asserts! (is-eq tx-sender (get owner asset)) error-unauthorized)
    (asserts! (get active asset) error-inactive)
    
    (map-set data-asset-registry
      { asset-id: validated-asset-id }
      (merge asset 
        {
          title: validated-title,
          description: validated-description,
          metadata-url: validated-metadata-url,
          content-hash: validated-content-hash,
          data-size-bytes: validated-data-size-bytes,
          last-updated: block-height,
          verified: false,
          quality-score: none
        }
      )
    )
    
    (ok true)
  )
)

;; Read-only functions

(define-read-only (get-data-asset (asset-id uint))
  (ok (unwrap! (map-get? data-asset-registry { asset-id: asset-id }) error-not-found))
)

(define-read-only (get-license (license-id uint))
  (ok (unwrap! (map-get? license-type-registry { license-id: license-id }) error-not-found))
)

(define-read-only (get-listing (listing-id uint))
  (ok (unwrap! (map-get? marketplace-listing-registry { listing-id: listing-id }) error-not-found))
)

(define-read-only (get-purchase (purchase-id uint))
  (ok (unwrap! (map-get? purchase-registry { purchase-id: purchase-id }) error-not-found))
)

(define-read-only (get-validation-report (asset-id uint) (validator principal))
  (ok (unwrap! (map-get? validation-report-registry { asset-id: asset-id, validator: validator }) error-not-found))
)

(define-read-only (get-reputation (user principal))
  (ok (default-to 
        {
          seller-score: u50,
          buyer-score: u50,
          data-quality-score: u50,
          disputes-initiated: u0,
          disputes-lost: u0,
          total-sales: u0,
          total-purchases: u0,
          average-data-quality: u0,
          total-reviews: u0,
          verified-identity: false
        }
        (map-get? reputation-score-registry { user: user })
      )
  )
)

(define-read-only (get-validator (validator principal))
  (ok (unwrap! (map-get? data-validator-registry { validator: validator }) error-not-found))
)

(define-read-only (get-dispute (dispute-id uint))
  (ok (unwrap! (map-get? data-dispute-registry { dispute-id: dispute-id }) error-not-found))
)

(define-read-only (get-escrow (purchase-id uint))
  (ok (unwrap! (map-get? escrow-fund-registry { purchase-id: purchase-id }) error-not-found))
)

(define-read-only (get-review (reviewer principal) (asset-id uint))
  (ok (unwrap! (map-get? review-registry { reviewer: reviewer, asset-id: asset-id }) error-not-found))
)

(define-read-only (get-access-log (purchase-id uint) (log-id uint))
  (ok (unwrap! (map-get? access-log-registry { purchase-id: purchase-id, log-id: log-id }) error-not-found))
)

(define-read-only (has-data-access (user principal) (asset-id uint))
  (ok false)
)

(define-read-only (get-platform-config)
  (ok {
    platform-fee-percentage: (var-get platform-fee-percentage),
    fee-recipient: (var-get fee-recipient),
    dispute-resolution-fee: (var-get dispute-resolution-fee),
    default-escrow-period: (var-get default-escrow-period),
    min-reputation-for-listing: (var-get min-reputation-for-listing)
  })
)

;; Admin functions

(define-public (set-platform-fee (new-fee uint))
  (let
    ((validated-new-fee (begin (try! (validate-uint-range new-fee u0 u1000)) new-fee)))
    
    (asserts! (is-eq tx-sender contract-owner-address) error-unauthorized)
    (var-set platform-fee-percentage validated-new-fee)
    (ok true)
  )
)

(define-public (set-fee-recipient (new-recipient principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner-address) error-unauthorized)
    (var-set fee-recipient new-recipient)
    (ok true)
  )
)

(define-public (set-dispute-fee (new-fee uint))
  (let
    ((validated-new-fee (begin (try! (validate-non-zero new-fee)) new-fee)))
    
    (asserts! (is-eq tx-sender contract-owner-address) error-unauthorized)
    (var-set dispute-resolution-fee validated-new-fee)
    (ok true)
  )
)

(define-public (deactivate-asset (asset-id uint))
  (let
    ((asset (unwrap! (map-get? data-asset-registry { asset-id: asset-id }) error-not-found))
     (validated-asset-id (begin (try! (validate-non-zero asset-id)) asset-id)))
    
    (asserts! (is-eq tx-sender contract-owner-address) error-unauthorized)
    
    (map-set data-asset-registry
      { asset-id: validated-asset-id }
      (merge asset { active: false })
    )
    
    (ok true)
  )
)

(define-public (deactivate-validator (validator principal))
  (let
    ((validator-data (unwrap! (map-get? data-validator-registry { validator: validator }) error-not-found)))
    
    (asserts! (is-eq tx-sender contract-owner-address) error-unauthorized)
    
    (map-set data-validator-registry
      { validator: validator }
      (merge validator-data { active: false })
    )
    
    (ok true)
  )
)