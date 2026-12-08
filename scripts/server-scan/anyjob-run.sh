#!/bin/bash
# Daily any-job scan (Riyadh, any field) on barakat from cron.
# Writes only data/server-scan/anyjob-<date>.md, mail/ and tracker-additions/; sends via sendmail.py.
set -u
cd "$HOME/job-hunt" || exit 1
mkdir -p data/server-scan logs
LOG="logs/anyjob-scan-$(date +%F).log"
TOOLS="Bash Read Write Edit Grep Glob WebSearch WebFetch mcp__claude_ai_Gmail__search_threads mcp__claude_ai_Gmail__get_thread mcp__jobbrowser mcp__claude_ai_Exa"
timeout 3000 "$HOME/.local/bin/claude" -p "$(cat scripts/server-scan/anyjob-prompt.md)" \
  --model claude-sonnet-5-5 --allowedTools $TOOLS --permission-mode dontAsk >>"$LOG" 2>&1
# $? must be read before $(date) runs, or it reports date's status instead of claude's.
rc=$?
echo "$(date) exit $rc" >>"$LOG"
[ -s "data/server-scan/anyjob-$(date +%F).md" ] || echo "$(date) NO REPORT WRITTEN" >>"$LOG"
