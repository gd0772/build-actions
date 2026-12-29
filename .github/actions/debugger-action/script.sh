#!/bin/bash
# SSH remote via upterm (tmate.io DNS is dead, replaced 2026-12-29)
set -uo pipefail; export TERM=xterm-256color
TIMEOUT_MIN="${INPUT_TIMEOUT_MINUTES:-30}"
READY_TIMEOUT_SEC="${UPTERM_READY_TIMEOUT_SEC:-120}"
UPTERM_VERSION="${UPTERM_VERSION:-0.14.3}"
WORKDIR="$(mktemp -d /tmp/upterm-XXXXXX)"
LOG="${WORKDIR}/upterm.log"
SESSION="upterm-ssh"
cleanup() { tmux kill-session -t "${SESSION}" 2>/dev/null || true; }
trap cleanup EXIT
echo "正在安装 SSH 远程工具 upterm ${UPTERM_VERSION}..."
if ! curl -fsSL --connect-timeout 15 --max-time 90 --retry 2 -o "${WORKDIR}/upterm.tar.gz" "https://github.com/owenthereal/upterm/releases/download/v${UPTERM_VERSION}/upterm_linux_amd64.tar.gz"; then echo "::warning::upterm 下载失败,跳过 SSH 远程,继续编译"; exit 0; fi
tar -xzf "${WORKDIR}/upterm.tar.gz" -C "${WORKDIR}" || { echo "::warning::upterm 解压失败,跳过 SSH 远程,继续编译"; exit 0; }
UPTERM="${WORKDIR}/upterm"
chmod +x "${UPTERM}"
"${UPTERM}" --version || true
command -v tmux >/dev/null 2>&1 || sudo apt-get install -y tmux >/dev/null 2>&1 || true
tmux kill-session -t "${SESSION}" 2>/dev/null || true
tmux new-session -d -s "${SESSION}" -c "${PWD}"
tmux send-keys -t "${SESSION}" "echo SSH-connected-run-make-menuconfig-then-exit-to-continue-build" Enter
mkdir -p ~/.upterm ~/.ssh; [ -f ~/.upterm/id_ed25519 ] || ssh-keygen -t ed25519 -f ~/.upterm/id_ed25519 -N '' -q; rm -f ~/.upterm/client_ed25519 ~/.upterm/client_ed25519.pub; ssh-keygen -t ed25519 -f ~/.upterm/client_ed25519 -N '' -q; cp ~/.upterm/client_ed25519.pub ~/.upterm/authorized_keys; ssh-keyscan -T 10 uptermd.upterm.dev >> ~/.upterm/known_hosts 2>/dev/null || true; cp ~/.upterm/known_hosts ~/.ssh/known_hosts 2>/dev/null || true; echo "Running upterm..."
echo "正在启动 SSH 远程(upterm),请稍候输出连接信息..."; echo "说明: 连接信息出来后,按系统把一键连接整段复制粘贴到终端回车即可,无需手动保存私钥或输入 yes"; : > "${LOG}"
( for i in $(seq 1 "${READY_TIMEOUT_SEC}"); do SSH_LINE="$(grep -Eo 'ssh [A-Za-z0-9._:=-]+@[A-Za-z0-9.-]+' "${LOG}" | head -n 1 || true)"; if [ -n "${SSH_LINE}" ]; then SSH_TARGET="${SSH_LINE#ssh }"; KEY_B64="$(base64 -w0 ~/.upterm/client_ed25519)"; echo "::notice title=SSH远程配置::请在日志中按系统复制一键连接整段,粘贴回车即可连接"; echo "========== SSH 一键连接(整段复制粘贴,不要改动) =========="; echo "【Windows】打开 PowerShell,把下面一整行完整复制粘贴后回车:"; echo "\$k=\"\$env:USERPROFILE\upterm_key\"; [IO.File]::WriteAllText(\$k,[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('${KEY_B64}'))); icacls \$k /inheritance:r /grant:r \"\$(\$env:USERNAME):(F)\" | Out-Null; ssh -i \$k -o StrictHostKeyChecking=accept-new -o IdentitiesOnly=yes ${SSH_TARGET}"; echo "【Linux/macOS】打开终端,把下面一整行完整复制粘贴后回车:"; echo "printf %s '${KEY_B64}' | base64 -d > /tmp/upterm_key && chmod 600 /tmp/upterm_key && ssh -i /tmp/upterm_key -o StrictHostKeyChecking=accept-new -o IdentitiesOnly=yes ${SSH_TARGET}"; echo "说明: 已自动写入私钥并设置权限,首次连接自动确认指纹,无需再手动保存私钥或输入 yes"; echo "连上后执行 make menuconfig 配置固件,保存退出后输入 exit 断开,编译自动继续"; echo "等待连接超时: ${TIMEOUT_MIN} 分钟;注意: 日志含临时私钥,看到日志的人都能连入,请勿公开分享"; exit 0; fi; sleep 1; done; echo "::warning::upterm ${READY_TIMEOUT_SEC}s 内未输出连接信息,跳过 SSH 远程,继续编译"; tail -n 50 "${LOG}" || true; tmux kill-session -t "${SESSION}" 2>/dev/null || true; pkill -f 'upterm host' || true ) &
WATCHER_PID=$!
timeout "${TIMEOUT_MIN}m" "${UPTERM}" host --accept --private-key ~/.upterm/id_ed25519 --known-hosts ~/.ssh/known_hosts --authorized-keys ~/.upterm/authorized_keys --force-command "tmux attach -t ${SESSION}" -- tmux attach -t "${SESSION}" < <(sleep 3; echo yes; sleep 100000) 2>&1 | tee -a "${LOG}"
STATUS=${PIPESTATUS[0]}
kill "${WATCHER_PID}" 2>/dev/null || true
if [ "${STATUS:-0}" -eq 124 ]; then echo "::warning::SSH 远程等待超过 ${TIMEOUT_MIN} 分钟,结束 SSH,继续编译"; fi
echo "SSH 远程结束,继续编译"
exit 0
