;; Veyra: Mystical Essence Cultivation Protocol
;; Ancient forest contract for growing mystical seeds backed by nature's essence

(define-constant forest-guardian tx-sender)
(define-constant err-guardian-only (err u400))
(define-constant err-essence-withered (err u401))
(define-constant err-seed-too-weak (err u402))
(define-constant err-grove-overflow (err u403))
(define-constant err-unknown-grove (err u404))
(define-constant err-unstable-harmony (err u405))
(define-constant err-grove-barren (err u406))
(define-constant err-forbidden-ritual (err u407))
(define-constant err-moonlight-dimmed (err u408))
(define-constant err-ritual-failed (err u409))
(define-constant err-sanctuary-sealed (err u410))
(define-constant err-invalid-offering (err u411))
(define-constant err-elder-circle-only (err u412))
(define-constant err-sage-only (err u413))
(define-constant err-storm-brewing (err u414))
(define-constant err-meditation-needed (err u415))

;; Define minimum essence harmony ratio (150%)
(define-constant min-harmony-balance u150)

;; Define seed cultivation parameters
(define-constant min-seed-growth u100000000) ;; 1 STX
(define-constant max-seed-growth u10000000000000) ;; 100,000 STX

;; Moonlight divination freshness in lunar cycles
(define-constant moonlight-divination-cycles u144) ;; ~24 hours

;; Sacred grove tribute rates (basis points - 100 = 1%)
(define-data-var seed-cultivation-offering uint u50) ;; 0.5% offering on cultivation
(define-data-var essence-harvest-offering uint u25) ;; 0.25% offering on harvest
(define-data-var blight-cleansing-cost uint u500) ;; 5% cost on blight cleansing

;; Sacred treasury tracking
(define-data-var total-sacred-offerings uint u0)

;; Druidic storm control
(define-data-var mystical-storms bool false)

;; Elder circle control
(define-map elder-circle 
  { elder: principal }
  { can-cast-rituals: bool }
)

;; Forest sage control
(define-map forest-sages
  { sage: principal }
  { can-divine-moon: bool }
)

;; Meditation periods (in lunar cycles)
(define-data-var essence-harvest-meditation uint u10) ;; ~100 minutes

;; Define sacred groves
(define-map sacred-groves
  { grove-id: (string-ascii 10) }
  { 
    is-blessed: bool,
    essence-potency: uint
  }
)

;; Define moonlight divination readings
(define-map moonlight-oracles
  { grove-id: (string-ascii 10) }
  {
    essence-power: uint,
    last-divined: uint,
    oracle-name: principal
  }
)

;; Track druid cultivations
(define-map druid-cultivations
  { druid: principal, grove-id: (string-ascii 10) }
  {
    essence-infused: uint,
    seeds-grown: uint,
    ritual-started: uint,
    last-tending: uint
  }
)

;; Keep track of grove totals
(define-map grove-totals
  { grove-id: (string-ascii 10) }
  {
    total-essence: uint,
    total-seeds: uint
  }
)

;; Sacred circle management functions

;; Initiate an elder
(define-public (initiate-elder (elder principal))
  (begin
    (asserts! (is-eq tx-sender forest-guardian) err-guardian-only)
    (map-set elder-circle
      { elder: elder }
      { can-cast-rituals: true }
    )
    (ok true)
  )
)

;; Banish an elder
(define-public (banish-elder (elder principal))
  (begin
    (asserts! (is-eq tx-sender forest-guardian) err-guardian-only)
    (map-delete elder-circle { elder: elder })
    (ok true)
  )
)

;; Bless a sage
(define-public (bless-sage (sage principal))
  (begin
    (asserts! (is-eq tx-sender forest-guardian) err-guardian-only)
    (map-set forest-sages
      { sage: sage }
      { can-divine-moon: true }
    )
    (ok true)
  )
)

;; Unbless a sage
(define-public (unbless-sage (sage principal))
  (begin
    (asserts! (is-eq tx-sender forest-guardian) err-guardian-only)
    (map-delete forest-sages { sage: sage })
    (ok true)
  )
)

;; Emergency storm ritual
(define-public (cast-storm-protection (storms-present bool))
  (begin
    (asserts! (is-authorized-elder) err-elder-circle-only)
    (var-set mystical-storms storms-present)
    (ok storms-present)
  )
)

