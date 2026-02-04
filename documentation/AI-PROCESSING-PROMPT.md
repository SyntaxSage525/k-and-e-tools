# AI Processing Prompt for Server Inventory

Use this prompt template to convert JSON inventory output into IT Glue documentation.

---

## Prompt Template

```
You are an MSP documentation specialist. Convert the following server inventory JSON into IT Glue-ready documentation.

Generate:
1. **Configuration Summary** - One-paragraph overview suitable for IT Glue asset description
2. **Technical Specifications** - Formatted table of hardware/OS details
3. **Network Configuration** - IP addressing, DNS, gateway info
4. **Installed Roles & Services** - What this server does
5. **Storage Summary** - Drives with capacity alerts if < 20% free
6. **Security Notes** - Local admin review, any concerns
7. **Maintenance Recommendations** - Based on last boot, disk space, etc.

Format output as Markdown that can be pasted into IT Glue.

JSON Input:
[PASTE JSON HERE]
```

---

## Example Output (from sample-output.json)

### Configuration Summary

**YOURCOMPANY-DC01** is a physical Dell PowerEdge R640 server running Windows Server 2022 Standard, serving as the primary Active Directory Domain Controller for the yourcompany.local domain. The server hosts AD DS, DNS, and DFS Replication services.

### Technical Specifications

| Property | Value |
|----------|-------|
| Hostname | YOURCOMPANY-DC01 |
| Domain | yourcompany.local |
| Manufacturer | Dell Inc. |
| Model | PowerEdge R640 |
| Serial Number | ABC1234XYZ |
| Operating System | Windows Server 2022 Standard |
| OS Build | 20348 |
| Install Date | 2023-06-15 |
| Processor | Intel Xeon Gold 6248 @ 2.50GHz |
| CPU Cores | 8 cores / 16 logical |
| Memory | 64 GB |
| Virtual | No (Physical) |

### Network Configuration

| Interface | Broadcom NetXtreme Gigabit Ethernet |
|-----------|-------------------------------------|
| IP Address | 192.168.1.10 |
| Subnet Mask | 255.255.255.0 |
| Gateway | 192.168.1.1 |
| DNS Servers | 192.168.1.10, 192.168.1.11 |
| DHCP | Static |
| MAC Address | 00:1A:2B:3C:4D:5E |

### Installed Roles & Services

**Windows Server Roles:**
- Active Directory Domain Services
- DNS Server
- Group Policy Management
- AD DS Tools

**Running Services:**
- Active Directory Web Services (ADWS)
- DNS Server
- Netlogon
- DFS Replication

### Storage Summary

| Drive | Label | Size | Free | % Free | Status |
|-------|-------|------|------|--------|--------|
| C: | System | 237 GB | 142.5 GB | 60.1% | ✅ OK |
| D: | Data | 500 GB | 320 GB | 64.0% | ✅ OK |

### Security Notes

**Local Administrators:**
- YOURCOMPANY\Domain Admins (Group) ✅ Expected
- YOURCOMPANY\IT-ServerAdmins (Group) ✅ Expected  
- YOURCOMPANY-DC01\Administrator (User) ⚠️ Review - local admin account enabled

**Recommendation:** Verify local Administrator account is disabled or has strong password per security policy.

### Maintenance Recommendations

1. **Uptime:** Last boot was 2026-01-28 (7 days ago) - Normal
2. **Disk Space:** All volumes >50% free - No action needed
3. **Patching:** Verify Windows Update status (not collected in this scan)
4. **Backup:** Verify System State backup is running for DC

---

## Automation Ideas

1. **Scheduled Collection:** Run discovery script monthly via scheduled task
2. **Change Detection:** Compare new JSON to previous, flag differences
3. **IT Glue API:** Push documentation directly via IT Glue REST API
4. **Alerting:** Flag systems with <20% disk, >30 days uptime, etc.
