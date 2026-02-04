# Decisions Log — Server Inventory

## 2026-02-04: Initial Creation

**Context:** 
Bill identified a pain point at K&E Consulting: initial client discovery and keeping documentation up to date in IT Glue. Manual documentation is slow and gets stale.

**Decision:** 
Build PowerShell scripts that collect system data → output JSON → process with AI → generate IT Glue-ready documentation.

**Why PowerShell + JSON:**
- PowerShell is native to Windows environments (primary client base)
- JSON is structured, AI-friendly, easy to diff for change detection
- WMI/CIM queries work locally and remotely
- No additional dependencies to install on client systems

**Alternatives Considered:**
- Python: More portable but requires installation on Windows clients
- Direct IT Glue API: More complex starting point, adds API dependency
- Commercial RMM tools: Already have Datto, but this gives more flexibility

**What This Enables:**
- Automated initial discovery when onboarding clients
- Scheduled re-collection to detect drift
- AI-generated documentation in consistent format
- Foundation for network device discovery, M365, AD structure

**Future Kevin:**
This is the starting point. The pattern (collect → JSON → AI → docs) should extend to:
- Network switches/firewalls (SNMP, vendor APIs)
- Microsoft 365 tenant (Graph API)
- Active Directory structure (AD PowerShell)
- Backup status (Datto/Veeam APIs)

The goal: Walk into any client, run discovery, get comprehensive documentation in hours not days.
