;; Title: milestone-tracker
;; Summary: Construction project management platform with automated milestone-based payments and progress tracking
;; Version: 1.0.0

;; Constants for error handling
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROJECT-NOT-FOUND (err u101))
(define-constant ERR-MILESTONE-NOT-FOUND (err u102))
(define-constant ERR-CONTRACTOR-NOT-FOUND (err u103))
(define-constant ERR-INVALID-MILESTONE-STATUS (err u104))
(define-constant ERR-MILESTONE-ALREADY-COMPLETED (err u105))
(define-constant ERR-INSUFFICIENT-FUNDS (err u106))
(define-constant ERR-PAYMENT-ALREADY-PROCESSED (err u107))
(define-constant ERR-QUALITY-INSPECTION-FAILED (err u108))
(define-constant ERR-DELIVERY-NOT-CONFIRMED (err u109))
(define-constant ERR-PROJECT-ALREADY-EXISTS (err u110))

;; Contract owner and project administrators
(define-constant CONTRACT-OWNER tx-sender)

;; Project status constants
(define-constant PROJECT-STATUS-PLANNING u1)
(define-constant PROJECT-STATUS-ACTIVE u2)
(define-constant PROJECT-STATUS-ON-HOLD u3)
(define-constant PROJECT-STATUS-COMPLETED u4)
(define-constant PROJECT-STATUS-CANCELLED u5)

;; Milestone status constants
(define-constant MILESTONE-STATUS-PENDING u1)
(define-constant MILESTONE-STATUS-IN-PROGRESS u2)
(define-constant MILESTONE-STATUS-COMPLETED u3)
(define-constant MILESTONE-STATUS-VERIFIED u4)
(define-constant MILESTONE-STATUS-PAID u5)

;; Contractor performance rating constants
(define-constant PERFORMANCE-EXCELLENT u5)
(define-constant PERFORMANCE-GOOD u4)
(define-constant PERFORMANCE-AVERAGE u3)
(define-constant PERFORMANCE-BELOW-AVERAGE u2)
(define-constant PERFORMANCE-POOR u1)

;; Data maps for construction project management
(define-map projects
  { project-id: uint }
  {
    project-name: (string-ascii 200),
    project-manager: principal,
    owner: principal,
    total-budget: uint,
    allocated-budget: uint,
    spent-budget: uint,
    start-date: uint,
    estimated-completion: uint,
    actual-completion: uint,
    status: uint,
    contractor-count: uint,
    milestone-count: uint,
    completed-milestones: uint,
    quality-score: uint,
    safety-incidents: uint,
    created-at: uint,
    last-updated: uint
  }
)

;; Project milestones with completion tracking
(define-map milestones
  { project-id: uint, milestone-id: uint }
  {
    milestone-name: (string-ascii 200),
    description: (string-ascii 500),
    assigned-contractor: principal,
    budget-allocation: uint,
    start-date: uint,
    target-completion: uint,
    actual-completion: uint,
    status: uint,
    completion-percentage: uint,
    quality-inspection-hash: (string-ascii 64),
    quality-score: uint,
    verification-documents-hash: (string-ascii 64),
    payment-released: bool,
    payment-amount: uint,
    dependencies: (list 10 uint),
    created-at: uint
  }
)

;; Contractor management and performance tracking
(define-map contractors
  { contractor-id: principal }
  {
    company-name: (string-ascii 200),
    license-number: (string-ascii 50),
    insurance-policy: (string-ascii 100),
    specialization: (string-ascii 100),
    performance-rating: uint,
    total-projects-completed: uint,
    on-time-completion-rate: uint,
    quality-score-average: uint,
    safety-record: uint,
    total-earnings: uint,
    active-projects: uint,
    last-project-completion: uint,
    is-verified: bool,
    created-at: uint
  }
)

;; Material deliveries and supply chain tracking
(define-map material-deliveries
  { delivery-id: uint }
  {
    project-id: uint,
    milestone-id: uint,
    supplier: principal,
    material-type: (string-ascii 100),
    quantity: uint,
    unit-price: uint,
    total-cost: uint,
    delivery-date: uint,
    expected-delivery: uint,
    quality-inspection-passed: bool,
    delivery-confirmed: bool,
    confirmed-by: principal,
    invoice-hash: (string-ascii 64),
    created-at: uint
  }
)

