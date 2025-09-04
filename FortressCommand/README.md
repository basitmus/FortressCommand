# FortressCommand Smart Contract

A strategic military defense system for tactical asset protection on the Stacks blockchain. This smart contract implements a comprehensive command and control system with hierarchical access, mission management, and operational logging.

## 🏛️ Architecture Overview

FortressCommand operates as a military-themed organizational system where:
- **Supreme Commander** has ultimate authority over fortress operations
- **Commanding Officers** manage tactical sentries and missions
- **Sentries** are deployed units with specific clearance levels
- **Missions** are secured operations assigned to sentries

## 📋 Core Components

### Command Structure
- **Supreme Commander**: The contract deployer with ultimate authority
- **Commanding Officers**: Principals who deploy and manage sentries
- **Backup Commanders**: Secondary command structure for redundancy
- **Sentry Units**: Operational entities assigned to commanding officers

### Security Features
- Multi-level clearance system (levels 1-5)
- Fortress lockdown capabilities
- Red alert mode for emergency operations
- Tactical delay mechanisms
- Comprehensive operational logging

## 🚀 Key Functions

### Sentry Management

#### Deploy Sentry
```clarity
(deploy-sentry (sentry-unit principal) (clearance-level uint))
```
- Deploys a new tactical sentry with specified clearance level
- Only available when fortress is not locked
- Automatically grants basic "recon" clearance
- Records deployment in command logs

#### Toggle Sentry Deployment
```clarity
(toggle-sentry-deployment (sentry-id uint))
```
- Activates or deactivates a sentry
- Only the commanding officer can modify their sentry's status
- Updates last report timestamp

#### Sentry Status Report
```clarity
(sentry-status-report (sentry-id uint))
```
- Allows sentry units to confirm operational status
- Updates last report timestamp
- Must be called by the assigned sentry unit

### Mission Operations

#### Secure Mission
```clarity
(secure-mission (sentry-id uint) (mission-class string) (strategic-value uint))
```
- Assigns a secured mission to a deployed sentry
- Requires sentry to be online and operational
- Only commanding officer of the sentry can create missions

#### Toggle Mission Classification
```clarity
(toggle-mission-classification (mission-id uint))
```
- Changes classification status of existing missions
- Can be called by mission commanding officer or assigned sentry unit
- Useful for operational security management

### Clearance System

#### Issue Clearance
```clarity
(issue-clearance (sentry-id uint) (clearance-type string))
```
- Grants specific clearance types to sentries
- Examples: "recon", "tactical", "classified", "top-secret"
- Only commanding officer can issue clearances

#### Revoke Clearance
```clarity
(revoke-clearance (sentry-id uint) (clearance-type string))
```
- Removes specific clearance from sentries
- Maintains security by allowing clearance downgrades

### Command Operations (Supreme Commander Only)

#### Red Alert Mode
```clarity
(initiate-red-alert)
(stand-down-red-alert)
```
- Emergency operational mode
- Affects fortress-wide operations
- Only supreme commander authority

#### Fortress Lockdown
```clarity
(toggle-fortress-lockdown)
```
- Prevents new deployments and modifications
- Emergency security measure
- Maintains existing operations while preventing changes

#### Tactical Delay
```clarity
(update-tactical-delay (new-delay uint))
```
- Adjusts operational timing parameters
- Default: 144 blocks (~24 hours)
- Strategic timing control

### Backup Command Structure

#### Assign Backup Commander
```clarity
(assign-backup-commander (commander-id uint) (commander-unit principal) (commander-rank string))
```
- Establishes redundant command structure
- Assigns ranks and units to backup commanders
- Ensures operational continuity

## 📊 Data Structures

### Tactical Sentries
```clarity
{
  commanding-officer: principal,
  sentry-unit: principal,
  is-deployed: bool,
  deployment-time: uint,
  last-report: uint,
  clearance-level: uint
}
```

