# TEST_PLAN.md

The TEST_PLAN.md outlines how we would verify the correctness of `Sync-Distinct`.  It includes both functional tests and edge cases, assuming automated tests (e.g. using Pester) or manual checks

 Basic functionality

   Create two empty temp directories. Run `Sync-Distinct`.  Expected No files to copy; directories remain empty.
   Put a set of files (e.g. file1.txt, file2.txt) in `SourceA`, leave `SourceB` empty. Run sync. Expected After running without `-WhatIf`, all files from A appear in B with identical contents and ACLs. Running with `-WhatIf` shows the same file names in output (simulate mode).

 Reverse direction

   Put files only in `SourceB` (e.g. file3.txt) and not in `SourceA`. Sync. Expected Files from B appear in A.

 Overlap and distinct

   Place some common files in both (e.g. fileX.txt present in A and B), and some unique to each. After sync, all files should be in both directories. Existing common files should be unchanged (no duplication). Unique files should be copied. Verify that ACL of a newly-copied file matches the source (e.g. compare `Get-Acl`).

 Nested directories

   Test with subfolders. For example, `SourceAsubfile.txt` exists, `SourceBsub` does not. Sync should create the `sub` folder in B and copy `file.txt` into it.

 File name conflicts

   (If applicable) If a file has the same name in both but different contents, current logic treats them as “common” and does nothing. Test this scenario. We may consider adding a test for this e.g. `file.txt` in A (content A) and `file.txt` in B (content B). Verify that neither is overwritten. (This behavior should be documented, or code adapted if conflict resolution is desired.)

 Permissions (ACL)

   On a system that supports ACLs (e.g. NTFS), set a non-default ACL on a file in `SourceA` (e.g. grant a user specific permission). After sync, check that the copied file in `SourceB` has the same ACL entries. This verifies `Copy-Acl`. (Likewise test copying from B to A.)

 Flags behavior

   Run with `-WhatIf` and confirm no files are actually created or changed. The output should list all operations with What if prefix (see standard behavior).
   Run with and without `-Verbose` to ensure verbose mode produces appropriate messages (each file copy and ACL clone).
   Test that if one of the source paths does not exist, the script produces a clear error message (and does not attempt partial sync).

 Error handling

   Simulate a failure condition e.g. make a file in `SourceA` read-only or locked. The script should report an error for that file but continue processing others (we should verify no unhandled exceptions crash the script). Ideally, we catch copy errors and log them.

 Performanceregression

   For a large directory tree, measure that all expected files are copied. (Not necessary for correctness, but as a sanity check or benchmark.)

Testing Tools We recommend using Pester (the PowerShell testing framework) to automate these tests. Pester tests would mock file system operations or use Temp folders, and could check results of `Sync-Distinct`.  For example, Pester can verify that after running the sync, directory contents match expected, and that ACLs were set.  (Pester has built-in support for testing script modules.) Manual tests as described above would also validate functionality.
