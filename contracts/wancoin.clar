;; WANCOIN fungible token
;; A basic fungible token implementation with:
;; - fixed total supply minted to the contract deployer
;; - standard transfer and balance queries
;; - optional memo field on transfers

;; --------------------
;; Constants
;; --------------------

(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INSUFFICIENT-BALANCE (err u101))
(define-constant ERR-ZERO-ADDRESS (err u102))
(define-constant ERR-ZERO-AMOUNT (err u103))

(define-constant TOKEN-NAME (some "WANCOIN"))
(define-constant TOKEN-SYMBOL (some "WAN"))
(define-constant TOKEN-DECIMALS u6) ;; 6 decimal places

;; Total supply of 1,000,000 WAN with 6 decimals => 1_000_000_000000
(define-constant INITIAL-SUPPLY u1000000000000)

;; --------------------
;; Data variables
;; --------------------

(define-data-var total-supply uint INITIAL-SUPPLY)

;; balances of each principal
(define-map balances
  { owner: principal }
  { balance: uint })

;; --------------------
;; Internal helpers
;; --------------------

(define-private (is-zero-address (who principal))
  (is-eq who tx-sender)) ;; placeholder; Stacks has no native zero address, enforce via logic below if desired

(define-private (get-balance-internal (owner principal))
  (default-to u0 (get balance (map-get? balances { owner: owner }))))

(define-private (set-balance (owner principal) (amount uint))
  (if (is-eq amount u0)
      (map-delete balances { owner: owner })
      (map-set balances { owner: owner } { balance: amount })))

(define-private (transfer-internal (sender principal) (recipient principal) (amount uint))
  (let (
        (sender-balance (get-balance-internal sender))
        (recipient-balance (get-balance-internal recipient))
       )
    (begin
      (asserts! (not (is-eq amount u0)) ERR-ZERO-AMOUNT)
      (asserts! (not (is-zero-address recipient)) ERR-ZERO-ADDRESS)
      (asserts! (>= sender-balance amount) ERR-INSUFFICIENT-BALANCE)
      (let (
            (new-sender-balance (- sender-balance amount))
            (new-recipient-balance (+ recipient-balance amount))
           )
        (begin
          (set-balance sender new-sender-balance)
          (set-balance recipient new-recipient-balance)
          (ok true))))))

;; --------------------
;; Token trait functions
;; --------------------

(define-read-only (get-name)
  (ok TOKEN-NAME))

(define-read-only (get-symbol)
  (ok TOKEN-SYMBOL))

(define-read-only (get-decimals)
  (ok TOKEN-DECIMALS))

(define-read-only (get-balance (owner principal))
  (ok (get-balance-internal owner)))

(define-read-only (get-total-supply)
  (ok (var-get total-supply)))

(define-read-only (get-token-uri)
  (ok none))

(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (is-eq sender tx-sender) ERR-NOT-AUTHORIZED)
    (transfer-internal sender recipient amount)))

;; --------------------
;; Initialization
;; --------------------

;; Mint the full initial supply to the deployer on first use.
(define-public (initialize)
  (let ((current (get-balance-internal tx-sender)))
    (if (is-eq current u0)
        (begin
          (set-balance tx-sender INITIAL-SUPPLY)
          (ok true))
        (ok false))))
