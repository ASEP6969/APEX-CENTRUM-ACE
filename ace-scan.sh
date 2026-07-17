#!/usr/bin/env bash
# ACE (Apex Centrum) - scan otonom, 2 lapis: YARA (signature, cepat, deterministic)
# lalu ACE/opencode (LLM, triase) HANYA untuk file yang kena hit YARA.
#
# Setup sekali:
#   sudo apt install yara -y   # atau: brew install yara
#   git clone https://github.com/Yara-Rules/rules.git ~/.config/ace/yara-rules
#   npm i -g opencode-ai && opencode auth login
#   mkdir -p ~/.config/opencode/agent && cp ace.md ~/.config/opencode/agent/ace.md
#
# Jalan manual:
#   ./ace-scan.sh /home/user/Downloads
#
# Cron otonom (tiap 30 menit, tanpa perlu ngetik prompt):
#   */30 * * * * /path/to/ace-scan.sh /home/user/Downloads >> ~/.local/share/ace/cron.log 2>&1
set -euo pipefail

TARGET="${1:?usage: ace-scan.sh <dir-to-scan>}"
RULES="${ACE_YARA_RULES:-$HOME/.config/ace/yara-rules/malware_index.yar}"
LOG="${ACE_LOG:-$HOME/.local/share/ace/scan.log}"
mkdir -p "$(dirname "$LOG")"

# Lapis 1: YARA — cepat, tanpa biaya API, tanpa LLM sama sekali.
HITS=$(yara -r "$RULES" "$TARGET" 2>/dev/null || true)

if [ -z "$HITS" ]; then
  printf '%s VERDICT: CLEAN (yara, no hits)\n' "$(date -Is)" >> "$LOG"
  exit 0
fi

printf '%s YARA HITS:\n%s\n' "$(date -Is)" "$HITS" >> "$LOG"

# Lapis 2: file yang kena hit YARA saja yang ditriase ACE (LLM) — hemat token.
FILES=$(awk '{print $2}' <<<"$HITS" | sort -u | tr '\n' ' ')
RESULT=$(opencode run --agent ace \
  "YARA menandai file berikut: $FILES. Periksa tiap file, jelaskan konteks temuan, dan tentukan false-positive atau bukan.")

printf '%s %s\n' "$(date -Is)" "$RESULT" >> "$LOG"

if grep -q "VERDICT: MALICIOUS\|VERDICT: SUSPICIOUS" <<<"$RESULT"; then
  command -v notify-send >/dev/null 2>&1 && notify-send "ACE Alert" "Ditemukan indikasi di $TARGET — cek $LOG"
  exit 1
fi
