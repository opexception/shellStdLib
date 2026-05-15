#!/usr/bin/env bash

# std_template.bash
#
# Bash starter template for scripts that use bashStdLib helpers.
# Target: Bash on macOS, RHEL-family Linux, and modern Unix-like systems.
#
# Copy this file when starting a script, then replace the example command with
# real work. Keep helper source statements simple so a future bundler can inline
# them into a single self-contained script.

###############################################################################
## Script Context
###############################################################################

SCRIPT_NAME=${0##*/}
SCRIPT_SOURCE=${BASH_SOURCE[0]}

while [ -h "$SCRIPT_SOURCE" ]; do
    SCRIPT_DIR=$(cd -P "$(dirname "$SCRIPT_SOURCE")" >/dev/null 2>&1 && pwd)
    SCRIPT_SOURCE=$(readlink "$SCRIPT_SOURCE")
    [[ $SCRIPT_SOURCE != /* ]] && SCRIPT_SOURCE=$SCRIPT_DIR/$SCRIPT_SOURCE
done

SCRIPT_DIR=$(cd -P "$(dirname "$SCRIPT_SOURCE")" >/dev/null 2>&1 && pwd)
STDLIB_DIR=${STDLIB_DIR:-$SCRIPT_DIR}

# Template convenience variables. Some generated scripts may not use all of
# these, so suppress ShellCheck's unused-variable warning for this block.
# shellcheck disable=SC2034
HOSTNAME=$(uname -n)
# shellcheck disable=SC2034
SHORT_NAME=${HOSTNAME%%.*}
# shellcheck disable=SC2034
FULL_DOMAIN=${HOSTNAME#*.}
# shellcheck disable=SC2034
DOMAIN=${FULL_DOMAIN%%.*}
# shellcheck disable=SC2034
MYPID=$$
# shellcheck disable=SC2034
TIMESTAMP=$(date +%Y%m%d%H%M%S)

###############################################################################
## Helpers
###############################################################################

std_template_require_helper()
{
    local helper=$1
    local helper_path=$STDLIB_DIR/$helper

    if [ ! -r "$helper_path" ]; then
        printf '%s\n' "$SCRIPT_NAME: unable to read helper '$helper_path'" >&2
        printf '%s\n' "$SCRIPT_NAME: set STDLIB_DIR to the helper directory if needed" >&2
        exit 1
    fi
}

std_template_require_helper "debugit.sh"
# shellcheck disable=SC1091
. "$STDLIB_DIR/debugit.sh"

std_template_require_helper "fecho.sh"
# shellcheck disable=SC1091
. "$STDLIB_DIR/fecho.sh"

std_template_require_helper "lock_file.sh"
# shellcheck disable=SC1091
. "$STDLIB_DIR/lock_file.sh"

std_template_require_helper "path_basename.sh"
# shellcheck disable=SC1091
. "$STDLIB_DIR/path_basename.sh"

std_template_require_helper "require_root.sh"
# shellcheck disable=SC1091
. "$STDLIB_DIR/require_root.sh"

std_template_require_helper "yaynay.sh"
# shellcheck disable=SC1091
. "$STDLIB_DIR/yaynay.sh"

###############################################################################
## Defaults
###############################################################################

VERSION="0.1.0"

: "${DEBUG_LEVEL:=1}"
debug_level=$DEBUG_LEVEL

: "${LOCK_FILE_DIR:=/tmp}"
: "${LOCK_FILE_TIMEOUT:=60}"

assume_yes=0
dry_run=0
force=0
lock_target=
require_root_first=0
command_name=

declare -a command_args=()

###############################################################################
## Help
###############################################################################

std_template_usage()
{
    cat <<USAGE
usage:
  $SCRIPT_NAME [GLOBAL OPTIONS] COMMAND [COMMAND OPTIONS] [ARGUMENTS]

global options:
  -h, --help                  Show this help.
  --version                   Show script version.
  -q, --quiet                 Disable log output.
  -v LEVEL                    Set debug level: 0, 1, 2, 3, 4.
  -vv, -vvv, -vvvv            Set debug level 2, 3, or 4.
  --verbose LEVEL             Set debug level: 0, 1, 2, 3, 4.
  --verbose=LEVEL             Set debug level: 0, 1, 2, 3, 4.
  -y, --yes                   Answer yes to confirmation prompts.
  -n, --dry-run               Show intended work without making changes.
  --force                     Skip the example confirmation prompt.
  --require-root              Require root privileges before running command.
  --lock TARGET               Hold an atomic lock for TARGET while running.
  --lock-timeout SECONDS      Seconds to wait for --lock. Default: $LOCK_FILE_TIMEOUT.

commands:
  example                     Demonstrate options, arguments, and helpers.
  help                        Show this help.

example command options:
  -f, --file PATH             Example file path.
  --file=PATH                 Example file path.
  --name NAME                 Example display name.
  --name=NAME                 Example display name.
  --count NUMBER              Example numeric option. Default: 1.
  --count=NUMBER              Example numeric option. Default: 1.

examples:
  $SCRIPT_NAME example --file /tmp/input.txt extra-arg
  $SCRIPT_NAME -vv --yes --lock /tmp/work example --name demo
  STDLIB_DIR=/opt/bashStdLib $SCRIPT_NAME --verbose=4 example
USAGE
}

std_template_example_usage()
{
    cat <<USAGE
usage:
  $SCRIPT_NAME [GLOBAL OPTIONS] example [OPTIONS] [ARGUMENTS]

example options:
  -f, --file PATH             Example file path.
  --file=PATH                 Example file path.
  --name NAME                 Example display name.
  --name=NAME                 Example display name.
  --count NUMBER              Example numeric option. Default: 1.
  --count=NUMBER              Example numeric option. Default: 1.

This command demonstrates:
  debugit                     log output controlled by debug_level
  fecho                       styled terminal output
  yay_nay                     confirmation prompt
  lock_file/unlock_file       optional lock via --lock
  path_basename               path handling
  require_root                optional root check via --require-root
USAGE
}

###############################################################################
## Parsing Helpers
###############################################################################

std_template_die()
{
    printf '%s\n' "$SCRIPT_NAME: $*" >&2
    exit 1
}

std_template_set_debug_level()
{
    case $1 in
        0|1|2|3|4)
            debug_level=$1
            ;;
        *)
            std_template_die "invalid debug level '$1'"
            ;;
    esac

    debugit DEBUG "debug_level set to '$debug_level'"
}

std_template_require_value()
{
    local option=$1
    local value=${2:-}

    if [ -z "$value" ]; then
        std_template_die "$option requires a value"
    fi
}

std_template_is_unsigned_integer()
{
    [[ $1 =~ ^[0-9]+$ ]]
}

###############################################################################
## Global Options
###############################################################################

while [ "$#" -gt 0 ]; do
    case $1 in
        -h|--help)
            std_template_usage
            exit 0
            ;;
        --version)
            printf '%s\n' "$VERSION"
            exit 0
            ;;
        -q|--quiet)
            std_template_set_debug_level 0
            ;;
        -v)
            shift
            std_template_require_value "-v" "${1:-}"
            std_template_set_debug_level "$1"
            ;;
        -vv)
            std_template_set_debug_level 2
            ;;
        -vvv)
            std_template_set_debug_level 3
            ;;
        -vvvv)
            std_template_set_debug_level 4
            ;;
        --verbose)
            shift
            std_template_require_value "--verbose" "${1:-}"
            std_template_set_debug_level "$1"
            ;;
        --verbose=*)
            std_template_set_debug_level "${1#*=}"
            ;;
        -y|--yes)
            assume_yes=1
            ;;
        -n|--dry-run)
            dry_run=1
            ;;
        --force)
            force=1
            ;;
        --require-root)
            require_root_first=1
            ;;
        --lock)
            shift
            std_template_require_value "--lock" "${1:-}"
            lock_target=$1
            ;;
        --lock=*)
            lock_target=${1#*=}
            std_template_require_value "--lock" "$lock_target"
            ;;
        --lock-timeout)
            shift
            std_template_require_value "--lock-timeout" "${1:-}"
            std_template_is_unsigned_integer "$1" || std_template_die "--lock-timeout must be a non-negative integer"
            LOCK_FILE_TIMEOUT=$1
            ;;
        --lock-timeout=*)
            LOCK_FILE_TIMEOUT=${1#*=}
            std_template_require_value "--lock-timeout" "$LOCK_FILE_TIMEOUT"
            std_template_is_unsigned_integer "$LOCK_FILE_TIMEOUT" || std_template_die "--lock-timeout must be a non-negative integer"
            ;;
        --)
            shift
            break
            ;;
        -*)
            std_template_die "unknown option '$1'"
            ;;
        *)
            command_name=$1
            shift
            break
            ;;
    esac

    shift
done

if [ -z "$command_name" ] && [ "$#" -gt 0 ]; then
    command_name=$1
    shift
fi

if [ -z "$command_name" ]; then
    std_template_usage >&2
    exit 1
fi

command_args=("$@")

###############################################################################
## Startup Actions
###############################################################################

std_template_cleanup()
{
    if [ -n "${LOCK_FILE:-}" ]; then
        unlock_file
    fi
}

trap std_template_cleanup EXIT
trap 'std_template_cleanup; exit 1' HUP INT TERM

if [ "$require_root_first" -eq 1 ]; then
    require_root "This command must be run as root." || exit $?
fi

if [ -n "$lock_target" ]; then
    lock_file "$lock_target" "$LOCK_FILE_TIMEOUT" || exit $?
    debugit INFO "Acquired lock for '$lock_target'"
fi

###############################################################################
## Commands
###############################################################################

std_template_run_example()
{
    local example_file=
    local example_name="world"
    local example_count=1
    local example_base=
    local arg
    local i
    local -a positional_args=()

    set -- "${command_args[@]}"

    while [ "$#" -gt 0 ]; do
        case $1 in
            -h|--help)
                std_template_example_usage
                return 0
                ;;
            -f|--file)
                shift
                std_template_require_value "--file" "${1:-}"
                example_file=$1
                ;;
            --file=*)
                example_file=${1#*=}
                std_template_require_value "--file" "$example_file"
                ;;
            --name)
                shift
                std_template_require_value "--name" "${1:-}"
                example_name=$1
                ;;
            --name=*)
                example_name=${1#*=}
                std_template_require_value "--name" "$example_name"
                ;;
            --count)
                shift
                std_template_require_value "--count" "${1:-}"
                std_template_is_unsigned_integer "$1" || std_template_die "--count must be a non-negative integer"
                example_count=$1
                ;;
            --count=*)
                example_count=${1#*=}
                std_template_require_value "--count" "$example_count"
                std_template_is_unsigned_integer "$example_count" || std_template_die "--count must be a non-negative integer"
                ;;
            --)
                shift
                while [ "$#" -gt 0 ]; do
                    positional_args+=("$1")
                    shift
                done
                break
                ;;
            -*)
                std_template_die "unknown example option '$1'"
                ;;
            *)
                positional_args+=("$1")
                ;;
        esac

        shift
    done

    debugit INFO "Running example command"
    debugit DEBUG "SCRIPT_DIR='$SCRIPT_DIR'"
    debugit DEBUG "STDLIB_DIR='$STDLIB_DIR'"

    fecho -b "Example:" -n " hello ${example_name}"

    if [ -n "$example_file" ]; then
        example_base=$(path_basename "$example_file")
        debugit INFO "path_basename '$example_file' -> '$example_base'"
    fi

    if [ "${#positional_args[@]}" -gt 0 ]; then
        debugit INFO "Received ${#positional_args[@]} positional argument(s)"
        for arg in "${positional_args[@]}"; do
            debugit DEBUG "argument: $arg"
        done
    fi

    if [ "$dry_run" -eq 1 ]; then
        fecho -u "Dry run:" -n " no changes will be made"
    fi

    if [ "$force" -ne 1 ] && [ "$assume_yes" -ne 1 ]; then
        yay_nay "Continue with the example command?" || {
            debugit WARNING "User declined confirmation"
            return 1
        }
    fi

    for ((i = 1; i <= example_count; i++)); do
        debugit DEBUG "example loop iteration $i"
    done

    fecho -b "Done:" -n " example command completed"
}

case $command_name in
    example)
        std_template_run_example
        ;;
    help)
        std_template_usage
        ;;
    *)
        std_template_die "unknown command '$command_name'"
        ;;
esac
