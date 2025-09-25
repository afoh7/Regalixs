;; Regalix - Fantasy Kingdom Inheritance Smart Contract
;; Build your digital dynasty on the Stacks blockchain
;; Allows nobles to create and manage royal inheritance with automated succession

;; Error codes
(define-constant ERR-NOT-NOBLE (err u100))
(define-constant ERR-KINGDOM-EXISTS (err u101))
(define-constant ERR-KINGDOM-NOT-FOUND (err u102))
(define-constant ERR-INVALID-HEIR (err u103))
(define-constant ERR-SUCCESSION-COMPLETE (err u104))
(define-constant ERR-INSUFFICIENT-TREASURY (err u105))
(define-constant ERR-INVALID-REIGN-PERIOD (err u106))
(define-constant ERR-NO-INHERITANCE (err u107))
(define-constant ERR-INVALID-REGENT (err u108))
(define-constant ERR-INVALID-TREASURE-TYPE (err u109))
(define-constant ERR-INVALID-ROYAL-DECREE (err u110))
(define-constant ERR-INVALID-PORTION-SIZE (err u111))

;; Constants for validation
(define-constant VALID-TREASURE-TYPES (list 
    "GOLD"
    "SILVER"
    "JEWELS"
    "MAGICAL-ARTIFACT"
    "ROYAL-LANDS"
    "ANCIENT-RELIC"
))

(define-constant MAX-PORTION-SIZE u100)
(define-constant MIN-PORTION-SIZE u1)
(define-constant MAX-REIGN-DURATION u31536000) ;; 365 days in seconds
(define-constant MIN-REIGN-DURATION u2592000) ;; 30 days in seconds

;; Regalix Data Maps
(define-map royal-kingdoms
    principal
    {
        ruling: bool,
        regent: principal,
        last-decree: uint,
        succession-completed: bool,
        total-portions: uint
    }
)

(define-map royal-heirs
    { kingdom-ruler: principal, heir: principal }
    {
        inheritance-portion: uint,
        treasure-type: (string-ascii 14),
        royal-decree: (optional (string-utf8 256))
    }
)

(define-map noble-presence
    principal
    {
        last-royal-appearance: uint,
        reign-duration: uint
    }
)

;; Regalix data variables
(define-data-var grand-chancellor principal tx-sender)
(define-data-var minimum-reign-duration uint MIN-REIGN-DURATION)
(define-data-var maximum-reign-duration uint MAX-REIGN-DURATION)

;; Private validation functions
(define-private (validate-royal-decree (decree (optional (string-utf8 256))))
    (match decree
        royal-text (and 
            (is-some decree)
            (< (len royal-text) u256)
            (> (len royal-text) u0)
            (not (is-eq royal-text u""))
        )
        true
    )
)

(define-private (validate-treasure-type (treasure (string-ascii 14)))
    (and
        (not (is-eq treasure ""))
        (is-some (index-of VALID-TREASURE-TYPES treasure))
    )
)

(define-private (validate-portion-size (portion uint))
    (and 
        (>= portion MIN-PORTION-SIZE)
        (<= portion MAX-PORTION-SIZE)
    )
)

(define-private (validate-reign-duration (duration uint))
    (and 
        (>= duration MIN-REIGN-DURATION)
        (<= duration MAX-REIGN-DURATION)
        (> duration u0)
    )
)

(define-private (purify-decree (input (string-utf8 256)))
    (let 
        (
            (default-decree u"INVALID")
        )
        (if (> (len input) u0)
            input
            default-decree
        )
    )
)

(define-private (purify-reign-duration (duration uint))
    (if (and (>= duration MIN-REIGN-DURATION) (<= duration MAX-REIGN-DURATION))
        duration
        MIN-REIGN-DURATION
    )
)

(define-private (purify-portion (portion uint))
    (if (and (>= portion MIN-PORTION-SIZE) (<= portion MAX-PORTION-SIZE))
        portion
        MIN-PORTION-SIZE
    )
)

;; Regalix Public Functions

;; Establish a new kingdom in the Regalix realm
(define-public (establish-kingdom (regent principal))
    (let
        (
            (noble tx-sender)
        )
        (asserts! (not (is-eq regent noble)) ERR-INVALID-REGENT)
        (asserts! (is-none (map-get? royal-kingdoms noble)) ERR-KINGDOM-EXISTS)
        (ok (map-set royal-kingdoms
            noble
            {
                ruling: true,
                regent: regent,
                last-decree: block-height,
                succession-completed: false,
                total-portions: u0
            }
        ))
    )
)

