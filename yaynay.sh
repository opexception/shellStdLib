#!/bin/sh

# yaynay.sh
#
# POSIX-compatible yes/no prompt.
#
# Source this file to use yay_nay from another shell script:
#   . ./yaynay.sh
#   if yay_nay "Would you like to continue?"; then ...
#
# It can also be run directly:
#   ./yaynay.sh "Would you like to continue?"

yay_nay()
{
    if [ "$#" -gt 0 ]; then
        yay_nay_msg=$*
    else
        yay_nay_msg="Would you like to continue?"
    fi

    while :; do
        printf '%s [y/N]: ' "$yay_nay_msg" >&2

        if ! IFS= read -r yay_nay_answer; then
            return 1
        fi

        case $yay_nay_answer in
            [Yy]*)
                return 0
                ;;
            [Nn]*|'')
                return 1
                ;;
            *)
                printf '%s\n' "Please answer yes or no." >&2
                ;;
        esac
    done
}

if (return 0 2>/dev/null); then
    return 0
fi

yay_nay "$@"
exit $?
