#!/usr/bin/env node
"use strict";

const fs = require("fs");
const path = require("path");

const SKILL_SPEC = {
  "id": "089",
  "slug": "mob-electron-desktop-security",
  "title": "Hardening Electron Desktop Apps with Context Isolation and Auto-Update",
  "description": "Hardens Electron desktop applications using contextIsolation, sandboxed renderers, strict IPC validation, CSP headers, and signed auto-update pipelines.",
  "category": "Mobile, Desktop & Extensions",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Electron Version",
      "detail": "Target Electron release and Chromium/Node versions."
    },
    {
      "field": "IPC Surface",
      "detail": "Required main-process capabilities (filesystem, keychain, native menus, shell)."
    },
    {
      "field": "Content Sources",
      "detail": "Local bundled UI vs remote URLs, OAuth popups, and external links."
    },
    {
      "field": "Signing & Update Infra",
      "detail": "macOS Developer ID + Notarization, Windows EV/Authenticode, and update server."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Lock Down BrowserWindow WebPreferences",
      "actions": [
        "Set nodeIntegration: false, contextIsolation: true, sandbox: true, and webSecurity: true globally.",
        "Disable allowRunningInsecureContent and experimentalFeatures across all windows and webviews."
      ]
    },
    {
      "stepTitle": "Build Least-Privilege Preload Bridge",
      "actions": [
        "Expose typed domain methods in preload.ts via contextBridge.exposeInMainWorld.",
        "Never expose raw ipcRenderer.send, ipcRenderer.invoke, or Node fs/child_process modules."
      ]
    },
    {
      "stepTitle": "Validate IPC Senders and Navigation",
      "actions": [
        "Check event.senderFrame.url against trusted app origins inside every ipcMain.handle handler.",
        "Intercept will-navigate and setWindowOpenHandler to block untrusted origins and open external links safely."
      ]
    },
    {
      "stepTitle": "Enforce CSP and Permission Handlers",
      "actions": [
        "Set a strict Content-Security-Policy via session.defaultSession.webRequest.onHeadersReceived.",
        "Implement session.setPermissionRequestHandler to deny camera, mic, and geolocation unless explicitly required."
      ]
    },
    {
      "stepTitle": "Configure Signed Auto-Updates and Fuse Checks",
      "actions": [
        "Enable Electron Fuses (RunAsNode = false, EnableCookieEncryption = true, OnlyLoadAppFromAsar = true).",
        "Configure code signing, Apple notarization, and signature-verified electron-updater releases."
      ]
    }
  ],
  "rules": [
    "Never pass user-controlled URLs directly to shell.openExternal(); validate protocol is strictly https: or http:.",
    "Do not load remote HTTP content or disable webSecurity even in staging builds.",
    "Every ipcMain handler must validate payload types/schemas (e.g., with Zod) before touching OS APIs."
  ],
  "pitfalls": [
    "Exposing a generic window.api.invoke(channel, ...args) in preload, which defeats channel allowlisting.",
    "Forgetting to validate event.senderFrame in apps that embed third-party iframes or OAuth redirects.",
    "Shipping unsigned updates or disabling macOS hardened runtime entitlements."
  ],
  "checklist": [
    "Hardened BrowserWindow webPreferences and strict CSP configuration.",
    "Typed contextBridge preload script with narrow IPC methods and Zod-validated ipcMain handlers.",
    "Navigation/openExternal origin allowlist and session permission handler.",
    "Configured Electron Fuses, macOS notarization, Windows signing, and auto-updater."
  ]
};

function buildTemplate() {
  const tpl = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    tpl[item.field] = "";
  }
  return tpl;
}

function validateInput(payload) {
  const present = [];
  const missing = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const val = payload[item.field];
    if (val === undefined || val === null || String(val).trim() === "") missing.push(item.field);
    else present.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const score = total > 0 ? Math.round((present.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missing.length === 0, readinessPercent: score, presentFields: present, missingFields: missing };
}

function main() {
  const args = process.argv.slice(2);
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const target = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(target, JSON.stringify(buildTemplate(), null, 2) + "\n", "utf8");
    console.log("Created template:", target);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const result = validateInput(JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")));
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  if (args.includes("--checklist")) {
    SKILL_SPEC.checklist.forEach((item, i) => console.log(`${i + 1}. [ ] ${item}`));
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    requiredFields: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (require.main === module) {
  main();
}

module.exports = { SKILL_SPEC, buildTemplate, validateInput };
