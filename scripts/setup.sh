#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
THIRD_DIR="${ROOT_DIR}/3rd"
INSTALL_DIR="${THIRD_DIR}/install"

if [[ "$(uname -s)" != "Linux" || ! -x "$(command -v apt-get || true)" ]]; then
    echo "当前脚本只支持 Debian/Ubuntu 系 Linux 环境。" >&2
    exit 1
fi

missing=()
for package in git build-essential cmake libeigen3-dev libopencv-dev; do
    if [[ "$(dpkg-query -W -f='${db:Status-Status}' "$package" 2>/dev/null)" != installed ]]; then
        missing+=("$package")
    fi
done
if ((${#missing[@]})); then
    sudo_cmd=()
    if ((EUID != 0)); then sudo_cmd=(sudo); fi
    "${sudo_cmd[@]}" apt-get install -y "${missing[@]}"
fi

cd "${ROOT_DIR}"
fetch_dependency() {
    local path="3rd/$1" tag="$2" url="$3"
    if [[ $(git ls-files --stage -- "$path" | cut -d' ' -f1) == 160000 ]]; then
        git submodule update --init --recursive -- "$path"
    elif [[ ! -f "$path/CMakeLists.txt" ]]; then
        git clone --depth 1 --branch "$tag" "$url" "$path"
    fi
}
fetch_dependency osqp v1.0.0 https://github.com/osqp/osqp.git
fetch_dependency osqp-eigen v0.11.0 https://github.com/robotology/osqp-eigen.git

cmake -S "${THIRD_DIR}/osqp" -B "${THIRD_DIR}/build-osqp" \
    -DCMAKE_BUILD_TYPE=Release \
    -DOSQP_BUILD_UNITTESTS=OFF \
    -DOSQP_BUILD_DEMO_EXE=OFF \
    -DFETCHCONTENT_UPDATES_DISCONNECTED=ON \
    -DCMAKE_INSTALL_PREFIX="${INSTALL_DIR}"
cmake --build "${THIRD_DIR}/build-osqp" --parallel
cmake --install "${THIRD_DIR}/build-osqp"

cmake -S "${THIRD_DIR}/osqp-eigen" -B "${THIRD_DIR}/build-osqp-eigen" \
    -DCMAKE_BUILD_TYPE=Release \
    -DBUILD_TESTING=OFF \
    -DCMAKE_PREFIX_PATH="${INSTALL_DIR}" \
    -DCMAKE_INSTALL_PREFIX="${INSTALL_DIR}"
cmake --build "${THIRD_DIR}/build-osqp-eigen" --parallel
cmake --install "${THIRD_DIR}/build-osqp-eigen"

echo "OSQP 和 OsqpEigen 已构建并安装到 ${INSTALL_DIR}。"
