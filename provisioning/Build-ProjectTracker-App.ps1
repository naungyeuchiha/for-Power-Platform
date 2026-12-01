[CmdletBinding()]
param(
    [string]$OutputPath = (Join-Path $PSScriptRoot '..\build\ProjectTracker-App-Scaffold'),
    [string]$SiteUrl = 'https://daiichilifemm.sharepoint.com/sites/DLMMTest',
    [switch]$ProvisionSharePoint
)

$ErrorActionPreference = 'Stop'
$resolvedOutput = [System.IO.Path]::GetFullPath($OutputPath)
New-Item -ItemType Directory -Path $resolvedOutput -Force | Out-Null

if ($ProvisionSharePoint) {
    $provisionScript = Join-Path $PSScriptRoot 'Provision-ProjectTracker.ps1'
    if (-not (Test-Path $provisionScript)) {
        throw "SharePoint provisioning script not found: $provisionScript"
    }
    Write-Host "Provisioning SharePoint lists on $SiteUrl ..."
    & $provisionScript -SiteUrl $SiteUrl
    if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) {
        throw "SharePoint provisioning failed with exit code $LASTEXITCODE"
    }
}

$appGuide = @'
# Project Tracker Canvas App scaffold

This generated scaffold contains the app's control contract and Power Fx starting points. Add the SharePoint lists as data sources in a Canvas app, create controls with the names below, and paste/adapt formulas in Power Apps Studio. This is not an exported `.msapp` or importable solution.

## Data sources

- `Project Master`
- `Project Status Updates`

## Suggested controls

- Screen `scrProjects`: gallery `galProjects`, search input `txtSearch`.
- Screen `scrUpdate`: labels `lblCurrentCondition`, `lblCurrentStatus`; inputs `drpStatus`, `drpHealth`, `sldProgress`, `txtCondition`, `txtRisks`, `txtComments`; button `btnSubmit`.
- App context variable `varProject` stores the selected SharePoint record.

## Project picker

Set `galProjects.Items` to:

```powerfx
SortByColumns(
    Filter(
        'Project Master',
        IsBlank(txtSearch.Text) ||
        StartsWith(ProjectName, txtSearch.Text) ||
        StartsWith(ProjectID, txtSearch.Text)
    ),
    "ProjectName",
    SortOrder.Ascending
)
```

Set the gallery row's `OnSelect` to:

```powerfx
Set(varProject, ThisItem);
Navigate(scrUpdate, ScreenTransition.Fade)
```

Show the existing status/condition before editing. Set `lblCurrentCondition.Text` to `Coalesce(varProject.CurrentCondition, "No condition recorded")` and initialize the editable inputs from `varProject` when the selected record changes. Keep the condition field prefilled; never replace an unchanged value with blank text.

## Choice controls

Set `drpStatus.Items` to `Choices('Project Master'.Status)` and `drpHealth.Items` to `Choices('Project Master'.Health)`. Set their defaults to the selected record's existing values using the control's `DefaultSelectedItems` property, for example:

```powerfx
[LookUp(Choices('Project Master'.Status), Value = varProject.Status.Value)]
```

Set the progress slider range to 0–100 and its default to `Coalesce(varProject.'Progress %', 0)`. Set condition and risks defaults to `Coalesce(varProject.CurrentCondition, "")` and `Coalesce(varProject.RisksIssues, "")`.

## Submit behavior

The formula below illustrates the required fields and preserves the existing condition if the input is blank. Adjust field/control names to the actual names created in the app. In production, prefer a solution-aware flow for the write/history operation if atomicity and reliable notifications are required; two SharePoint writes from a Canvas app can partially succeed.

