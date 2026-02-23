
#!/usr/bin/env bash
set -Eeuo pipefail

# -----------------------------
# Configuration / Defaults
# -----------------------------
DEFAULT_IFACE="eth2"
IFACE="${1:-$DEFAULT_IFACE}"
COUNTDOWN_SECONDS=10

# -----------------------------
# Helpers
# -----------------------------
countdown_exit() {
  local code="${1:-1}"
  local msg="${2:-"Exiting..."}"
  local s="${3:-$COUNTDOWN_SECONDS}"

  echo "Error: $msg" >&2
  echo "Exiting in ${s}s..." >&2

  while (( s > 0 )); do
    printf "\rExit in %2ds... " "$s" >&2
    sleep 1
    ((s--))
  done

  echo >&2
  exit "$code"
}

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || countdown_exit 127 "Required command not found: $1"
}

# -----------------------------
# Main
# -----------------------------
need_cmd ip
need_cmd awk
need_cmd cut
need_cmd head

# Check interface exists
ip link show dev "$IFACE" >/dev/null 2>&1 \
  || countdown_exit 2 "Network interface '$IFACE' not found."

# Extract the first global-scoped IPv4 address on the interface
remote_ipadd="$(
  ip -o -4 addr show dev "$IFACE" scope global \
  | awk '{print $4}' \
  | cut -d/ -f1 \
  | head -n1
)"

if [[ -n "${remote_ipadd:-}" ]]; then
  echo "Remote IP Address found on ${IFACE}: ${remote_ipadd}"
else
  countdown_exit 3 "No global IPv4 address found on interface '${IFACE}'. \n Run \`ifconfig\` to troubleshoot."
fi
