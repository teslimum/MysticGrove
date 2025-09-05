;; MysticGrove - Enchanted Trading Sanctuary
;; A magical marketplace for alchemical essence exchange

;; Constants
(define-constant grove-guardian tx-sender)
(define-constant err-guardian-only (err u400))
(define-constant err-forbidden-magic (err u401))
(define-constant err-empty-vial (err u402))
(define-constant err-depleted-essence (err u403))
(define-constant err-shrine-absent (err u404))
(define-constant err-cursed-essence (err u405))
(define-constant err-ritual-disrupted (err u406))
(define-constant err-shrine-occupied (err u407))
(define-constant err-barren-grove (err u408))
(define-constant err-excessive-tribute (err u409))
(define-constant err-dark-eclipse (err u410))

;; Data Variables
(define-data-var grove-sealed bool false)
(define-data-var ritual-tribute uint u40) ;; 0.4% tribute to the grove
(define-data-var sacred-shrines uint u0)

;; Data Maps
(define-map mystical-shrines
  { essence-alpha: principal, essence-beta: principal }
  {
    power-alpha: uint,
    power-beta: uint,
    spirit-bonds: uint,
    tribute-alpha: uint,
    tribute-beta: uint,
    blessed-at: uint
  }
)

(define-map alchemist-bonds
  { alchemist: principal, essence-alpha: principal, essence-beta: principal }
  { spirit-crystals: uint }
)

(define-map blessed-essences principal bool)

(define-map shrine-manifest
  { essence-alpha: principal, essence-beta: principal }
  bool
)

;; Private Functions
(define-private (is-grove-guardian)
  (is-eq tx-sender grove-guardian)
)

(define-private (is-eclipse-active)
  (var-get grove-sealed)
)

(define-private (harmonize-essences (essence-alpha principal) (essence-beta principal))
  (if (< (unwrap-panic (to-consensus-buff? essence-alpha)) 
         (unwrap-panic (to-consensus-buff? essence-beta)))
    { essence-alpha: essence-alpha, essence-beta: essence-beta }
    { essence-alpha: essence-beta, essence-beta: essence-alpha }
  )
)

(define-private (transmute-essence (elixir-in uint) (power-in uint) (power-out uint))
  (let (
    (tribute-adjusted-elixir (- elixir-in (/ (* elixir-in (var-get ritual-tribute)) u10000)))
    (magical-energy (* tribute-adjusted-elixir power-out))
    (spiritual-resistance (+ power-in tribute-adjusted-elixir))
  )
    (/ magical-energy spiritual-resistance)
  )
)

(define-private (weave-initial-bonds (power-alpha uint) (power-beta uint))
  (if (< power-alpha power-beta)
    power-alpha
    power-beta
  )
)

;; Public Functions

;; Grove Management
(define-public (seal-grove (sealed bool))
  (begin
    (asserts! (is-grove-guardian) err-guardian-only)
    (ok (var-set grove-sealed sealed))
  )
)

(define-public (adjust-tribute (new-tribute uint))
  (begin
    (asserts! (is-grove-guardian) err-guardian-only)
    (asserts! (<= new-tribute u900) err-excessive-tribute) ;; Max 9%
    (ok (var-set ritual-tribute new-tribute))
  )
)

(define-public (bless-essence (essence principal))
  (begin
    (asserts! (is-grove-guardian) err-guardian-only)
    (ok (map-set blessed-essences essence true))
  )
)

(define-public (curse-essence (essence principal))
  (begin
    (asserts! (is-grove-guardian) err-guardian-only)
    (ok (map-set blessed-essences essence false))
  )
)

