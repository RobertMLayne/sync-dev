# CHANGELOG.md

We follow a [“Keep a Changelog”](httpskeepachangelog.com) style.  Each version has an entry with sections like Added, Changed, etc.  Our initial (1.0.0) entry describes the completed functionality and notes any renamingrefactoring that occurred during development.

```
# Changelog

## [1.0.0] - 2025-06-21

### Added
- Initial release of SyncDistinct.psm1.  Implements synchronization of unique files between two directories. Files present in one directory and not the other are copied accordingly, then their ACLs are cloned so that permissions match on both sides. Supports the `Sync-Distinct` cmdlet with parameters `-SourceA` and `-SourceB`, as well as `-Verbose` and `-WhatIf` flags.

### Changed (from earlier drafts)
- Function renames The helper functions were renamed for clarity. The original `CloneAcl` function was renamed to `Copy-Acl`, and the old `CopyFileWithPermissions` routine was refactored into `Copy-Replica`.
- Parameter renaming The folder parameters were standardized to `SourceA``SourceB` (from earlier drafts like `Primary``Mirror`). This makes the roles symmetric.
- Restructuring File-listing and difference logic were refactored into clear steps; repeated code was consolidated into the helpers above.

(No prior public versions; these are non-breaking renames made during final cleanup before v1.0.0.)
```

This changelog entry shows the initial release date and version. We grouped changes under Added (new features in 1.0.0) and Changed (key renamingsrefactoring).  We followed the guideline that the latest version is listed first and categorized changes for readability.  Notably, since these renames were made before v1.0.0 was released, we mention them under “Changed” with a note that they apply to internal drafts. Future versions would similarly list new features or breaking changes (e.g. if functions or parameters were renamed again, the Major version would be bumped under [SemVer rules].