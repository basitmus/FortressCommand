;; FortressCommand Smart Contract
;; A strategic military defense system for tactical asset protection on Stacks blockchain

;; Supreme commander
(define-constant supreme-commander tx-sender)

;; Error codes
(define-constant err-commander-only (err u400))
(define-constant err-mission-not-found (err u401))
(define-constant err-access-restricted (err u402))
(define-constant err-resources-insufficient (err u403))
(define-constant err-invalid-parameters (err u404))
(define-constant err-unit-deployed (err u405))
(define-constant err-sentry-offline (err u406))
(define-constant err-tactical-delay (err u407))
(define-constant err-invalid-sentry (err u408))

;; Tactical sentries structure
(define-map tactical-sentries
  { sentry-id: uint }
  {
    commanding-officer: principal,
    sentry-unit: principal,
    is-deployed: bool,
    deployment-time: uint,
    last-report: uint,
    clearance-level: uint
  }
)

;; Secured missions mapping
(define-map secured-missions
  { mission-id: uint }
  {
    commanding-officer: principal,
    sentry-id: uint,
    mission-class: (string-ascii 50),
    strategic-value: uint,
    operation-start: uint,
    is-classified: bool
  }
)

;; Sentry clearances
(define-map sentry-clearances
  { sentry-id: uint, clearance-type: (string-ascii 20) }
  { granted: bool, issued-at: uint }
)

;; Backup commanders
(define-map backup-commanders
  { commanding-officer: principal, commander-id: uint }
  { commander-unit: principal, commander-rank: (string-ascii 20) }
)

;; Command logs
(define-map command-logs
  { log-id: uint }
  {
    operation-type: (string-ascii 50),
    executed-by: principal,
    operation-time: uint,
    sentry-id: (optional uint),
    mission-brief: (string-ascii 200)
  }
)

;; Data variables
(define-data-var sentry-roster uint u0)
(define-data-var mission-roster uint u0)
(define-data-var log-roster uint u0)
(define-data-var fortress-locked bool false)
(define-data-var red-alert-mode bool false)
(define-data-var tactical-delay uint u144) ;; ~24 hours in blocks

;; Command treasury for operations
(define-data-var command-treasury uint u0)

;; Read-only functions

;; Get sentry details
(define-read-only (get-tactical-sentry (sentry-id uint))
  (map-get? tactical-sentries { sentry-id: sentry-id })
)

;; Get secured mission details
(define-read-only (get-secured-mission (mission-id uint))
  (map-get? secured-missions { mission-id: mission-id })
)

;; Check if sentry has specific clearance
(define-read-only (has-clearance (sentry-id uint) (clearance-type (string-ascii 20)))
  (match (map-get? sentry-clearances { sentry-id: sentry-id, clearance-type: clearance-type })
    entry (get granted entry)
    false
  )
)

;; Get fortress status
(define-read-only (get-fortress-status)
  {
    locked: (var-get fortress-locked),
    red-alert-mode: (var-get red-alert-mode),
    total-sentries: (var-get sentry-roster),
    total-missions: (var-get mission-roster),
    treasury-funds: (var-get command-treasury)
  }
)

;; Get command log
(define-read-only (get-command-log (log-id uint))
  (map-get? command-logs { log-id: log-id })
)

;; Check if address is supreme commander
(define-read-only (is-supreme-commander (address principal))
  (is-eq address supreme-commander)
)

;; Private functions

;; Record command operation
(define-private (record-command-operation 
  (operation-type (string-ascii 50)) 
  (executed-by principal) 
  (sentry-id (optional uint)) 
  (mission-brief (string-ascii 200))
)
  (let
    (
      (current-log-id (+ (var-get log-roster) u1))
    )
    (map-set command-logs
      { log-id: current-log-id }
      {
        operation-type: operation-type,
        executed-by: executed-by,
        operation-time: stacks-block-height,
        sentry-id: sentry-id,
        mission-brief: mission-brief
      }
    )
    (var-set log-roster current-log-id)
    (ok current-log-id)
  )
)

;; Validate sentry exists and is deployed
(define-private (validate-tactical-sentry (sentry-id uint))
  (match (map-get? tactical-sentries { sentry-id: sentry-id })
    sentry-data
      (if (get is-deployed sentry-data)
        (ok true)
        err-sentry-offline
      )
    err-mission-not-found
  )
)

;; Public functions