;; Payment records and financial tracking
(define-map payments
  { payment-id: uint }
  {
    project-id: uint,
    milestone-id: uint,
    recipient: principal,
    amount: uint,
    payment-type: (string-ascii 50),
    payment-date: uint,
    authorized-by: principal,
    verification-hash: (string-ascii 64),
    status: (string-ascii 20),
    created-at: uint
  }
)

;; Quality inspections and compliance tracking
(define-map quality-inspections
  { inspection-id: uint }
  {
    project-id: uint,
    milestone-id: uint,
    inspector: principal,
    inspection-date: uint,
    inspection-type: (string-ascii 100),
    passed: bool,
    score: uint,
    issues-found: uint,
    corrective-actions: (string-ascii 500),
    reinspection-required: bool,
    report-hash: (string-ascii 64),
    created-at: uint
  }
)

;; Progress reports and communication
(define-map progress-reports
  { report-id: uint }
  {
    project-id: uint,
    reporting-period: uint,
    overall-progress: uint,
    budget-utilization: uint,
    milestones-completed: uint,
    issues-count: uint,
    risk-level: uint,
    reported-by: principal,
    report-hash: (string-ascii 64),
    created-at: uint
  }
)

;; Counters for unique identifiers
(define-data-var project-counter uint u0)
(define-data-var delivery-counter uint u0)
(define-data-var payment-counter uint u0)
(define-data-var inspection-counter uint u0)
(define-data-var report-counter uint u0)

;; Platform statistics
(define-data-var total-projects-value uint u0)
(define-data-var total-payments-processed uint u0)

;; Project creation and initialization
(define-public (create-project
  (project-name (string-ascii 200))
  (total-budget uint)
  (start-date uint)
  (estimated-completion uint)
  (contractor-list (list 20 principal))
)
  (let
    (
      (project-id (+ (var-get project-counter) u1))
    )
    (begin
      (asserts! (is-none (map-get? projects { project-id: project-id })) ERR-PROJECT-ALREADY-EXISTS)
      (asserts! (> total-budget u0) ERR-INSUFFICIENT-FUNDS)
      (asserts! (> estimated-completion start-date) ERR-INVALID-MILESTONE-STATUS)
      
      ;; Create project record
      (map-set projects
        { project-id: project-id }
        {
          project-name: project-name,
          project-manager: tx-sender,
          owner: tx-sender,
          total-budget: total-budget,
          allocated-budget: u0,
          spent-budget: u0,
          start-date: start-date,
          estimated-completion: estimated-completion,
          actual-completion: u0,
          status: PROJECT-STATUS-PLANNING,
          contractor-count: (len contractor-list),
          milestone-count: u0,
          completed-milestones: u0,
          quality-score: u0,
          safety-incidents: u0,
          created-at: stacks-block-height,
          last-updated: stacks-block-height
        }
      )
      
      ;; Update platform statistics
      (var-set total-projects-value (+ (var-get total-projects-value) total-budget))
      (var-set project-counter project-id)
      
      (ok project-id)
    )
  )
)

