#!/usr/bin/env bash
set -euo pipefail

if [ $# -eq 0 ]; then
    echo "Usage: $0 <playId>"
    echo "Error: playId argument is required"
    exit 1
fi

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

playId="$1"

# The operator version the tutorial documents (vars.nix), not the latest release.
version=$(nix eval --raw --file "$DIR/../../../vars.nix" vmOperatorVersion)

{
    echo "export VM_OPERATOR_VERSION=$version"
    cat "$DIR/solve.sh"
} | labctl ssh --machine dev-machine "$playId"
