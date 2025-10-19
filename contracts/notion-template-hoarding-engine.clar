;; title: notion-template-hoarding-engine
;; version: 1.0.0
;; summary: Counts aesthetic productivity templates downloaded vs. actual tasks completed using said templates
;; description: A smart contract that humorously tracks the productivity paradox of downloading templates vs actually using them

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-USER (err u101))
(define-constant ERR-INVALID-AMOUNT (err u102))
(define-constant ERR-DIVISION-BY-ZERO (err u103))

;; Data maps to store user productivity data
(define-map user-templates
  { user-id: uint }
  {
    templates-downloaded: uint,
    tasks-completed: uint,
    last-template-download: uint,
    favorite-template-category: (string-ascii 50)
  }
)

;; Map to store template details
(define-map template-catalog
  { template-id: uint }
  {
    name: (string-ascii 100),
    category: (string-ascii 50),
    download-count: uint,
    usage-count: uint,
    aesthetic-rating: uint
  }
)

;; Counter for template IDs
(define-data-var next-template-id uint u1)

;; Counter for total users
(define-data-var total-users uint u0)

;; Global statistics
(define-data-var global-templates-downloaded uint u0)
(define-data-var global-tasks-completed uint u0)

;; Private functions
(define-private (is-valid-user (user-id uint))
  (> user-id u0)
)

(define-private (calculate-productivity-ratio (templates uint) (tasks uint))
  (if (is-eq templates u0)
    u0
    (/ (* tasks u100) templates)
  )
)

(define-private (update-global-stats (templates-delta uint) (tasks-delta uint))
  (begin
    (var-set global-templates-downloaded (+ (var-get global-templates-downloaded) templates-delta))
    (var-set global-tasks-completed (+ (var-get global-tasks-completed) tasks-delta))
    true
  )
)

;; Public functions

;; Register a new user in the system
(define-public (register-user (user-id uint) (favorite-category (string-ascii 50)))
  (begin
    (asserts! (is-valid-user user-id) ERR-INVALID-USER)
    (asserts! (is-none (map-get? user-templates { user-id: user-id })) ERR-NOT-AUTHORIZED)
    
    (map-set user-templates
      { user-id: user-id }
      {
        templates-downloaded: u0,
        tasks-completed: u0,
        last-template-download: stacks-block-height,
        favorite-template-category: favorite-category
      }
    )
    (var-set total-users (+ (var-get total-users) u1))
    (ok true)
  )
)

;; Add a new template to the catalog
(define-public (add-template (name (string-ascii 100)) (category (string-ascii 50)) (aesthetic-rating uint))
  (let (
    (template-id (var-get next-template-id))
  )
    (asserts! (<= aesthetic-rating u10) ERR-INVALID-AMOUNT)
    
    (map-set template-catalog
      { template-id: template-id }
      {
        name: name,
        category: category,
        download-count: u0,
        usage-count: u0,
        aesthetic-rating: aesthetic-rating
      }
    )
    (var-set next-template-id (+ template-id u1))
    (ok template-id)
  )
)

;; Record template download
(define-public (record-template-download (user-id uint) (template-id uint) (template-name (string-ascii 100)))
  (let (
    (user-data (unwrap! (map-get? user-templates { user-id: user-id }) ERR-INVALID-USER))
    (template-data (map-get? template-catalog { template-id: template-id }))
  )
    (asserts! (is-valid-user user-id) ERR-INVALID-USER)
    
    ;; Update user template count
    (map-set user-templates
      { user-id: user-id }
      (merge user-data {
        templates-downloaded: (+ (get templates-downloaded user-data) u1),
        last-template-download: stacks-block-height
      })
    )
    
    ;; Update template download count if exists
    (match template-data
      some-template (begin
        (map-set template-catalog
          { template-id: template-id }
          (merge some-template {
            download-count: (+ (get download-count some-template) u1)
          })
        )
        true
      )
      true
    )
    
    ;; Update global statistics
    (update-global-stats u1 u0)
    (ok true)
  )
)

;; Record task completion using a template
(define-public (record-task-completion (user-id uint) (tasks-count uint) (template-id uint))
  (let (
    (user-data (unwrap! (map-get? user-templates { user-id: user-id }) ERR-INVALID-USER))
    (template-data (map-get? template-catalog { template-id: template-id }))
  )
    (asserts! (is-valid-user user-id) ERR-INVALID-USER)
    (asserts! (> tasks-count u0) ERR-INVALID-AMOUNT)
    
    ;; Update user task count
    (map-set user-templates
      { user-id: user-id }
      (merge user-data {
        tasks-completed: (+ (get tasks-completed user-data) tasks-count)
      })
    )
    
    ;; Update template usage count if exists
    (match template-data
      some-template (begin
        (map-set template-catalog
          { template-id: template-id }
          (merge some-template {
            usage-count: (+ (get usage-count some-template) tasks-count)
          })
        )
        true
      )
      true
    )
    
    ;; Update global statistics
    (update-global-stats u0 tasks-count)
    (ok true)
  )
)

;; read only functions

;; Get user productivity ratio
(define-read-only (get-productivity-ratio (user-id uint))
  (let (
    (user-data (unwrap! (map-get? user-templates { user-id: user-id }) ERR-INVALID-USER))
  )
    (ok (calculate-productivity-ratio 
      (get templates-downloaded user-data) 
      (get tasks-completed user-data)
    ))
  )
)

;; Get user statistics
(define-read-only (get-user-stats (user-id uint))
  (map-get? user-templates { user-id: user-id })
)

;; Get template information
(define-read-only (get-template-info (template-id uint))
  (map-get? template-catalog { template-id: template-id })
)

;; Get template efficiency (usage vs downloads)
(define-read-only (get-template-efficiency (template-id uint))
  (let (
    (template-data (unwrap! (map-get? template-catalog { template-id: template-id }) ERR-INVALID-USER))
    (downloads (get download-count template-data))
    (usage (get usage-count template-data))
  )
    (ok (if (is-eq downloads u0)
      u0
      (/ (* usage u100) downloads)
    ))
  )
)

;; Get global productivity paradox ratio
(define-read-only (get-global-paradox-ratio)
  (let (
    (total-templates (var-get global-templates-downloaded))
    (total-tasks (var-get global-tasks-completed))
  )
    (if (is-eq total-templates u0)
      u0
      (/ (* total-tasks u100) total-templates)
    )
  )
)

;; Get global statistics
(define-read-only (get-global-stats)
  {
    total-users: (var-get total-users),
    total-templates-downloaded: (var-get global-templates-downloaded),
    total-tasks-completed: (var-get global-tasks-completed),
    paradox-ratio: (get-global-paradox-ratio)
  }
)

;; Check if user exists
(define-read-only (user-exists (user-id uint))
  (is-some (map-get? user-templates { user-id: user-id }))
)

