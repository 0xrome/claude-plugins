#!/bin/sh
# Copy the Claude plugin files from 0xrome/rankwise-plugin (the one home of the
# plugin) into plugins/rankwise, the path the Claude directory submission reads.
# Leaves out build scripts and the SVG logo: the directory refuses both.
# Usage: sh sync-rankwise.sh [path to a rankwise-plugin checkout]
set -eu
SRC="${1:-$HOME/Dev/rankwise-plugin}"
DST="$(cd "$(dirname "$0")" && pwd)/plugins/rankwise"
rm -rf "$DST"
mkdir -p "$DST/.claude-plugin" "$DST/assets"
cp "$SRC/.claude-plugin/plugin.json" "$DST/.claude-plugin/plugin.json"
cp "$SRC/.mcp.json" "$SRC/LICENSE" "$DST/"
# README for the Claude directory: Claude install lines only, no other assistant
# named (directory rule), and no file layout of the other stores.
python3 - "$SRC/README.md" "$DST/README.md" <<'PY'
import re, sys
src, dst = sys.argv[1], sys.argv[2]
t = open(src).read()
t = t.split("\n## Files")[0].rstrip() + "\n"
t = t.replace("Rankwise in your AI assistant. Check whether ChatGPT, Perplexity, Claude and Google AI cite your site.",
              "Rankwise in Claude. Check whether AI answers cite your site.")
t = re.sub(r"This repo is one plugin for [^\n]*\n", "The plugin points at the hosted Rankwise server:\n", t)
t = "\n".join(l for l in t.split("\n") if not re.match(r"\| (ChatGPT|Gemini CLI|Cursor|Grok) \|", l)) 
bad = re.findall(r"ChatGPT|Perplexity|Gemini|Cursor|Grok|Codex|OpenAI", t)
if bad: sys.exit("README still names: " + ", ".join(sorted(set(bad))))
open(dst, "w").write(t)
PY
cp "$SRC/assets/logo.png" "$SRC/assets/logo-dark.png" "$DST/assets/"
# The directory reads the listing icon from .claude-plugin/icon.png.
cp "$SRC/assets/logo.png" "$DST/.claude-plugin/icon.png"
cp -R "$SRC/skills" "$DST/skills"
echo "synced plugins/rankwise from $SRC at $(git -C "$SRC" rev-parse --short HEAD)"