;; Update sacred offerings
(define-public (update-sacred-offerings (new-cultivation-offering uint) (new-harvest-offering uint) (new-cleansing-cost uint))
  (begin
    (asserts! (is-authorized-elder) err-elder-circle-only)
    ;; Validate offering ranges
    (asserts! (and (<= new-cultivation-offering u500) (<= new-harvest-offering u500)) err-invalid-offering)
    (asserts! (<= new-cleansing-cost u1000) err-invalid-offering)
    
    (var-set seed-cultivation-offering new-cultivation-offering)
    (var-set essence-harvest-offering new-harvest-offering)
    (var-set blight-cleansing-cost new-cleansing-cost)
    (ok true)
  )
)

;; Update meditation requirements
(define-public (update-meditation-period (new-meditation-cycles uint))
  (begin
    (asserts! (is-authorized-elder) err-elder-circle-only)
    (var-set essence-harvest-meditation new-meditation-cycles)
    (ok true)
  )
)

;; Withdraw sacred treasury
(define-public (withdraw-sacred-treasury (beneficiary principal))
  (let
    (
      (offering-amount (var-get total-sacred-offerings))
    )
    (asserts! (is-eq tx-sender forest-guardian) err-guardian-only)
    (asserts! (> offering-amount u0) err-essence-withered)
    
    ;; Reset treasury
    (var-set total-sacred-offerings u0)
    
    ;; Transfer offerings to beneficiary
    (try! (as-contract (stx-transfer? offering-amount (as-contract tx-sender) beneficiary)))
    
    (ok offering-amount)
  )
)

;; Consecrate new sacred groves
(define-public (consecrate-grove (grove-id (string-ascii 10)) (essence-potency uint))
  (begin
    (asserts! (is-eq tx-sender forest-guardian) err-guardian-only)
    (map-set sacred-groves
      { grove-id: grove-id }
      {
        is-blessed: true,
        essence-potency: essence-potency
      }
    )
    (map-set grove-totals
      { grove-id: grove-id }
      {
        total-essence: u0,
        total-seeds: u0
      }
    )
    (ok true)
  )
)

;; Perform moonlight divination
(define-public (divine-moonlight (grove-id (string-ascii 10)) (essence-power uint))
  (let
    (
      (grove-info (unwrap! (get-grove-info grove-id) err-unknown-grove))
      (previous-divination (default-to 
                             { essence-power: u0, last-divined: u0, oracle-name: forest-guardian }
                             (map-get? moonlight-oracles { grove-id: grove-id })))
    )
    ;; Check if sage is authorized
    (asserts! (is-authorized-sage) err-sage-only)
    (asserts! (is-eq (get is-blessed grove-info) true) err-unknown-grove)
    
    ;; Record the divination
    (map-set moonlight-oracles
      { grove-id: grove-id }
      {
        essence-power: essence-power,
        last-divined: stacks-block-height,
        oracle-name: tx-sender
      }
    )
    
    (ok essence-power)
  )
)

;; Get essence power from moonlight divination
(define-read-only (get-essence-power (grove-id (string-ascii 10)))
  (let
    (
      (oracle-data (unwrap! (map-get? moonlight-oracles { grove-id: grove-id }) err-unknown-grove))
      (last-divined (get last-divined oracle-data))
      (divination-age (- stacks-block-height last-divined))
    )
    ;; Check if divination is fresh enough
    (asserts! (< divination-age moonlight-divination-cycles) err-moonlight-dimmed)
    
    (ok {
      essence-power: (get essence-power oracle-data),
      last-divined: last-divined
    })
  )
)

;; Helper to calculate sacred offering
(define-read-only (calculate-sacred-offering (amount uint) (offering-rate uint))
  (/ (* amount offering-rate) u10000)
)

