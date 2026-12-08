<!-- Verbatim excerpt from career-ops AGENTS.md v1.40.0. Do not hand-edit; regenerate from agents-ref/AGENTS.full.md. -->
# Apply scope — where apply may read, and how to open a form

## Apply scope

Apply reads and searches only this checkout, plus the data root when `CAREER_OPS_ROOT` or `CAREER_OPS_DATA_DIR` is set. Run `node apply-scope.mjs root` and use only the directories it prints.

- Do not search `$HOME`. Do not grep or open another career-ops install.
- Open forms in a Playwright browser this project launches. Run `node apply-scope.mjs launch-options` and pass that object to `chromium.launch`. Do not call `chromium.connect` or `connectOverCDP`. Do not read `DevToolsActivePort`. Do not pass a remote-debugging port or a Chrome user-data directory.
- If Playwright is unavailable, ask the candidate to paste the questions or share a screenshot.
- Do not submit the form. Ethical Use still holds. Stop before Submit, Send, or Apply until the candidate confirms they submitted it.
