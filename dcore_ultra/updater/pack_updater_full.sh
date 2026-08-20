#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/../../../../.." && pwd)"

TARGET_PACKAGE_DIR="${SCRIPT_DIR}/target_package"
OUTPUT_PACKAGE_DIR="${ROOT_DIR}/output_package"
PACKAGING_TOOLS_DIR="${ROOT_DIR}/base/update/packaging_tools"
PRIVATE_KEY="${TARGET_PACKAGE_DIR}/updater_config/rsa_private_key2048.pem"
UPDATER_BINARY_SRC="${ROOT_DIR}/out/dcore_ultra/packages/phone/updater/bin/updater_binary"
UPDATER_BINARY_DST="${TARGET_PACKAGE_DIR}/updater_binary"

require_file() {
    if [[ ! -f "$1" ]]; then
        echo "missing file: $1" >&2
        exit 1
    fi
}

require_dir() {
    if [[ ! -d "$1" ]]; then
        echo "missing directory: $1" >&2
        exit 1
    fi
}

require_dir "${TARGET_PACKAGE_DIR}"
require_dir "${PACKAGING_TOOLS_DIR}"
require_file "${PRIVATE_KEY}"
require_file "${UPDATER_BINARY_SRC}"

mkdir -p "${OUTPUT_PACKAGE_DIR}"
rm -f "${UPDATER_BINARY_DST}"
install -m 755 "${UPDATER_BINARY_SRC}" "${UPDATER_BINARY_DST}"

cd "${PACKAGING_TOOLS_DIR}"

TARGET_PACKAGE_REL="$(realpath --relative-to="${PACKAGING_TOOLS_DIR}" "${TARGET_PACKAGE_DIR}")"
OUTPUT_PACKAGE_REL="$(realpath --relative-to="${PACKAGING_TOOLS_DIR}" "${OUTPUT_PACKAGE_DIR}")"
PRIVATE_KEY_REL="$(realpath --relative-to="${PACKAGING_TOOLS_DIR}" "${PRIVATE_KEY}")"

python3 build_update.py "${TARGET_PACKAGE_REL}" "${OUTPUT_PACKAGE_REL}" -pk "${PRIVATE_KEY_REL}"
