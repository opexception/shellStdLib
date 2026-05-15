# AGENTS.md

Guidance for coding agents working in this repository.

## Project Goal

This repository is a small personal standard library for shell scripting. The
goal is to reduce repeated helper code by keeping utilities that can be sourced
from scripts or run as standalone commands.

Prefer broad Unix portability. Utilities should work on macOS and RHEL-family
Linux where practical.

## Portability Expectations

- Prefer POSIX `sh` for new or cleaned-up utilities.
- Use `#!/bin/sh` unless the file intentionally requires Bash.
- Rename files from `.bash` to `.sh` only after removing Bash-specific behavior.
- Treat existing `.bash` files as legacy until reviewed.
- Keep sourceable utilities safe to source without unexpectedly exiting the
  caller.
- When direct execution is useful, preserve meaningful exit statuses.

## Shell Style

- Use `printf` instead of `echo -e`.
- Use `read -r`; avoid Bash-only forms such as `read -p`.
- Quote parameter expansions unless word splitting is intentional.
- Prefer POSIX conditionals and arithmetic.
- Avoid Bash-only syntax such as arrays, `[[ ... ]]`, `(( ... ))`, substring
  expansion, process substitution, and `source` in portable files.
- Keep helpers small and dependency-light.

## Function Names

- Keep function names unique across the repository because helpers are designed
  to be sourced into the caller's shell.
- Public helper functions should usually match the file stem, such as
  `require_root` in `require_root.sh`.
- Internal functions must be namespaced with the public function or file stem,
  such as `lock_file_owner`, `fecho_init`, or `std_template_usage`.
- Avoid generic sourceable function names such as `usage`, `cleanup`, `die`,
  `init`, `main`, and `helper`.
- If preserving a legacy helper, give its function an explicit legacy name so it
  cannot shadow the current public API.

## Verification

For portable `.sh` files, run syntax checks with the shells available locally,
for example:

```sh
sh -n script.sh
bash -n script.sh
ksh -n script.sh
zsh -n script.sh
```

When a utility can be sourced and run directly, test both paths. Also test return
codes for the main success and failure cases.

If `shellcheck` is installed, run it. Do not assume it is available.

## Documentation

Update `README.md` when adding, renaming, or changing the portability status of a
utility.

Keep examples simple and copy-pasteable. Prefer showing exit-status based usage
with `if`, `&&`, or `||`.
