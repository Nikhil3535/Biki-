#!/usr/bin/env bash

set -e

python3.12 -m venv venv

source venv/bin/activate

python -m pip install --upgrade pip

python -m pip install -r requirements-dev.txt

python -m pytest -v
