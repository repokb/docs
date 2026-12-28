# repokb User Manual

Welcome to the repokb user manual. This guide covers how to install, use, and manage your project's knowledge base using [@dzangolab/repokb](https://github.com/dzangolab/repokb).

## What is repokb?

**repokb** is a CLI tool that creates and manages an **LLM-wiki** in your project — a knowledge base designed to augment Large Language Models with project-specific information. It scaffolds a `knowledge/` directory in [Open Knowledge Format](https://github.com/open-knowledge-format/open-knowledge-format/blob/main/SPEC.md) (OKF) v0.3 and [AI-XF](https://github.com/DavidROliverBA/ai-xf-format) v0.6 format, provides Claude Code skills for reading and writing to it, and integrates with your project's documentation workflow.

### Key Concepts

- **Knowledge Base**: A structured collection of project knowledge stored in Open Knowledge Format
- **Knowledge Catalog**: An SQLite index of all pages for fast searching and querying
- **Claude Code Skills**: Built-in skills that read from and write to your knowledge base
- **Source of Truth**: Your code is the source of truth for *what* the system does, while your knowledge base documents *why*, *how we learned it*, and *what to watch out for*

## Quick Start

The fastest way to get started:

```bash
# Using npx (no installation required)
npx @dzangolab/repokb init

# Or install globally first
npm install -g @dzangolab/repokb
repokb init
```

This will scaffold your knowledge base and set up Claude Code skills.

## What Gets Created

When you run `repokb init`, the following structure is created:

```
knowledge/
├── index.md              # Bundle root - table of contents
├── manifest.ai-xf.yaml   # AI-XF bundle declaration
├── .catalog.sqlite       # Knowledge catalog (auto-generated)
├── AGENTS.md             # Authoring contract and guidelines
├── CLAUDE.md             # Imports AGENTS.md
├── wiki/                 # Project knowledge sections
├── raw/                  # Originals from ingested material
├── _log/                 # Change history
└── _evals/               # Evaluation questions and results
```

Wiki sections include: architecture, CI, components, conventions, domain, local setup, operations, reference, security, technical debt, testing, troubleshooting, and UI.

## Documentation Structure

This manual is organized into the following sections:

- **[How It Works](how-it-works.md)**: Understanding LLM-wikis, OKF/AI-XF specs, and the knowledge base architecture
- **[Installation](installation.md)**: How to install repokb and initialize your knowledge base
- **[Usage](usage.md)**: Guide to repokb commands and Claude Code skills
- **[Validation](validation.md)**: Validating your knowledge base structure
- **[Confidence](confidence.md)**: Understanding confidence and status metadata
- **[Evaluations](evals.md)**: Testing your knowledge base with the eval command

## Requirements

- **Node.js**: 24 or later
- **Claude CLI** (optional): Required for evaluations, available from [claude.com/claude-code](https://claude.com/claude-code)
- **Git**: For version control and git hooks

## Support

For issues, questions, or contributions, visit the [repokb GitHub repository](https://github.com/dzangolab/repokb).

---

**Want to understand what this is?** Start with [How It Works](how-it-works.md).

**Ready to set it up?** Head to the [Installation](installation.md) guide.
