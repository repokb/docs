# Evaluations

This guide explains how to use `repokb eval` to test whether your knowledge base helps answer questions correctly.

## Overview

Evaluations measure how well your knowledge base helps Claude answer questions about your project. By asking the same questions over time, you can track whether your documentation is getting better.

## Getting Started

### Prerequisites

Before running evaluations, ensure you have:

- A knowledge base initialized with `repokb init`
- **Claude CLI** installed and signed in from [claude.com/claude-code](https://claude.com/claude-code)
- Questions written in `knowledge/_evals/questions.json`

### Quick Start

1. Write evaluation questions:

```bash
cat > knowledge/_evals/questions.json << 'EOF'
[
  { "id": 1, "question": "What authentication method does the API use?", "added": "2026-11-15" },
  { "id": 2, "question": "How are database migrations handled?", "added": "2026-11-15" }
]
EOF
```

2. Run an evaluation:

```bash
repokb eval
```

3. Grade each answer as correct or incorrect

4. Review the results in `scores.md` and `results.jsonl`

## Writing Evaluation Questions

### Format

Questions are stored in `knowledge/_evals/questions.json` as a JSON array:

```json
[
  {
    "id": 1,
    "question": "What authentication method does the API use?",
    "added": "2026-11-15"
  },
  {
    "id": 2,
    "question": "How are database migrations handled?",
    "added": "2026-11-15",
    "deprecated_since": "2026-11-20"
  }
]
```

### Field Reference

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `id` | number | Yes | Unique identifier (never reused) |
| `question` | string | Yes | The question to ask |
| `added` | string (date) | Yes | When the question was added (ISO date) |
| `deprecated_since` | string (date) | No | When deprecated (omit to ask) |

### Writing Good Questions

A good evaluation question should:

#### ✓ Ask What Code Alone Doesn't Show

Good questions test your knowledge base, not just the code:

```
✓ "What was the reason for choosing PostgreSQL over MySQL?"
✓ "How do we handle API rate limiting and why?"
✓ "What's the deployment procedure and common issues?"
✗ "What language is the API written in?" (code shows this)
```

#### ✓ Be Graded Objectively

A good question has clear correct and incorrect answers:

```
✓ "What are the three main components of the architecture?"
✓ "How do we authenticate API requests?"
✗ "What do you think about our codebase?" (subjective)
```

#### ✓ Cover Important Areas

Include questions about:

- Architecture decisions and trade-offs
- Configuration and environment setup
- Known issues and workarounds
- Security practices
- Deployment procedures
- Team conventions and standards

### Examples

```json
[
  {
    "id": 1,
    "question": "Why does the catalog skip _log/?",
    "added": "2026-11-03"
  },
  {
    "id": 2,
    "question": "What broke when the hook ran in a worktree?",
    "added": "2026-11-03",
    "deprecated_since": "2026-11-10"
  },
  {
    "id": 3,
    "question": "What are the main sections of the knowledge base?",
    "added": "2026-11-15"
  },
  {
    "id": 4,
    "question": "How do we handle breaking changes in dependencies?",
    "added": "2026-11-15"
  }
]
```

## Running Evaluations

### Basic Command

```bash
repokb eval
```

This:

1. Loads all non-deprecated questions from `knowledge/_evals/questions.json`
2. Asks each question to a Claude agent in your repository
3. Presents each answer for you to grade
4. Saves the results when complete

### Command Options

| Option | Effect |
|--------|--------|
| `-d, --dir <name>` | Knowledge base directory (default: auto-detect) |
| `--report` | Rebuild scores from results without asking questions |
| `--model <model>` | Model to use (default: Claude CLI's default) |
| `--timeout <seconds>` | Seconds to wait per answer (default: 600) |
| `-h, --help` | Show help message |

### Examples

```bash
# Use a specific model
repokb eval --model claude-opus-5-6

# Increase timeout for complex questions
repokb eval --timeout 900

# Rebuild scores without asking questions
repokb eval --report

# Use a knowledge base in a different directory
repokb eval --dir second-brain
```

## Grading Answers

When running `repokb eval`, each question displays:

1. The question
2. Claude's answer
3. A prompt to grade the answer

```
Question 1 of 3: "What authentication method does the API use?"

Claude's answer:
The API uses OAuth 2.0 with JWT tokens for authentication. 
Clients request tokens from the /auth endpoint and include them 
in the Authorization header for subsequent requests.

---
Grade this answer:
  (y) Correct
  (n) Incorrect
  (?) Not answered
```

### Grading Options

- **`y` - Correct**: The answer accurately addresses the question
- **`n` - Incorrect**: The answer is wrong or doesn't address the question
- **`?` - Not answered**: Claude didn't provide an answer or timed out

### Grading Strategy

**Correct** if:

- Addresses the specific question
- Factually accurate
- Shows understanding from the knowledge base
- Cites relevant documentation or code

```
Question: "What's the deployment procedure?"

✓ Correct answer:
"We use blue-green deployments with health checks. 
Traffic shifts gradually after the new version passes tests."
```

**Incorrect** if:

- Doesn't address the question
- Factually wrong
- Contradicts documentation
- Makes up information

```
Question: "What's the deployment procedure?"

✗ Incorrect answer:
"We deploy randomly whenever someone feels like it."
(Contradicts documented procedure)
```

**Not Answered** if:

- Claude failed to generate an answer
- Response timed out (default: 600 seconds)
- Answer is completely off-topic

## Results Files

After grading all questions, two files are created/updated:

### `results.jsonl`

A newline-delimited JSON file with evaluation run results:

```jsonl
{"run": 1, "date": "2026-11-15T10:30:00Z", "results": [{"id": 1, "grade": "correct"}, {"id": 2, "grade": "incorrect"}]}
{"run": 2, "date": "2026-11-20T14:15:00Z", "results": [{"id": 1, "grade": "correct"}, {"id": 2, "grade": "correct"}]}
```

### `scores.md`

A human-readable report with:

- Overall score (e.g., "2 / 3")
- Graph of scores over time
- Breakdown by question
- Last 5 runs for each question

```markdown
# Knowledge Base Evaluation Scores

## Overall

**Latest Score**: 2 / 3 (67%)

### Score History

| Date | Score | Percentage |
|------|-------|-----------|
| 2026-11-20 | 2/3 | 67% |
| 2026-11-15 | 1/3 | 33% |

### Score by Question

#### Question 1: "What authentication method does the API use?"

| Run | Date | Grade |
|-----|------|-------|
| 2 | 2026-11-20 | ✓ |
| 1 | 2026-11-15 | ✓ |

#### Question 2: "How are database migrations handled?"

| Run | Date | Grade |
|-----|------|-------|
| 2 | 2026-11-20 | ✓ |
| 1 | 2026-11-15 | ✗ |

#### Question 3: "What's the deployment procedure?"

| Run | Date | Grade |
|-----|------|-------|
| 2 | 2026-11-20 | ✗ |
| 1 | 2026-11-15 | ✓ |
```

## Managing Results

### Viewing Results

```bash
# View scores
cat knowledge/_evals/scores.md

# Query raw results
cat knowledge/_evals/results.jsonl | jq .
```

### Updating Scores Without Running Questions

```bash
repokb eval --report
```

This rebuilds `scores.md` from `results.jsonl` without asking any new questions. Use this after:

- Fixing formatting issues in `scores.md`
- Recovering from accidental changes
- Setting up CI/CD reporting

### Committing Results

Results are NOT auto-committed. After running evals:

```bash
git add knowledge/_evals/results.jsonl knowledge/_evals/scores.md
git commit -m "docs: eval run - improved api auth coverage"
```

This keeps evaluations separate from other changes and makes it easy to track documentation improvements over time.

### Merging Evaluation Branches

The `.gitattributes` file in the knowledge base uses git's union merge for `results.jsonl`:

```
knowledge/_evals/results.jsonl merge=union
knowledge/_evals/questions.json merge=union
```

This allows branches to safely add evaluation runs in parallel. When merged, both runs are included:

```bash
# Branch A adds run 1
# Branch B adds run 2
# After merge, results.jsonl contains both
```

## Improving Scores

If you're getting low scores:

1. **Review what questions fail**: Check `scores.md` for patterns
2. **Check the knowledge base**: Run `/repokb:load --audit` to find gaps
3. **Resync the codebase**: Run `/repokb:resync` to catch code changes
4. **Add documentation**: Write pages on topics questions reveal gaps in
5. **Ingest external sources**: Use `/repokb:ingest` for important references
6. **Re-run evaluations**: After improvements, run `repokb eval` again

### Example Improvement Cycle

```
1. Run: repokb eval
   Score: 1/3 (33%)
   
2. Failed question: "What's our caching strategy?"
   
3. Action: Run /repokb:ingest with caching documentation
   
4. Action: Run /repokb:resync to sync code changes
   
5. Run: repokb eval
   Score: 2/3 (67%) ← Improvement!
```

## Deprecating Questions

As your knowledge base improves, some questions become obsolete. Mark them deprecated:

```json
[
  {
    "id": 1,
    "question": "How do we authenticate?",
    "added": "2026-11-15"
  },
  {
    "id": 2,
    "question": "What's the old auth system? (Deprecated)",
    "added": "2026-11-15",
    "deprecated_since": "2026-11-20"
  }
]
```

Deprecated questions:

- Are not asked during evaluations
- Remain in the file for history
- Do not affect scores

Create a new question (with new `id`) if you rephrase an existing one.

## Considerations

### Evaluation Cost

Each question costs tokens (1 or more API calls per answer). Budget accordingly:

- 10 questions × 5 runs = 50 evaluations
- Expect $1-10+ depending on model and answer length

### Cold Starts

The first evaluation provides a baseline. Subsequent evaluations show progress:

```
Run 1: 1/3 (33%) - Baseline, knowledge base minimal
Run 2: 2/3 (67%) - After adding documentation
Run 3: 3/3 (100%) - After full review
```

### Session Isolation

Each question is asked to a fresh Claude session (`claude -p`) with:

- Your repository code
- Knowledge base
- Claude Code skills
- Read-only tools only

This ensures consistent, isolated evaluations.

### Partial Runs

If you quit early with Ctrl+C or "Quit without saving":

- Results are **not** saved
- `results.jsonl` is not modified
- You can safely restart

## Best Practices

1. **Start with 5-10 questions**: Easy to manage, gives good baseline
2. **Cover different areas**: Architecture, ops, security, development
3. **Run quarterly**: Track progress over time
4. **Deprecate obsoletion**: Remove questions as they become outdated
5. **Share results**: Include `scores.md` in documentation
6. **Iterate**: Use failing grades to identify documentation gaps
