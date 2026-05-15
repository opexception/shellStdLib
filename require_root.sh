#!/bin/sh

# require_root.sh
#
# POSIX-compatible helper for scripts that require root privileges.
#
# Source this file to use require_root from another shell script:
#   . ./require_root.sh
#   require_root || exit $?
#
# It can also be run directly:
#   ./require_root.sh

require_root()
{
    if [ "$(id -u)" -eq 0 ]; then
        return 0
    fi

    if [ "$#" -gt 0 ]; then
        printf '%s\n' "$*" >&2
    else
        printf '%s\n' "This command must be run as root." >&2
    fi

    return 1
}

if (return 0 2>/dev/null); then
    return 0
fi

require_root "$@"
exit $?
