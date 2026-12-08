#!/bin/bash
# Headless Playwright MCP for the server scans. Loads the LinkedIn/Naukrigulf session
# saved by capture-login.mjs (run on the Mac) when it exists; guest forms work without it.
D="$HOME/.config/jobbrowser"
ARGS=(--browser chromium --headless --isolated --viewport-size 1280x860 --output-dir /tmp/jobbrowser)
[ -s "$D/state.json" ] && ARGS+=(--storage-state "$D/state.json")
[ -s "$D/user-agent.txt" ] && ARGS+=(--user-agent "$(cat "$D/user-agent.txt")")
exec npx -y @playwright/mcp@0.0.83 "${ARGS[@]}"
