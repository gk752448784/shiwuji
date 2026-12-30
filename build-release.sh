#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOOLS_DIR="${HARMONYOS_CLI_DIR:-${HOME}/.local/share/harmonyos/command-line-tools}"
HVIGORW="${TOOLS_DIR}/bin/hvigorw"
JAVA_BIN="${TOOLS_DIR}/tool/jre/bin/java"
SIGN_TOOL="${TOOLS_DIR}/sdk/default/openharmony/toolchains/lib/hap-sign-tool.jar"
PACK_TOOL="${TOOLS_DIR}/sdk/default/openharmony/toolchains/lib/app_packing_tool.jar"

SIGN_DIR="${HOME}/.harmonyos-signing/shiwuji"
P12_FILE="${SIGN_DIR}/shiwuji_release.p12"
CER_FILE="${SIGN_DIR}/shiwuji_release.cer"
P7B_FILE="${SIGN_DIR}/shiwuji_release_profileRelease.p7b"
KEY_ALIAS="shiwuji_release"

for f in "${P12_FILE}" "${CER_FILE}" "${P7B_FILE}"; do
  if [[ ! -f "${f}" ]]; then
    echo "ERROR: missing signing file: ${f}" >&2
    exit 1
  fi
done

STAGE_DIR="/tmp/shiwuji-harmonyos-release"
DIST_DIR="${SCRIPT_DIR}/dist"
OUT_APP="${DIST_DIR}/shiwuji-harmonyos-release-signed.app"
DOWNLOADS_APP="${HOME}/Downloads/shiwuji-harmonyos-release-signed.app"

export DEVECO_SDK_HOME="${TOOLS_DIR}/sdk"
export PATH="${TOOLS_DIR}/tool/node/bin:${TOOLS_DIR}/bin:${PATH}"

rm -rf "${STAGE_DIR}"
mkdir -p "${STAGE_DIR}" "${DIST_DIR}"
rsync -a --exclude 'dist' --exclude '.hvigor' --exclude 'entry/build' --exclude 'build' --exclude 'tests' "${SCRIPT_DIR}/" "${STAGE_DIR}/"

echo "==> [1/4] 编译 Release HAP 与 pack.info..."
cd "${STAGE_DIR}"
"${HVIGORW}" assembleHap --mode module -p product=default -p buildMode=release --no-daemon
"${HVIGORW}" assembleApp --mode project -p product=default -p buildMode=release --no-daemon

UNSIGNED_HAP="${STAGE_DIR}/entry/build/default/outputs/default/entry-default-unsigned.hap"
PACK_INFO="${STAGE_DIR}/build/outputs/default/pack.info"
if [[ ! -f "${PACK_INFO}" ]]; then
  PACK_INFO="$(find "${STAGE_DIR}/entry/build" "${STAGE_DIR}/build" -name pack.info -type f 2>/dev/null | head -n 1)"
fi
if [[ ! -f "${UNSIGNED_HAP}" || ! -f "${PACK_INFO}" ]]; then
  echo "ERROR: build outputs missing (hap=${UNSIGNED_HAP}, pack.info=${PACK_INFO})" >&2
  exit 1
fi

echo ""
read -r -s -p "请输入 ${P12_FILE} 密钥库密码: " STORE_PWD
echo ""
if [[ -z "${STORE_PWD}" ]]; then
  echo "ERROR: 密码不能为空" >&2
  exit 1
fi

SIGNED_DIR="${STAGE_DIR}/signed"
mkdir -p "${SIGNED_DIR}"
SIGNED_HAP="${SIGNED_DIR}/entry-default.hap"
HVIGOR_APP="$(find "${STAGE_DIR}/build/outputs/default" -name "*-unsigned.app" -type f | head -n 1)"
PAC_JSON="${SIGNED_DIR}/pac.json"
if [[ -f "${HVIGOR_APP}" ]]; then
  unzip -o -j "${HVIGOR_APP}" pac.json -d "${SIGNED_DIR}" >/dev/null 2>&1 || true
fi
if [[ ! -f "${PAC_JSON}" ]]; then
  echo '{"dataProcess":[],"specialAPIs":[]}' > "${PAC_JSON}"
fi
UNSIGNED_APP="${STAGE_DIR}/shiwuji-release-unsigned.app"

echo "==> [2/4] 签名 Release HAP (entry-default.hap)..."
"${JAVA_BIN}" -jar "${SIGN_TOOL}" sign-app \
  -mode localSign \
  -keyAlias "${KEY_ALIAS}" \
  -keyPwd "${STORE_PWD}" \
  -keystorePwd "${STORE_PWD}" \
  -appCertFile "${CER_FILE}" \
  -profileFile "${P7B_FILE}" \
  -keystoreFile "${P12_FILE}" \
  -signAlg SHA256withECDSA \
  -compatibleVersion 12 \
  -signCode 1 \
  -inFile "${UNSIGNED_HAP}" \
  -outFile "${SIGNED_HAP}"

echo "==> [3/4] 打包 .app (含 entry-default.hap + pack.info + pac.json)..."
"${JAVA_BIN}" -jar "${PACK_TOOL}" \
  --mode app \
  --hap-path "${SIGNED_HAP}" \
  --pack-info-path "${PACK_INFO}" \
  --pac-json-path "${PAC_JSON}" \
  --out-path "${UNSIGNED_APP}" \
  --force true

echo "==> [4/4] 签名 .app 并校验..."
"${JAVA_BIN}" -jar "${SIGN_TOOL}" sign-app \
  -mode localSign \
  -keyAlias "${KEY_ALIAS}" \
  -keyPwd "${STORE_PWD}" \
  -keystorePwd "${STORE_PWD}" \
  -appCertFile "${CER_FILE}" \
  -profileFile "${P7B_FILE}" \
  -keystoreFile "${P12_FILE}" \
  -signAlg SHA256withECDSA \
  -inForm zip \
  -signCode 0 \
  -inFile "${UNSIGNED_APP}" \
  -outFile "${OUT_APP}"

"${JAVA_BIN}" -jar "${SIGN_TOOL}" verify-app \
  -inFile "${OUT_APP}" \
  -inForm zip \
  -outCertChain "${STAGE_DIR}/verify_cert.cer" \
  -outProfile "${STAGE_DIR}/verify_profile.p7b"

unset STORE_PWD
cp -f "${OUT_APP}" "${DOWNLOADS_APP}"

echo ""
echo "OK: 正式上架包已生成并校验通过："
ls -lh "${OUT_APP}" "${DOWNLOADS_APP}"
