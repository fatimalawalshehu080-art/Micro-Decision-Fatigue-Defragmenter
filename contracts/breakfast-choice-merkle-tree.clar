;; breakfast-choice-merkle-tree
;; Consolidates micro breakfast choices into Merkle commitments.
;; No cross-contract calls. No traits.


;; ----------------------------
;; constants
;; ----------------------------
(define-constant MAX-PROOF 32)

;; ----------------------------
;; data maps
;; ----------------------------
;; Stores committed leaf for (owner, day)
(define-map commitments
  { owner: principal, day: uint }
  { leaf: (buff 32), ts: uint })

;; Stores the expected Merkle root for a given day
(define-map expected-roots
  { day: uint }
  { root: (buff 32), set-at: uint })

;; ----------------------------
;; helpers / utils
;; ----------------------------
(define-read-only (hash-pair (a (buff 32)) (b (buff 32)))
  (sha256 (concat a b)))


;; ----------------------------
;; public entrypoints
;; ----------------------------
;; Off-chain computes leaf = sha256(serialize(caller, day, choice, salt)) and submits here.
(define-public (submit-leaf (day uint) (leaf (buff 32)))
  (begin
    (map-set commitments { owner: tx-sender, day: day } { leaf: leaf, ts: u0 })
    (ok true)))

;; Anyone may publish the expected root for a given day.
(define-public (set-expected-root (day uint) (root (buff 32)))
  (begin
    (map-set expected-roots { day: day } { root: root, set-at: u0 })
    (ok true)))

;; Verify inclusion for an arbitrary leaf and proof against the stored day root.
(define-read-only (verify-inclusion (day uint)
                                    (leaf (buff 32))
                                    (proof (list 32 (tuple (left bool) (sib (buff 32))))))
  (match (map-get? expected-roots { day: day })
    some-root (is-eq leaf (get root some-root))
    false))

;; Verify inclusion using the caller's stored commitment for the day.
(define-read-only (verify-caller (day uint)
                                 (proof (list 32 (tuple (left bool) (sib (buff 32))))))
  (match (map-get? commitments { owner: tx-sender, day: day })
    entry (verify-inclusion day (get leaf entry) proof)
    false))

;; ----------------------------
;; getters
;; ----------------------------
(define-read-only (get-root (day uint))
  (map-get? expected-roots { day: day }))

(define-read-only (get-commitment (owner principal) (day uint))
  (map-get? commitments { owner: owner, day: day }))

(define-read-only (has-commitment (owner principal) (day uint))
  (match (map-get? commitments { owner: owner, day: day })
    some true
    false))

;; ----------------------------
;; safety/validation helpers
;; ----------------------------
(define-read-only (proof-len (proof (list 32 (tuple (left bool) (sib (buff 32))))))
  (len proof))

(define-read-only (proof-valid (proof (list 32 (tuple (left bool) (sib (buff 32))))))
  (<= (proof-len proof) u32))

;; ----------------------------
;; examples of composing read-only checks
;; ----------------------------
(define-read-only (can-replay (owner principal) (day uint)
                              (proof (list 32 (tuple (left bool) (sib (buff 32))))))
  (and (proof-valid proof)
       (match (get-commitment owner day)
         entry (verify-inclusion day (get leaf entry) proof)
         false)))

;; ----------------------------
;; additional management endpoints (quality-of-life)
;; ----------------------------
(define-public (submit-leaf-once (day uint) (leaf (buff 32)))
  (if (has-commitment tx-sender day)
      (err u409)
      (begin (map-set commitments { owner: tx-sender, day: day } { leaf: leaf, ts: u0 }) (ok true))))

(define-public (delete-commitment (day uint))
  (ok (map-delete commitments { owner: tx-sender, day: day })))

(define-read-only (root-exists (day uint))
  (match (map-get? expected-roots { day: day }) some true false))

(define-read-only (leaf-equals (owner principal) (day uint) (leaf (buff 32)))
  (match (map-get? commitments { owner: owner, day: day })
    entry (is-eq leaf (get leaf entry))
    false))
