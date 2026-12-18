---
name: mob-electron-desktop-security
description: >-
  Use when: Auditing or hardening an existing Electron app against RCE and XSS escalation. Hardens Electron desktop applications using contextIsolation, sandboxed renderers, strict IPC validation, CSP headers, and signed auto-update pipelines. Produces: Hardened BrowserWindow webPreferences and strict CSP configuration. | Kích hoạt khi cần: Gia cố Bảo mật Ứng dụng Desktop Electron với Context Isolation và Auto-Update - Bảo mật ứng dụng desktop Electron bằng contextIsolation, renderer chạy trong sandbox, kiểm tra IPC chặt chẽ, header CSP và luồng tự động cập nhật có chữ ký..
---

# Hardening Electron Desktop Apps with Context Isolation and Auto-Update (Gia cố Bảo mật Ứng dụng Desktop Electron với Context Isolation và Auto-Update)

> **Language Rule / Quy tắc ngôn ngữ:** Respond in the user's language (English or Vietnamese) or bilingually when requested.
> **Category / Danh mục:** Mobile, Desktop & Extensions | **Repository:** `vbc-official/mob-electron-desktop-security`
> **VI Summary:** Bảo mật ứng dụng desktop Electron bằng contextIsolation, renderer chạy trong sandbox, kiểm tra IPC chặt chẽ, header CSP và luồng tự động cập nhật có chữ ký.

## 1. When to Use / Khi nào kích hoạt
- Auditing or hardening an existing Electron app against RCE and XSS escalation.
- Designing a secure preload script with contextBridge and validated IPC handlers.
- Configuring code-signed macOS/Windows auto-updates with electron-updater.

## 2. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn
- Enable contextIsolation: true, nodeIntegration: false, and sandbox: true on all BrowserWindows.
- Expose only narrow, intent-specific functions via contextBridge instead of generic ipcRenderer wrappers.
- Validate sender origin, frame URL, and argument schemas in every ipcMain.handle listener.

## 3. Required Inputs / Dữ liệu đầu vào
| Input Field | Requirement & Format |
| :--- | :--- |
| **Electron Version** | Target Electron release and Chromium/Node versions. |
| **IPC Surface** | Required main-process capabilities (filesystem, keychain, native menus, shell). |
| **Content Sources** | Local bundled UI vs remote URLs, OAuth popups, and external links. |
| **Signing & Update Infra** | macOS Developer ID + Notarization, Windows EV/Authenticode, and update server. |

## 4. Step-by-Step Workflow / Quy trình thực hiện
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

## 5. Rules, Formulas & Guardrails / Quy tắc kiểm soát
- Never pass user-controlled URLs directly to shell.openExternal(); validate protocol is strictly https: or http:.
- Do not load remote HTTP content or disable webSecurity even in staging builds.
- Every ipcMain handler must validate payload types/schemas (e.g., with Zod) before touching OS APIs.

## 6. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu
### Common Pitfalls to Avoid
- [!] Exposing a generic window.api.invoke(channel, ...args) in preload, which defeats channel allowlisting.
- [!] Forgetting to validate event.senderFrame in apps that embed third-party iframes or OAuth redirects.
- [!] Shipping unsigned updates or disabling macOS hardened runtime entitlements.

### Verification Checklist
- [ ] Hardened BrowserWindow webPreferences and strict CSP configuration.
- [ ] Typed contextBridge preload script with narrow IPC methods and Zod-validated ipcMain handlers.
- [ ] Navigation/openExternal origin allowlist and session permission handler.
- [ ] Configured Electron Fuses, macOS notarization, Windows signing, and auto-updater.
