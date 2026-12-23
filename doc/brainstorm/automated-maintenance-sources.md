# Automated Maintenance Sources

## Repository inputs

- `all/arch-maintenance.sh` - maintenance report; clears the pending marker unconditionally at the end of
  a run.
- `all/maintenance-reminder.sh` - due and reminder logic over local and SSH-remote state.
- `all/backup.sh` - creates backup archives.
- `all/git-checker.sh` - repository status scan.
- `local/config` - config template (`BACKUP_DIR`, `GIT_CHECKER`, `STATE_DIR`, `DAYS_DUE`, `SERVER`,
  `SEARCH_DIR`, `IGNORE_DIRS`).
- `GLOSSARY.md` - Maintenance, Backup, and Git vocabulary.
- `spec/` - per-script specs.
- `tests/` - Bash test harness; run with `bash tests/run.sh`.
- `doc/TEST_PLAN.md` - test plan.

## Tracker

- https://github.com/codysork/Personal-Scripts/issues/1 - architecture-debt map issue.
- Issues #2-#7 - wayfinding sub-issues.
- Issue #8 - maintenance-state reset defect, created during this brainstorm.

## Environment observations on this machine

- The pending marker was set since Dec 7, the last reminder was Nov 30, and the newest backup was Nov 2
  (51 days old, over the 30-day limit).
- `btrfs` is missing; `timeshift`, `fwupdmgr`, `checkupdates`, `paccache`, `notify-send`, and
  `/usr/local/bin/git-checker.sh` are present.
- `gh` 2.106.1 is installed and authenticated as `codysork`; the token lacks the `read:org` scope.

## Methods

- `16.05-outcome-contract` - used for the issue-creation task.
- Grilling with documentation (`16.02-grill-with-docs`) - interview method for the design questions.
