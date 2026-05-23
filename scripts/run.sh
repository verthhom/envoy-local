#!/usr/bin/env bash
# run.sh - Main entry point for envoy-local
# Starts a local Envoy proxy instance using a provided or default config.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")"; pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

CONFIG_DIR="${PROJECT_ROOT}/configs"
DEFAULT_CONFIG="${CONFIG_DIR}/envoy.yaml"
ENVOY_BIN="${ENVOY_BIN:-envoy}"
ADMIN_PORT="${ADMIN_PORT:-9901}"
LOG_LEVEL="${LOG_LEVEL:-info}"

usage() {
  cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Script-driven local Envoy proxy setup for testing service mesh configs.

Options:
  -c, --config PATH    Path to Envoy config file (default: configs/envoy.yaml)
  -l, --log-level LVL  Log level: trace|debug|info|warn|error (default: info)
  -a, --admin-port PORT Admin API port (default: 9901)
  -h, --help           Show this help message

Environment Variables:
  ENVOY_BIN     Path to the envoy binary (default: envoy)
  ADMIN_PORT    Admin API port
  LOG_LEVEL     Envoy log level

Examples:
  $(basename "$0")
  $(basename "$0") -c configs/grpc-bridge.yaml -l debug
EOF
}

check_dependencies() {
  if ! command -v "$ENVOY_BIN" &>/dev/null; then
    echo "ERROR: Envoy binary not found at '${ENVOY_BIN}'" >&2
    echo "Install Envoy or set ENVOY_BIN to its path." >&2
    echo "See: https://www.envoyproxy.io/docs/envoy/latest/start/install" >&2
    exit 1
  fi

  echo "Using Envoy: $($ENVOY_BIN --version 2>&1 | head -1)"
}

validate_config() {
  local config_file="$1"

  if [[ ! -f "$config_file" ]]; then
    echo "ERROR: Config file not found: ${config_file}" >&2
    echo "Available configs in ${CONFIG_DIR}:" >&2
    ls "${CONFIG_DIR}"/*.yaml 2>/dev/null | xargs -I{} basename {} || echo "  (none)" >&2
    exit 1
  fi

  echo "Validating config: ${config_file}"
  if ! "$ENVOY_BIN" --mode validate -c "$config_file" 2>&1; then
    echo "ERROR: Config validation failed." >&2
    exit 1
  fi
}

# Parse arguments
CONFIG_FILE="$DEFAULT_CONFIG"

while [[ $# -gt 0 ]]; do
  case "$1" in
    -c|--config)
      CONFIG_FILE="$2"
      shift 2
      ;;
    -l|--log-level)
      LOG_LEVEL="$2"
      shift 2
      ;;
    -a|--admin-port)
      ADMIN_PORT="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage
      exit 1
      ;;
  esac
done

echo "==> envoy-local starting"
check_dependencies
validate_config "$CONFIG_FILE"

echo "Starting Envoy proxy..."
echo "  Config:     ${CONFIG_FILE}"
echo "  Log level:  ${LOG_LEVEL}"
echo "  Admin port: ${ADMIN_PORT}"
echo "  Admin UI:   http://localhost:${ADMIN_PORT}"
echo ""

exec "$ENVOY_BIN" \
  -c "$CONFIG_FILE" \
  --log-level "$LOG_LEVEL" \
  --drain-time-s 5
