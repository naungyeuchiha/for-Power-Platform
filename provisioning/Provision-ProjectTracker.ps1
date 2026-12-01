[CmdletBinding()]
param(
    [Parameter()]
    [string]$SiteUrl = 'https://daiichilifemm.sharepoint.com/sites/DLMMTest'
)

$ErrorActionPreference = 'Stop'

if (-not (Get-Module -ListAvailable -Name PnP.PowerShell)) {
    throw 'PnP.PowerShell is required. Install with: Install-Module PnP.PowerShell -Scope CurrentUser'
}

Import-Module PnP.PowerShell
Connect-PnPOnline -Url $SiteUrl -Interactive

function Ensure-List {
    param([Parameter(Mandatory)][string]$Title)
    $list = Get-PnPList -Identity $Title -ErrorAction SilentlyContinue
    if (-not $list) {
        Write-Host "Creating list: $Title"
        New-PnPList -Title $Title -Template GenericList | Out-Null
    }
}

function Ensure-Field {
    param(
        [Parameter(Mandatory)][string]$List,
        [Parameter(Mandatory)][string]$DisplayName,
        [Parameter(Mandatory)][string]$InternalName,
        [Parameter(Mandatory)][string]$Type,
        [string[]]$Choices,
        [switch]$AddToDefaultView
    )
    $existing = Get-PnPField -List $List -Identity $InternalName -ErrorAction SilentlyContinue
    if ($existing) { return }

    $args = @{
        List          = $List
        DisplayName   = $DisplayName
        InternalName  = $InternalName
        Type          = $Type
        AddToDefaultView = [bool]$AddToDefaultView
    }
    if ($Choices) { $args['Choices'] = $Choices }
    Add-PnPField @args | Out-Null
}

$master = 'Project Master'
$history = 'Project Status Updates'
Ensure-List -Title $master
Ensure-List -Title $history

# Current project snapshot.
Ensure-Field -List $master -DisplayName 'Project ID' -InternalName 'ProjectID' -Type Text -AddToDefaultView
Ensure-Field -List $master -DisplayName 'Project Name' -InternalName 'ProjectName' -Type Text -AddToDefaultView
Ensure-Field -List $master -DisplayName 'Sponsor' -InternalName 'Sponsor' -Type User -AddToDefaultView
Ensure-Field -List $master -DisplayName 'Project Owner' -InternalName 'ProjectOwner' -Type User -AddToDefaultView
Ensure-Field -List $master -DisplayName 'Department' -InternalName 'Department' -Type Choice -Choices @('Unassigned') -AddToDefaultView
Ensure-Field -List $master -DisplayName 'Status' -InternalName 'Status' -Type Choice -Choices @('Not Started','Planning','In Progress','On Hold','Completed','Cancelled') -AddToDefaultView
Ensure-Field -List $master -DisplayName 'Health' -InternalName 'Health' -Type Choice -Choices @('🟢 Green','🟡 Amber','🔴 Red') -AddToDefaultView
Ensure-Field -List $master -DisplayName 'Progress %' -InternalName 'ProgressPercent' -Type Number -AddToDefaultView
Ensure-Field -List $master -DisplayName 'Target Date' -InternalName 'TargetDate' -Type DateTime -AddToDefaultView
Ensure-Field -List $master -DisplayName 'Current Milestone' -InternalName 'CurrentMilestone' -Type Note
Ensure-Field -List $master -DisplayName 'Risks / Issues' -InternalName 'RisksIssues' -Type Note
Ensure-Field -List $master -DisplayName 'Current Condition' -InternalName 'CurrentCondition' -Type Note
Ensure-Field -List $master -DisplayName 'Latest Update Comments' -InternalName 'LatestUpdateComments' -Type Note
Ensure-Field -List $master -DisplayName 'Last Update Date' -InternalName 'LastUpdateDate' -Type DateTime -AddToDefaultView
Ensure-Field -List $master -DisplayName 'Update By' -InternalName 'UpdateBy' -Type User -AddToDefaultView

# Append-only submission history; the app/flow writes one item per update.
Ensure-Field -List $history -DisplayName 'Project ID' -InternalName 'ProjectID' -Type Text -AddToDefaultView
Ensure-Field -List $history -DisplayName 'Project Name' -InternalName 'ProjectName' -Type Text -AddToDefaultView
Ensure-Field -List $history -DisplayName 'Previous Status' -InternalName 'PreviousStatus' -Type Text
Ensure-Field -List $history -DisplayName 'Status' -InternalName 'Status' -Type Text -AddToDefaultView
Ensure-Field -List $history -DisplayName 'Previous Health' -InternalName 'PreviousHealth' -Type Text
Ensure-Field -List $history -DisplayName 'Health' -InternalName 'Health' -Type Text -AddToDefaultView
Ensure-Field -List $history -DisplayName 'Previous Progress %' -InternalName 'PreviousProgressPercent' -Type Number
Ensure-Field -List $history -DisplayName 'Progress %' -InternalName 'ProgressPercent' -Type Number -AddToDefaultView
Ensure-Field -List $history -DisplayName 'Previous Condition' -InternalName 'PreviousCondition' -Type Note
Ensure-Field -List $history -DisplayName 'Current Condition' -InternalName 'CurrentCondition' -Type Note
Ensure-Field -List $history -DisplayName 'Risks / Issues' -InternalName 'RisksIssues' -Type Note
Ensure-Field -List $history -DisplayName 'Comments' -InternalName 'Comments' -Type Note
Ensure-Field -List $history -DisplayName 'Updated By' -InternalName 'UpdatedBy' -Type User -AddToDefaultView
Ensure-Field -List $history -DisplayName 'Updated On' -InternalName 'UpdatedOn' -Type DateTime -AddToDefaultView

Write-Host "Provisioning complete for $SiteUrl. Lists: '$master', '$history'."
Write-Warning "Department choices are initialized with 'Unassigned'; replace/add your approved department values in SharePoint before production use. Configure Project ID uniqueness/indexing and list permissions as required."
Disconnect-PnPOnline