;; Cultivate mystical seeds
(define-public (cultivate-mystical-seeds 
    (grove-id (string-ascii 10)) 
    (essence-amount uint) 
    (seed-amount uint))
  (let
    (
      (grove-info (unwrap! (get-grove-info grove-id) err-unknown-grove))
      (power-result (unwrap! (get-essence-power grove-id) err-unknown-grove))
      (essence-power (get essence-power power-result))
      (offering-amount (calculate-sacred-offering essence-amount (var-get seed-cultivation-offering)))
      (net-essence (- essence-amount offering-amount))
      (essence-value (* net-essence u100000000))
      (seed-value (* seed-amount essence-power))
      (harmony-balance-ratio (/ (* essence-value u100) seed-value))
      (druid-key { druid: tx-sender, grove-id: grove-id })
      (grove-key { grove-id: grove-id })
      (existing-totals (default-to { total-essence: u0, total-seeds: u0 } 
                      (map-get? grove-totals grove-key)))
      (existing-cultivation (map-get? druid-cultivations druid-key))
    )
    ;; Check if mystical storms are present
    (asserts! (not (var-get mystical-storms)) err-storm-brewing)
    
    ;; Check if seed cultivation would be valid
    (asserts! (>= seed-amount min-seed-growth) err-seed-too-weak)
    (asserts! (<= seed-amount max-seed-growth) err-grove-overflow)
    (asserts! (>= harmony-balance-ratio min-harmony-balance) err-essence-withered)
    (asserts! (is-eq (get is-blessed grove-info) true) err-unknown-grove)
    
    ;; Transfer essence from druid to sacred vault
    (try! (stx-transfer? essence-amount tx-sender (as-contract tx-sender)))
    
    ;; Update sacred offerings
    (var-set total-sacred-offerings (+ (var-get total-sacred-offerings) offering-amount))
    
    ;; Create or update cultivation
    (match existing-cultivation
      existing-cult ;; Update existing cultivation
      (map-set druid-cultivations
        druid-key
        {
          essence-infused: (+ (get essence-infused existing-cult) net-essence),
          seeds-grown: (+ (get seeds-grown existing-cult) seed-amount),
          ritual-started: (get ritual-started existing-cult),
          last-tending: stacks-block-height
        }
      )
      ;; Create new cultivation
      (map-set druid-cultivations
        druid-key
        {
          essence-infused: net-essence,
          seeds-grown: seed-amount,
          ritual-started: stacks-block-height,
          last-tending: stacks-block-height
        }
      )
    )
    
    ;; Update grove totals
    (map-set grove-totals
      grove-key
      {
        total-essence: (+ (get total-essence existing-totals) net-essence),
        total-seeds: (+ (get total-seeds existing-totals) seed-amount)
      }
    )
    
    ;; Return success
    (ok seed-amount)
  )
)

;; Infuse more essence into cultivation
(define-public (infuse-more-essence (grove-id (string-ascii 10)) (amount uint))
  (let
    (
      (druid-key { druid: tx-sender, grove-id: grove-id })
      (cultivation (unwrap! (map-get? druid-cultivations druid-key) err-grove-barren))
      (grove-key { grove-id: grove-id })
      (existing-totals (default-to { total-essence: u0, total-seeds: u0 }
                      (map-get? grove-totals grove-key)))
      (new-essence-amount (+ (get essence-infused cultivation) amount))
    )
    ;; Check if mystical storms are present
    (asserts! (not (var-get mystical-storms)) err-storm-brewing)
    
    ;; Transfer additional essence
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    
    ;; Update cultivation
    (map-set druid-cultivations
      druid-key
      {
        essence-infused: new-essence-amount,
        seeds-grown: (get seeds-grown cultivation),
        ritual-started: (get ritual-started cultivation),
        last-tending: stacks-block-height
      }
    )
    
    ;; Update grove totals
    (map-set grove-totals
      grove-key
      {
        total-essence: (+ (get total-essence existing-totals) amount),
        total-seeds: (get total-seeds existing-totals)
      }
    )
    
    (ok new-essence-amount)
  )
)

;; Harvest seeds and reclaim essence
(define-public (harvest-essence (grove-id (string-ascii 10)) (seed-amount uint))
  (let
    (
      (druid-key { druid: tx-sender, grove-id: grove-id })
      (cultivation (unwrap! (map-get? druid-cultivations druid-key) err-grove-barren))
      (grove-key { grove-id: grove-id })
      (existing-totals (default-to { total-essence: u0, total-seeds: u0 }
                       (map-get? grove-totals grove-key)))
      (cultivation-seeds (get seeds-grown cultivation))
      (cultivation-essence (get essence-infused cultivation))
      (last-tending (get last-tending cultivation))
      (cycles-since-tending (- stacks-block-height last-tending))
    )
    ;; Check if mystical storms are present
    (asserts! (not (var-get mystical-storms)) err-storm-brewing)
    
    ;; Check meditation requirement
    (asserts! (>= cycles-since-tending (var-get essence-harvest-meditation)) err-meditation-needed)
    
    ;; Check if druid has enough seeds
    (asserts! (<= seed-amount cultivation-seeds) err-essence-withered)
    
    ;; Calculate essence to return based on seed proportion
    (let
      (
        (harvest-ratio (/ (* seed-amount u100000000) cultivation-seeds))
        (essence-to-return (/ (* cultivation-essence harvest-ratio) u100000000))
        (offering-amount (calculate-sacred-offering essence-to-return (var-get essence-harvest-offering)))
        (net-essence-return (- essence-to-return offering-amount))
        (remaining-seeds (- cultivation-seeds seed-amount))
        (remaining-essence (- cultivation-essence essence-to-return))
      )
      ;; Update sacred offerings
      (var-set total-sacred-offerings (+ (var-get total-sacred-offerings) offering-amount))
      
      ;; If harvesting all seeds, end the cultivation
      (if (is-eq remaining-seeds u0)
        (begin
          (map-delete druid-cultivations druid-key)
          
          ;; Update grove totals
          (map-set grove-totals
            grove-key
            {
              total-essence: (- (get total-essence existing-totals) cultivation-essence),
              total-seeds: (- (get total-seeds existing-totals) cultivation-seeds)
            }
          )
        )
        (begin
          ;; Update cultivation with remaining amounts
          (map-set druid-cultivations
            druid-key
            {
              essence-infused: remaining-essence,
              seeds-grown: remaining-seeds,
              ritual-started: (get ritual-started cultivation),
              last-tending: stacks-block-height
            }
          )
          
          ;; Update grove totals
          (map-set grove-totals
            grove-key
            {
              total-essence: (- (get total-essence existing-totals) essence-to-return),
              total-seeds: (- (get total-seeds existing-totals) seed-amount)
            }
          )
        )
      )
      
      ;; Transfer essence back to druid
      (try! (as-contract (stx-transfer? net-essence-return (as-contract tx-sender) tx-sender)))
      
      (ok {
        seeds-harvested: seed-amount,
        essence-returned: net-essence-return,
        offering-paid: offering-amount
      })
    )
  )
)