;; Designate royal heir with improved input validation
(define-public (designate-heir (heir principal) (portion uint) (treasure (string-ascii 14)) (decree (optional (string-utf8 256))))
    (let
        (
            (noble tx-sender)
            (kingdom-data (unwrap! (map-get? royal-kingdoms noble) ERR-KINGDOM-NOT-FOUND))
            (current-heir-data (map-get? royal-heirs { kingdom-ruler: noble, heir: heir }))
            (current-portion (default-to u0 (get inheritance-portion current-heir-data)))
            (purified-portion (purify-portion portion))
            (is-valid-portion (validate-portion-size purified-portion))
        )
        (asserts! (not (is-eq heir noble)) ERR-INVALID-HEIR)
        (asserts! (not (get succession-completed kingdom-data)) ERR-SUCCESSION-COMPLETE)
        (asserts! is-valid-portion ERR-NO-INHERITANCE)
        (asserts! (validate-treasure-type treasure) ERR-INVALID-TREASURE-TYPE)
        (asserts! (validate-royal-decree decree) ERR-INVALID-ROYAL-DECREE)
        (asserts! (<= (- (+ (get total-portions kingdom-data) purified-portion) current-portion) MAX-PORTION-SIZE) ERR-INVALID-PORTION-SIZE)
        
        ;; Update total portions in kingdom
        (map-set royal-kingdoms
            noble
            (merge kingdom-data { 
                total-portions: (- (+ (get total-portions kingdom-data) purified-portion) current-portion), 
                last-decree: block-height
            })
        )
        
        ;; Set heir data
        (ok (map-set royal-heirs
            { kingdom-ruler: noble, heir: heir }
            {
                inheritance-portion: purified-portion,
                treasure-type: treasure,
                royal-decree: decree
            }
        ))
    )
)

;; Royal appearance with improved period validation
(define-public (royal-appearance (optional-duration (optional uint)))
    (let
        (
            (noble tx-sender)
            (current-time block-height)
            (raw-duration (match optional-duration
                duration duration
                (var-get minimum-reign-duration)
            ))
            (purified-duration (purify-reign-duration raw-duration))
        )
        (asserts! (validate-reign-duration purified-duration) ERR-INVALID-REIGN-PERIOD)
        
        (ok (map-set noble-presence
            noble
            {
                last-royal-appearance: current-time,
                reign-duration: purified-duration
            }
        ))
    )
)

;; Execute royal succession in Regalix
(define-public (execute-succession (kingdom-ruler principal))
    (let
        (
            (regent tx-sender)
            (kingdom-data (unwrap! (map-get? royal-kingdoms kingdom-ruler) ERR-KINGDOM-NOT-FOUND))
            (presence-data (unwrap! (map-get? noble-presence kingdom-ruler) ERR-KINGDOM-NOT-FOUND))
        )
        (asserts! (is-eq regent (get regent kingdom-data)) ERR-NOT-NOBLE)
        (asserts! (get ruling kingdom-data) ERR-NOT-NOBLE)
        (asserts! (not (get succession-completed kingdom-data)) ERR-SUCCESSION-COMPLETE)
        (asserts! (> block-height (+ (get last-royal-appearance presence-data) (get reign-duration presence-data))) ERR-NOT-NOBLE)
        (asserts! (> (get total-portions kingdom-data) u0) ERR-INVALID-HEIR)
        
        (ok (map-set royal-kingdoms
            kingdom-ruler
            (merge kingdom-data { 
                succession-completed: true,
                ruling: false,
                last-decree: block-height
            })
        ))
    )
)

;; Abdicate throne in the Regalix realm
(define-public (abdicate-throne)
    (let
        (
            (noble tx-sender)
            (kingdom-data (unwrap! (map-get? royal-kingdoms noble) ERR-KINGDOM-NOT-FOUND))
        )
        (asserts! (not (get succession-completed kingdom-data)) ERR-SUCCESSION-COMPLETE)
        (ok (map-set royal-kingdoms
            noble
            (merge kingdom-data { 
                ruling: false,
                last-decree: block-height
            })
        ))
    )
)

;; Change regent in your Regalix kingdom
(define-public (change-regent (new-regent principal))
    (let
        (
            (noble tx-sender)
            (kingdom-data (unwrap! (map-get? royal-kingdoms noble) ERR-KINGDOM-NOT-FOUND))
        )
        (asserts! (not (is-eq new-regent noble)) ERR-INVALID-REGENT)
        (asserts! (not (get succession-completed kingdom-data)) ERR-SUCCESSION-COMPLETE)
        (ok (map-set royal-kingdoms
            noble
            (merge kingdom-data { 
                regent: new-regent,
                last-decree: block-height
            })
        ))
    )
)

;; Regalix Read-only functions

;; Get kingdom details
(define-read-only (get-kingdom (ruler principal))
    (map-get? royal-kingdoms ruler)
)

;; Get heir details
(define-read-only (get-heir (kingdom-ruler principal) (heir principal))
    (map-get? royal-heirs { kingdom-ruler: kingdom-ruler, heir: heir })
)

;; Check if kingdom is actively ruling in Regalix
(define-read-only (is-kingdom-ruling (ruler principal))
    (match (map-get? royal-kingdoms ruler)
        kingdom-data (and (get ruling kingdom-data) (not (get succession-completed kingdom-data)))
        false
    )
)

;; Get noble presence status
(define-read-only (get-noble-presence (ruler principal))
    (map-get? noble-presence ruler)
)

;; Get valid treasure types supported by Regalix
(define-read-only (get-valid-treasure-types)
    VALID-TREASURE-TYPES
)

;; Calculate time since last royal appearance
(define-private (time-since-last-appearance (ruler principal))
    (match (map-get? noble-presence ruler)
        presence-data (- block-height (get last-royal-appearance presence-data))
        u0
    )
)

;; Get Regalix contract version
(define-read-only (get-contract-info)
    {
        name: "Regalix",
        version: "1.0.0",
        description: "Fantasy Kingdom Inheritance Smart Contract"
    }
)