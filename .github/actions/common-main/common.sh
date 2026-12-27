#!/bin/bash
# https://github.com/281677160/build-actions
# common Module by 28677160
# matrix.target=${FOLDER_NAME}

ACTIONS_VERSION="2.8.0"

function TIME() {
  case "$1" in
    r) local Color="\033[0;31m";;
    g) local Color="\033[0;32m";;
    y) local Color="\033[0;33m";;
    b) local Color="\033[0;34m";;
    z) local Color="\033[0;35m";;
    l) local Color="\033[0;36m";;
    *) local Color="\033[0;0m";;
  esac
echo -e "\n${Color}${2}\033[0m"
}

function variable() {
local overall="$1"
export "${overall}"
echo "${overall}" >> "${GITHUB_ENV}"
}

function Diy_variable() {
# 读取变量
case "${SOURCE_CODE}" in
COOLSNOWWOLF)
  variable REPO_URL="https://github.com/coolsnowwolf/lede"
  variable SOURCE="Lede"
  variable SOURCE_OWNER="Lean"
  variable LUCI_EDITION="23.05"
  variable DISTRIB_SOURCECODE="lede"
  variable GENE_PATH="${HOME_PATH}/package/base-files/files/bin/config_generate"
;;
IMMORTALWRT)
  variable REPO_URL="https://github.com/immortalwrt/immortalwrt"
  variable SOURCE="Immortalwrt"
  variable SOURCE_OWNER="ctcgfw"
  variable DISTRIB_SOURCECODE="immortalwrt"
  variable LUCI_EDITION="$(echo "${REPO_BRANCH}" |sed 's/openwrt-//g')"
  variable GENE_PATH="${HOME_PATH}/package/base-files/files/bin/config_generate"
;;
OFFICIAL)
  variable REPO_URL="https://github.com/openwrt/openwrt"
  variable SOURCE="Official"
  variable SOURCE_OWNER="openwrt"
  variable DISTRIB_SOURCECODE="official"
  variable LUCI_EDITION="$(echo "${REPO_BRANCH}" |sed 's/openwrt-//g')"
  variable GENE_PATH="${HOME_PATH}/package/base-files/files/bin/config_generate"
;;
*)
  TIME r unsupported-source
  exit 1
;;
esac

variable FILES_PATH="${HOME_PATH}/package/base-files/files/etc/shadow"
variable DELETE="${HOME_PATH}/package/base-files/files/etc/deletefile"
variable DEFAULT_PATH="${HOME_PATH}/package/auto-scripts/files/99-first-run"
variable KEEPD_PATH="${HOME_PATH}/package/base-files/files/lib/upgrade/keep.d/base-files-essential"
variable CLEAR_PATH="/tmp/Clear"
variable UPGRADE_DATE="`date -d "$(date +'%Y-%m-%d %H:%M:%S')" +%s`"
variable GUJIAN_DATE="$(date +%m.%d)"
variable LICENSES_DOC="${HOME_PATH}/LICENSES/doc"

# 启动编译时的变量文件