;; Deploy a new tactical sentry
(define-public (deploy-sentry (sentry-unit principal) (clearance-level uint))
  (let
    (
      (new-sentry-id (+ (var-get sentry-roster) u1))
    )
    (asserts! (not (var-get fortress-locked)) err-access-restricted)
    (asserts! (> clearance-level u0) err-invalid-parameters)
    (asserts! (<= clearance-level u5) err-invalid-parameters)
    
    (map-set tactical-sentries
      { sentry-id: new-sentry-id }
      {
        commanding-officer: tx-sender,
        sentry-unit: sentry-unit,
        is-deployed: true,
        deployment-time: stacks-block-height,
        last-report: stacks-block-height,
        clearance-level: clearance-level
      }
    )
    
    ;; Grant basic clearances
    (map-set sentry-clearances
      { sentry-id: new-sentry-id, clearance-type: "recon" }
      { granted: true, issued-at: stacks-block-height }
    )
    
    (var-set sentry-roster new-sentry-id)
    
    ;; Record the operation
    (unwrap-panic (record-command-operation 
      "sentry-deployed" 
      tx-sender 
      (some new-sentry-id) 
      "Tactical sentry deployed for duty"
    ))
    
    (ok new-sentry-id)
  )
)

;; Toggle sentry deployment status
(define-public (toggle-sentry-deployment (sentry-id uint))
  (match (map-get? tactical-sentries { sentry-id: sentry-id })
    sentry-data
      (begin
        (asserts! (is-eq tx-sender (get commanding-officer sentry-data)) err-access-restricted)
        (asserts! (not (var-get fortress-locked)) err-access-restricted)
        
        (map-set tactical-sentries
          { sentry-id: sentry-id }
          (merge sentry-data { 
            is-deployed: (not (get is-deployed sentry-data)),
            last-report: stacks-block-height
          })
        )
        
        (unwrap-panic (record-command-operation 
          "sentry-status-changed" 
          tx-sender 
          (some sentry-id) 
          "Sentry deployment status modified"
        ))
        
        (ok true)
      )
    err-mission-not-found
  )
)

;; Secure a mission
(define-public (secure-mission 
  (sentry-id uint) 
  (mission-class (string-ascii 50)) 
  (strategic-value uint)
)
  (let
    (
      (new-mission-id (+ (var-get mission-roster) u1))
    )
    (asserts! (not (var-get fortress-locked)) err-access-restricted)
    (asserts! (> strategic-value u0) err-invalid-parameters)
    (try! (validate-tactical-sentry sentry-id))
    
    (match (map-get? tactical-sentries { sentry-id: sentry-id })
      sentry-data
        (begin
          (asserts! (is-eq tx-sender (get commanding-officer sentry-data)) err-access-restricted)
          
          (map-set secured-missions
            { mission-id: new-mission-id }
            {
              commanding-officer: tx-sender,
              sentry-id: sentry-id,
              mission-class: mission-class,
              strategic-value: strategic-value,
              operation-start: stacks-block-height,
              is-classified: false
            }
          )
          
          (var-set mission-roster new-mission-id)
          
          (unwrap-panic (record-command-operation 
            "mission-secured" 
            tx-sender 
            (some sentry-id) 
            "Strategic mission secured for protection"
          ))
          
          (ok new-mission-id)
        )
      err-mission-not-found
    )
  )
)

;; Toggle mission classification status
(define-public (toggle-mission-classification (mission-id uint))
  (match (map-get? secured-missions { mission-id: mission-id })
    mission-data
      (let
        (
          (sentry-id (get sentry-id mission-data))
        )
        (match (map-get? tactical-sentries { sentry-id: sentry-id })
          sentry-data
            (begin
              (asserts! (not (var-get fortress-locked)) err-access-restricted)
              (asserts! 
                (or 
                  (is-eq tx-sender (get commanding-officer mission-data))
                  (is-eq tx-sender (get sentry-unit sentry-data))
                ) 
                err-access-restricted
              )
              
              (map-set secured-missions
                { mission-id: mission-id }
                (merge mission-data { is-classified: (not (get is-classified mission-data)) })
              )
              
              (unwrap-panic (record-command-operation 
                "mission-classification-toggled" 
                tx-sender 
                (some sentry-id) 
                "Mission classification status changed"
              ))
              
              (ok true)
            )
          err-mission-not-found
        )
      )
    err-mission-not-found
  )
)

