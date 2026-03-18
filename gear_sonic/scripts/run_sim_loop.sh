#!/bin/bash
# Wrapper script to fix boost-python library path issue
# This script sets LD_LIBRARY_PATH before running the Python script

# Get the script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Set LD_LIBRARY_PATH to prioritize virtual environment's boost-python310
CMEEL_LIB_PATH="$REPO_ROOT/.venv_sim/lib/python3.10/site-packages/cmeel.prefix/lib"

if [ -d "$CMEEL_LIB_PATH" ]; then
    if [ -n "$LD_LIBRARY_PATH" ]; then
        export LD_LIBRARY_PATH="$CMEEL_LIB_PATH:$LD_LIBRARY_PATH"
    else
        export LD_LIBRARY_PATH="$CMEEL_LIB_PATH"
    fi
fi

# Activate virtual environment and run the script
source "$REPO_ROOT/.venv_sim/bin/activate"
exec python3 "$SCRIPT_DIR/run_sim_loop.py" "$@"
