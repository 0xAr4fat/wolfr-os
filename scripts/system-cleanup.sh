#!/bin/bash
# WOLFR OS project helper: system-level cache cleanup (needs sudo)
# User caches are already cleaned; Android/mobile caches are NOT touched.
set -e
sudo apt clean 2>/dev/null || true
command -v journalctl >/dev/null && sudo journalctl --vacuum-size=50M || true
command -v snap >/dev/null && sudo snap set system refresh.retain=2 || true
echo "System-level caches cleaned (Android untouched)."