### Secured Missions
```clarity
{
  commanding-officer: principal,
  sentry-id: uint,
  mission-class: string,
  strategic-value: uint,
  operation-start: uint,
  is-classified: bool
}
```

### Sentry Clearances
```clarity
{
  granted: bool,
  issued-at: uint
}
```

### Command Logs
```clarity
{
  operation-type: string,
  executed-by: principal,
  operation-time: uint,
  sentry-id: optional uint,
  mission-brief: string
}
```

## 🔍 Read-Only Functions

### Query Functions
- `get-tactical-sentry(sentry-id)` - Retrieve sentry details
- `get-secured-mission(mission-id)` - Get mission information
- `has-clearance(sentry-id, clearance-type)` - Check clearance status
- `get-fortress-status()` - Overall system status
- `get-command-log(log-id)` - Retrieve operation logs
- `is-supreme-commander(address)` - Verify supreme commander status

### System Status
```clarity
{
  locked: bool,
  red-alert-mode: bool,
  total-sentries: uint,
  total-missions: uint,
  treasury-funds: uint
}
```

## ⚠️ Error Codes

- `u400` - Commander only operation
- `u401` - Mission/Sentry not found
- `u402` - Access restricted
- `u403` - Insufficient resources
- `u404` - Invalid parameters
- `u405` - Unit already deployed
- `u406` - Sentry offline
- `u407` - Tactical delay in effect
- `u408` - Invalid sentry

## 🛡️ Security Features

### Access Control
- Role-based permissions (Supreme Commander, Commanding Officers, Sentries)
- Multi-level clearance system
- Fortress lockdown capability
- Emergency red alert mode

### Operational Security
- Comprehensive audit logging
- Mission classification controls
- Sentry status monitoring
- Tactical delay mechanisms

### Data Integrity
- Validation of sentry deployment status
- Parameter validation for all operations
- Consistent state management
- Immutable operation records

## 📈 Usage Examples

### Basic Deployment Flow
1. Deploy sentry: `(deploy-sentry 'ST123... u3)`
2. Issue clearances: `(issue-clearance u1 "tactical")`
3. Secure mission: `(secure-mission u1 "perimeter-defense" u100)`
4. Monitor status: `(sentry-status-report u1)`

### Emergency Procedures
1. Red alert: `(initiate-red-alert)` (Supreme Commander only)
2. Lockdown: `(toggle-fortress-lockdown)` (Supreme Commander only)
3. Stand down: `(stand-down-red-alert)` (Supreme Commander only)

## 🔧 Contract Variables

- `sentry-roster` - Total number of deployed sentries
- `mission-roster` - Total number of secured missions
- `log-roster` - Total number of command log entries
- `fortress-locked` - Lockdown status
- `red-alert-mode` - Emergency status
- `tactical-delay` - Operational timing parameter (default: 144 blocks)
- `command-treasury` - Available operational funds

## 📝 Best Practices

### For Commanding Officers
- Regularly update sentry status reports
- Maintain appropriate clearance levels
- Monitor mission classifications
- Use descriptive mission classes and briefs

### For Sentry Units
- Submit status reports regularly
- Maintain operational readiness
- Follow clearance protocols
- Report to commanding officers

### For Supreme Commander
- Use emergency powers judiciously
- Monitor overall fortress status
- Maintain tactical delay parameters
- Review command logs regularly

## 🚀 Deployment Instructions

1. Deploy contract to Stacks blockchain
2. Supreme commander is automatically set to deployer address
3. Begin deploying tactical sentries
4. Establish mission parameters
5. Configure backup command structure

## 📞 Support & Documentation

This contract provides a robust framework for tactical asset protection with comprehensive logging and security features. All operations are recorded in the command logs for audit purposes.

For technical support or questions about implementation, refer to the contract's read-only functions for system status and operational data.

---

**Security Notice**: This contract implements military-themed organizational structures for asset protection. Ensure proper understanding of access controls and operational procedures before deployment in production environments.