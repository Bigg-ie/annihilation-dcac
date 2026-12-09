# Campaign storage decision

Use Arma's server-side `missionProfileNamespace` for the first Altis campaign. It stores the campaign separately from the general server variables and needs only the existing campaign mod. Keep the mission save identity and FASTER profile name and directory stable between restarts. A later mission rename must preserve the save identity with a stable `missionGroup` or include an explicit migration.

| Option | Deployment and recovery |
| --- | --- |
| `missionProfileNamespace` | The dedicated server writes a dedicated mission `.vars` file under its active profile. Logical slot and generation validation can recover a bad record inside a readable file. An unreadable file requires a separately retained copy. |
| `profileNamespace` | The same dedicated-server test recovered the campaign here, but the data shares the general server profile variables file. Moving or restoring only the Annihilation state is less convenient. |
| Mod-owned save folder | The probe's file writer flushed a partial temporary file and was killed. The previous checkpoint remained readable. Same-directory replacement also kept a previous-generation backup. Using this from Arma would require a server extension with packaging and version maintenance. The PowerShell probe exercises the Windows file protocol only. |

Reconsider the extension if we need automatic recovery from a torn save file, per-slot backup and restore at the filesystem level, or if profiling on representative campaigns shows that native save latency exceeds the server budget. Native logical generations share one physical file. They provide no independent fallback if that file becomes unreadable.

## Contract for #6

- Keep one writer on the dedicated server. Identify records by stable campaign slot ID. Store a format version, campaign schema version, generation, terrain and slot ID with a data-only snapshot. Rebuild local runtime handles on load. Save only after capturing any active engagement state.
- Validate the envelope and state before loading. If a newer record is malformed, report the fallback and use the newest valid compatible generation. If the newest intact checkpoint uses a newer format, keep it and refuse writes to that slot until a compatible build or an explicit restore is available. Apply known migrations to an in-memory copy and retain the original until a replacement is verified.
- Preserve absolute deadlines and the saved campaign clock. Verify a pending order completes once using only the remaining occupied seconds. Confirm isolation between two campaign IDs in one mission.
- Check the Boolean result from `saveMissionProfileNamespace`. Report a failed flush as a failed save. Coalesce checkpoint requests instead of flushing in the per-second campaign loop. On an unreadable file, report recovery required and preserve the file for diagnosis.

## FASTER deployment and restore

1. Add a dedicated Annihilation preset with its own port and profile directory. Enable the campaign mod and select the bundled `DCAC_Front.Altis` mission. Preserve the same `-name` and `-profiles` values across launches. Keep the optional probe addon in the disposable validation preset only.
2. Stop that preset before backing up the mission `.vars` file. Keep the copy outside the active profile directory. The probe observed `DCAC_Front.vars` under the test profile. Check the actual generated path, especially if a future build defines `missionGroup`.
3. With that preset stopped, retain a copy of the suspect file and put the known-good copy back at the original path. Restart using the same profile and check the loaded slot ID, generation, clock, stock and active order in the RPT.

The probe starts `arma3server_x64.exe` directly with the same profile arguments used by a FASTER launch. Verify the actual preset and end-to-end named-slot workflow from FASTER before relying on it in a campaign.

```powershell
hemtt build --no-bin
.\tests\Run-StorageProbe.ps1 -ServerExe 'E:\Arma 3 Server\arma3server_x64.exe' -RunRoot ..\annihilation-smoke-runs
```

- [Bohemia Interactive mission save command](https://community.bohemia.net/wiki/saveMissionProfileNamespace)
- [Bohemia Interactive server profiles](https://community.bohemia.net/wiki/Arma_3:_Server_Profile)
- [Bohemia Interactive extension interface](https://community.bohemia.net/wiki/callExtension)
- [FASTER profile setup](https://github.com/Foxlider/FASTER/wiki/Profile-Page)
