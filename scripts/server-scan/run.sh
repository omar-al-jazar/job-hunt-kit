#!/bin/bash
# Daily server half of the job scan (runs on barakat from cron).
# Writes only data/server-scan/; applies by email (sendmail.py) and guest forms (jobbrowser).
set -u
cd "$HOME/job-hunt" || exit 1
mkdir -p data/server-scan logs
# `claude setup-token` prints a 1-year token but does not save it; the interactive login kept
# expiring (11-25, 11-29). Omar stores the token in this file (chmod 600); anyjob-run.sh inherits it.
[ -s "$HOME/.claude-oauth-token" ] && export CLAUDE_CODE_OAUTH_TOKEN="$(tr -d '[:space:]' <"$HOME/.claude-oauth-token")"
LOG="logs/server-scan-$(date +%F).log"
TOOLS="Bash Read Write Edit Grep Glob WebSearch WebFetch mcp__claude_ai_Gmail__search_threads mcp__claude_ai_Gmail__get_thread mcp__jobbrowser mcp__claude_ai_Exa"
timeout 3000 "$HOME/.local/bin/claude" -p "$(cat scripts/server-scan/prompt.md)" \
  --model claude-sonnet-5-5 --allowedTools $TOOLS --permission-mode dontAsk >>"$LOG" 2>&1
# Capture the status BEFORE anything else runs: `echo "$(date) exit $?"` reports date's status,
# not claude's, so every failed run used to log a reassuring "exit 0" (2026-11-25..29).
rc=$?
echo "$(date) exit $rc" >>"$LOG"
REPORT="data/server-scan/$(date +%F).md"
# A dead scan used to be invisible until Omar happened to look (it sat broken 11-25..11-26 on an
# expired OAuth session). sendmail.py is plain SMTP, so it still works when claude cannot log in.
if [ ! -s "$REPORT" ]; then
  echo "$(date) NO REPORT WRITTEN" >>"$LOG"
  # An expired login is the one failure Omar has to fix by hand, and it is the one that kept
  # recurring, so name the remedy in the subject instead of making him read a log tail.
  SUBJECT="barakat job scan wrote no report ($(date +%F))"
  REMEDY=""
  if grep -qi "Failed to authenticate\|OAuth session expired\|Invalid API key\|Please run /login" "$LOG"; then
    SUBJECT="barakat job scan is SIGNED OUT — run 'claude setup-token' ($(date +%F))"
    REMEDY="Claude on barakat is signed out, so no scan can run until you log it back in.

Fix (about a minute, on barakat):
    ssh barakat
    ~/.local/bin/claude setup-token
Open the URL it prints, approve, paste the code back. It prints a token (sk-ant-oat...):
save it with   umask 077; cat > ~/.claude-oauth-token   (paste, Enter, Ctrl-D).
Then check it took:
    ~/job-hunt/scripts/server-scan/run.sh
"
  fi
  ALERT=$(mktemp)
  {
    [ -n "$REMEDY" ] && { echo "$REMEDY"; echo "----------------------------------------"; echo; }
    echo "The barakat job scan ran at $(date) and wrote no report."
    echo "claude exited with status $rc."
    echo
    echo "Expected: ~/job-hunt/$REPORT"
    echo "Log:      ~/job-hunt/$LOG"
    echo
    echo "Last 25 lines of the log:"
    echo "----------------------------------------"
    tail -n 25 "$LOG"
  } >"$ALERT"
  python3 scripts/server-scan/sendmail.py --alert \
    --to YOUR_NOTIFY_EMAIL@gmail.com \
    --subject "$SUBJECT" \
    --body-file "$ALERT" >>"$LOG" 2>&1
  rm -f "$ALERT"
fi
# One daily scan (Omar, 2026-10-31): the any-job scan runs right after, and its report is appended here.
"$HOME/job-hunt/scripts/server-scan/anyjob-run.sh"
A="data/server-scan/anyjob-$(date +%F).md"
[ -s "$A" ] && { echo; cat "$A"; } >>"data/server-scan/$(date +%F).md"
