#!/usr/bin/env bash
# Runs the same checks as the Task 1 pipeline, on my own machine.
# Use it before pushing: if this is green, the pipeline should be green.
set -euo pipefail

cd "$(dirname "$0")/../task-1"

echo "==> Setting up a virtual environment"
[ -d .venv ] || python3 -m venv .venv
# shellcheck disable=SC1091
source .venv/bin/activate
pip install -q -r requirements.txt flake8

echo "==> Lint (flake8)"
flake8 . --max-line-length=100 --exclude .venv

echo "==> Unit tests"
python -m unittest discover -v

echo "==> Docker build"
if docker info >/dev/null 2>&1; then
  docker build -q -t small-app:local .
else
  echo "Docker isn't running here, so I skipped the image build."
fi

echo "All checks passed."
