#!/usr/bin/env bash
# Deploy the self-hosted Taktloom services to an explicitly named SSH host.
set -euo pipefail
HOST=${1:?usage: server/deploy.sh <ssh-host>}
cd "$(dirname "$0")"
tar --create --gzip --exclude='__pycache__' --exclude='*.pyc' --exclude='*.env' . \
  | ssh "$HOST" 'set -e; rm -rf /opt/lynx/src.new; mkdir -p /opt/lynx/src.new; tar -xzf - -C /opt/lynx/src.new;
                 rm -rf /opt/lynx/src; mv /opt/lynx/src.new /opt/lynx/src; bash /opt/lynx/src/setup.sh'
