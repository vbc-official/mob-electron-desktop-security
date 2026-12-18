#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="089"
SKILL_SLUG="mob-electron-desktop-security"
REPO_URL="https://github.com/vbc-official/mob-electron-desktop-security.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Electron Version" "Target Electron release and Chromium/Node versions."
  printf '  - %s: %s\n' "IPC Surface" "Required main-process capabilities (filesystem, keychain, native menus, shell)."
  printf '  - %s: %s\n' "Content Sources" "Local bundled UI vs remote URLs, OAuth popups, and external links."
  printf '  - %s: %s\n' "Signing & Update Infra" "macOS Developer ID + Notarization, Windows EV/Authenticode, and update server."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Hardened BrowserWindow webPreferences and strict CSP configuration."
  printf '%s\n' "2. [ ] Typed contextBridge preload script with narrow IPC methods and Zod-validated ipcMain handlers."
  printf '%s\n' "3. [ ] Navigation/openExternal origin allowlist and session permission handler."
  printf '%s\n' "4. [ ] Configured Electron Fuses, macOS notarization, Windows signing, and auto-updater."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Lock Down BrowserWindow WebPreferences"
  printf '   - %s\n' "Set nodeIntegration: false, contextIsolation: true, sandbox: true, and webSecurity: true globally."
  printf '   - %s\n' "Disable allowRunningInsecureContent and experimentalFeatures across all windows and webviews."
  printf '%s\n' "2. Build Least-Privilege Preload Bridge"
  printf '   - %s\n' "Expose typed domain methods in preload.ts via contextBridge.exposeInMainWorld."
  printf '   - %s\n' "Never expose raw ipcRenderer.send, ipcRenderer.invoke, or Node fs/child_process modules."
  printf '%s\n' "3. Validate IPC Senders and Navigation"
  printf '   - %s\n' "Check event.senderFrame.url against trusted app origins inside every ipcMain.handle handler."
  printf '   - %s\n' "Intercept will-navigate and setWindowOpenHandler to block untrusted origins and open external links safely."
  printf '%s\n' "4. Enforce CSP and Permission Handlers"
  printf '   - %s\n' "Set a strict Content-Security-Policy via session.defaultSession.webRequest.onHeadersReceived."
  printf '   - %s\n' "Implement session.setPermissionRequestHandler to deny camera, mic, and geolocation unless explicitly required."
  printf '%s\n' "5. Configure Signed Auto-Updates and Fuse Checks"
  printf '   - %s\n' "Enable Electron Fuses (RunAsNode = false, EnableCookieEncryption = true, OnlyLoadAppFromAsar = true)."
  printf '   - %s\n' "Configure code signing, Apple notarization, and signature-verified electron-updater releases."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Never pass user-controlled URLs directly to shell.openExternal(); validate protocol is strictly https: or http:."
  printf '  * %s\n' "Do not load remote HTTP content or disable webSecurity even in staging builds."
  printf '  * %s\n' "Every ipcMain handler must validate payload types/schemas (e.g., with Zod) before touching OS APIs."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
