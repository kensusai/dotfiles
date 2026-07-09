#!/usr/bin/env python3
"""PreToolUse hook: block file deletions targeting paths outside the session directory.

Allowed roots: the session directory (CLAUDE_PROJECT_DIR / cwd) and temp dirs.
Fails closed: unparseable or unverifiable delete commands are denied.
"""
import json
import os
import re
import shlex
import sys

DELETE_CMDS = {"rm", "rmdir", "unlink", "shred", "trash"}
WRAPPERS = {"sudo", "command", "env", "nohup", "nice", "time"}
SHELLS = {"sh", "bash", "zsh", "dash"}
DELETE_RE = re.compile(r"\b(rm|rmdir|unlink|shred|trash)\b|-delete\b")


def deny(reason):
    print(json.dumps({
        "hookSpecificOutput": {
            "hookEventName": "PreToolUse",
            "permissionDecision": "deny",
            "permissionDecisionReason": reason,
        }
    }))
    sys.exit(0)


def resolve(path, cur):
    p = os.path.expandvars(os.path.expanduser(path))
    if not os.path.isabs(p):
        p = os.path.join(cur, p)
    return os.path.realpath(p)


def is_allowed(path, roots):
    for r in roots:
        try:
            if os.path.commonpath([r, path]) == r:
                return True
        except ValueError:
            continue
    return False


def strip_prefixes(tokens):
    changed = True
    while changed and tokens:
        changed = False
        if re.match(r"^[A-Za-z_]\w*=", tokens[0]):
            tokens.pop(0)
            changed = True
            continue
        if tokens[0] in WRAPPERS:
            tokens.pop(0)
            while tokens and tokens[0].startswith("-"):
                tokens.pop(0)
            changed = True
    return tokens


def check_paths(args, cur, roots, label):
    seen_ddash = False
    for a in args:
        if a == "--" and not seen_ddash:
            seen_ddash = True
            continue
        if not seen_ddash and a.startswith("-"):
            continue
        expanded = os.path.expandvars(os.path.expanduser(a))
        if "$" in expanded:
            deny(f"Cannot verify variable path {a!r} in a delete command; blocked by deletion guard.")
        p = resolve(a, cur)
        if not is_allowed(p, roots):
            deny(f"{label} targets {p!r}, outside the session directory {roots[0]!r}; blocked by deletion guard.")


def analyze(cmd, cwd, roots):
    for seg in re.split(r"&&|\|\||[;|\n]", cmd):
        seg = seg.strip()
        if not seg:
            continue
        if DELETE_RE.search(seg) and re.search(r"`|\$\(", seg):
            deny("Command substitution combined with a delete command cannot be verified; blocked by deletion guard.")
        try:
            tokens = shlex.split(seg)
        except ValueError:
            if DELETE_RE.search(seg):
                deny("Unparseable segment containing a delete command; blocked by deletion guard.")
            continue
        tokens = strip_prefixes(tokens)
        if not tokens:
            continue
        name = os.path.basename(tokens[0])
        if name in ("cd", "pushd"):
            target = tokens[1] if len(tokens) > 1 else "~"
            cwd = resolve(target, cwd)
            continue
        if name in SHELLS and "-c" in tokens:
            idx = tokens.index("-c")
            if idx + 1 < len(tokens):
                analyze(tokens[idx + 1], cwd, roots)
            continue
        if name == "xargs" and any(os.path.basename(t) in DELETE_CMDS for t in tokens[1:]):
            deny("Piping into a delete command via xargs cannot be verified; blocked by deletion guard.")
        if name == "find" and (
            "-delete" in tokens or any(os.path.basename(t) in DELETE_CMDS for t in tokens[1:])
        ):
            start_paths = []
            for t in tokens[1:]:
                if t.startswith("-") or t in ("(", "!"):
                    break
                start_paths.append(t)
            check_paths(start_paths or ["."], cwd, roots, "find with deletion")
            continue
        if name in DELETE_CMDS:
            check_paths(tokens[1:], cwd, roots, f"{name} command")
    return cwd


def main():
    data = json.load(sys.stdin)
    cmd = (data.get("tool_input") or {}).get("command") or ""
    if not DELETE_RE.search(cmd):
        return
    cwd = data.get("cwd") or os.getcwd()
    root = os.path.realpath(os.environ.get("CLAUDE_PROJECT_DIR") or cwd)
    roots = [root, "/tmp", "/private/tmp"]
    tmpdir = os.environ.get("TMPDIR")
    if tmpdir:
        roots.append(os.path.realpath(tmpdir))
    analyze(cmd, os.path.realpath(cwd), roots)


if __name__ == "__main__":
    main()
