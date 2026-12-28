# Usage

This guide covers all repokb commands and the Claude Code skills for working with your knowledge base.

## repokb Commands

### init

Initialize a knowledge base in your project.

```bash
repokb init
```

See [Installation](installation.md) for detailed options and configuration.

### resync

Bring an existing knowledge base in line with new repokb versions and install missing skills.

```bash
repokb resync
```

| Option | Effect |
|--------|--------|
| `-d, --dir <name>` | Knowledge base directory (default: auto-detect) |
| `--handoff` | Hand off to Claude Code after syncing |
| `--no-handoff` | Never hand off to Claude Code |
| `-h, --help` | Show help message |

### update

Update an existing knowledge base to the latest repokb version.

```bash
repokb update
```

!!! warning
    Commit all changes before running update. The command will refuse to run over uncommitted changes.

| Option | Effect |
|--------|--------|
| `-d, --dir <name>` | Knowledge base directory (default: auto-detect) |
| `--from <version>` | Specify the last update version if unknown |
| `--handoff` | Hand off to Claude Code for conflict resolution |
| `--no-handoff` | Never hand off to Claude Code |
| `-h, --help` | Show help message |

#### Update Strategy

The update process handles different file types differently:

- **Merged**: `AGENTS.md`, `CLAUDE.md`, `.gitattributes`, `.gitignore`, `REPOKB.md`, skills, scripts, workflows, and hooks
- **Code-only changes**: `.github/okf-validate.yml`, manifest, `plugin.json`
- **Preserved**: Pages, `index.md`, `_sources/`, `raw/`, `_log/`, `_evals/`
- **Left alone**: Files not in templates

Conflicts are marked in the file and can be resolved in Claude Code.

### eval

Test your knowledge base by asking it questions and grading the answers.

```bash
repokb eval
```

This command asks questions from `knowledge/_evals/questions.json` and scores how well the knowledge base helps answer them.

