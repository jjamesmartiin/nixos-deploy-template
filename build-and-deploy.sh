#!/bin/bash
# Core deployment script for nixos-deploy-template
# This script builds the NixOS configuration locally and then copies it to the target system.

ssh-add -l > /dev/null || { echo "No SSH keys found in agent. Please run ssh-add."; exit 1; }

set -e # stop on failure
set -o pipefail

# Display how to use the script
display_usage() {
    echo "Usage: $0 --system|-s <system-name> [--target|-t <deploy-target>] [--user|-u <ssh-user>]"
    echo "  --system|-s <system-name> : The name of the folder in systems/ to build (required)"
    echo "  --target|-t <deploy-target> : The IP or hostname to deploy to. If not provided, <system-name> will be used."
    echo "  --user|-u <ssh-user> : The SSH user for deployment. Defaults to 'root'."
    exit 1
}

# Exit program
die () {
    echo >&2 "$@"
    exit 1
}

# Initialize variables with default values
export SYSTEM=""
export DEPLOY_TARGET=""
export SSH_USER="root"

# Display how to use if no arguments provided
if [[ $# -eq 0 ]]; then
  display_usage
fi

# Parse named arguments
while [[ "$#" -gt 0 ]]; do
    case $1 in
        --system|-s) SYSTEM="$2"; shift ;;
        --target|-t) DEPLOY_TARGET="$2"; shift ;;
        --user|-u)   SSH_USER="$2"; shift ;;
        *) echo "Error: Unknown parameter passed: $1" >&2; exit 1 ;;
    esac
    shift
done

# Validate required arguments
[ -z "$SYSTEM" ] && die "The --system argument is required."

# Use system for deploy target if deploy target is empty 
if [ -z "$DEPLOY_TARGET" ]; then
  DEPLOY_TARGET=$SYSTEM
fi
 
DEPLOY_VERSION="$(git describe --always --dirty 2>/dev/null || echo "untracked") $(date '+%Y-%m-%d %H:%M:%S')"

export NIXPKGS_ALLOW_UNFREE=1

echo "Building NixOS configuration for $SYSTEM..."

# Create the builds directory if it doesn't exist
mkdir -p builds

# Build the system
# This generates a 'result' symlink pointing to the Nix derivation
result=$(nix-build -o builds/$SYSTEM)
export result 

echo "Copying configuration to $DEPLOY_TARGET..."
nix-copy-closure --to $SSH_USER@$DEPLOY_TARGET $result

echo "Activating new configuration on $DEPLOY_TARGET..."
# Execute the switch script built by Nix
ssh -t $SSH_USER@$DEPLOY_TARGET $result/nixos-rebuild-switch $USER "$DEPLOY_VERSION"

echo "Deployment complete."
