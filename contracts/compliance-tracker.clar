;; Medical Equipment Compliance Tracker Contract
;; Manages sanitization, safety inspections, and regulatory compliance

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u500))
(define-constant ERR-INVALID-INPUT (err u501))
(define-constant ERR-RECORD-NOT-FOUND (err u502))
(define-constant ERR-INSPECTION-OVERDUE (err u503))
(define-constant ERR-COMPLIANCE-VIOLATION (err u504))
(define-constant ERR-INCIDENT-NOT-FOUND (err u505))

;; Sanitization status constants
(define-constant SANITIZATION-PENDING u1)
(define-constant SANITIZATION-IN-PROGRESS u2)
(define-constant SANITIZATION-COMPLETED u3)
(define-constant SANITIZATION-FAILED u4)

;; Inspection status constants
(define-constant INSPECTION-SCHEDULED u1)
(define-constant INSPECTION-COMPLETED u2)
(define-constant INSPECTION-FAILED u3)
(define-constant INSPECTION-OVERDUE u4)

;; Compliance status constants
(define-constant COMPLIANCE-COMPLIANT u1)
(define-constant COMPLIANCE-NON-COMPLIANT u2)
(define-constant COMPLIANCE-UNDER-REVIEW u3)
(define-constant COMPLIANCE-SUSPENDED u4)

;; Incident severity levels
(define-constant SEVERITY-LOW u1)
(define-constant SEVERITY-MEDIUM u2)
(define-constant SEVERITY-HIGH u3)
(define-constant SEVERITY-CRITICAL u4)

;; Data Variables
(define-data-var next-sanitization-id uint u1)
(define-data-var next-inspection-id uint u1)
(define-data-var next-incident-id uint u1)

;; Data Maps
(define-map sanitization-records
  { sanitization-id: uint }
  {
    equipment-id: (string-ascii 50),
    rental-id: (string-ascii 50),
    status: uint,
    sanitization-type: (string-ascii 50),
    procedure-used: (string-ascii 200),
    performed-by: principal,
    started-at: uint,
    completed-at: uint,
    verification-method: (string-ascii 100),
    test-results: (string-ascii 300),
    next-required: uint,
    notes: (string-ascii 500),
    photo-evidence: (string-ascii 200)
  }
)

(define-map safety-inspections
  { inspection-id: uint }
  {
    equipment-id: (string-ascii 50),
    inspection-type: (string-ascii 50),
    status: uint,
    scheduled-date: uint,
    performed-date: uint,
    inspector: principal,
    checklist-items: (string-ascii 1000),
    passed-items: uint,
    failed-items: uint,
    overall-result: bool,
    next-inspection: uint,
    corrective-actions: (string-ascii 500),
    certification-number: (string-ascii 100)
  }
)

(define-map regulatory-compliance
  { equipment-id: (string-ascii 50), regulation-type: (string-ascii 50) }
  {
    regulation-name: (string-ascii 200),
    compliance-status: uint,
    last-audit: uint,
    next-audit: uint,
    auditor: (optional principal),
    compliance-certificate: (string-ascii 100),
    expiry-date: uint,
    violations: uint,
    corrective-plan: (string-ascii 500),
    notes: (string-ascii 300)
  }
)

(define-map incident-reports
  { incident-id: uint }
  {
    equipment-id: (string-ascii 50),
    rental-id: (string-ascii 50),
    reported-by: principal,
    incident-type: (string-ascii 50),
    severity: uint,
    occurred-at: uint,
    reported-at: uint,
    description: (string-ascii 1000),
    immediate-actions: (string-ascii 500),
    root-cause: (string-ascii 500),
    corrective-actions: (string-ascii 500),
    preventive-measures: (string-ascii 500),
    status: uint,
    assigned-investigator: (optional principal),
    resolved-at: uint
  }
)

(define-map sanitization-procedures
  { procedure-id: (string-ascii 50) }
  {
    name: (string-ascii 200),
    equipment-types: (string-ascii 300),
    steps: (string-ascii 1000),
    required-materials: (string-ascii 500),
    duration-minutes: uint,
    verification-method: (string-ascii 200),
    frequency-hours: uint,
    regulatory-standard: (string-ascii 100),
    created-at: uint,
    updated-at: uint
  }
)

(define-map authorized-sanitizers principal bool)
(define-map authorized-inspectors principal bool)
(define-map authorized-compliance-officers principal bool)

;; Authorization Functions
(define-private (is-authorized-sanitizer (caller principal))
  (or
    (is-eq caller CONTRACT-OWNER)
    (default-to false (map-get? authorized-sanitizers caller))
  )
)

(define-private (is-authorized-inspector (caller principal))
  (or
    (is-eq caller CONTRACT-OWNER)
    (default-to false (map-get? authorized-inspectors caller))
  )
)