;; Shrine Creation and Rituals
(define-public (consecrate-shrine (essence-alpha principal) (essence-beta principal) (power-alpha uint) (power-beta uint))
  (let (
    (harmonized-essences (harmonize-essences essence-alpha essence-beta))
    (shrine-location { essence-alpha: (get essence-alpha harmonized-essences), essence-beta: (get essence-beta harmonized-essences) })
    (initial-bonds (weave-initial-bonds power-alpha power-beta))
  )
    (asserts! (not (is-eclipse-active)) err-dark-eclipse)
    (asserts! (> power-alpha u0) err-empty-vial)
    (asserts! (> power-beta u0) err-empty-vial)
    (asserts! (is-none (map-get? mystical-shrines shrine-location)) err-shrine-occupied)
    
    ;; Consecrate the shrine
    (map-set mystical-shrines shrine-location {
      power-alpha: power-alpha,
      power-beta: power-beta,
      spirit-bonds: initial-bonds,
      tribute-alpha: u0,
      tribute-beta: u0,
      blessed-at: stacks-block-height
    })
    
    ;; Record shrine in manifest
    (map-set shrine-manifest shrine-location true)
    
    ;; Grant initial bonds to consecrator
    (map-set alchemist-bonds
      { alchemist: tx-sender, essence-alpha: (get essence-alpha harmonized-essences), essence-beta: (get essence-beta harmonized-essences) }
      { spirit-crystals: initial-bonds }
    )
    
    ;; Count new shrine
    (var-set sacred-shrines (+ (var-get sacred-shrines) u1))
    
    (ok initial-bonds)
  )
)

(define-public (channel-power (essence-alpha principal) (essence-beta principal) (power-alpha uint) (power-beta uint) (min-bonds uint))
  (let (
    (harmonized-essences (harmonize-essences essence-alpha essence-beta))
    (shrine-location { essence-alpha: (get essence-alpha harmonized-essences), essence-beta: (get essence-beta harmonized-essences) })
    (shrine-energy (unwrap! (map-get? mystical-shrines shrine-location) err-shrine-absent))
    (alchemist-location { alchemist: tx-sender, essence-alpha: (get essence-alpha harmonized-essences), essence-beta: (get essence-beta harmonized-essences) })
    (current-bonds (default-to u0 (get spirit-crystals (map-get? alchemist-bonds alchemist-location))))
    (bonds-from-alpha (/ (* power-alpha (get spirit-bonds shrine-energy)) (get power-alpha shrine-energy)))
    (bonds-from-beta (/ (* power-beta (get spirit-bonds shrine-energy)) (get power-beta shrine-energy)))
    (new-bonds (if (< bonds-from-alpha bonds-from-beta) bonds-from-alpha bonds-from-beta))
  )
    (asserts! (not (is-eclipse-active)) err-dark-eclipse)
    (asserts! (> power-alpha u0) err-empty-vial)
    (asserts! (> power-beta u0) err-empty-vial)
    (asserts! (>= new-bonds min-bonds) err-ritual-disrupted)
    
    ;; Enhance shrine power
    (map-set mystical-shrines shrine-location
      (merge shrine-energy {
        power-alpha: (+ (get power-alpha shrine-energy) power-alpha),
        power-beta: (+ (get power-beta shrine-energy) power-beta),
        spirit-bonds: (+ (get spirit-bonds shrine-energy) new-bonds)
      })
    )
    
    ;; Update alchemist's bonds
    (map-set alchemist-bonds alchemist-location { spirit-crystals: (+ current-bonds new-bonds) })
    
    (ok new-bonds)
  )
)