| Option | Effect |
|--------|--------|
| `-d, --dir <name>` | Knowledge base directory (default: auto-detect) |
| `--report` | Rebuild scores from results without asking questions |
| `--model <model>` | Model to use (default: Claude CLI's default) |
| `--timeout <seconds>` | Seconds to wait per answer (default: 600) |
| `-h, --help` | Show help message |

See [Evaluations](evals.md) for detailed information.

## Claude Code Skills

After running `repokb init`, six Claude Code skills are installed as a plugin under `.claude/skills/repokb/`. They share the `repokb` namespace and are invoked as `/repokb:<skill>`.

### /repokb:load

Load and read the knowledge base.

```
/repokb:load                    # Load indexes and orientation
/repokb:load <topic>            # Load everything relevant to <topic>
/repokb:load --section <name>   # Load one section, e.g., architecture
/repokb:load --full             # Load everything including _sources/
/repokb:load --audit            # Health report: staleness, trust, drift
```

**When to use**: At the start of a session before answering questions about how the repo works, or before changing an unfamiliar part of it.

**Output**: The indexes first, then relevant concepts, with reports on trust and freshness.

### /repokb:init

Bootstrap the knowledge base from your repository.

```
/repokb:init                           # Full research and writing
/repokb:init --dry-run                 # Plan only, don't write
/repokb:init --section <name>          # Bootstrap one section only
/repokb:init --depth <level>           # Tracing depth: deep, standard, quick
/repokb:init --no-questions            # Never ask - write proposals instead
```

**When to use**: Once, after scaffolding the knowledge base. Runs three research passes over your codebase:

1. **Map surfaces**: Identify key files and entry points
2. **Trace flows**: Follow representative end-to-end flows
3. **Verify**: Check against tests and git history

**Output**: Concept documents across all sections with citations to code spans like `repo://path#L12-L48`.

**Depth levels**:

- `deep` (default): Thorough investigation with extensive flow tracing
- `standard`: Standard coverage
- `quick`: Faster initial pass for large codebases

### /repokb:resync

Update the knowledge base when code changes.

```
/repokb:resync                      # Detect and update
/repokb:resync --dry-run            # Plan only, don't write
/repokb:resync --section <name>     # Update one section only
/repokb:resync --since <ref>        # Use a git ref as baseline
/repokb:resync --no-questions       # Never ask - report proposals only
```

**When to use**: Whenever significant code changes occur. Checks each page against code changes since its `generated.at` baseline.

**What it does**:

- Re-anchors citations to match code changes
- Proposes corrections when code changes
- Marks pages as deprecated when code is removed
- Creates draft pages for newly uncovered systems
- Preserves human reviews and local edits

**Human-reviewed pages**: Changes are proposed, not automatically applied.

### /repokb:ingest

Extract and add external material to the knowledge base.

```
/repokb:ingest <url>                           # Web page or document
/repokb:ingest <path>                          # Local file
/repokb:ingest <path-or-url> --into <section>  # Route to specific section
/repokb:ingest <url> --deep                    # Follow and ingest sub-pages
/repokb:ingest <path> --verbatim               # Keep full extraction too
```

**Supported formats**:

- Web pages (via URL)
- PDFs
- Word documents (.docx)
- Images
- Markdown
- Plain text
- CSV
- Videos

**What it does**:

1. Extracts content from the source
2. Distills it into concept documents under `knowledge/_sources/external/`
3. Archives the original in `knowledge/raw/`
4. Updates relevant `index.md` files
5. Records the operation in the daily log

**ADRs (Architecture Decision Records)**:

- Always archived verbatim under `knowledge/raw/adrs/`
- Only decided ADRs (accepted/rejected/deprecated) are distilled into wiki concepts
- Undecided ADRs are archived but not promoted to the wiki

### /repokb:ingest-conversation

Capture and extract knowledge from a working session.

```
/repokb:ingest-conversation                # Triage whole session
/repokb:ingest-conversation <focus>        # Focus on specific topic
/repokb:ingest-conversation --dry-run      # Show triage, don't write
/repokb:ingest-conversation --session-only # Save only transcript
```

**What it does**:

1. Triages the session to identify durable knowledge
2. Routes decisions, constraints, bugs, and rejected approaches to concept documents
3. Archives the conversation verbatim under `knowledge/raw/conversations/`
4. Creates a session record matching the archived conversation

**When to use**: After important working sessions to capture what was learned, decisions made, and approaches ruled out.

## Knowledge Catalog

The knowledge base is indexed into an SQLite catalog at `knowledge/.catalog.sqlite`. The catalog is:

- **Auto-generated**: Built by the pre-commit hook from staged pages
- **Committed to git**: Included in version control
- **Fast to search**: Uses full-text search (FTS5)

### Searching the Catalog

Search from the command line:

```bash
# Full-text search
python3 .claude/skills/repokb/scripts/catalog.py --search "retry timeout" knowledge

# SQL queries
sqlite3 knowledge/.catalog.sqlite "SELECT path, tier FROM search JOIN pages USING (path) WHERE search MATCH 'retry OR timeout' ORDER BY rank LIMIT 10"
```

The catalog indexes:

- Page frontmatter (metadata)
- Tags and cross-references
- Sources and reviews
- Full-text page content by section

## Workflow Example

A typical workflow looks like this:

1. **Initialize**: Run `repokb init` to scaffold the knowledge base
2. **Bootstrap**: Run `/repokb:init` in Claude Code to research and populate sections
3. **Review**: Read `knowledge/AGENTS.md` and review generated pages
4. **Approve**: Mark important pages as `stable` after review
5. **Use**: Run `/repokb:load` at the start of sessions to consult the knowledge base
6. **Maintain**: Run `/repokb:resync` when code changes significantly
7. **Ingest**: Run `/repokb:ingest` to add external materials
8. **Evaluate**: Run `repokb eval` to test knowledge base quality

## Troubleshooting

### Git hooks not running

Ensure git hooks are configured:

```bash
git config core.hooksPath .githooks
```

If using husky or another hooks manager, call `.githooks/pre-commit` from it.

### Catalog out of sync

Rebuild the catalog manually:

```bash
python3 .claude/skills/repokb/scripts/catalog.py knowledge
```

### Skills not discovered

Restart any Claude Code sessions that were open before running `repokb init`.

### Update conflicts

Run `repokb update --handoff` to let Claude Code help resolve conflicts.
