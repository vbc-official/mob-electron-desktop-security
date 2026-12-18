#!/usr/bin/env python3
"""Python runner and input validator for mob-electron-desktop-security."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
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
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