(define-public (drain-shrine (essence-alpha principal) (essence-beta principal) (bonds-to-dissolve uint) (min-power-alpha uint) (min-power-beta uint))
  (let (
    (harmonized-essences (harmonize-essences essence-alpha essence-beta))
    (shrine-location { essence-alpha: (get essence-alpha harmonized-essences), essence-beta: (get essence-beta harmonized-essences) })
    (shrine-energy (unwrap! (map-get? mystical-shrines shrine-location) err-shrine-absent))
    (alchemist-location { alchemist: tx-sender, essence-alpha: (get essence-alpha harmonized-essences), essence-beta: (get essence-beta harmonized-essences) })
    (alchemist-bond-data (unwrap! (map-get? alchemist-bonds alchemist-location) err-depleted-essence))
    (drained-power-alpha (/ (* bonds-to-dissolve (get power-alpha shrine-energy)) (get spirit-bonds shrine-energy)))
    (drained-power-beta (/ (* bonds-to-dissolve (get power-beta shrine-energy)) (get spirit-bonds shrine-energy)))
  )
    (asserts! (not (is-eclipse-active)) err-dark-eclipse)
    (asserts! (> bonds-to-dissolve u0) err-empty-vial)
    (asserts! (>= (get spirit-crystals alchemist-bond-data) bonds-to-dissolve) err-depleted-essence)
    (asserts! (>= drained-power-alpha min-power-alpha) err-ritual-disrupted)
    (asserts! (>= drained-power-beta min-power-beta) err-ritual-disrupted)
    
    ;; Drain shrine power
    (map-set mystical-shrines shrine-location
      (merge shrine-energy {
        power-alpha: (- (get power-alpha shrine-energy) drained-power-alpha),
        power-beta: (- (get power-beta shrine-energy) drained-power-beta),
        spirit-bonds: (- (get spirit-bonds shrine-energy) bonds-to-dissolve)
      })
    )
    
    ;; Update alchemist's bonds
    (map-set alchemist-bonds alchemist-location 
      { spirit-crystals: (- (get spirit-crystals alchemist-bond-data) bonds-to-dissolve) }
    )
    
    (ok { power-alpha: drained-power-alpha, power-beta: drained-power-beta })
  )
)

;; Transmutation Functions
(define-public (perfect-transmutation (essence-in principal) (essence-out principal) (elixir-in uint) (min-elixir-out uint))
  (let (
    (harmonized-essences (harmonize-essences essence-in essence-out))
    (shrine-location { essence-alpha: (get essence-alpha harmonized-essences), essence-beta: (get essence-beta harmonized-essences) })
    (shrine-energy (unwrap! (map-get? mystical-shrines shrine-location) err-shrine-absent))
    (is-essence-alpha-in (is-eq essence-in (get essence-alpha harmonized-essences)))
    (power-in (if is-essence-alpha-in (get power-alpha shrine-energy) (get power-beta shrine-energy)))
    (power-out (if is-essence-alpha-in (get power-beta shrine-energy) (get power-alpha shrine-energy)))
    (elixir-out (transmute-essence elixir-in power-in power-out))
    (tribute-amount (/ (* elixir-in (var-get ritual-tribute)) u10000))
  )
    (asserts! (not (is-eclipse-active)) err-dark-eclipse)
    (asserts! (> elixir-in u0) err-empty-vial)
    (asserts! (>= elixir-out min-elixir-out) err-ritual-disrupted)
    (asserts! (> power-out elixir-out) err-barren-grove)
    
    ;; Update shrine energy and tribute
    (map-set mystical-shrines shrine-location
      (if is-essence-alpha-in
        (merge shrine-energy {
          power-alpha: (+ (get power-alpha shrine-energy) elixir-in),
          power-beta: (- (get power-beta shrine-energy) elixir-out),
          tribute-alpha: (+ (get tribute-alpha shrine-energy) tribute-amount)
        })
        (merge shrine-energy {
          power-alpha: (- (get power-alpha shrine-energy) elixir-out),
          power-beta: (+ (get power-beta shrine-energy) elixir-in),
          tribute-beta: (+ (get tribute-beta shrine-energy) tribute-amount)
        })
      )
    )
    
    (ok elixir-out)
  )
)

