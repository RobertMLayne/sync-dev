# README.md

DevSync – SyncDistinct Script is a PowerShell utility to synchronize the “distinct” (unique) files between two directories.  It finds files present in one directory but missing in the other, copies those files, and then clones their ACL permissions so that both locations end up with the same set of files and permissions.  This ensures that the union of files in SourceA and SourceB is preserved, without deleting anything.  It is implemented as a script module (`SyncDistinct.psm1`) that defines a `Sync-Distinct` function (or runs its logic when invoked).

Installation Copy `SyncDistinct.psm1` into a PowerShell module path or any folder.  You can place it under a directory like `$HOMEDocumentsPowerShellModulesDevSyncSyncDistinct.psm1`, or simply import it from its location.  For example

```powershell
Import-Module 'CpathtoSyncDistinct.psm1'
```

This will load the script so you can call its cmdlet.  If the module file is not in `$EnvPSModulePath`, use the fully qualified path (as shown above).  Alternatively you can dot-source it in your session

```powershell
. 'CpathtoSyncDistinct.psm1'
```

Once loaded, the `Sync-Distinct` cmdlet is available.  (PowerShell’s module system automatically creates the `Sync-Distinct` command when the module is imported.)

Usage The main command takes two folder paths as parameters, plus common switches

```powershell
Sync-Distinct -SourceA pathA -SourceB pathB [-Verbose] [-WhatIf]
```

 `-SourceA` and `-SourceB` are the two directories to synchronize (e.g. a local dev folder and a OneDrive folder).
 `-Verbose` enables detailed output.
 `-WhatIf` shows what actions would be taken without actually copying any files (a safety dry-run).

For example, to simulate syncing from `CDev` into OneDrive, you could run

```powershell
Sync-Distinct -SourceA 'CDev' `
              -SourceB 'CUsersWorkstationAdminOneDriveDocumentsDev' `
              -WhatIf -Verbose
```

This will list all the file-copy and ACL-clone operations without making changes.  (Like the standard PowerShell `-WhatIf` output, it prints lines such as `Performing the operation Clone ACL on target CUsers…`.)

Once you are satisfied with the preview, run the same command without `-WhatIf` to actually copy files and replicate ACLs.  After running without `-WhatIf`, both directories will contain the same set of files, and each copied file’s ACL will have been cloned from the original.

Examples

 Basic sync (dry run)

  ```powershell
  Sync-Distinct -SourceA 'CDev' -SourceB 'DBackupDev' -WhatIf -Verbose
  ```

  This prints which files would be copied from `CDev` to `DBackupDev` (and vice versa) and which ACLs would be cloned, without copying.

 Actual sync

  ```powershell
  Sync-Distinct -SourceA 'CDev' -SourceB 'DBackupDev' -Verbose
  ```

  This performs the file copies and ACL updates. You should see verbose messages like Performing the operation Clone ACL on target ... for each file (confirming permissions were applied).

No special installation beyond copying the `.psm1` file is required.  Because the module supports `-WhatIf` and `-Verbose`, you can safely test its actions before committing changes.  (The underlying code uses PowerShell’s `SupportsShouldProcess` model, so that specifying `-WhatIf` automatically previews each copyclone action.)
