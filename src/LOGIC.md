# LOGIC.md

Purpose LOGIC.md explains the step-by-step logic of the `Sync-Distinct` script in plain English (and some symbolic form).  It outlines how the script computes differences and performs the sync, including helper functions.

Steps The script proceeds roughly as follows

1. Parameter Input Read the `SourceA` and `SourceB` folder paths from the parameters. Verify that both are valid directories (error if not). Normalize paths (e.g. remove trailing backslashes).

2. Gather File Lists Recursively get all files under `SourceA` and under `SourceB` (e.g. with `Get-ChildItem -Recurse`). Compute their relative paths by subtracting the base folder.

    Let RA = set of relative file paths from `SourceA`.
    Let RB = set of relative file paths from `SourceB`.

3. Compute Differences Find which files are unique to each folder.

    UniqueA = RA – RB  (files in A but not in B)
    UniqueB = RB – RA  (files in B but not in A)

   Equivalently, the symmetric difference of the sets gives all distinct files (RA ∪ RB) – (RA ∩ RB). But we treat each side separately for copying.

4. Copy Files from A to B For each relative path `p` in UniqueA

    Compute full source path `src = Join-Path $SourceA $p`.
    Compute target path `dest = Join-Path $SourceB $p`.
    Ensure the target directory (`Split-Path $dest`) exists (create it if needed).
    If `ShouldProcess($dest, copy file from $src)` (automatically honoring `-WhatIf`), then perform `Copy-Item $src $dest -Force`.
    After copying, call the helper `Copy-Acl($src, $dest)` to clone the permissions from the source file to the copied file.

5. Copy Files from B to A Similarly, for each path `p` in UniqueB copy `SourceBp` to `SourceAp` and then clone ACL from B to A.  (If the script is intended one-way, this step might be omitted; the final design should clarify whether sync is bidirectional.  In either case, the process is symmetrical.)

6. Helper Logic – Copy-Acl The script defines a function `Copy-Acl($sourceFile, $destFile)` which does

   ```powershell
   $acl = Get-Acl -Path $sourceFile
   Set-Acl -Path $destFile -AclObject $acl
   ```

   In verbose mode it writes `Performing the operation Clone ACL on target $destFile`. This uses PowerShell’s built-in ACL cmdlets to replicate permissions exactly.

7. Helper Logic – Copy-Replica The function `Copy-Replica($src, $dest)` is a wrapper that ensures the directory exists, copies the file, and then calls `Copy-Acl`. It encapsulates the file-copy-with-metadata process. (For example, it may preserve file attributes or timestamps if needed.)

8. Output For each copy or ACL operation, `Write-Verbose` or `ShouldProcess` generates output. If `-WhatIf` was used, the operations are not executed but still reported as “What if Performing the operation ...” (see ).  Otherwise, actual copying and ACL setting occur. At the end, the script may optionally summarize how many files were copied.

9. End State When done, every file that was unique to one side has been replicated to the other side with the same contents and ACLs.  Files that existed on both sides already are left untouched (no overwriting or deleting in this “distinct sync” mode).

Key Logic Points

 File paths are compared relative to their base folders.  For example, if `SourceA = CDev` and it contains `CDevsubfile.txt` while `SourceB = DBackupDev` does not contain `DBackupDevsubfile.txt`, then `subfile.txt` is in UniqueA and gets copied to the B side.
 Each copy is done with `-Force` to overwrite any existing file at the destination.
 The script uses `$PSCmdlet.ShouldProcess(...)` (enabled by `[CmdletBinding(SupportsShouldProcess)]`) around each operation, so that `-WhatIf` and `-Confirm` work correctly.  In effect, before copying or cloning ACL, the script checks

  ```powershell
  if ($PSCmdlet.ShouldProcess($destPath, Copy file or ACL)) {
      # perform action
  }
  ```

  This is the recommended pattern to support safe execution.

Overall, the logic is (List files) → (compute set differences) → (for each new file, copy it) → (clone permissions on each copy). The helper functions `Copy-Replica` and `Copy-Acl` factor out the detailed steps for copying and permission replication, making the main flow clear. No non-idempotent actions (like deletions) are performed – the script only adds missing files.
