set shell := ["bash", "-c"]

@default:
    just --list

# Install dependencies in virtual environment
@install:
    python3 -m venv venv
    source venv/bin/activate && pip install -r requirements.txt
    echo "✓ Dependencies installed. Activate with: source venv/bin/activate"

# Run development server
@run:
    source venv/bin/activate && ./serve.sh
