#!/usr/bin/env bash
# @file maintenance-reminder.sh
# @author Cody Sork <codysork@gmail.com> with help from ChatGPT
# @created 2026-11-01
# @modified 2026-11-30
# @description Sends a notification when the computer or server is due for
#              maintenance.
#
# A target is due once its record is at least DAYS_DUE old. A pending mark
# makes the target due on every run until the maintenance script resets it.
# AI-generated documentation (not reviewed by a human)
# Missing or empty records are initialized to the current time and treated as
# due immediately.
#
# Run:
#   ./maintenance-reminder.sh
#
# Configuration can be overridden in the environment, for example:
#   DAYS_DUE=14 SERVER= ./maintenance-reminder.sh

set -uo pipefail

#------------------------------------------------------------------------------
# Constants
#------------------------------------------------------------------------------

# AI-generated code (unreviewed by a human)
DEFAULT_DAYS_DUE=6
MAX_DAYS_DUE=36500
SECONDS_PER_DAY=86400

STATE_VALUE=""
STATE_CHECK_RESULT=""

#------------------------------------------------------------------------------
# Configuration helpers
#------------------------------------------------------------------------------

parse_config_args() {
    CONFIG_FILE="${USER_SCRIPTS_CONFIG:-}"
    SCRIPT_ARGS=()

    while (($#)); do
        case "$1" in
            --config-file|-c)
                if (($# < 2)) || [[ -z "$2" ]]; then
                    printf 'Error: %s requires a config file.\n' "$1" >&2
                    exit 2
                fi
                CONFIG_FILE=$2
                shift 2
                ;;
            --config-file=*)
                CONFIG_FILE=${1#*=}
                if [[ -z "$CONFIG_FILE" ]]; then
                    printf 'Error: --config-file requires a config file.\n' >&2
                    exit 2
                fi
                shift
                ;;
            -h|--help)
                printf 'Usage: %s [-c|--config-file FILE] [-h|--help]\n' "$0"
                exit 0
                ;;
            *)
                SCRIPT_ARGS+=("$1")
                shift
                ;;
        esac
    done
}

# @description Finds the first readable config file in the installed, legacy,
#   and repository locations, in that order.
# @param $1 Repository root, where the config template lives in local/config.
resolve_config_file() {
    local repo_dir=$1
    local config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/user-scripts"
    local candidate

    for candidate in \
        "$config_dir/config" \
        "$config_dir/config.conf" \
        "$repo_dir/local/config"; do
        if [[ -r "$candidate" ]]; then
            printf '%s\n' "$candidate"
            return 0
        fi
    done

    return 1
}

# @description Loads the chosen config, falling back to the first readable
#   default when no file was requested explicitly.
# @param $1 Directory containing the repository config template.
# @return 0; a requested but unreadable file is reported and exits 1.
load_config() {
    local repo_dir=$1
    local path=${CONFIG_FILE:-}

    if [[ -z "$path" ]]; then
        path=$(resolve_config_file "$repo_dir") || return 0
        [[ -n "$path" ]] || return 0
    fi

    if [[ ! -r "$path" ]]; then
        printf 'Error: Config file is not readable: %s\n' "$path" >&2
        exit 1
    fi

    # shellcheck disable=SC1090
    source "$path"
    export USER_SCRIPTS_CONFIG="$path"
}

#------------------------------------------------------------------------------
# Functions
#------------------------------------------------------------------------------

info() {
    printf '%s\n' "$1" >&2
}

warn() {
    printf 'WARNING: %s\n' "$1" >&2
}

error() {
    printf 'ERROR: %s\n' "$1" >&2
    exit 1
}

clock() {
    date +%s
}

# @description Converts a day count to seconds, capping oversized values so
#   the interval arithmetic stays bounded.
# @param $1 Number of days.
# @return 0; prints the interval in seconds.
to_seconds() {
    local days=$1

    if (( 10#$days > MAX_DAYS_DUE )); then
        printf 'DAYS_DUE "%s" exceeds %s; using %s.\n' \
            "$days" "$MAX_DAYS_DUE" "$MAX_DAYS_DUE" >&2
        days=$MAX_DAYS_DUE
    fi

    printf '%s\n' "$((10#$days * SECONDS_PER_DAY))"
}

# @description Loads config, applies defaults, validates DAYS_DUE, and chooses
#   the local state paths.
# @return 0; exits 1 when a requested config is unreadable.
# AI-generated code (unreviewed by a human)
read_settings() {
    local repo_dir

    repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
    load_config "$repo_dir"

    DAYS_DUE=${DAYS_DUE:-$DEFAULT_DAYS_DUE}
    SERVER=${SERVER-sork.local}
    SERVER_USER=${SERVER_USER-cody}
    SSH_TIMEOUT=${SSH_TIMEOUT:-5}
    REMOTE_STATE_DIR=${REMOTE_STATE_DIR:-.local/state/arch-maintenance}
    STATE_DIR=${STATE_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/arch-maintenance}

    LAST_REMINDER="$STATE_DIR/last-reminder"
    PENDING="$STATE_DIR/pending"

    if [[ ! "$DAYS_DUE" =~ ^[0-9]+$ ]]; then
        printf 'Invalid DAYS_DUE "%s"; using %s.\n' \
            "$DAYS_DUE" "$DEFAULT_DAYS_DUE" >&2
        DAYS_DUE=$DEFAULT_DAYS_DUE
    fi

    if [[ -n "$SERVER" && -z "$SERVER_USER" ]]; then
        warn "SERVER_USER is not set; skipping remote maintenance."
        SERVER=""
    fi
}

# @description Runs a command on the remote host with a non-interactive SSH
#   connection.
# @param $1 Remote host.
# @param $@ Command and arguments to run remotely.
# @return The ssh exit status.
# AI-generated code (unreviewed by a human)
remote_ssh() {
    local address=$1
    shift

    ssh \
        -o BatchMode=yes \
        -o ConnectTimeout="$SSH_TIMEOUT" \
        "$SERVER_USER@$address" "$@"
}

# @description Creates the target's state folder when it is missing.
# @param $1 Target address: localhost or the remote host.
# @return 0 when the folder exists; 1 when remote creation fails. Local
#   creation failures exit via error.
# AI-generated code (unreviewed by a human)
conditional_make_state_folder() {
    local address=$1

    if [[ "$address" == "localhost" ]]; then
        if [[ ! -d "$STATE_DIR" ]]; then
            info "Creating state directory: $STATE_DIR"

            mkdir -p "$STATE_DIR" ||
                error "Failed to create state directory: $STATE_DIR"
        fi
        return 0
    fi

    remote_ssh "$address" bash -s -- "$REMOTE_STATE_DIR" <<'REMOTE'
state_dir="$HOME/$1"

if [[ ! -d "$state_dir" ]]; then
    mkdir -p "$state_dir" || exit 1
fi
REMOTE
}

# @description Reads one target's pending marker or last-reminder value.
# @param $1 Transport: file for localhost, ssh for the remote host.
# @param $2 Target address.
# @return 0 and prints pending, missing, or the stored timestamp; nonzero when
#   a local file or SSH read fails.
read_state() {
    local transport=$1
    local address=$2
    local value

    if [[ "$transport" == "file" ]]; then
        if [[ -f "$PENDING" ]]; then
            printf 'pending\n'
        elif [[ -s "$LAST_REMINDER" ]]; then
            value=$(<"$LAST_REMINDER") || return 1
            printf '%s\n' "$value"
        else
            printf 'missing\n'
        fi
        return
    fi

    remote_ssh "$address" bash -s -- "$REMOTE_STATE_DIR" <<'REMOTE'
state_dir="$HOME/$1"
pending="$state_dir/pending"
last_reminder="$state_dir/last-reminder"

if [[ -f "$pending" ]]; then
    printf 'pending\n'
elif [[ -s "$last_reminder" ]]; then
    value=$(<"$last_reminder") || exit 1
    printf '%s\n' "$value"
else
    printf 'missing\n'
fi
REMOTE
}

# @description Creates a missing last-reminder record set to the current time.
# @param $1 Transport: file for localhost, ssh for the remote host.
# @param $2 Target address.
# @param $3 Current Unix time.
# @return 0 on success; local failures exit 1, remote failures return 1.
initialize_record() {
    local transport=$1
    local address=$2
    local now=$3

    if [[ "$transport" == "file" ]]; then
        printf '%s\n' "$now" > "$LAST_REMINDER" ||
            error "Failed to initialize local countdown."
        return 0
    fi

    remote_ssh "$address" bash -s -- "$REMOTE_STATE_DIR" "$now" <<'REMOTE'
state_dir="$HOME/$1"

mkdir -p "$state_dir" || exit 1
printf '%s\n' "$2" > "$state_dir/last-reminder" || exit 1
REMOTE
}

# @description Marks one target as pending so the reminder repeats until the
#   maintenance script resets it.
# @param $1 Transport: file for localhost, ssh for the remote host.
# @param $2 Target address.
# @return 0 on success; local failures exit 1, remote failures return 1.
mark_pending() {
    local transport=$1
    local address=$2

    if [[ "$transport" == "file" ]]; then
        touch "$PENDING" ||
            error "Could not mark local maintenance as pending."
        return 0
    fi

    remote_ssh "$address" bash -s -- "$REMOTE_STATE_DIR" <<'REMOTE'
state_dir="$HOME/$1"

mkdir -p "$state_dir" || exit 1
touch "$state_dir/pending" || exit 1
REMOTE
}

# @description Checks one target's state and sets STATE_CHECK_RESULT to a
#   token that notify can render.
# @param $1 Target address: localhost or the remote host.
# @param $2 Transport: file for localhost, ssh for the remote host.
# @param $3 Current Unix time.
# @param $4 Maintenance interval in seconds.
# @return 0; problems are reported and reflected in STATE_CHECK_RESULT.
# AI-generated code (unreviewed by a human)
check() {
    local address=$1
    local transport=$2
    local now=$3
    local interval=$4
    local label="Local maintenance"
    local last

    if [[ "$address" != "localhost" ]]; then
        label="Remote maintenance"
    fi

    if ! STATE_VALUE=$(read_state "$transport" "$address"); then
        if [[ "$transport" == "file" ]]; then
            warn "Could not read local maintenance timestamp."
        else
            info "Server unavailable. Skipping remote maintenance check."
        fi
        STATE_CHECK_RESULT="unreachable"
        return 0
    fi

    if [[ "$STATE_VALUE" == "pending" ]]; then
        info "$label is already pending."
        STATE_CHECK_RESULT="pending"
        return 0
    fi

    if [[ -z "$STATE_VALUE" || "$STATE_VALUE" == "missing" ]]; then
        info "$label record is missing; initializing and treating as due."

        if ! initialize_record "$transport" "$address" "$now"; then
            warn "Could not initialize remote maintenance countdown."
            STATE_CHECK_RESULT="unreachable"
            return 0
        fi

        if ! mark_pending "$transport" "$address"; then
            warn "Could not mark remote maintenance as pending."
            STATE_CHECK_RESULT="unreachable"
            return 0
        fi

        info "$label is due."
        STATE_CHECK_RESULT="due"
        return 0
    fi

    if [[ ! "$STATE_VALUE" =~ ^[0-9]+$ ]]; then
        warn "$label: invalid timestamp '$STATE_VALUE'."
        STATE_CHECK_RESULT="invalid"
        return 0
    fi

    last=$((10#$STATE_VALUE))

    if (( last > now )); then
        warn "$label: timestamp is in the future."
        STATE_CHECK_RESULT="future"
        return 0
    fi

    if (( now - last < interval )); then
        info "$label is not due yet."
        STATE_CHECK_RESULT="not-due"
        return 0
    fi

    info "$label is due."

    if ! mark_pending "$transport" "$address"; then
        warn "Could not mark remote maintenance as pending."
        STATE_CHECK_RESULT="unreachable"
        return 0
    fi

    STATE_CHECK_RESULT="due"
}

# @description Logs one target's result and displays the matching desktop
#   notification.
# @param $1 Target address: localhost or the remote host.
# @param $2 Result token from check.
notify() {
    local address=$1
    local result=$2
    local target="Local"
    local urgency="low"
    local title
    local body

    if [[ "$address" != "localhost" ]]; then
        target="Remote"
    fi

    case "$result" in
        due|pending)
            urgency="normal"
            title="$target Maintenance Due"
            body="Time to run maintenance on $address."
            ;;
        not-due)
            title="$target Maintenance: Good to Go!"
            body="No maintenance is currently due on $address."
            ;;
        *)
            title="$target Maintenance: Unknown"
            body="Could not determine maintenance status for $address."
            ;;
    esac

    info "$title: $body"

    if ! command -v notify-send >/dev/null 2>&1; then
        warn "notify-send is not installed; notification not displayed."
        return 0
    fi

    notify-send \
        -a "maintenance-reminder.sh" \
        -u "$urgency" \
        "$title" \
        "$body" ||
        warn "notify-send failed; notification not displayed."
}

#------------------------------------------------------------------------------
# Main Flow
#------------------------------------------------------------------------------

# @description Checks the local target and the configured remote target, then
#   sends one notification for each.
# @return Does not return; exits 0 after sending notifications.
main() {
    local now
    local interval

    read_settings
    now=$(clock) || error "Could not read the current time."
    interval=$(to_seconds "$DAYS_DUE")

    conditional_make_state_folder "localhost"
    check localhost file "$now" "$interval"
    notify localhost "$STATE_CHECK_RESULT"

    if [[ -n "$SERVER" ]]; then
        conditional_make_state_folder "$SERVER"
        check "$SERVER" ssh "$now" "$interval"
        notify "$SERVER" "$STATE_CHECK_RESULT"
    fi

    exit 0
}

#------------------------------------------------------------------------------
# Entry
#------------------------------------------------------------------------------

parse_config_args "$@"
set -- "${SCRIPT_ARGS[@]}"
unset SCRIPT_ARGS
main
