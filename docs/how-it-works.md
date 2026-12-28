# How It Works

This page explains the architecture and design principles behind repokb's knowledge base system.

## LLM-Wiki Concept

repokb implements an **LLM-wiki** as defined by Andrej Karpathy in [A.A.](https://github.com/karpathy/LLMFlo) — a knowledge base designed specifically to augment Large Language Models with project-specific information.

An LLM-wiki:

- Is **machine-readable**: Structured in a standard format (OKF/AI-XF) that LLMs can efficiently parse and search
- Is **human-editable**: Written in Markdown with clear semantic structure
- Is **versioned**: Stored in git alongside code for tracking changes over time
- Is **cited**: Every claim references specific code locations or external sources
- Is **verified**: Includes metadata about trust, freshness, and verification status
- Is **searchable**: Indexed into a SQLite catalog for fast retrieval

The key insight is that LLMs reason better when they have access to well-structured, authoritative project knowledge. Rather than trying to infer everything from code, an LLM-wiki lets you explicitly document:

- **Why** things are the way they are (decisions, trade-offs, history)
- **How** to accomplish common tasks (procedures, workflows, conventions)
- **What** to watch out for (gotchas, known issues, debugging tips)
- **Where** to find things (architecture, component locations, dependencies)

## Knowledge Base Format

### OKF 0.3 Specification

The knowledge base is structured according to the [Open Knowledge Format (OKF) 0.3](https://github.com/open-knowledge-format/open-knowledge-format/blob/main/SPEC.md), which defines:

- **Bundle structure**: A directory containing an `index.md` root and semantic sections
- **Frontmatter**: YAML metadata on every page (except indexes and raw materials)
- **Metadata fields**: Type, ID, status, verification, freshness tracking
- **Linking**: Standardized cross-references between concepts

OKF ensures your knowledge base is portable and can be used by any OKF-compliant tool.

### AI-XF 0.6 Specification

The knowledge base also conforms to [AI-XF 0.6](https://github.com/DavidROliverBA/ai-xf-format), AI-XF (AI eXtended Format) is a superset of OKF that adds:

- **Conformance levels**: Different rigor levels (Core, Extended, etc.)
- **AI-specific metadata**: Additional fields for LLM consumption
- **Structured provenance**: Enhanced tracking of sources and reasoning
- **Semantic richness**: Better support for LLM understanding

The knowledge base targets **AI-XF Core conformance level 1**, which means:

- Every page has a unique `id`
- Every page has a semantic `type`
- Structure follows strict hierarchy rules
- All links are resolvable

## Directory Structure

The knowledge base is organized into semantic sections under `wiki/`, plus operational directories marked with an initial underscore:

```
knowledge/
├── wiki/                  # THE KNOWLEDGE BASE (OKF/AI-XF content)
│   ├── index.md          # Root index (table of contents)
│   ├── architecture/      # System design and patterns
│   ├── ci/                # Build, test, deploy pipelines
│   ├── components/        # Individual modules and services
│   ├── conventions/       # Code style and practices
│   ├── domain/            # Business logic and data models
│   ├── local/             # Development environment setup
│   ├── operations/        # Deployment and monitoring
│   ├── reference/         # APIs, configurations, schemas
│   ├── security/          # Authentication, authorization, risks
│   ├── technical-debt/    # Known issues and improvements
│   ├── testing/           # Test strategy and tools
│   ├── troubleshooting/   # Common problems and solutions
│   └── ui/                # User interface and design
│
├── _sources/              # Ingested external material (NOT part of wiki proper)
│   ├── external/          # Material from web pages and documents
│   └── conversations/     # Distilled working sessions
│
├── raw/                   # Original sources (NOT part of wiki proper)
│   ├── images/
│   ├── pdfs/
│   ├── documents/
│   ├── adrs/
│   ├── conversations/
│   └── others/
│
├── _log/                  # Change history (NOT part of wiki proper)
│   ├── 2026-11-15.md
│   ├── 2026-11-16.md
│   └── ...
│
└── _evals/                # Evaluation questions (NOT part of wiki proper)
    ├── questions.json
    ├── results.jsonl
    └── scores.md
```

### Wiki Proper vs. Operational Directories

**Wiki Proper** (`wiki/` and indexes):

- Contains the authoritative knowledge
- Every page is validated against OKF/AI-XF specs
- Included in the catalog search
- Consulted by `/repokb:load` by default
- Subject to approval workflows

**Operational Directories** (starting with `_`):

- `_sources/` - Ingested material, structured but secondary
- `_log/` - Change history, one entry per operation
- `_evals/` - Evaluation tests and results
- `raw/` - Originals from ingestion (never processed)

Directories with an initial underscore are not part of the wiki proper. They:

- Support the wiki's operation and maintenance
- Are excluded from core validation
- Use different rules (e.g., `_log/` has one entry per day)
- Provide metadata and history
- Are not included in basic searches

This separation ensures the wiki stays focused on authoritative knowledge while supporting tools and workflows operate separately.

## How LLMs Use It

When an LLM runs in your repository with Claude Code, it:

1. **Loads the index**: Understands the structure and what sections exist
2. **Searches efficiently**: Uses the SQLite catalog to find relevant pages
3. **Reads focused content**: Only loads pages relevant to the current task
4. **Trusts the source**: Knows the trust level and freshness of each page
5. **Cites accurately**: References specific code locations and sources

For example, when asking "How do we authenticate requests?":

```
/repokb:load authentication

→ Loads index hierarchy
→ Searches catalog for "authentication"
→ Finds wiki/security/authentication.md
→ Reports: [stable, verified] - safe to cite
→ Loads and reads the page
→ Uses the knowledge to answer accurately
```

## Metadata for LLM Reasoning

Every page carries metadata that helps LLMs reason about reliability:

```yaml
---
type: guide              # What kind of content
id: api-auth-flow        # Unique identifier
status: stable           # draft or stable
verified: "Alice Smith"  # Who verified it
stale_after: "2027-06-15"  # When to review
generated_at: "2026-11-15T10:30:00Z"  # When created
---
```

This metadata allows LLMs to:

- **Choose authoritative sources**: Prefer `stable` over `draft`
- **Assess recency**: Check the `stale_after` date
- **Understand origin**: Know if it's AI-generated or human-written
- **Follow up appropriately**: Link back to sources for verification

## Workflow Integration

The knowledge base integrates with your development workflow:

1. **Code changes** → `/repokb:resync` updates documentation
2. **External info** → `/repokb:ingest` captures it
3. **Sessions** → `/repokb:ingest-conversation` records decisions
4. **Reviews** → Approval workflows mark pages as verified
5. **Evaluation** → `repokb eval` tests quality over time
6. **Search** → Catalog is auto-indexed on every commit

This creates a **feedback loop**:

- Code changes are detected automatically
- Documentation is proposed and reviewed
- Changes are tracked in `_log/`
- Quality is measured by evaluations
- LLMs get better information with each cycle

## SQLite Catalog & Indexing

Fast searching is critical for LLM efficiency. The knowledge base is indexed into an **SQLite database** at `.catalog.sqlite` that enables instant lookups across the entire knowledge base.

### How the Catalog Works

The catalog indexes every page in the wiki and `_sources/` directories (excluding `raw/`, `_log/`, and `_evals/`):

```
knowledge/
├── wiki/              ← Indexed
├── _sources/          ← Indexed
├── _log/              ← NOT indexed
├── _evals/            ← NOT indexed
├── raw/               ← NOT indexed
└── .catalog.sqlite    ← SQLite database with section-level search
```

The catalog stores:

- **Page metadata**: Frontmatter fields (type, id, status, verified, etc.)
- **Section-based indexing**: Each `##` heading and its content are indexed separately for precise searching
- **Full-text search**: Over page titles, descriptions, tags, and body content
- **Cross-references**: Links between pages and sections
- **Trust metadata**: Status, verification, freshness information

This means when you search for a topic, results point not just to pages but to specific sections within them, allowing LLMs to find the exact information needed.

### Building & Maintaining the Catalog

The catalog is **automatically rebuilt** at key points:

1. **On commit**: The `.githooks/pre-commit` hook rebuilds it from staged pages
2. **On CI validation**: GitHub Actions verify the built catalog matches the pages
3. **On merge**: Approval workflows rebuild it after recording verification
4. **On demand**: Run `catalog.py` manually if needed

```bash
# Manual rebuild
python3 .claude/skills/repokb/scripts/catalog.py knowledge
```

The catalog is **committed to git** alongside your pages, so it's always in sync and available to all clone/checkout operations.

### Querying the Catalog

LLMs use the catalog to find relevant pages efficiently:

```bash
# Full-text search
python3 .claude/skills/repokb/scripts/catalog.py --search "retry timeout" knowledge

# SQL queries directly
sqlite3 knowledge/.catalog.sqlite "SELECT path, tier FROM search JOIN pages USING (path) WHERE search MATCH 'retry OR timeout' ORDER BY rank LIMIT 10"
```

The catalog supports:

- **FTS5 full-text search**: Natural language queries
- **Structured queries**: SQL access to metadata
- **Ranked results**: Most relevant pages first
- **Metadata filtering**: By type, status, verification level

### Why SQLite?

SQLite is chosen because:

- **No server required**: Single file, embedded in the repo
- **Fast FTS5**: Full-text search optimized for LLMs
- **Git-friendly**: Binary file merges cleanly with `.gitattributes`
- **Standard SQL**: Can query programmatically or with standard tools
- **Portable**: Works everywhere Python runs
- **Zero dependencies**: Built into Python's stdlib

### Conflict Resolution

When merging branches that both updated the catalog, git's union merge (configured in `.gitattributes`) combines both changes automatically. If conflicts occur:

```bash
# Rebuild cleanly from the merged pages
python3 .claude/skills/repokb/scripts/catalog.py knowledge
```

This ensures the catalog is always accurate after any merge.

## Standards Compliance

The knowledge base is validated against two standards:

**OKF v0.3**:
- Core format standard from Google Cloud
- Ensures portability and interoperability
- Checked on every commit via git hook
- Checked on every PR via GitHub Actions

**AI-XF v0.6**:
- Extended format for AI consumption
- Superset of OKF with LLM-specific features
- Conformance level 1 (Core)
- Enables better LLM reasoning

### CI Validation

Compliance is enforced automatically in CI/CD via the [dzangolab/okf-actions](https://github.com/dzangolab/okf-actions) GitHub Actions:

- **On every commit** to any branch: Local pre-commit hook validates pages
- **On every pull request**: CI workflow runs full validation
- **Before merge to main**: Compliance gates must pass
- **On merge**: Approval workflows record verification metadata

This ensures your knowledge base is always valid, even during active development.

### Open Standards

Both standards are open, vendor-neutral specifications. This means your knowledge base:

- Won't be locked into one tool or vendor
- Can be migrated or used elsewhere
- Follows industry best practices
- Is built on proven, stable foundations

## See Also

- [Installation](installation.md) - Set up your knowledge base
- [Validation](validation.md) - Understanding the validation rules
- [Confidence](confidence.md) - Trust and metadata explained
- [Usage](usage.md) - Commands for managing the wiki
