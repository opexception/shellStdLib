#!/bin/sh

# path_basename.sh
#
# POSIX-compatible basename helper implemented with shell parameter expansion.
#
# Source this file to use path_basename from another shell script:
#   . ./path_basename.sh
#   name=$(path_basename "/tmp/example.txt")
#
# It can also be run directly:
#   ./path_basename.sh "/tmp/example.txt"

path_basename()
{
    if [ "$#" -lt 1 ]; then
        printf '%s\n' "usage: path_basename PATH" >&2
        return 2
    fi

    path_basename_path=$1

    while [ "$path_basename_path" != "/" ]; do
        case $path_basename_path in
            */)
                path_basename_path=${path_basename_path%/}
                ;;
            *)
                break
                ;;
        esac
    done

    if [ "$path_basename_path" = "/" ]; then
        printf '%s\n' "/"
        return 0
    fi

    printf '%s\n' "${path_basename_path##*/}"
}

if (return 0 2>/dev/null); then
    return 0
fi

path_basename "$@"
exit $?