;; Milestone creation and management
(define-public (create-milestone
  (project-id uint)
  (milestone-name (string-ascii 200))
  (description (string-ascii 500))
  (assigned-contractor principal)
  (budget-allocation uint)
  (target-completion uint)
  (dependencies (list 10 uint))
)
  (let
    (
      (project-data (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
      (milestone-id (+ (get milestone-count project-data) u1))
    )
    (begin
      ;; Verify project manager authorization
      (asserts! (is-eq tx-sender (get project-manager project-data)) ERR-NOT-AUTHORIZED)
      ;; Verify contractor exists
      (asserts! (is-some (map-get? contractors { contractor-id: assigned-contractor })) ERR-CONTRACTOR-NOT-FOUND)
      ;; Verify budget allocation
      (asserts! (<= (+ (get allocated-budget project-data) budget-allocation) (get total-budget project-data)) ERR-INSUFFICIENT-FUNDS)
      
      ;; Create milestone
      (map-set milestones
        { project-id: project-id, milestone-id: milestone-id }
        {
          milestone-name: milestone-name,
          description: description,
          assigned-contractor: assigned-contractor,
          budget-allocation: budget-allocation,
          start-date: stacks-block-height,
          target-completion: target-completion,
          actual-completion: u0,
          status: MILESTONE-STATUS-PENDING,
          completion-percentage: u0,
          quality-inspection-hash: "",
          quality-score: u0,
          verification-documents-hash: "",
          payment-released: false,
          payment-amount: u0,
          dependencies: dependencies,
          created-at: stacks-block-height
        }
      )
      
      ;; Update project milestone count and allocated budget
      (map-set projects
        { project-id: project-id }
        (merge project-data {
          milestone-count: milestone-id,
          allocated-budget: (+ (get allocated-budget project-data) budget-allocation),
          last-updated: stacks-block-height
        })
      )
      
      (ok milestone-id)
    )
  )
)

;; Milestone completion and verification
(define-public (complete-milestone
  (project-id uint)
  (milestone-id uint)
  (completion-percentage uint)
  (quality-inspection-hash (string-ascii 64))
  (verification-documents-hash (string-ascii 64))
)
  (let
    (
      (project-data (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
      (milestone-data (unwrap! (map-get? milestones { project-id: project-id, milestone-id: milestone-id }) ERR-MILESTONE-NOT-FOUND))
    )
    (begin
      ;; Verify contractor authorization
      (asserts! (is-eq tx-sender (get assigned-contractor milestone-data)) ERR-NOT-AUTHORIZED)
      ;; Verify milestone is not already completed
      (asserts! (< (get status milestone-data) MILESTONE-STATUS-COMPLETED) ERR-MILESTONE-ALREADY-COMPLETED)
      ;; Verify completion percentage is valid
      (asserts! (<= completion-percentage u100) ERR-INVALID-MILESTONE-STATUS)
      
      ;; Update milestone status
      (map-set milestones
        { project-id: project-id, milestone-id: milestone-id }
        (merge milestone-data {
          status: (if (is-eq completion-percentage u100) MILESTONE-STATUS-COMPLETED MILESTONE-STATUS-IN-PROGRESS),
          completion-percentage: completion-percentage,
          quality-inspection-hash: quality-inspection-hash,
          verification-documents-hash: verification-documents-hash,
          actual-completion: (if (is-eq completion-percentage u100) stacks-block-height u0)
        })
      )
      
      ;; Update project progress if milestone is completed
      (if (is-eq completion-percentage u100)
        (update-project-progress project-id)
        true
      )
      
      (ok true)
    )
  )
)

;; Automated milestone-based payment processing
(define-public (process-milestone-payment
  (project-id uint)
  (milestone-id uint)
  (quality-score uint)
)
  (let
    (
      (project-data (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
      (milestone-data (unwrap! (map-get? milestones { project-id: project-id, milestone-id: milestone-id }) ERR-MILESTONE-NOT-FOUND))
      (payment-id (+ (var-get payment-counter) u1))
      (payment-amount (get budget-allocation milestone-data))
    )
    (begin
      ;; Verify project manager authorization
      (asserts! (is-eq tx-sender (get project-manager project-data)) ERR-NOT-AUTHORIZED)
      ;; Verify milestone is completed and verified
      (asserts! (is-eq (get status milestone-data) MILESTONE-STATUS-COMPLETED) ERR-INVALID-MILESTONE-STATUS)
      ;; Verify payment not already processed
      (asserts! (not (get payment-released milestone-data)) ERR-PAYMENT-ALREADY-PROCESSED)
      ;; Verify quality score meets minimum standards
      (asserts! (>= quality-score u70) ERR-QUALITY-INSPECTION-FAILED)
      
      ;; Transfer payment to contractor
      (try! (stx-transfer? payment-amount tx-sender (get assigned-contractor milestone-data)))
      
      ;; Record payment
      (map-set payments
        { payment-id: payment-id }
        {
          project-id: project-id,
          milestone-id: milestone-id,
          recipient: (get assigned-contractor milestone-data),
          amount: payment-amount,
          payment-type: "milestone-completion",
          payment-date: stacks-block-height,
          authorized-by: tx-sender,
          verification-hash: (get verification-documents-hash milestone-data),
          status: "completed",
          created-at: stacks-block-height
        }
      )
      
      ;; Update milestone payment status
      (map-set milestones
        { project-id: project-id, milestone-id: milestone-id }
        (merge milestone-data {
          status: MILESTONE-STATUS-PAID,
          payment-released: true,
          payment-amount: payment-amount,
          quality-score: quality-score
        })
      )
      
      ;; Update project spent budget
      (map-set projects
        { project-id: project-id }
        (merge project-data {
          spent-budget: (+ (get spent-budget project-data) payment-amount),
          last-updated: stacks-block-height
        })
      )
      
      ;; Update platform statistics
      (var-set total-payments-processed (+ (var-get total-payments-processed) payment-amount))
      (var-set payment-counter payment-id)
      
      ;; Update contractor performance
      (update-contractor-performance (get assigned-contractor milestone-data) quality-score)
      
      (ok payment-id)
    )
  )
)

;; Contractor registration and management
(define-public (register-contractor
  (company-name (string-ascii 200))
  (license-number (string-ascii 50))
  (insurance-policy (string-ascii 100))
  (specialization (string-ascii 100))
)
  (begin
    (asserts! (is-none (map-get? contractors { contractor-id: tx-sender })) ERR-CONTRACTOR-NOT-FOUND)
    
    (ok (map-set contractors
      { contractor-id: tx-sender }
      {
        company-name: company-name,
        license-number: license-number,
        insurance-policy: insurance-policy,
        specialization: specialization,
        performance-rating: PERFORMANCE-AVERAGE,
        total-projects-completed: u0,
        on-time-completion-rate: u100,
        quality-score-average: u0,
        safety-record: u100,
        total-earnings: u0,
        active-projects: u0,
        last-project-completion: u0,
        is-verified: false,
        created-at: stacks-block-height
      }
    ))
  )
)

;; Helper functions
(define-private (update-project-progress (project-id uint))
  (match (map-get? projects { project-id: project-id })
    project-data
    (map-set projects
      { project-id: project-id }
      (merge project-data {
        completed-milestones: (+ (get completed-milestones project-data) u1),
        last-updated: stacks-block-height
      })
    )
    false
  )
)

(define-private (update-contractor-performance (contractor-id principal) (quality-score uint))
  (match (map-get? contractors { contractor-id: contractor-id })
    contractor-data
    (let
      (
        (completed-projects (+ (get total-projects-completed contractor-data) u1))
        (new-avg-quality (/ (+ (* (get quality-score-average contractor-data) (get total-projects-completed contractor-data)) quality-score) completed-projects))
      )
      (map-set contractors
        { contractor-id: contractor-id }
        (merge contractor-data {
          total-projects-completed: completed-projects,
          quality-score-average: new-avg-quality,
          total-earnings: (+ (get total-earnings contractor-data) u1),
          last-project-completion: stacks-block-height
        })
      )
    )
    false
  )
)

;; Read-only functions
(define-read-only (get-project (project-id uint))
  (map-get? projects { project-id: project-id })
)

(define-read-only (get-milestone (project-id uint) (milestone-id uint))
  (map-get? milestones { project-id: project-id, milestone-id: milestone-id })
)

(define-read-only (get-contractor (contractor-id principal))
  (map-get? contractors { contractor-id: contractor-id })
)

(define-read-only (get-payment (payment-id uint))
  (map-get? payments { payment-id: payment-id })
)

(define-read-only (get-project-progress (project-id uint))
  (match (map-get? projects { project-id: project-id })
    project-data
    (if (> (get milestone-count project-data) u0)
      (/ (* (get completed-milestones project-data) u100) (get milestone-count project-data))
      u0
    )
    u0
  )
)

(define-read-only (get-project-count)
  (var-get project-counter)
)

(define-read-only (get-total-projects-value)
  (var-get total-projects-value)
)

(define-read-only (get-total-payments-processed)
  (var-get total-payments-processed)
)
