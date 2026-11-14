#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title python3
# @raycast.mode silent

# Optional parameters:
# @raycast.icon 🐍
# @raycast.packageName Developer Utils

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
PYTHON_BIN="$(command -v python3)"

open -na Ghostty.app --args -e "$PYTHON_BIN"
