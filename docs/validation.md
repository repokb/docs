# Validation

This guide explains how repokb validates your knowledge base structure and content.

## Overview

Validation ensures your knowledge base conforms to standards and best practices. repokb uses two layers of validation:

1. **Git hooks** - Local validation on every commit
2. **GitHub Actions** - CI/CD validation on every pull request

## Local Validation

### Pre-commit Hook

The pre-commit hook runs automatically before each commit if git hooks are configured:

```bash
# Configure hooks (usually done by repokb init)
git config core.hooksPath .githooks
```

The hook:

1. Rebuilds the knowledge catalog from staged pages
2. Validates all pages against OKF/AI-XF standards
3. Prevents commits with validation errors (unless forced)

### Manual Validation

Rebuild and validate the catalog manually:

```bash
python3 .claude/skills/repokb/scripts/catalog.py knowledge
```

If validation fails, the command exits with status 1 and displays errors.

## GitHub Actions Validation

### dzangolab/okf-actions

The [dzangolab/okf-actions](https://github.com/dzangolab/okf-actions) GitHub Actions provide automated validation and approval workflows:

- **okf-validate**: Validates all pages against OKF/AI-XF standards on every PR and push to `main`
- **okf-approve**: Marks pages as `stable` and records verification on merge
- **okf-status**: Manual workflow to verify or deprecate pages after merge

These are configured during `repokb init` and work alongside the catalog validation.

### kb-catalog Workflow

The `.github/workflows/kb-catalog.yml` workflow:

- Runs on every pull request and push to `main`
- Rebuilds the knowledge catalog
- Verifies it matches the pages
- Fails if the catalog is out of sync

This ensures the catalog is always committed alongside page changes.

### okf-validate Workflow

This workflow (from dzangolab/okf-actions) is configured during `repokb init`. It:

- Validates against [AI-XF](https://github.com/DavidROliverBA/ai-xf-format) 0.6 at conformance level 1
- Checks OKF v0.3 compliance for indexes
- Runs on every pull request and push to `main`

**Validation rules** (in `.github/okf-validate.yml`):

```yaml
rules:
  - paths: ["knowledge/**/index.md", "!knowledge/raw/**"]
    spec: okf
    version: "0.3"
  - paths: [knowledge/**, "!knowledge/raw/**"]
    spec: ai-xf
    version: "0.6"
```

**What gets validated**:

- Every page has a `type` and `id` (except indexes and `raw/`)
- Required metadata fields are present
- Link formats are correct
- Cross-references are resolvable

**Excluded from validation**:

- `raw/` - Stores original unmodified sources
- `_evals/` - Evaluation tests
- `_log/` - Change history

### Common Validation Errors

**Missing `type` field**

Error: Page is missing required `type` in frontmatter.

```yaml
---
type: guide  # Add this
id: my-page-123
---
```

Allowed types: `guide`, `concept`, `reference`, `how-to`, `decision`, `issue`, etc.

**Missing `id` field**

Error: Page is missing required unique `id`.

```yaml
---
type: guide
id: unique-page-id-123  # Add this
---
```

IDs should be:

- Unique within the knowledge base
- Lowercase with hyphens (kebab-case)
- Descriptive of the page content

**Index pages without frontmatter**

Correct - `index.md` files should NOT have frontmatter:

```markdown
# Section Name

Description of this section...

## Subsection 1

...
```

**Invalid heading structure**

Error: Headings skip levels or use wrong hierarchy.

Correct structure:

```markdown
# Main Title (h1 - one per page)

## Section (h2)

### Subsection (h3)

Content here...

## Another Section (h2)

### Another Subsection (h3)
```

**Broken links**

Error: Links point to non-existent pages.

Use paths relative to knowledge base root:

```markdown
[Link text](./wiki/architecture/design-patterns.md)
[Concept link](./wiki/components/api-server.md#configuration)
```

## Knowledge Base Structure

The knowledge base follows this structure:

```
knowledge/
├── index.md              # Root index (no frontmatter)
├── manifest.ai-xf.yaml   # AI-XF bundle declaration
├── AGENTS.md             # Authoring guidelines
├── wiki/                 # Concept documents (validated)
│   ├── index.md
│   ├── architecture/
│   ├── ci/
│   ├── components/
│   ├── conventions/
│   ├── domain/
│   ├── local/
│   ├── operations/
│   ├── reference/
│   ├── security/
│   ├── technical-debt/
│   ├── testing/
│   ├── troubleshooting/
│   └── ui/
├── raw/                  # Originals (not validated)
├── _log/                 # Change logs (validated but different rules)
└── _evals/               # Evaluations (not validated)
```

### Section Guidelines

Each section under `wiki/` serves a specific purpose:

| Section | Purpose |
|---------|---------|
| **architecture** | System design, patterns, decisions |
| **ci** | Build, test, deploy pipelines |
| **components** | Individual modules and services |
| **conventions** | Code style, naming, practices |
| **domain** | Business logic and domain model |
| **local** | Setup, environment, development tools |
| **operations** | Deployment, monitoring, scaling |
| **reference** | APIs, configurations, schemas |
| **security** | Authentication, authorization, vulnerabilities |
| **technical-debt** | Known issues and improvement areas |
| **testing** | Test strategy, coverage, tools |
| **troubleshooting** | Common problems and solutions |
| **ui** | User interface, design patterns |

## Semantic Heading Structure

Every page must follow a strict heading hierarchy:

- **Exactly one `#` (h1)**: The page title
- **`##` (h2)**: Major sections
- **`###` (h3)**: Subsections
- Never skip heading levels

Each heading must clearly describe its section content. Avoid:

- Generic titles like "Contents" or "Pages"
- Abbreviated headings
- Unclear structure

Example:

```markdown
# API Rate Limiting Strategy

## Overview
Explanation of rate limiting approach...

## Implementation
Details about how it works...

### Request Headers
How rate limit headers are set...

### Response Codes
Which status codes indicate rate limits...

## Troubleshooting
Common issues...
```

## Frontmatter Requirements

Every page (except `index.md` and `raw/`) requires:

```yaml
---
type: <type>  # Required: page type
id: <id>      # Required: unique identifier
status: draft|stable|deprecated  # Optional: review status
verified: <name>      # Optional: who verified it
stale_after: <date>   # Optional: when to review
---
```

### Status Values

- **`draft`**: Inferred rather than verified (default)
- **`stable`**: Reviewed and approved
- **`deprecated`**: No longer accurate or relevant; kept for historical reference

### Verified Field

Records who verified the page:

```yaml
verified: "Alice Smith"
```

### Stale After

Indicates when the page should be reviewed:

```yaml
stale_after: "2026-12-31"
```

## Merge Conflicts

When merging branches that both modify pages:

1. The `.gitattributes` file uses git's union merge for `_log/` files
2. Manual conflicts in page files should be resolved carefully
3. Rebuild the catalog after resolving conflicts:

```bash
python3 .claude/skills/repokb/scripts/catalog.py knowledge
```

## Linting Page Content

While repokb validates structure, follow these content guidelines:

### Citation Format

All claims should cite code or documentation:

```
According to [this code](repo://src/api/server.ts#L42-L50), the server listens on port 3000.
```

### Tag Usage

Tag pages with relevant keywords:

```yaml
---
type: guide
id: api-authentication
tags: [security, api, authentication]
---
```

### Cross-references

Link to related pages:

```markdown
See also: [API Architecture](./architecture/api-design.md)
```

## Approval and Status Workflow

The [dzangolab/okf-actions](https://github.com/dzangolab/okf-actions) provide automated approval and verification:

### How Approval Works

1. Pages start as `status: draft`
2. When a pull request is merged, `okf-approve` runs automatically
3. If configured with reviewers, it marks pages as `stable`
4. The `verified` field records who approved it and when
5. The workflow rebuilds the catalog to include verification metadata

### Installing Approval and Status Workflows

Installing approval and status workflows is **optional**. You have three options:

**Option 1: Enable with the `--okf-approve` flag**

```bash
repokb init --okf-approve --owners "@alice @bob"
```

**Option 2: During interactive setup**

When running `repokb init` without flags, it will prompt you to add approval workflows. Answer `yes` at the prompt:

```bash
repokb init
# When prompted: "Add GitHub Actions for knowledge approval? (y/n)"
# Answer: y
# When prompted: "GitHub users/teams who review the knowledge base:"
# Enter: @alice @bob
```

**Option 3: Explicitly skip approval workflows**

If you want to skip approval workflows during setup, use the `--no-okf-approve` flag:

```bash
repokb init --no-okf-approve
```

This will also skip the interactive prompt about approval workflows.

**After repo initialization:**

If you already initialized a knowledge base without these workflows, you can install them later by running `repokb init` again with the `--okf-approve` option. This will add the workflows to an existing knowledge base without reinitializing it.

### Manual Verification with okf-status

The [okf-status](https://github.com/dzangolab/okf-actions/tree/main/status) workflow allows manual verification after merge:

- **Verify pages**: Manually mark pages as `stable` after reviewing them in production
- **Deprecate pages**: Change a page's status to `deprecated` after learning it's no longer accurate
- **Reset to draft**: Change `stable` pages back to `draft` if they need review
- **Records verification**: Each action records who ran it and when
- **Manual trigger**: Run by hand as needed, unlike `okf-approve` which runs automatically on merge

This is useful when you want to verify pages after they've been live for a while, or when you discover that documentation needs updating after merge.

## Deprecation

Deprecate pages when they're no longer accurate:

```yaml
---
type: guide
id: old-approach
deprecated_since: "2026-11-15"
---

# Old Approach (Deprecated)

!!! warning
    This approach was replaced on 2026-11-15. See [New Approach](./new-approach.md) instead.
```

## Health Audit

Check the overall health of your knowledge base:

```
/repokb:load --audit
```

This reports:

- Pages that are stale (beyond `stale_after`)
- Trust levels of all pages
- Broken links and references
- Missing documentation in covered sections
