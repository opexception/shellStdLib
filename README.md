# bashStdLib

`bashStdLib` is a personal collection of small shell utilities built to avoid
copying the same helper code from script to script.

The long-term goal is for these utilities to be simple, sourceable, and broadly
portable across common Unix-like systems, including macOS and RHEL-family Linux
systems. Where practical, scripts should prefer POSIX `sh` features so they can
be used from Bash, Ksh, Zsh, and from non-Bourne shells such as Csh or Tcsh by
running them as standalone commands.

This repository still contains older files that were written in a Bash-first
style. The current cleanup effort is incremental: each utility should be reviewed
and adjusted before being treated as portable.

## Current Utilities

| File | Status | Description |
| --- | --- | --- |
| `yaynay.sh` | POSIX `sh` | Prompt for a yes/no answer. Can be sourced or run directly. |
| `debugit.sh` | POSIX `sh` | Debug logging helper. Can be sourced or run directly. |
| `fecho.sh` | POSIX `sh` | Fancy echo helper for terminal text styles. Can be sourced or run directly. |
| `lock_file.sh` | POSIX `sh` | Atomic lock helper. Can be sourced or run directly around a command. |
| `path_basename.sh` | POSIX `sh` | Extract the final component of a path. Can be sourced or run directly. |
| `require_root.sh` | POSIX `sh` | Check whether the current user is root. Can be sourced or run directly. |
| `std_template.bash` | Bash template | Starter script for Bash on macOS, RHEL, and modern Unix-like systems. |

## Using `yaynay.sh`

Source it from a POSIX-compatible shell script:

```sh
. ./yaynay.sh

if yay_nay "Would you like to continue?"; then
    printf '%s\n' "Continuing"
else
    printf '%s\n' "Stopping"
fi
```

Run it directly from any shell:

```sh
./yaynay.sh "Would you like to continue?"
```

The command exits with status `0` for yes and `1` for no, empty input, or
end-of-file. Invalid input is prompted again.

## Using `fecho.sh`

Source it from a POSIX-compatible shell script:

```sh
. ./fecho.sh

fecho -b "Important:" -n " check the logs"
```

Run it directly from any shell:

```sh
./fecho.sh -u "Underlined" -n " and " -b "bold"
```

Supported style options are `-b`/`--bold`, `-u`/`--underline`,
`-i`/`--inverse`, and `-n`/`--normal`. Bold, underline, and inverse can also be
combined with options such as `--bu`, `--iu`, or `--bui`.

## Using `debugit.sh`

Source it from a POSIX-compatible shell script:

```sh
. ./debugit.sh

debug_level=3
debugit INFO "Starting work"
debugit ERROR "Something failed"
```

Run it directly from any shell:

```sh
DEBUG_LEVEL=4 ./debugit.sh DEBUG "Parsed arguments"
```

`debug_level` controls verbosity:

- `0`: silent
- `1`: errors only
- `2`: warnings and errors
- `3`: info, warnings, and errors
- `4`: debug, info, warnings, and errors

Errors are written to standard error. Other enabled messages are written to
standard output.

## Using `require_root.sh`

Source it from a POSIX-compatible shell script:

```sh
. ./require_root.sh

require_root "Please run this script with sudo." || exit $?
```

Run it directly from any shell:

```sh
./require_root.sh "Please run this command with sudo."
```

The command exits with status `0` when the current user is root and `1`
otherwise. When sourced, the `require_root` function returns those statuses
instead of exiting the caller.

## Using `lock_file.sh`

Source it from a POSIX-compatible shell script:

```sh
. ./lock_file.sh

lock_file "/tmp/work" 60 || exit $?
trap 'unlock_file' EXIT HUP INT TERM
```

Run a command while holding a lock:

```sh
./lock_file.sh "/tmp/work" 60 -- ./do-work.sh
```

`lock_file` uses an atomic lock directory under `/tmp` by default. Set
`LOCK_FILE_DIR` to choose another directory, or `LOCK_FILE_TIMEOUT` to change
the default wait time.

## Using `path_basename.sh`

Source it from a POSIX-compatible shell script:

```sh
. ./path_basename.sh

name=$(path_basename "/tmp/example.txt")
```

Run it directly from any shell:

```sh
./path_basename.sh "/tmp/example.txt"
```

The helper uses shell parameter expansion rather than relying on an external
`basename` command.

## Using `std_template.bash`

Copy `std_template.bash` when starting a new Bash script that needs a consistent
layout, context variables, logging, optional locking, root checks, yes/no
prompts, helper examples, and command parsing. Unlike the `.sh` helpers above,
this template is intentionally Bash. It sources the helper files instead of
embedding static copies of their functions.

## Portability Guidelines

For utilities that are intended to be portable:

- Use `#!/bin/sh` unless Bash-specific behavior is required.
- Prefer POSIX syntax and built-ins.
- Use `printf` instead of `echo -e`.
- Use `read -r` instead of Bash-only prompt forms such as `read -p`.
- Quote parameter expansions unless word splitting is intentional.
- Return useful exit statuses so scripts can compose helpers with `if`, `&&`,
  and `||`.
- Keep utilities sourceable when possible, and directly executable when useful.

## Function Naming

All sourceable files share the caller's shell namespace, so function names must
be unique across the repository.

Use these conventions:

- Public helper functions should be documented in this README.
- A public helper should usually match its file name without `.sh`, such as
  `lock_file` in `lock_file.sh` or `path_basename` in `path_basename.sh`.
- Internal helper functions must be prefixed with the public function or file
  stem, such as `lock_file_owner`, `fecho_init`, or `std_template_usage`.
- Avoid generic function names like `usage`, `cleanup`, `die`, `init`, `main`,
  or `helper` in sourceable files and templates.
- Legacy compatibility functions should get an explicit legacy suffix or prefix
  so they do not shadow current helpers.

## Repository Direction

The name `bashStdLib` reflects where the project started, but the direction is a
small standard library for shell scripting rather than Bash only. Existing
`.bash` files should be treated as candidates for review. When a utility no
longer depends on Bash, it should be renamed to `.sh` and documented here.
