# Hardening Electron Desktop Apps with Context Isolation and Auto-Update (Gia cố Bảo mật Ứng dụng Desktop Electron với Context Isolation và Auto-Update)

> **Category / Danh mục:** Mobile, Desktop & Extensions | **Repository:** `vbc-official/mob-electron-desktop-security` | **License:** MIT

- **EN:** Hardens Electron desktop applications using contextIsolation, sandboxed renderers, strict IPC validation, CSP headers, and signed auto-update pipelines.
- **VI:** **Gia cố Bảo mật Ứng dụng Desktop Electron với Context Isolation và Auto-Update** - Bảo mật ứng dụng desktop Electron bằng contextIsolation, renderer chạy trong sandbox, kiểm tra IPC chặt chẽ, header CSP và luồng tự động cập nhật có chữ ký.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Hardening Electron Desktop Apps with Context Isolation and Auto-Update** (**Gia cố Bảo mật Ứng dụng Desktop Electron với Context Isolation và Auto-Update**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Auditing or hardening an existing Electron app against RCE and XSS escalation.
- Designing a secure preload script with contextBridge and validated IPC handlers.
- Configuring code-signed macOS/Windows auto-updates with electron-updater.

**Sample Prompts (EN / VI):**
- *"Use `mob-electron-desktop-security` to execute Hardening Electron Desktop Apps with Context Isolation and Auto-Update for my current project."*
- *"Áp dụng skill `mob-electron-desktop-security` (Gia cố Bảo mật Ứng dụng Desktop Electron với Context Isolation và Auto-Update) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Hardening Electron Desktop Apps with Context Isolation and Auto-Update."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Enable contextIsolation: true, nodeIntegration: false, and sandbox: true on all BrowserWindows.
- Expose only narrow, intent-specific functions via contextBridge instead of generic ipcRenderer wrappers.
- Validate sender origin, frame URL, and argument schemas in every ipcMain.handle listener.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Electron Version** | Target Electron release and Chromium/Node versions. |
| **IPC Surface** | Required main-process capabilities (filesystem, keychain, native menus, shell). |
| **Content Sources** | Local bundled UI vs remote URLs, OAuth popups, and external links. |
| **Signing & Update Infra** | macOS Developer ID + Notarization, Windows EV/Authenticode, and update server. |

**Sample JSON Payload (`input.json`):**
```json
{
  "Electron Version": "<Target Electron release and Chromium/Node versio>",
  "IPC Surface": "<Required main-process capabilities (filesystem, >",
  "Content Sources": "<Local bundled UI vs remote URLs, OAuth popups, a>",
  "Signing & Update Infra": "<macOS Developer ID + Notarization, Windows EV/Au>"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

### Step 1: Lock Down BrowserWindow WebPreferences
  - Set nodeIntegration: false, contextIsolation: true, sandbox: true, and webSecurity: true globally.
  - Disable allowRunningInsecureContent and experimentalFeatures across all windows and webviews.

### Step 2: Build Least-Privilege Preload Bridge
  - Expose typed domain methods in preload.ts via contextBridge.exposeInMainWorld.
  - Never expose raw ipcRenderer.send, ipcRenderer.invoke, or Node fs/child_process modules.

### Step 3: Validate IPC Senders and Navigation
  - Check event.senderFrame.url against trusted app origins inside every ipcMain.handle handler.
  - Intercept will-navigate and setWindowOpenHandler to block untrusted origins and open external links safely.

### Step 4: Enforce CSP and Permission Handlers
  - Set a strict Content-Security-Policy via session.defaultSession.webRequest.onHeadersReceived.
  - Implement session.setPermissionRequestHandler to deny camera, mic, and geolocation unless explicitly required.

### Step 5: Configure Signed Auto-Updates and Fuse Checks
  - Enable Electron Fuses (RunAsNode = false, EnableCookieEncryption = true, OnlyLoadAppFromAsar = true).
  - Configure code signing, Apple notarization, and signature-verified electron-updater releases.

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- Never pass user-controlled URLs directly to shell.openExternal(); validate protocol is strictly https: or http:.
- Do not load remote HTTP content or disable webSecurity even in staging builds.
- Every ipcMain handler must validate payload types/schemas (e.g., with Zod) before touching OS APIs.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Exposing a generic window.api.invoke(channel, ...args) in preload, which defeats channel allowlisting.
- [!] Forgetting to validate event.senderFrame in apps that embed third-party iframes or OAuth redirects.
- [!] Shipping unsigned updates or disabling macOS hardened runtime entitlements.

### Verification Checklist
- [ ] Hardened BrowserWindow webPreferences and strict CSP configuration.
- [ ] Typed contextBridge preload script with narrow IPC methods and Zod-validated ipcMain handlers.
- [ ] Navigation/openExternal origin allowlist and session permission handler.
- [ ] Configured Electron Fuses, macOS notarization, Windows signing, and auto-updater.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/mob-electron-desktop-security.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\mob-electron-desktop-security` (Windows) or `~/.gemini/config/plugins/mob-electron-desktop-security` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/mob-electron-desktop-security/` into `.agents/skills/mob-electron-desktop-security` or `.claude/skills/mob-electron-desktop-security`.

### Repository Layout / Cấu trúc tệp
```text
mob-electron-desktop-security/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/mob-electron-desktop-security/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
