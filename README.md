# repokb User Manual

This repository contains the user manual for [@dzangolab/repokb](https://github.com/dzangolab/repokb), built with mkdocs.

## Setup

### Prerequisites

- Python 3.9 or later

### Installation

1. Clone the repository:

```bash
git clone https://github.com/dzangolab/repokb-docs.git
cd repokb-docs
```

2. Create a virtual environment:

```bash
python3 -m venv venv
source venv/bin/activate
```

3. Install dependencies:

```bash
pip install -r requirements.txt
```

## Building

This site uses the [ReadTheDocs](https://www.mkdocs.org/user-guide/choosing-your-theme/#readthedocs) theme for mkdocs.

### Development Server

Serve the documentation locally with hot-reload. The port is configured via the `MKDOCS_PORT` environment variable (default: 8080):

**Using the provided script** (recommended):

```bash
# Using default port 8080
./serve.sh

# Using a custom port
MKDOCS_PORT=9000 ./serve.sh
```

**Or use mkdocs directly**:

```bash
mkdocs serve --dev-addr localhost:8080
```

Visit the URL shown in the terminal output in your browser.

### Static Build

Build the static site for deployment:

```bash
mkdocs build
```

The built site is in the `site/` directory.

## Documentation Structure

```
docs/
├── index.md          # Home page
├── installation.md   # Installation and setup guide
├── usage.md          # Commands and skills reference
├── validation.md     # Validation and structure guidelines
├── confidence.md     # Trust metadata and status tracking
└── evals.md          # Evaluation and scoring guide
```

## Sections

- **[Installation](docs/installation.md)**: How to install repokb and initialize your knowledge base
- **[Usage](docs/usage.md)**: Guide to repokb commands and Claude Code skills
- **[Validation](docs/validation.md)**: Validating your knowledge base structure and content
- **[Confidence](docs/confidence.md)**: Understanding confidence levels and trust metadata
- **[Evaluations](docs/evals.md)**: Testing your knowledge base with the eval command

## Configuration

The site is configured in `mkdocs.yml`. Key settings:

- **Site name**: repokb User Manual
- **Theme**: Material for MkDocs
- **Build directory**: `site/`
- **Docs directory**: `docs/`

## Contributing

To contribute to the documentation:

1. Create a branch for your changes
2. Edit or add files in `docs/`
3. Test locally with `mkdocs serve`
4. Submit a pull request

## License

This documentation is part of the repokb project and follows the same license.

## Support

For issues or questions about repokb, visit the [repokb repository](https://github.com/dzangolab/repokb).