;; Issue clearance to sentry
(define-public (issue-clearance 
  (sentry-id uint) 
  (clearance-type (string-ascii 20))
)
  (match (map-get? tactical-sentries { sentry-id: sentry-id })
    sentry-data
      (begin
        (asserts! (is-eq tx-sender (get commanding-officer sentry-data)) err-access-restricted)
        (asserts! (not (var-get fortress-locked)) err-access-restricted)
        
        (map-set sentry-clearances
          { sentry-id: sentry-id, clearance-type: clearance-type }
          { granted: true, issued-at: stacks-block-height }
        )
        
        (unwrap-panic (record-command-operation 
          "clearance-issued" 
          tx-sender 
          (some sentry-id) 
          "Security clearance issued to sentry"
        ))
        
        (ok true)
      )
    err-mission-not-found
  )
)

;; Revoke clearance from sentry
(define-public (revoke-clearance 
  (sentry-id uint) 
  (clearance-type (string-ascii 20))
)
  (match (map-get? tactical-sentries { sentry-id: sentry-id })
    sentry-data
      (begin
        (asserts! (is-eq tx-sender (get commanding-officer sentry-data)) err-access-restricted)
        (asserts! (not (var-get fortress-locked)) err-access-restricted)
        
        (map-set sentry-clearances
          { sentry-id: sentry-id, clearance-type: clearance-type }
          { granted: false, issued-at: stacks-block-height }
        )
        
        (unwrap-panic (record-command-operation 
          "clearance-revoked" 
          tx-sender 
          (some sentry-id) 
          "Security clearance revoked from sentry"
        ))
        
        (ok true)
      )
    err-mission-not-found
  )
)

;; Assign backup commander
(define-public (assign-backup-commander 
  (commander-id uint) 
  (commander-unit principal) 
  (commander-rank (string-ascii 20))
)
  (begin
    (asserts! (not (var-get fortress-locked)) err-access-restricted)
    
    (map-set backup-commanders
      { commanding-officer: tx-sender, commander-id: commander-id }
      { commander-unit: commander-unit, commander-rank: commander-rank }
    )
    
    (unwrap-panic (record-command-operation 
      "backup-commander-assigned" 
      tx-sender 
      none 
      "Backup commander assigned to unit"
    ))
    
    (ok true)
  )
)

;; Initiate red alert mode (commander only)
(define-public (initiate-red-alert)
  (begin
    (asserts! (is-eq tx-sender supreme-commander) err-commander-only)
    (var-set red-alert-mode true)
    
    (unwrap-panic (record-command-operation 
      "red-alert-initiated" 
      tx-sender 
      none 
      "Red alert mode has been initiated"
    ))
    
    (ok true)
  )
)

;; Stand down from red alert (commander only)
(define-public (stand-down-red-alert)
  (begin
    (asserts! (is-eq tx-sender supreme-commander) err-commander-only)
    (asserts! (var-get red-alert-mode) err-mission-not-found)
    (var-set red-alert-mode false)
    
    (unwrap-panic (record-command-operation 
      "red-alert-stood-down" 
      tx-sender 
      none 
      "Stand down from red alert mode"
    ))
    
    (ok true)
  )
)

;; Toggle fortress lockdown (commander only)
(define-public (toggle-fortress-lockdown)
  (begin
    (asserts! (is-eq tx-sender supreme-commander) err-commander-only)
    (var-set fortress-locked (not (var-get fortress-locked)))
    
    (unwrap-panic (record-command-operation 
      "fortress-lockdown-toggled" 
      tx-sender 
      none 
      "Fortress lockdown status changed"
    ))
    
    (ok true)
  )
)

;; Update tactical delay (commander only)
(define-public (update-tactical-delay (new-delay uint))
  (begin
    (asserts! (is-eq tx-sender supreme-commander) err-commander-only)
    (asserts! (> new-delay u0) err-invalid-parameters)
    (var-set tactical-delay new-delay)
    
    (unwrap-panic (record-command-operation 
      "tactical-delay-updated" 
      tx-sender 
      none 
      "Tactical delay period updated"
    ))
    
    (ok true)
  )
)

;; Sentry status report - confirms sentry is still operational
(define-public (sentry-status-report (sentry-id uint))
  (match (map-get? tactical-sentries { sentry-id: sentry-id })
    sentry-data
      (begin
        (asserts! (is-eq tx-sender (get sentry-unit sentry-data)) err-access-restricted)
        (asserts! (get is-deployed sentry-data) err-sentry-offline)
        
        (map-set tactical-sentries
          { sentry-id: sentry-id }
          (merge sentry-data { last-report: stacks-block-height })
        )
        
        (ok true)
      )
    err-mission-not-found
  )
)