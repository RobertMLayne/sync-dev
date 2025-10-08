**Section 3: Canonical Files & Artifacts**

> *Defines the essential project artifacts and their roles—your reference backbone for DevSync.*

---

1. **README.md**

   * **Location:** `src/README.md`
   * **Purpose:**

     * High-level overview of DevSync’s mission, installation, usage examples, and flags.
     * Quick-start examples illustrating typical invocations:

       ```powershell
       Import-Module .\DevSync.psm1 -Force
       DevSync -SourceA C:\Dev -SourceB D:\Backup -Verbose
       ```
   * **Contents:**

     * Project name, version badge
     * Synopsis paragraph
     * Installation instructions
     * Parameter reference table (`-SourceA`, `-SourceB`, `-ReplicateBoth`, `-WhatIf`, `-Verbose`)
     * Links to LOGIC.md, CONFIG.json, and CHANGELOG.md

2. **LOGIC.md**

   * **Location:** `src/LOGIC.md`
   * **Purpose:** Plain-English & symbolic representation of the program flow, decoupled from code syntax.
   * **Sections:**

     1. **Inventory Phase:**

        * `For each Root ∈ {A,B}`
        * Build table of `(RelPath, FullPath, Hash)`
     2. **Add-Only Sync:**

        * `AddToB = TblA \ TblB by RelPath` → copy & clone ACL
        * `AddToA = TblB \ TblA by RelPath` → copy & clone ACL
     3. **Collision Handling:**

        * If same RelPath & HashA ≠ HashB:

          * Copy-Replica A→B (`…_from-A`)
          * If `-ReplicateBoth`, also B→A (`…_from-B`)
     4. **Logging & Safety:**

        * Transcript start/stop
        * `ShouldProcess` guard on ACL cloning
        * `-WhatIf` dry run coverage
   * **Format:** numbered steps + minimal pseudo-code + diagram link (if added)

3. **CONFIG.json**

   * **Location:** `src/CONFIG.json`
   * **Purpose:** Externalize defaults & filters for easy tweaking.
   * **Example Fields:**

     ```json
     {
       "TimestampFormat": "yyyyMMdd_HHmmss",
       "ReplicaSuffixFromA": "from-A",
       "ReplicaSuffixFromB": "from-B",
       "IncludePatterns": ["*"],
       "ExcludePatterns": ["*.tmp","*.log"]
     }
     ```
   * **Usage:** Load at script start; override suffix tags, path filters, timestamp format.

4. **CHANGELOG.md**

   * **Location:** `CHANGELOG.md` (repo root)
   * **Purpose:** Chronicle every version’s changes, following [Keep a Changelog](https://keepachangelog.com/) style.
   * **Structure:**

     * `## [Unreleased]`
     * `### Added`, `### Changed`, `### Fixed`, etc.
     * Date-stamp each release (`## [1.0.0] - 2025-06-21`)

5. **TEST\_PLAN.md**

   * **Location:** `tests/TEST_PLAN.md`
   * **Purpose:** Outline test scenarios (dry-run vs real copy, ACL checks, collision cases, filters) and expected outcomes.

6. **Project Folder Structure**

   ```
   C:\Users\…\DevSync\
   ├── src\
   │   ├── DevSync.psm1
   │   ├── README.md
   │   ├── LOGIC.md
   │   ├── CONFIG.json
   ├── tests\
   │   ├── TEST_PLAN.md
   │   └── [future test scripts]
   ├── CHANGELOG.md
   └── .gitignore
   ```

7. **Optional “project\_vault”**

   * **Purpose:** Archive large canonical recaps for context reloads.
   * **Contents:** zipped recaps, deep-dive docs (e.g., `DevSync-Canonical-Recap-2025-06-21.pdf`)

---

**Review Section 3:**
Do these artifacts and their organization match your vision? Any additions or refinements before moving on to **Section 4: Key Implementations**?
