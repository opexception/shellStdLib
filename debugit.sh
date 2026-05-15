#!/bin/sh

# debugit.sh
#
# POSIX-compatible debug logging helper.
#
# Source this file to use debugit from another shell script:
#   . ./debugit.sh
#   debug_level=3
#   debugit INFO "Starting work"
#
# It can also be run directly:
#   DEBUG_LEVEL=3 ./debugit.sh INFO "Starting work"

: "${debug_level:=${DEBUG_LEVEL:-1}}"

debugit_usage()
{
    printf '%s\n' "usage: debugit LEVEL MESSAGE..."
    printf '%s\n' "levels: ERROR, WARNING, INFO, DEBUG"
    printf '%s\n' "debug_level: 0=silent, 1=errors, 2=warnings, 3=info, 4=debug"
}

debugit()
{
    if [ "$#" -lt 1 ]; then
        printf '%s\n' "debugit: missing message level" >&2
        return 2
    fi

    case ${debug_level:-1} in
        0|1|2|3|4)
            ;;
        *)
            printf '%s\n' "debugit: invalid debug_level '${debug_level}'" >&2
            return 2
            ;;
    esac

    case $1 in
        ERROR|error)
            debugit_name=ERROR
            debugit_threshold=1
            debugit_stream=2
            ;;
        WARNING|warning|WARN|warn)
            debugit_name=WARNING
            debugit_threshold=2
            debugit_stream=1
            ;;
        INFO|info)
            debugit_name=INFO
            debugit_threshold=3
            debugit_stream=1
            ;;
        DEBUG|debug)
            debugit_name=DEBUG
            debugit_threshold=4
            debugit_stream=1
            ;;
        -h|--help)
            debugit_usage
            return 0
            ;;
        *)
            printf '%s\n' "debugit: invalid message level '$1'" >&2
            return 1
            ;;
    esac

    shift

    if [ "$debug_level" -lt "$debugit_threshold" ]; then
        return 0
    fi

    if [ "$debugit_stream" -eq 2 ]; then
        printf '%s: %s\n' "$debugit_name" "$*" >&2
    else
        printf '%s: %s\n' "$debugit_name" "$*"
    fi
}

if (return 0 2>/dev/null); then
    return 0
fi

if [ "$#" -eq 0 ]; then
    debugit_usage
else
    debugit "$@"
fi
