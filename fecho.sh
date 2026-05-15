#!/bin/sh

# fecho.sh
#
# POSIX-compatible terminal text formatting helpers.
#
# Source this file to use fecho from another shell script:
#   . ./fecho.sh
#   fecho -b "Important:" -n " check the logs"
#
# It can also be run directly:
#   ./fecho.sh -b "Important:" -n " check the logs"

fecho_init()
{
    if [ "${FONT_INIT+x}" ]; then
        return 0
    fi

    FONT_INIT=1
    FONT_ENABLE=0
    FONT_NORM=
    FONT_BOLD=
    FONT_INV=
    FONT_UL=
    FONT_NOUL=

    if [ ! -t 1 ] || [ -z "${TERM:-}" ] || ! command -v tput >/dev/null 2>&1; then
        return 0
    fi

    FONT_NORM=$(tput sgr0 2>/dev/null) || FONT_NORM=
    FONT_BOLD=$(tput bold 2>/dev/null) || FONT_BOLD=
    FONT_INV=$(tput smso 2>/dev/null) || FONT_INV=
    FONT_UL=$(tput smul 2>/dev/null) || FONT_UL=
    FONT_NOUL=$(tput rmul 2>/dev/null) || FONT_NOUL=

    if [ -n "$FONT_BOLD$FONT_INV$FONT_UL" ]; then
        FONT_ENABLE=1
    fi
}

fecho_print()
{
    fecho_prefix=$1
    fecho_suffix=$2
    fecho_text=$3

    if [ "$FONT_ENABLE" -eq 1 ]; then
        printf '%s%s%s' "$fecho_prefix" "$fecho_text" "$fecho_suffix"
    else
        printf '%s' "$fecho_text"
    fi
}

fecho_require_text()
{
    fecho_option=$1
    shift

    if [ "$#" -gt 0 ]; then
        return 0
    fi

    printf '%s\n' "fecho: $fecho_option requires text" >&2
    return 1
}

fecho()
{
    fecho_init

    while [ "$#" -gt 0 ]; do
        case $1 in
            -b|--bold)
                fecho_option=$1
                shift
                fecho_require_text "$fecho_option" "$@" || return 2
                fecho_print "$FONT_BOLD" "$FONT_NORM" "$1"
                ;;
            -n|--normal)
                fecho_option=$1
                shift
                fecho_require_text "$fecho_option" "$@" || return 2
                printf '%s' "$1"
                ;;
            -i|--inverse)
                fecho_option=$1
                shift
                fecho_require_text "$fecho_option" "$@" || return 2
                fecho_print "$FONT_INV" "$FONT_NORM" "$1"
                ;;
            -u|--underline)
                fecho_option=$1
                shift
                fecho_require_text "$fecho_option" "$@" || return 2
                fecho_print "$FONT_UL" "$FONT_NOUL" "$1"
                ;;
            -bi|--bi|-ib|--ib)
                fecho_option=$1
                shift
                fecho_require_text "$fecho_option" "$@" || return 2
                fecho_print "$FONT_BOLD$FONT_INV" "$FONT_NORM" "$1"
                ;;
            -bu|--bu|-ub|--ub)
                fecho_option=$1
                shift
                fecho_require_text "$fecho_option" "$@" || return 2
                fecho_print "$FONT_BOLD$FONT_UL" "$FONT_NORM$FONT_NOUL" "$1"
                ;;
            -iu|--iu|-ui|--ui)
                fecho_option=$1
                shift
                fecho_require_text "$fecho_option" "$@" || return 2
                fecho_print "$FONT_INV$FONT_UL" "$FONT_NORM$FONT_NOUL" "$1"
                ;;
            -bui|-biu|-ubi|-uib|-ibu|-iub|--bui|--biu|--ubi|--uib|--ibu|--iub)
                fecho_option=$1
                shift
                fecho_require_text "$fecho_option" "$@" || return 2
                fecho_print "$FONT_BOLD$FONT_INV$FONT_UL" "$FONT_NORM$FONT_NOUL" "$1"
                ;;
            -h|--help)
                fecho_help
                return 0
                ;;
            --)
                shift
                while [ "$#" -gt 0 ]; do
                    printf ' %s' "$1"
                    shift
                done
                break
                ;;
            *)
                printf ' %s' "$1"
                ;;
        esac

        shift
    done

    printf '\n'
}

fecho_help()
{
    fecho -n "fecho = " -u "f" -n "ancy " -u "echo"
    printf '\n'
    printf '%s\n' "Use fecho to print text in common terminal styles."
    printf '\n'
    printf '%s\n' "Styles:"
    fecho -n "  -b, --bold       " -b "Bold"
    fecho -n "  -u, --underline  " -u "Underlined"
    fecho -n "  -i, --inverse    " -i "Inverted"
    fecho -n "  -n, --normal     Normal"
    printf '\n'
    printf '%s\n' "Styles can be combined:"
    fecho -n "  --bu             " --bu "Bold underlined"
    fecho -n "  --iub            " --iub "Inverted underlined bold"
}

if (return 0 2>/dev/null); then
    return 0
fi

if [ "$#" -eq 0 ]; then
    fecho_help
else
    fecho "$@"
fi
