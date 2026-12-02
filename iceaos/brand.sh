#!/usr/bin/env bash
# ICEAOS Remote: write our app name, server and server key into the
# hbb_common submodule before building. Run from the repository root.
#
#   ICEAOS_SERVER  host or IP of our rustdesk-server (hbbs), e.g. 1.2.3.4
#   ICEAOS_PUBKEY  contents of id_ed25519.pub on that server (public, not secret)
#
# In GitHub Actions both come from repository variables (Settings > Variables).
set -euo pipefail

CONFIG=libs/hbb_common/src/config.rs
APP_NAME="ICEAOS-Remote"

: "${ICEAOS_SERVER:?ICEAOS_SERVER is empty: set the repository variable first}"
: "${ICEAOS_PUBKEY:?ICEAOS_PUBKEY is empty: set the repository variable first}"

case "$ICEAOS_SERVER$ICEAOS_PUBKEY" in
  *'"'*|*'|'*|*'\'*) echo "server or key contains a forbidden character" >&2; exit 1 ;;
esac

replace() {
  local pattern="$1" replacement="$2"
  if ! grep -qE "$pattern" "$CONFIG"; then
    echo "pattern not found in $CONFIG: $pattern" >&2
    exit 1
  fi
  sed -i -E "s|$pattern|$replacement|" "$CONFIG"
}

replace 'APP_NAME: RwLock<String> = RwLock::new\("RustDesk"\.to_owned\(\)\)' \
        "APP_NAME: RwLock<String> = RwLock::new(\"$APP_NAME\".to_owned())"
replace 'ORG: RwLock<String> = RwLock::new\("com\.carriez"\.to_owned\(\)\)' \
        'ORG: RwLock<String> = RwLock::new("com.iceaos".to_owned())'
replace '^pub const RENDEZVOUS_SERVERS: &\[&str\] = &\[[^]]*\];' \
        "pub const RENDEZVOUS_SERVERS: \&[\&str] = \&[\"$ICEAOS_SERVER\"];"
replace '^pub const RS_PUB_KEY: &str = "[^"]*";' \
        "pub const RS_PUB_KEY: \&str = \"$ICEAOS_PUBKEY\";"

echo "ICEAOS branding applied:"
grep -nE 'APP_NAME: RwLock|ORG: RwLock|^pub const RENDEZVOUS_SERVERS|^pub const RS_PUB_KEY' "$CONFIG"
