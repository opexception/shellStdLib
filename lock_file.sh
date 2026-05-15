#!/bin/sh

# lock_file.sh
#
# POSIX-compatible lock helper using atomic mkdir.
#
# Source this file to use lock_file and unlock_file from another shell script:
#   . ./lock_file.sh
#   lock_file "/tmp/work" 60 || exit $?
#   trap 'unlock_file' EXIT HUP INT TERM
#
# It can also be run directly to hold a lock while a command runs:
#   ./lock_file.sh "/tmp/work" -- command arg...

: "${LOCK_FILE_DIR:=/tmp}"
: "${LOCK_FILE_TIMEOUT:=60}"

lock_file_path()
{
    if [ "$#" -lt 1 ] || [ -z "$1" ]; then
        printf '%s\n' "lock_file: missing file name" >&2
        return 2
    fi

    lock_file_base=${1##*/}

    if [ -z "$lock_file_base" ]; then
        printf '%s\n' "lock_file: invalid file name '$1'" >&2
        return 2
    fi

    LOCK_FILE="${LOCK_FILE_DIR%/}/${lock_file_base}.lck"
    printf '%s\n' "$LOCK_FILE"
}

lock_file_owner()
{
    lock_file_owner_path=$1

    if [ -f "$lock_file_owner_path/owner" ]; then
        IFS= read -r lock_file_owner_line < "$lock_file_owner_path/owner"
        printf '%s\n' "$lock_file_owner_line"
    else
        printf '%s\n' "unknown owner"
    fi
}

lock_file()
{
    if [ "$#" -lt 1 ]; then
        printf '%s\n' "usage: lock_file FILE [TIMEOUT_SECONDS]" >&2
        return 2
    fi

    lock_file_target=$1
    lock_file_timeout=${2:-$LOCK_FILE_TIMEOUT}

    case $lock_file_timeout in
        ''|*[!0-9]*)
            printf '%s\n' "lock_file: invalid timeout '$lock_file_timeout'" >&2
            return 2
            ;;
    esac

    lock_file_lock=$(lock_file_path "$lock_file_target") || return $?
    lock_file_count=0

    while ! mkdir "$lock_file_lock" 2>/dev/null; do
        if [ "$lock_file_count" -ge "$lock_file_timeout" ]; then
            printf '%s\n' "lock_file: timed out waiting for $lock_file_lock ($(lock_file_owner "$lock_file_lock"))" >&2
            return 1
        fi

        sleep 1
        lock_file_count=$((lock_file_count + 1))
    done

    LOCK_FILE=$lock_file_lock
    {
        printf 'user=%s\n' "${USER:-unknown}"
        printf 'pid=%s\n' "$$"
        printf 'created=%s\n' "$(date '+%Y-%m-%d %H:%M:%S %z')"
        printf 'target=%s\n' "$lock_file_target"
    } > "$LOCK_FILE/owner" || {
        rmdir "$LOCK_FILE" 2>/dev/null
        printf '%s\n' "lock_file: unable to write owner file '$LOCK_FILE/owner'" >&2
        return 1
    }

    return 0
}

unlock_file()
{
    unlock_file_lock=${1:-${LOCK_FILE:-}}

    if [ -z "$unlock_file_lock" ]; then
        printf '%s\n' "unlock_file: no lock specified" >&2
        return 2
    fi

    if [ ! -d "$unlock_file_lock" ]; then
        return 0
    fi

    if [ -f "$unlock_file_lock/owner" ]; then
        unlock_file_pid=$(awk -F= '$1 == "pid" { print $2; exit }' "$unlock_file_lock/owner")
        if [ -n "$unlock_file_pid" ] && [ "$unlock_file_pid" != "$$" ]; then
            printf '%s\n' "unlock_file: refusing to remove lock owned by pid $unlock_file_pid" >&2
            return 1
        fi
    fi

    rm -f "$unlock_file_lock/owner" || return 1
    rmdir "$unlock_file_lock" 2>/dev/null || return 1

    if [ "${LOCK_FILE:-}" = "$unlock_file_lock" ]; then
        LOCK_FILE=
    fi
}

lock_file_usage()
{
    printf '%s\n' "usage: lock_file.sh FILE [TIMEOUT_SECONDS] -- command [arg...]"
    printf '%s\n' "       lock_file.sh FILE [TIMEOUT_SECONDS]"
}

if (return 0 2>/dev/null); then
    return 0
fi

if [ "$#" -lt 1 ] || [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
    lock_file_usage
    exit 2
fi

lock_file_target=$1
shift

lock_file_timeout=$LOCK_FILE_TIMEOUT
if [ "$#" -gt 0 ] && [ "$1" != "--" ]; then
    lock_file_timeout=$1
    shift
fi

lock_file "$lock_file_target" "$lock_file_timeout" || exit $?
trap 'unlock_file' EXIT
trap 'unlock_file; exit 1' HUP INT TERM

if [ "$#" -gt 0 ] && [ "$1" = "--" ]; then
    shift
fi

if [ "$#" -gt 0 ]; then
    "$@"
    lock_file_status=$?
else
    lock_file_status=0
fi

exit "$lock_file_status"
