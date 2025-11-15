
(define-constant err-not-found (err u100))
(define-constant err-unauthorized (err u101))
(define-constant err-invalid-status (err u102))

(define-data-var consultant-count uint u0)
(define-data-var project-count uint u0)
(define-data-var poc-count uint u0)
(define-data-var roadmap-count uint u0)

(define-map consultants
  { id: uint }
  {
    name: (string-ascii 128),
    principal: principal,
    expertise: (string-ascii 256),
    active: bool
  }
)

(define-map projects
  { id: uint }
  {
    consultant-id: uint,
    client-name: (string-ascii 128),
    scope: (string-ascii 256),
    status: (string-ascii 32),
    budget-usd: uint
  }
)

(define-map proofs-of-concept
  { id: uint }
  {
    project-id: uint,
    title: (string-ascii 128),
    completion-percent: uint,
    outcomes: (string-ascii 256)
  }
)

(define-map implementation-roadmaps
  { id: uint }
  {
    project-id: uint,
    phase: uint,
    description: (string-ascii 256),
    delivery-date: uint
  }
)

(define-public (register-consultant (name (string-ascii 128)) (expertise (string-ascii 256)))
  (let ((id (var-get consultant-count)))
    (map-set consultants { id: id } { name: name, principal: tx-sender, expertise: expertise, active: true })
    (var-set consultant-count (+ id u1))
    (ok id)
  )
)

(define-public (create-use-case (consultant-id uint) (client-name (string-ascii 128)) (scope (string-ascii 256)) (budget uint))
  (let ((id (var-get project-count)))
    (if (is-some (map-get? consultants { id: consultant-id }))
      (begin
        (map-set projects { id: id } { consultant-id: consultant-id, client-name: client-name, scope: scope, status: "scoped", budget-usd: budget })
        (var-set project-count (+ id u1))
        (ok id)
      )
      err-not-found
    )
  )
)

(define-public (submit-proof-of-concept (project-id uint) (title (string-ascii 128)) (percent uint) (outcomes (string-ascii 256)))
  (let ((id (var-get poc-count)))
    (if (is-some (map-get? projects { id: project-id }))
      (begin
        (map-set proofs-of-concept { id: id } { project-id: project-id, title: title, completion-percent: percent, outcomes: outcomes })
        (var-set poc-count (+ id u1))
        (ok id)
      )
      err-not-found
    )
  )
)

(define-public (publish-roadmap (project-id uint) (phase uint) (description (string-ascii 256)) (delivery-date uint))
  (let ((id (var-get roadmap-count)))
    (if (is-some (map-get? projects { id: project-id }))
      (begin
        (map-set implementation-roadmaps { id: id } { project-id: project-id, phase: phase, description: description, delivery-date: delivery-date })
        (var-set roadmap-count (+ id u1))
        (ok id)
      )
      err-not-found
    )
  )
)

(define-public (update-project-status (project-id uint) (new-status (string-ascii 32)))
  (let ((project (map-get? projects { id: project-id })))
    (if (is-some project)
      (begin
        (map-set projects { id: project-id } (merge (unwrap-panic project) { status: new-status }))
        (ok true)
      )
      err-not-found
    )
  )
)

(define-read-only (get-consultant (id uint))
  (map-get? consultants { id: id })
)

(define-read-only (get-project (id uint))
  (map-get? projects { id: id })
)

(define-read-only (get-poc (id uint))
  (map-get? proofs-of-concept { id: id })
)

(define-read-only (get-roadmap (id uint))
  (map-get? implementation-roadmaps { id: id })
)

