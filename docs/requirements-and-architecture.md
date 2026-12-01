# Requirements and architecture

## Goal

Let stakeholders update project status themselves, preserve the current status/condition text, notify the right people as soon as meaningful changes occur, and provide current executive reporting without weekly manual slide copy/paste.

## Target architecture

```text
Stakeholders
  -> Canvas app project picker and update form
  -> SharePoint Project Master (latest project state)
  -> SharePoint Project Status Updates (append-only update history)
  -> Power Automate notifications, escalations, reminders, and refresh triggers
  -> Power BI executive dashboard
  -> PowerPoint deck with embedded Power BI visuals
```

## SharePoint data model

### Project Master

| Display name | Type | Notes |
| --- | --- | --- |
| Project ID | Single line of text | Required; unique business identifier. |
| Project Name | Single line of text | Required; shown in project selector. |
| Sponsor | Person | Project sponsor. |
| Project Owner | Person | Accountable owner; reminder and alert recipient. |
| Department | Choice | Configure department options for the organization. |
| Status | Choice | Not Started, Planning, In Progress, On Hold, Completed, Cancelled. |
| Health | Choice | 🟢 Green, 🟡 Amber, 🔴 Red. |
| Progress % | Number | 0–100; app validates range. |
| Target Date | Date only | Target completion date. |
| Current Milestone | Multiple lines of text | Current milestone description. |
| Risks / Issues | Multiple lines of text | Current risks and issues. |
| Current Condition | Multiple lines of text | Current status-condition narrative; shown on update form and retained unless the user changes it. |
| Latest Update Comments | Multiple lines of text | Most recent update comment. |
| Last Update Date | Date and time | Set on each successful submission. |
| Update By | Person | Set to the submitting user. |

SharePoint's built-in `Title` field remains available but is not used as the app's business identifier. `Project ID` is indexed and should be made unique in list settings if the tenant's list configuration permits it.

### Project Status Updates

One item per submitted update; treat it as an audit/history log. Include `Project` (lookup to Project Master), `Project ID` (text snapshot), `Project Name` (text snapshot), `Previous Status`, `Status`, `Previous Health`, `Health`, `Previous Progress %`, `Progress %`, `Previous Condition`, `Current Condition`, `Risks / Issues`, `Comments`, `Updated By` (person), and `Updated On` (date/time). The provisioning script creates this list and fields. Configure a lookup relationship and indexing as needed in the target tenant if further customization is desired.

### Choice values

- Status: `Not Started`, `Planning`, `In Progress`, `On Hold`, `Completed`, `Cancelled`
- Health: `🟢 Green`, `🟡 Amber`, `🔴 Red`
- Department: tenant-specific values; add them before launch.

## Canvas app requirements

1. On launch, show a searchable, selectable project picker (popup/modal or dedicated selection screen) showing Project Name, Project ID, Status, Health, and Project Owner.
2. Selecting a project opens its update form. Load the latest SharePoint record and show its current Status, Health, Progress %, Current Condition, Risks / Issues, Current Milestone, and Target Date.
3. Allow the stakeholder to update Status, Health, Progress %, Risks / Issues, Current Condition, and update Comments. Do not silently blank existing values. Prepopulate editable fields with current values; if Current Condition is left unchanged, keep its existing text.
4. Provide a clear `Submit Update` action with validation, success/failure feedback, and a way to return to project selection.
5. On submit, update Project Master's latest state, Last Update Date, Update By, and Latest Update Comments, and create one history item capturing previous and new values.
6. Restrict editing to appropriate users via SharePoint permissions and/or app-side role handling; do not rely on hiding controls as the only security boundary.

## Automated update process and alerts

A Power Automate flow should trigger when a Project Master item is modified. Compare trigger values with a saved prior state or use the update-history event to determine whether Status, Health, or Progress % changed. Avoid alert loops caused by the flow's own updates. Include project name, previous/current values, updater, update comments, and a link to the project in notifications.

### Required notification paths

- Notify the Project Owner when status, health, or progress changes.
- Notify the PMO/OPEX team and configured Teams PMO channel/distribution leadership recipients for meaningful status updates.
- If Health becomes 🔴 Red, alert Sponsor, department lead (if configured), and PMO.
- If Target Date is earlier than today and Status is not Completed or Cancelled, send a delay escalation with target date and days overdue. Avoid sending duplicate daily alerts without an escalation policy.

Recipients and Teams channel IDs must be configured for the tenant; they are not hard-coded in this repository.

### Weekly reminders

Every Friday at 4:00 PM in the configured business time zone, find projects whose Last Update Date is more than seven days old and which are not Completed or Cancelled. Remind the Project Owner to update before Monday's review. Define behavior for missing Last Update Date and prevent reminders for inactive/cancelled work as agreed with PMO.

### Power BI refresh

Use the supported Power BI connector/API and workspace/dataset permissions to request refresh after changes, subject to licensing, capacity, and service limits. Prefer scheduled refresh plus an optional event-triggered refresh where appropriate; do not promise instantaneous refresh if the tenant's capacity or connector limits do not support it.

## Executive reporting

### Executive Summary KPIs

- Total Projects
- Green / Amber / Red counts
- Delayed projects
- Completed projects

### Report pages/visuals

- Portfolio table: Project, Health, Progress %, Status, Owner, Target Date, Last Update Date.
- Department-by-health matrix/heat map.
- Delayed-project list.
- Major milestones and top risks.
- Filters for Department, Sponsor, Owner, Status, Health, and target date.

Use the SharePoint Project Master list for the current snapshot and Project Status Updates for trend/history. Define KPI treatment for Cancelled projects consistently.

## PowerPoint executive deck

Recommended slides: Executive Summary, Portfolio Health, Delayed Projects, Top Risks, and Major Milestones. Embed Power BI report visuals using the Power BI PowerPoint add-in for live-linked report content. Ensure viewers have Power BI permissions and connectivity. A live add-in visual is not the same as an unattended refreshed static deck; automatic generation/export requires separate automation and may require additional licensing/capabilities.

## Acceptance criteria

- Stakeholder can find and select the intended project.
- Existing status and condition text are visible before editing and are preserved when unchanged.
- A valid submission updates the master item and creates a history record with old/new values and updater/time.
- Changes to status, health, or progress trigger the configured alerts.
- Red and overdue conditions reach configured escalation recipients without unintended repeat storms.
- Friday reminders target stale, active projects and their owners.
- Power BI shows current project state and portfolio KPIs, subject to configured refresh.
- PowerPoint can display the approved live Power BI visuals for authorized users.
