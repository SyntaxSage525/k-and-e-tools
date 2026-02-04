<#
.SYNOPSIS
    Collects server/workstation inventory for MSP documentation.
.DESCRIPTION
    Gathers system info, hardware, services, software, network config.
    Outputs clean JSON for AI processing into IT Glue documentation.
.PARAMETER ComputerName
    Target computer(s). Defaults to localhost.
.PARAMETER OutputPath
    Path to save JSON output. Defaults to current directory.
.EXAMPLE
    .\Get-ServerInventory.ps1 -ComputerName "SERVER01","SERVER02"
.NOTES
    K&E Consulting - MSP Discovery Script
    Version: 1.0 | 2026-02-04
    Read-only - makes no changes to target systems
#>

param(
    [string[]]$ComputerName = $env:COMPUTERNAME,
    [string]$OutputPath = "."
)

function Get-SystemInventory {
    param([string]$Computer)
    
    $inventory = @{
        CollectionDate = (Get-Date -Format "yyyy-MM-dd HH:mm:ss")
        ComputerName = $Computer
        System = @{}
        Hardware = @{}
        Network = @{}
        Storage = @{}
        Services = @()
        Software = @()
        WindowsFeatures = @()
        LocalAdmins = @()
        ScheduledTasks = @()
    }
    
    try {
        # Use CIM for remote compatibility
        $cs = Get-CimInstance -ClassName Win32_ComputerSystem -ComputerName $Computer -ErrorAction Stop
        $os = Get-CimInstance -ClassName Win32_OperatingSystem -ComputerName $Computer
        $bios = Get-CimInstance -ClassName Win32_BIOS -ComputerName $Computer
        
        # System Info
        $inventory.System = @{
            Hostname = $cs.Name
            Domain = $cs.Domain
            Manufacturer = $cs.Manufacturer
            Model = $cs.Model
            OSName = $os.Caption
            OSVersion = $os.Version
            OSBuild = $os.BuildNumber
            InstallDate = $os.InstallDate
            LastBoot = $os.LastBootUpTime
            SerialNumber = $bios.SerialNumber
        }
        
        # Hardware
        $proc = Get-CimInstance -ClassName Win32_Processor -ComputerName $Computer
        $inventory.Hardware = @{
            Processor = $proc.Name
            Cores = $proc.NumberOfCores
            LogicalProcessors = $proc.NumberOfLogicalProcessors
            TotalMemoryGB = [math]::Round($cs.TotalPhysicalMemory / 1GB, 2)
            IsVirtual = ($cs.Model -match "Virtual|VMware|Hyper-V|KVM")
        }
        
        # Network Adapters
        $adapters = Get-CimInstance -ClassName Win32_NetworkAdapterConfiguration -ComputerName $Computer | 
            Where-Object { $_.IPEnabled -eq $true }
        $inventory.Network = @{
            Adapters = @($adapters | ForEach-Object {
                @{
                    Description = $_.Description
                    IPAddress = $_.IPAddress
                    SubnetMask = $_.IPSubnet
                    Gateway = $_.DefaultIPGateway
                    DNS = $_.DNSServerSearchOrder
                    DHCP = $_.DHCPEnabled
                    MACAddress = $_.MACAddress
                }
            })
        }
        
        # Storage
        $disks = Get-CimInstance -ClassName Win32_LogicalDisk -ComputerName $Computer | 
            Where-Object { $_.DriveType -eq 3 }
        $inventory.Storage = @{
            Volumes = @($disks | ForEach-Object {
                @{
                    Drive = $_.DeviceID
                    Label = $_.VolumeName
                    SizeGB = [math]::Round($_.Size / 1GB, 2)
                    FreeGB = [math]::Round($_.FreeSpace / 1GB, 2)
                    PercentFree = [math]::Round(($_.FreeSpace / $_.Size) * 100, 1)
                }
            })
        }
        
        # Key Services (running)
        $keyServices = @('MSSQLSERVER','SQLAgent*','W3SVC','WinRM','DNS','DHCP','ADWS','Netlogon','DFSR')
        $services = Get-CimInstance -ClassName Win32_Service -ComputerName $Computer |
            Where-Object { $_.State -eq 'Running' -and ($keyServices | Where-Object { $_.Name -like $_ }) }
        $inventory.Services = @($services | Select-Object Name, DisplayName, StartMode, State)
        
        # Installed Software (major items)
        $software = Get-CimInstance -ClassName Win32_Product -ComputerName $Computer -ErrorAction SilentlyContinue |
            Select-Object Name, Version, Vendor | Sort-Object Name
        $inventory.Software = @($software | Where-Object { $_.Name })
        
        # Windows Features/Roles (if server)
        if ($os.Caption -match "Server") {
            try {
                $features = Invoke-Command -ComputerName $Computer -ScriptBlock {
                    Get-WindowsFeature | Where-Object Installed | Select-Object Name, DisplayName
                } -ErrorAction SilentlyContinue
                $inventory.WindowsFeatures = @($features)
            } catch {
                $inventory.WindowsFeatures = @("Unable to collect - requires PS Remoting")
            }
        }
        
        # Local Administrators
        try {
            $admins = Invoke-Command -ComputerName $Computer -ScriptBlock {
                Get-LocalGroupMember -Group "Administrators" | Select-Object Name, ObjectClass
            } -ErrorAction SilentlyContinue
            $inventory.LocalAdmins = @($admins)
        } catch {
            $inventory.LocalAdmins = @("Unable to collect")
        }
        
    } catch {
        $inventory.Error = $_.Exception.Message
    }
    
    return $inventory
}

# Main execution
$results = @()

foreach ($computer in $ComputerName) {
    Write-Host "Collecting inventory from $computer..." -ForegroundColor Cyan
    $results += Get-SystemInventory -Computer $computer
}

# Output JSON
$outputFile = Join-Path $OutputPath "inventory_$(Get-Date -Format 'yyyyMMdd_HHmmss').json"
$results | ConvertTo-Json -Depth 10 | Out-File $outputFile -Encoding UTF8

Write-Host "`nInventory saved to: $outputFile" -ForegroundColor Green
Write-Host "Collected $($results.Count) system(s)" -ForegroundColor Green

# Return for pipeline use
return $results
