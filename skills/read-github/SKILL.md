---
name: read-github
description: Dynamically list directories and read files from remote GitHub repositories through the GitHub CLI (`gh`) without cloning. Use when the user wants to inspect a GitHub repo, browse its tree, or fetch file contents from an `OWNER/REPO` reference or GitHub URL.
---

# GitHub Repo Content

Use this skill when the user wants to inspect a remote GitHub repository without cloning it locally.

The skill relies on `gh api` and ships two small bash tools:

- `scripts/ls` to list a directory or inspect a single path
- `scripts/read` to print a file's raw contents

## Prerequisites

- `gh` is installed
- A Bash-compatible shell is available:
  - macOS/Linux: `bash`
  - Windows: `Git Bash` or `WSL`
- Network access is available
- `gh auth login` is recommended, and is required for private repositories

## Windows Support

These tools are Bash scripts, so on Windows run them from `Git Bash` or `WSL`, not `cmd.exe`.

Examples:

```bash
bash scripts/ls OWNER/REPO
bash scripts/read OWNER/REPO README.md
```

If `gh` is installed only in PowerShell or Command Prompt, make sure it is also on the `PATH` seen by `Git Bash` or `WSL`.

## Inputs

Both scripts accept either:

- `OWNER/REPO`
- `https://github.com/OWNER/REPO`
- A common `.../tree/<ref>/<path>` or `.../blob/<ref>/<path>` URL

If the ref contains `/`, prefer passing it explicitly with `--ref` instead of relying on URL parsing.

When passing repository paths on Windows, keep using forward slashes such as `src/index.ts`; do not convert them to `src\index.ts`.

## Commands

### List repository contents

```bash
scripts/ls OWNER/REPO [PATH] [--ref REF]
scripts/ls https://github.com/OWNER/REPO/tree/main/src
scripts/ls OWNER/REPO docs --ref release/v1 --json
bash scripts/ls OWNER/REPO docs --ref release/v1 --json   # Windows (Git Bash / WSL)
```

Default output is tab-separated:

```text
TYPE  SIZE  PATH  SHA
```

Use `--json` when downstream processing needs the raw GitHub API response.

### Read a file

```bash
scripts/read OWNER/REPO PATH [--ref REF]
scripts/read https://github.com/OWNER/REPO/blob/main/README.md
bash scripts/read OWNER/REPO PATH [--ref REF]             # Windows (Git Bash / WSL)
```

`read` prints the raw file body to stdout.

## Working Rules

- Prefer `ls` before `read` when the path is uncertain.
- Use `--ref` whenever the task depends on a non-default branch, tag, or commit.
- If `read` reports that the target is a directory, switch back to `ls`.
- If the repo is private and access fails, surface the `gh` authentication error directly instead of guessing.
