#!/bin/bash
# Development server wrapper that respects MKDOCS_PORT environment variable
# Default port: 8080

PORT=${MKDOCS_PORT:-8080}
HOST=${MKDOCS_HOST:-localhost}

echo "Starting mkdocs server on http://$HOST:$PORT"
echo "To use a different port, set MKDOCS_PORT:"
echo "  MKDOCS_PORT=9000 ./serve.sh"
echo ""

mkdocs serve --dev-addr "$HOST:$PORT"
