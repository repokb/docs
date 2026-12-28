# Installation

This guide walks you through installing repokb and initializing your project's knowledge base.

## Requirements

Before installing repokb, ensure you have:

- **Node.js 24 or later** - Check your version with `node --version`
- **Git** - For version control and git hooks
- **Claude CLI** (optional, for evaluations) - Install from [claude.com/claude-code](https://claude.com/claude-code)

## Installing repokb

### Option 1: Using npx (Recommended)

No installation required. Run this from your project root:

```bash
npx @dzangolab/repokb init
```

### Option 2: Global Installation

Install globally to use the `repokb` command from anywhere:

```bash
npm install -g @dzangolab/repokb
```

Then initialize your knowledge base:

```bash
repokb init
```

### Verifying Installation

Check that repokb is installed correctly:

```bash
repokb --version
```

## Initializing Your Knowledge Base

Run the `init` command from your project root directory:

```bash
repokb init
```

This command will:

1. Ask where the knowledge base should live (defaults to `knowledge/`)
2. Create the bundle directory structure with templates
3. Install Claude Code skills under `.claude/skills/repokb/`
4. Generate a `REPOKB.md` file with knowledge base instructions
5. Set up git hooks to validate the knowledge base on commits
6. Create GitHub Actions workflows for CI/CD

!!! note "Terminal Required"
    If running without a terminal, use the `--no-bootstrap` flag to skip handoff to Claude Code.

## Initialization Options

Control the initialization process with command-line options:

| Option | Effect |
|--------|--------|
| `-d, --dir <name>` | Knowledge base directory (default: `knowledge`) |
| `-b, --bootstrap` | Hand off to Claude Code after scaffolding |
| `--no-bootstrap` | Scaffold only, don't hand off to Claude Code |
| `--okf-approve` | Add GitHub Actions for knowledge approval |
| `--no-okf-approve` | Don't add approval workflows |
| `--owners <list>` | GitHub users/teams who review the knowledge base |
| `-h, --help` | Show help message |
| `-V, --version` | Print version number |

### Examples

Create a knowledge base in a custom directory:

```bash
repokb init --dir second-brain
```

Initialize without handing off to Claude Code:

```bash
repokb init --no-bootstrap
```

Specify knowledge base reviewers:

```bash
repokb init --owners "@alice @org/team-name"
```

## Directory Naming Requirements

The knowledge base directory name must:

- Be a single directory name (no path separators)
- Not be `.` or `..`
- Not be `wiki` (reserved for internal use)
- Not start with `_` (reserved for operational directories)

!!! example "Valid directory names"
    - `knowledge`
    - `second-brain`
    - `team-docs`

## GitHub Actions Workflows

By default, `repokb init` creates these GitHub Actions:

- **kb-catalog.yml**: Validates the knowledge catalog on every pull request
- **okf-validate.yml** (optional): Validates against OKF/AI-XF standards
- **okf-approve.yml** (optional): Marks pages as `stable` when merged
- **okf-status.yml** (optional): Allows manual verification of pages

Specify reviewers to enable approval workflows:

```bash
repokb init --okf-approve --owners "@alice @bob"
```

## Git Configuration

The init command automatically:

1. Creates `.githooks/pre-commit` to rebuild the knowledge catalog
2. Configures `git core.hooksPath` to use `.githooks`
3. Adds `.gitattributes` for clean merges of `_log/` files

If your project uses another hooks manager (like husky), `init` will tell you to call `.githooks/pre-commit` from it.

## Resynchronizing an Existing Knowledge Base

If you have an older knowledge base and want to sync it with the latest version:

```bash
repokb resync
```

This will:

1. Detect the existing knowledge base location
2. Install any missing skills
3. Update the catalog script if needed
4. Hand off to Claude Code if requested

## Updating an Existing Knowledge Base

To bring an existing knowledge base up to the latest version:

```bash
repokb update
```

!!! warning "Before Updating"
    Commit all changes first. The update command will refuse to run over uncommitted changes.

The update process:

- Preserves your local customizations
- Merges template changes where possible
- Marks conflicts for manual resolution
- Applies version-specific upgrades

## What Gets Created

After initialization, your project will have:

```
knowledge/
├── index.md              # Bundle index
├── manifest.ai-xf.yaml   # AI-XF manifest
├── AGENTS.md             # Authoring guidelines
├── wiki/                 # Knowledge sections
├── raw/                  # Ingested originals
├── _log/                 # Change logs
└── _evals/               # Evaluation tests

.claude/skills/repokb/    # Claude Code skills
.github/workflows/        # GitHub Actions
.githooks/pre-commit      # Git hooks
```

## Next Steps

After initialization:

1. **Bootstrap the knowledge base**: Run `/repokb:init` in Claude Code to research your codebase and create initial documentation
2. **Review the guidelines**: Read `knowledge/AGENTS.md` to understand the authoring contract
3. **Explore your knowledge**: Use `/repokb:load` to load and inspect the knowledge base

For detailed information on using repokb, see the [Usage](usage.md) guide.
