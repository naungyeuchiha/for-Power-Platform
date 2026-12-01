# Implementation and deployment guide

## 1. Provision SharePoint

Run `provisioning/Provision-ProjectTracker.ps1` against the requested site after reviewing it and confirming permissions. Add the tenant's Department choice values and configure Project ID uniqueness/indexing. Seed a small test dataset before connecting the app.

## 2. Build the Canvas app

Create a Canvas app in the target Power Platform environment and add SharePoint connections for `Project Master` and `Project Status Updates`. Suggested screens:

- **Project picker:** searchable gallery with project name, ID, status, health, and owner; selecting a row stores the selected project and opens the update form.
- **Update form:** prepopulated fields for Status, Health, Progress %, Risks / Issues, Current Condition, and Comments. Display target date and current milestone as context. Keep current condition text intact when not edited.
- **Confirmation/error state:** confirm success only after both master update and history write succeed; provide actionable retry/error information.

Important implementation pattern: read the selected record into a local variable before edits so its original values remain available for the history entry. Validate progress is from 0 to 100. Use `Patch`/form submission with error handling; consider a Power Automate child flow or other transactional pattern if partial failure between master and history writes must be recovered. Set `Update By` to the authenticated user and `Last Update Date` to the current time. Enforce data permissions at the SharePoint layer.

## 3. Implement Power Automate

Build and test separate flows (or clearly isolated scopes) for:

1. **Project change alert:** on master modification, compare old/new status, health, and progress; send email/Teams alerts to owner and configured PMO/distribution recipients. Use update-history records or a carefully designed prior-value mechanism for reliable previous-value reporting.
2. **Red health escalation:** when health transitions to Red, notify Sponsor, configured department lead, and PMO.
3. **Delay escalation:** daily or on relevant edits, identify target dates before today where status is neither Completed nor Cancelled. Include overdue days; use a deduplication marker/escalation cadence.
4. **Weekly reminder:** recurrence Friday 4 PM in the business time zone; query active projects not updated in over seven days; notify owners.
5. **Dataset refresh:** invoke the Power BI refresh operation only when configured and within tenant/service limits; retain scheduled refresh as a fallback.

Store recipients, Teams team/channel identifiers, workspace/dataset IDs, and time zone in environment variables or equivalent configuration. Configure trigger conditions and concurrency to avoid loops and duplicate notifications. Use a service account or connection references in production according to tenant policy.

## 4. Build Power BI

Connect to Project Master and Project Status Updates. Create measures for project totals, health counts, overdue count, and completed count. Confirm handling of Cancelled projects and blank dates with PMO. Build portfolio summary, department/health matrix, delayed projects, top risks, and milestone visuals. Configure refresh credentials, workspace access, and an appropriate schedule.

## 5. Build PowerPoint review deck

Create the five-slide template described in the requirements document and insert Power BI visuals via the Power BI add-in. Validate that executive viewers have permission to the report/workspace and that the slides display the intended report state. If unattended `.pptx` creation or refresh is mandatory, scope and license that as a separate automation; embedded live visuals require a user to open the deck with access and connectivity.

## 6. Package and release as a Power Platform solution

This repository does not contain a fabricated export ZIP. To produce a valid importable solution:

1. In Power Apps, create a solution in the target development environment and add the Canvas app and any solution-aware flows.
2. Add connection references and environment variables for SharePoint site/list names, recipients, Teams channel, Power BI workspace/dataset, and time zone where supported.
3. Ensure flow triggers/actions and app references use solution-aware components; remove environment-specific hard-coded values.
4. Test in a development environment with representative permissions and test projects. Verify history logging, notification routing, duplicate prevention, stale reminders, and reporting.
5. Export as managed for downstream production deployment (and unmanaged for development), then import into the destination environment and bind connections/configure variables.
6. Provision SharePoint lists in each target site using the script or approved tenant provisioning pipeline. SharePoint lists are not automatically created merely by importing a solution package.
7. Publish the app, enable flows, grant app/list/report permissions, validate monitoring/owners, and document rollback.

## Operational and security checklist

- Least-privilege site/list access; verify who can read/edit project and update-history data.
- Confirm sponsor/owner Person fields resolve to tenant identities.
- Use approved DLP policies and managed connections/service principals.
- Decide retention/audit policy for update history and sensitive risks/issues.
- Handle flow failures with run-after/error logging and an operational owner.
- Validate SharePoint list threshold/indexing for expected portfolio size.
- Verify connector, Power BI, and Power Automate licensing/capacity before promising refresh cadence or fully automated deck generation.