(define-public (reverse-transmutation (essence-in principal) (essence-out principal) (elixir-out uint) (max-elixir-in uint))
  (let (
    (harmonized-essences (harmonize-essences essence-in essence-out))
    (shrine-location { essence-alpha: (get essence-alpha harmonized-essences), essence-beta: (get essence-beta harmonized-essences) })
    (shrine-energy (unwrap! (map-get? mystical-shrines shrine-location) err-shrine-absent))
    (is-essence-alpha-in (is-eq essence-in (get essence-alpha harmonized-essences)))
    (power-in (if is-essence-alpha-in (get power-alpha shrine-energy) (get power-beta shrine-energy)))
    (power-out (if is-essence-alpha-in (get power-beta shrine-energy) (get power-alpha shrine-energy)))
    (elixir-in-required (+ (/ (* elixir-out power-in) (- power-out elixir-out)) u1))
    (tribute-amount (/ (* elixir-in-required (var-get ritual-tribute)) u10000))
  )
    (asserts! (not (is-eclipse-active)) err-dark-eclipse)
    (asserts! (> elixir-out u0) err-empty-vial)
    (asserts! (<= elixir-in-required max-elixir-in) err-ritual-disrupted)
    (asserts! (> power-out elixir-out) err-barren-grove)
    
    ;; Update shrine energy and tribute
    (map-set mystical-shrines shrine-location
      (if is-essence-alpha-in
        (merge shrine-energy {
          power-alpha: (+ (get power-alpha shrine-energy) elixir-in-required),
          power-beta: (- (get power-beta shrine-energy) elixir-out),
          tribute-alpha: (+ (get tribute-alpha shrine-energy) tribute-amount)
        })
        (merge shrine-energy {
          power-alpha: (- (get power-alpha shrine-energy) elixir-out),
          power-beta: (+ (get power-beta shrine-energy) elixir-in-required),
          tribute-beta: (+ (get tribute-beta shrine-energy) tribute-amount)
        })
      )
    )
    
    (ok elixir-in-required)
  )
)

;; Read-only Functions
(define-read-only (divine-shrine (essence-alpha principal) (essence-beta principal))
  (let (
    (harmonized-essences (harmonize-essences essence-alpha essence-beta))
    (shrine-location { essence-alpha: (get essence-alpha harmonized-essences), essence-beta: (get essence-beta harmonized-essences) })
  )
    (map-get? mystical-shrines shrine-location)
  )
)

(define-read-only (check-alchemist-bonds (alchemist principal) (essence-alpha principal) (essence-beta principal))
  (let (
    (harmonized-essences (harmonize-essences essence-alpha essence-beta))
    (alchemist-location { alchemist: alchemist, essence-alpha: (get essence-alpha harmonized-essences), essence-beta: (get essence-beta harmonized-essences) })
  )
    (default-to u0 (get spirit-crystals (map-get? alchemist-bonds alchemist-location)))
  )
)

(define-read-only (prophecy-transmutation (essence-in principal) (essence-out principal) (elixir-in uint))
  (let (
    (harmonized-essences (harmonize-essences essence-in essence-out))
    (shrine-location { essence-alpha: (get essence-alpha harmonized-essences), essence-beta: (get essence-beta harmonized-essences) })
    (shrine-energy (map-get? mystical-shrines shrine-location))
  )
    (match shrine-energy
      shrine
      (let (
        (is-essence-alpha-in (is-eq essence-in (get essence-alpha harmonized-essences)))
        (power-in (if is-essence-alpha-in (get power-alpha shrine) (get power-beta shrine)))
        (power-out (if is-essence-alpha-in (get power-beta shrine) (get power-alpha shrine)))
      )
        (ok (transmute-essence elixir-in power-in power-out))
      )
      err-shrine-absent
    )
  )
)

(define-read-only (grove-wisdom)
  {
    guardian: grove-guardian,
    sealed: (var-get grove-sealed),
    tribute: (var-get ritual-tribute),
    sacred-shrines: (var-get sacred-shrines)
  }
)

(define-read-only (shrine-exists (essence-alpha principal) (essence-beta principal))
  (let (
    (harmonized-essences (harmonize-essences essence-alpha essence-beta))
    (shrine-location { essence-alpha: (get essence-alpha harmonized-essences), essence-beta: (get essence-beta harmonized-essences) })
  )
    (default-to false (map-get? shrine-manifest shrine-location))
  )
)

(define-read-only (is-essence-blessed (essence principal))
  (default-to false (map-get? blessed-essences essence))
)