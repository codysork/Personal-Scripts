#!/usr/bin/env bash
# @description Regression tests for the maintenance completion step: finishing
#              a run must clear the pending marker and refresh the
#              last-reminder timestamp.
# AI-generated documentation (not reviewed by a human)

# @description Prepares the scratch config and command shims the maintenance
#   script needs to reach its completion step, then seeds a pending marker and
#   an old last-reminder timestamp.
# @return 0.
# AI-generated code (unreviewed by a human)
prepare_maintenance_completion_run() {
    local config="$SCRATCH/maintenance-config"
    local shim
    for shim in pacman checkupdates paccache systemctl journalctl fwupdmgr \
        btrfs findmnt git-checker; do
        write_shim "$shim" <<'EOF'
#!/bin/sh
exit 0
EOF
    done
    cat > "$config" <<EOF
BACKUP_DIR="$SCRATCH/out"
ARCHIVE_HEADER="scratch-backup"
STATE_DIR="$SCRATCH/state"
MAX_BACKUP_AGE_DAYS="30"
MIN_SNAPSHOTS="3"
MAX_SNAPSHOT_AGE_DAYS="30"
GIT_CHECKER="$STUB_BIN/git-checker"
EOF
    : > "$SCRATCH/state/pending"
    printf '1\n' > "$SCRATCH/state/last-reminder"
    USER_SCRIPTS_CONFIG="$config"
}

# @description Verifies that a completed run removes the pending marker so the
#   reminder does not keep reporting maintenance as pending.
# @return Status of the final assertion: 0 on pass, 1 on failure.
# AI-generated code (unreviewed by a human)
test_maintenance_completion_clears_pending() {
    prepare_maintenance_completion_run
    run_script "all/arch-maintenance.sh"
    assert_file_absent "$SCRATCH/state/pending"
}

# @description Verifies that a completed run refreshes last-reminder so the next
#   check measures the interval from the completion time.
# @return Status of the final assertion: 0 on pass, 1 on failure.
# AI-generated code (unreviewed by a human)
test_maintenance_completion_refreshes_last_reminder() {
    local recorded outcome
    prepare_maintenance_completion_run
    run_script "all/arch-maintenance.sh"
    recorded=$(<"$SCRATCH/state/last-reminder")
    if [[ ${recorded:-0} -gt 1 ]]; then
        outcome=refreshed
    else
        outcome=stale
    fi
    assert_eq "refreshed" "$outcome"
}
