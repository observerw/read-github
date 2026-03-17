# read-github

`read-github` is a skill for remotely inspecting GitHub repository contents.

## What It Can Do

- View the directory structure of any public GitHub repository
- Check whether a given path is a file or a directory
- Read the raw contents of a file directly
- Read repository contents by branch, tag, or commit
- Accept `OWNER/REPO`, GitHub repository URLs, and `tree/blob` page URLs as input
- Output the raw GitHub API response with `--json` for downstream processing
- Quickly inspect remote repositories without `git clone`

## Included Commands

This skill includes two Bash scripts:

- `scripts/ls`
  Lists directory contents or checks the entry for a specific path
- `scripts/read`
  Reads the raw contents of a single file

This means users can provide either a repository name or a direct GitHub page URL.

## Examples

List the repository root:

```bash
scripts/ls cli/cli
```

Inspect a specific directory:

```bash
scripts/ls cli/cli docs
```

Read a file:

```bash
scripts/read cli/cli README.md
```

Read a file from a specific branch:

```bash
scripts/read OWNER/REPO PATH --ref feature/my-branch
```

Use GitHub page URLs directly:

```bash
scripts/ls https://github.com/OWNER/REPO/tree/main/src
scripts/read https://github.com/OWNER/REPO/blob/main/README.md
```

## Requirements

- `gh` must be installed
- Network access is required
- For private repositories, run `gh auth login` first
- A Bash environment is required
  - macOS/Linux: `bash`
  - Windows: `Git Bash` or `WSL`

Recommended usage on Windows:

```bash
bash scripts/ls OWNER/REPO
bash scripts/read OWNER/REPO README.md
```

## Limitations

- Depends on GitHub CLI and GitHub API availability
- Access to private repositories depends on the current `gh` authentication state
- `read` can only read files, not directories
- If the ref contains `/`, it is safer to pass it explicitly with `--ref`
