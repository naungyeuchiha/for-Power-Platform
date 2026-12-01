# Canvas app build automation: supported boundary

The repository now includes `provisioning/Build-ProjectTracker-App.ps1`. It generates a reproducible Canvas app implementation scaffold (control contract, Power Fx starting points, and manifest) and can optionally invoke SharePoint list provisioning with `-ProvisionSharePoint`.

## Why it does not claim to create an app automatically

Microsoft's Power Platform CLI does not provide a general-purpose command that converts arbitrary Power Fx/app requirements into a complete, SharePoint-connected Canvas app. The documented `pac canvas create` scenario is connector-based app creation; it is not a general project-tracker generator. A scaffold must be implemented and tested in Power Apps Studio, then added to a solution and exported from a Power Platform environment. See the [Canvas CLI reference](https://learn.microsoft.com/en-us/power-platform/developer/cli/reference/canvas), [solution CLI reference](https://learn.microsoft.com/en-us/power-platform/developer/cli/reference/solution), and [Canvas app Git integration overview](https://learn.microsoft.com/en-us/power-apps/maker/canvas-apps/git-integration-overview).

## Run the scaffold generator

```powershell
./provisioning/Build-ProjectTracker-App.ps1
```

It writes `Canvas-App-Implementation.md` and `manifest.json` under `build/ProjectTracker-App-Scaffold` by default. To provision the SharePoint lists in the same run:

```powershell
./provisioning/Build-ProjectTracker-App.ps1 -ProvisionSharePoint -SiteUrl 'https://daiichilifemm.sharepoint.com/sites/DLMMTest'
```

Provisioning requires `PnP.PowerShell`, interactive sign-in, and permission to create lists/fields. Review the script and generated formulas before use; internal names and person-field shapes should be verified against the tenant.

## Finish and export

Create/complete the Canvas app in Power Apps Studio using the generated guide, test it in a development environment, add it plus solution-aware flows to a Power Platform solution, configure connection references/environment variables, and export the solution from the environment. The scaffold output is not an `.msapp` and is not an import-ready solution ZIP.