```powerfx
With(
    {
        prior: varProject,
        nextCondition: If(IsBlank(Trim(txtCondition.Text)), varProject.CurrentCondition, txtCondition.Text)
    },
    If(
        sldProgress.Value < 0 || sldProgress.Value > 100,
        Notify("Progress must be between 0 and 100.", NotificationType.Error),
        IfError(
            Patch(
                'Project Master',
                prior,
                {
                    Status: drpStatus.Selected,
                    Health: drpHealth.Selected,
                    'Progress %': sldProgress.Value,
                    CurrentCondition: nextCondition,
                    RisksIssues: txtRisks.Text,
                    LatestUpdateComments: txtComments.Text,
                    LastUpdateDate: Now(),
                    UpdateBy: {
                        '@odata.type': "#Microsoft.Azure.Connectors.SharePoint.SPListExpandedUser",
                        Claims: "i:0#.f|membership|" & Lower(User().Email),
                        DisplayName: User().FullName,
                        Email: User().Email
                    }
                }
            );
            Patch(
                'Project Status Updates',
                Defaults('Project Status Updates'),
                {
                    Title: prior.ProjectName & " - " & Text(Now(), DateTimeFormat.UTC),
                    ProjectID: prior.ProjectID,
                    ProjectName: prior.ProjectName,
                    PreviousStatus: prior.Status.Value,
                    Status: drpStatus.Selected.Value,
                    PreviousHealth: prior.Health.Value,
                    Health: drpHealth.Selected.Value,
                    PreviousProgressPercent: prior.'Progress %',
                    ProgressPercent: sldProgress.Value,
                    PreviousCondition: prior.CurrentCondition,
                    CurrentCondition: nextCondition,
                    RisksIssues: txtRisks.Text,
                    Comments: txtComments.Text,
                    UpdatedOn: Now()
                }
            );
            Notify("Project update submitted.", NotificationType.Success);
            Back(),
            Notify("The update could not be saved. Check your connection and permissions, then try again.", NotificationType.Error)
        )
    )
)
```

Verify the SharePoint connector's person field shape and list internal names in your tenant; adapt the example as needed. Ensure the history item's Updated By field is populated with the appropriate person object or rely on SharePoint's built-in Created By field. Configure the flow to use the history record as the authoritative update event to avoid comparing unreliable prior values from a modified-item trigger.

## Build and deployment

1. Open Power Apps Studio in the target environment and create a Canvas app.
2. Add both SharePoint lists as data sources and implement the screen/control contract above.
3. Test with a non-production project and verify preservation of condition text, choice values, person fields, errors, and history.
4. Add the app and solution-aware flows to a Power Platform solution, configure connection references/environment variables, and export through the Power Platform maker portal or supported PAC solution workflow.

The supported CLI does not offer a general-purpose command that takes arbitrary Power Fx and automatically produces a fully implemented SharePoint-connected Canvas app. This script therefore generates implementation scaffolding rather than falsely claiming to create an `.msapp` or solution ZIP. See `docs/canvas-app-build-limitations.md`.
'@

$guidePath = Join-Path $resolvedOutput 'Canvas-App-Implementation.md'
Set-Content -Path $guidePath -Value $appGuide -Encoding utf8

$manifest = @{
    name = 'Project Tracker Canvas App Scaffold'
    siteUrl = $SiteUrl
    generatedAtUtc = [DateTime]::UtcNow.ToString('o')
    lists = @('Project Master', 'Project Status Updates')
    artifact = 'Canvas-App-Implementation.md'
    artifactType = 'Power Apps Studio implementation scaffold; not an .msapp or solution ZIP'
}
$manifest | ConvertTo-Json -Depth 4 | Set-Content -Path (Join-Path $resolvedOutput 'manifest.json') -Encoding utf8

Write-Host "Canvas app implementation scaffold generated: $guidePath"
if (-not $ProvisionSharePoint) {
    Write-Host 'SharePoint provisioning was not requested. Add -ProvisionSharePoint to run the list provisioning script.'
}
Write-Warning 'This script does not create or publish a Canvas app. Complete the app in Power Apps Studio and export it through a Power Platform solution.'
