;; outfit-selection-gossip
;; Weighted signaling on outfit options with a simple current-winner view.
;; No cross-contract calls. No traits.

;; ----------------------------
;; storage
;; ----------------------------
(define-data-var next-id uint u1)
(define-data-var option-ids (list 1000 uint) (list))

(define-map options { id: uint } { name: (string-ascii 64) })
(define-map totals { id: uint } { total: uint })
(define-map weights { voter: principal, id: uint } { weight: uint })

;; ----------------------------
;; public entrypoints
;; ----------------------------
(define-public (propose (name (string-ascii 64)))
  (let ((id (var-get next-id)))
    (let ((new-ids (unwrap! (as-max-len? (append (var-get option-ids) id) u1000) (err u413))))
      (begin
        (map-set options { id: id } { name: name })
        (map-set totals { id: id } { total: u0 })
        (var-set option-ids new-ids)
        (var-set next-id (+ id u1))
        (ok id)))))

(define-public (vote (id uint) (weight uint))
  (match (map-get? options { id: id })
    opt
      (let (
            (prev (match (map-get? weights { voter: tx-sender, id: id }) w (get weight w) u0))
            (tot  (match (map-get? totals  { id: id }) t (get total t) u0))
          )
        (begin
          (map-set weights { voter: tx-sender, id: id } { weight: weight })
          (map-set totals  { id: id } { total: (+ (- tot prev) weight) })
          (ok (+ (- tot prev) weight))))
    (err u404)))

;; ----------------------------
;; read-only views
;; ----------------------------
(define-read-only (get-option (id uint))
  (map-get? options { id: id }))

(define-read-only (get-total (id uint))
  (map-get? totals { id: id }))

(define-read-only (get-weight (who principal) (id uint))
  (map-get? weights { voter: who, id: id }))

(define-read-only (list-options)
  (var-get option-ids))

;; reducer for fold: carries the current best tuple
(define-read-only (reduce-best (oid uint) (best (tuple (id uint) (total uint) (exists bool))))
  (let ((t (match (map-get? totals { id: oid }) tt (get total tt) u0))
        (seen (get exists best))
        (best-total (get total best)))
    (if (or (not seen) (> t best-total))
        { id: oid, total: t, exists: true }
        best)))

(define-read-only (current-winner)
  (let ((ids (var-get option-ids)))
    (fold reduce-best ids { id: u0, total: u0, exists: false })))

;; Convenience view to return only the id
(define-read-only (current-winner-id)
  (let ((w (current-winner)))
    (if (get exists w) (some (get id w)) none)))

;; Convenience view to return only the total
(define-read-only (current-winner-total)
  (let ((w (current-winner)))
    (if (get exists w) (some (get total w)) none)))