(define-private (is-authorized-compliance (caller principal))
  (or
    (is-eq caller CONTRACT-OWNER)
    (default-to false (map-get? authorized-compliance-officers caller))
  )
)

(define-public (add-sanitizer (sanitizer principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-sanitizers sanitizer true))
  )
)

(define-public (add-inspector (inspector principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-inspectors inspector true))
  )
)

(define-public (add-compliance-officer (officer principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-compliance-officers officer true))
  )
)

;; Sanitization Functions
(define-public (create-sanitization-procedure
  (procedure-id (string-ascii 50))
  (name (string-ascii 200))
  (equipment-types (string-ascii 300))
  (steps (string-ascii 1000))
  (required-materials (string-ascii 500))
  (duration-minutes uint)
  (verification-method (string-ascii 200))
  (frequency-hours uint)
  (regulatory-standard (string-ascii 100))
)
  (let
    (
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (begin
      (asserts! (is-authorized-compliance tx-sender) ERR-NOT-AUTHORIZED)
      (asserts! (> (len procedure-id) u0) ERR-INVALID-INPUT)
      (asserts! (> duration-minutes u0) ERR-INVALID-INPUT)

      (ok (map-set sanitization-procedures
        { procedure-id: procedure-id }
        {
          name: name,
          equipment-types: equipment-types,
          steps: steps,
          required-materials: required-materials,
          duration-minutes: duration-minutes,
          verification-method: verification-method,
          frequency-hours: frequency-hours,
          regulatory-standard: regulatory-standard,
          created-at: current-time,
          updated-at: current-time
        }
      ))
    )
  )
)

(define-public (start-sanitization
  (equipment-id (string-ascii 50))
  (rental-id (string-ascii 50))
  (sanitization-type (string-ascii 50))
  (procedure-used (string-ascii 200))
)
  (let
    (
      (sanitization-id (var-get next-sanitization-id))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (begin
      (asserts! (is-authorized-sanitizer tx-sender) ERR-NOT-AUTHORIZED)
      (asserts! (> (len equipment-id) u0) ERR-INVALID-INPUT)

      (map-set sanitization-records
        { sanitization-id: sanitization-id }
        {
          equipment-id: equipment-id,
          rental-id: rental-id,
          status: SANITIZATION-IN-PROGRESS,
          sanitization-type: sanitization-type,
          procedure-used: procedure-used,
          performed-by: tx-sender,
          started-at: current-time,
          completed-at: u0,
          verification-method: "",
          test-results: "",
          next-required: u0,
          notes: "",
          photo-evidence: ""
        }
      )

      (var-set next-sanitization-id (+ sanitization-id u1))
      (ok sanitization-id)
    )
  )
)

(define-public (complete-sanitization
  (sanitization-id uint)
  (verification-method (string-ascii 100))
  (test-results (string-ascii 300))
  (next-required uint)
  (notes (string-ascii 500))
  (photo-evidence (string-ascii 200))
)
  (let
    (
      (record (unwrap! (map-get? sanitization-records { sanitization-id: sanitization-id }) ERR-RECORD-NOT-FOUND))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (begin
      (asserts! (is-eq tx-sender (get performed-by record)) ERR-NOT-AUTHORIZED)
      (asserts! (is-eq (get status record) SANITIZATION-IN-PROGRESS) ERR-INVALID-INPUT)

      (ok (map-set sanitization-records
        { sanitization-id: sanitization-id }
        (merge record {
          status: SANITIZATION-COMPLETED,
          completed-at: current-time,
          verification-method: verification-method,
          test-results: test-results,
          next-required: next-required,
          notes: notes,
          photo-evidence: photo-evidence
        })
      ))
    )
  )
)

;; Safety Inspection Functions
(define-public (schedule-safety-inspection
  (equipment-id (string-ascii 50))
  (inspection-type (string-ascii 50))
  (scheduled-date uint)
  (inspector principal)
)
  (let
    (
      (inspection-id (var-get next-inspection-id))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (begin
      (asserts! (is-authorized-compliance tx-sender) ERR-NOT-AUTHORIZED)
      (asserts! (> scheduled-date current-time) ERR-INVALID-INPUT)
      (asserts! (is-authorized-inspector inspector) ERR-NOT-AUTHORIZED)

      (map-set safety-inspections
        { inspection-id: inspection-id }
        {
          equipment-id: equipment-id,
          inspection-type: inspection-type,
          status: INSPECTION-SCHEDULED,
          scheduled-date: scheduled-date,
          performed-date: u0,
          inspector: inspector,
          checklist-items: "",
          passed-items: u0,
          failed-items: u0,
          overall-result: false,
          next-inspection: u0,
          corrective-actions: "",
          certification-number: ""
        }
      )

      (var-set next-inspection-id (+ inspection-id u1))
      (ok inspection-id)
    )
  )
)

(define-public (complete-safety-inspection
  (inspection-id uint)
  (checklist-items (string-ascii 1000))
  (passed-items uint)
  (failed-items uint)
  (overall-result bool)
  (next-inspection uint)
  (corrective-actions (string-ascii 500))
  (certification-number (string-ascii 100))
)
  (let
    (
      (inspection (unwrap! (map-get? safety-inspections { inspection-id: inspection-id }) ERR-RECORD-NOT-FOUND))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (begin
      (asserts! (is-eq tx-sender (get inspector inspection)) ERR-NOT-AUTHORIZED)
      (asserts! (is-eq (get status inspection) INSPECTION-SCHEDULED) ERR-INVALID-INPUT)

      (ok (map-set safety-inspections
        { inspection-id: inspection-id }
        (merge inspection {
          status: INSPECTION-COMPLETED,
          performed-date: current-time,
          checklist-items: checklist-items,
          passed-items: passed-items,
          failed-items: failed-items,
          overall-result: overall-result,
          next-inspection: next-inspection,
          corrective-actions: corrective-actions,
          certification-number: certification-number
        })
      ))
    )
  )
)

;; Regulatory Compliance Functions
(define-public (update-compliance-status
  (equipment-id (string-ascii 50))
  (regulation-type (string-ascii 50))
  (regulation-name (string-ascii 200))
  (compliance-status uint)
  (next-audit uint)
  (compliance-certificate (string-ascii 100))
  (expiry-date uint)
)
  (let
    (
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (begin
      (asserts! (is-authorized-compliance tx-sender) ERR-NOT-AUTHORIZED)
      (asserts! (> (len equipment-id) u0) ERR-INVALID-INPUT)
      (asserts! (or (is-eq compliance-status COMPLIANCE-COMPLIANT)
                    (is-eq compliance-status COMPLIANCE-NON-COMPLIANT)
                    (is-eq compliance-status COMPLIANCE-UNDER-REVIEW)
                    (is-eq compliance-status COMPLIANCE-SUSPENDED)) ERR-INVALID-INPUT)

      (ok (map-set regulatory-compliance
        { equipment-id: equipment-id, regulation-type: regulation-type }
        {
          regulation-name: regulation-name,
          compliance-status: compliance-status,
          last-audit: current-time,
          next-audit: next-audit,
          auditor: (some tx-sender),
          compliance-certificate: compliance-certificate,
          expiry-date: expiry-date,
          violations: u0,
          corrective-plan: "",
          notes: ""
        }
      ))
    )
  )
)

;; Incident Reporting Functions
(define-public (report-incident
  (equipment-id (string-ascii 50))
  (rental-id (string-ascii 50))
  (incident-type (string-ascii 50))
  (severity uint)
  (occurred-at uint)
  (description (string-ascii 1000))
  (immediate-actions (string-ascii 500))
)
  (let
    (
      (incident-id (var-get next-incident-id))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (begin
      (asserts! (> (len equipment-id) u0) ERR-INVALID-INPUT)
      (asserts! (> (len description) u0) ERR-INVALID-INPUT)
      (asserts! (and (>= severity SEVERITY-LOW) (<= severity SEVERITY-CRITICAL)) ERR-INVALID-INPUT)
      (asserts! (<= occurred-at current-time) ERR-INVALID-INPUT)

      (map-set incident-reports
        { incident-id: incident-id }
        {
          equipment-id: equipment-id,
          rental-id: rental-id,
          reported-by: tx-sender,
          incident-type: incident-type,
          severity: severity,
          occurred-at: occurred-at,
          reported-at: current-time,
          description: description,
          immediate-actions: immediate-actions,
          root-cause: "",
          corrective-actions: "",
          preventive-measures: "",
          status: u1, ;; Open
          assigned-investigator: none,
          resolved-at: u0
        }
      )

      (var-set next-incident-id (+ incident-id u1))
      (ok incident-id)
    )
  )
)

;; Read-only Functions
(define-read-only (get-sanitization-record (sanitization-id uint))
  (map-get? sanitization-records { sanitization-id: sanitization-id })
)

(define-read-only (get-safety-inspection (inspection-id uint))
  (map-get? safety-inspections { inspection-id: inspection-id })
)

(define-read-only (get-compliance-status
  (equipment-id (string-ascii 50))
  (regulation-type (string-ascii 50))
)
  (map-get? regulatory-compliance { equipment-id: equipment-id, regulation-type: regulation-type })
)

(define-read-only (get-incident-report (incident-id uint))
  (map-get? incident-reports { incident-id: incident-id })
)

(define-read-only (is-equipment-compliant (equipment-id (string-ascii 50)))
  ;; Simplified check - would need comprehensive compliance verification
  true
)

(define-read-only (get-next-sanitization-due (equipment-id (string-ascii 50)))
  ;; Would calculate based on last sanitization and frequency requirements
  u0
)