;; Get harmony balance ratio helper function
(define-read-only (calculate-harmony-balance-ratio (essence-amount uint) (seed-amount uint) (essence-power uint))
  (let
    (
      (essence-value (* essence-amount u100000000))
      (seed-value (* seed-amount essence-power))
    )
    (/ (* essence-value u100) seed-value)
  )
)

;; Helper functions for internal authorization checks
(define-read-only (is-authorized-elder)
  (or 
    (is-eq tx-sender forest-guardian)
    (is-some (map-get? elder-circle { elder: tx-sender }))
  )
)

(define-read-only (is-authorized-sage)
  (or 
    (is-eq tx-sender forest-guardian)
    (is-some (map-get? forest-sages { sage: tx-sender }))
  )
)

;; Read-only functions for druidic interface
(define-read-only (get-cultivation (druid principal) (grove-id (string-ascii 10)))
  (map-get? druid-cultivations { druid: druid, grove-id: grove-id })
)

;; Get cultivation info for a druid
(define-read-only (get-cultivation-details (druid principal) (grove-id (string-ascii 10)))
  (let
    (
      (cultivation (unwrap! (map-get? druid-cultivations { druid: druid, grove-id: grove-id }) err-grove-barren))
    )
    (ok {
      essence-infused: (get essence-infused cultivation),
      seeds-grown: (get seeds-grown cultivation),
      ritual-started: (get ritual-started cultivation),
      last-tending: (get last-tending cultivation)
    })
  )
)

;; Public function to check harmony balance ratio
(define-public (check-harmony-balance-ratio (druid principal) (grove-id (string-ascii 10)))
  (let
    (
      (cultivation (unwrap! (map-get? druid-cultivations { druid: druid, grove-id: grove-id }) err-grove-barren))
      (power-result (unwrap! (get-essence-power grove-id) err-unknown-grove))
      (essence-power (get essence-power power-result))
    )
    (ok (calculate-harmony-balance-ratio 
          (get essence-infused cultivation) 
          (get seeds-grown cultivation) 
          essence-power))
  )
)

(define-read-only (get-grove-info (grove-id (string-ascii 10)))
  (map-get? sacred-groves { grove-id: grove-id })
)

(define-read-only (get-grove-stats (grove-id (string-ascii 10)))
  (map-get? grove-totals { grove-id: grove-id })
)

(define-read-only (get-moonlight-divination (grove-id (string-ascii 10)))
  (map-get? moonlight-oracles { grove-id: grove-id })
)

;; Sacred protocol info functions
(define-read-only (get-sacred-treasury)
  (var-get total-sacred-offerings)
)

(define-read-only (get-offering-rates)
  {
    seed-cultivation-offering: (var-get seed-cultivation-offering),
    essence-harvest-offering: (var-get essence-harvest-offering),
    blight-cleansing-cost: (var-get blight-cleansing-cost)
  }
)

(define-read-only (get-mystical-conditions)
  {
    storms-present: (var-get mystical-storms),
    min-harmony-balance: min-harmony-balance,
    essence-harvest-meditation: (var-get essence-harvest-meditation),
    moonlight-divination-cycles: moonlight-divination-cycles
  }
)