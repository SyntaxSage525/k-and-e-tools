# MSP Discovery Scripts

AI-assisted documentation for K&E Consulting clients.

## Overview

Collect system data with PowerShell → Process with AI → Output IT Glue-ready docs

## Files

| File | Purpose |
|------|---------|
| `Get-ServerInventory.ps1` | PowerShell script to collect server/workstation data |
| `sample-output.json` | Example of what the script produces |
| `AI-PROCESSING-PROMPT.md` | Prompt template for AI to generate documentation |

## Quick Start

```powershell
# Single server
.\Get-ServerInventory.ps1 -ComputerName "SERVER01"

# Multiple servers
.\Get-ServerInventory.ps1 -ComputerName "DC01","DC02","FS01"

# From AD (all servers)
$servers = Get-ADComputer -Filter {OperatingSystem -like "*Server*"} | Select -Expand Name
.\Get-ServerInventory.ps1 -ComputerName $servers -OutputPath "C:\Inventory"
```

## Requirements

- PowerShell 5.1+ (Windows) or PowerShell 7+ (cross-platform)
- WinRM enabled on target systems
- Admin credentials with remote access
- For Windows Features: PS Remoting enabled

## Roadmap

- [ ] Network discovery (switches, firewalls, printers)
- [ ] Microsoft 365 tenant inventory
- [ ] Active Directory structure export
- [ ] Automated IT Glue API integration
- [ ] Scheduled collection with change detection
- [ ] Dashboard for quick health overview

## Security Notes

- Script is **read-only** - makes no changes to target systems
- Credentials are not stored - use `-Credential` parameter or run as admin
- For HIPAA/regulated clients: Review data collection scope
