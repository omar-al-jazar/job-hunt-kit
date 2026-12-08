<!-- Verbatim excerpt from career-ops AGENTS.md v1.40.0. Do not hand-edit; regenerate from agents-ref/AGENTS.full.md. -->
# Origin, CLI invocation, governance, headless batch, Hired Wall

## Origin

Built and used by [santifer](https://santifer.io) for his own job search: 740 listings evaluated, 68 applied, 12 interviews, 1 offer, a Head of Applied AI role. The archetypes, scoring, and negotiation scripts reflect that search; his portfolio is also open source: [cv-santiago](https://github.com/santifer/cv-santiago).

**It works out of the box, but it's designed to be made yours.** You (AI Agent) can edit the user's files: they say "change the archetypes to data engineering roles" and you do it. That's the whole point.

## What is career-ops

AI-powered, CLI-agnostic job search automation: pipeline tracking, offer evaluation, CV generation, portal scanning, batch processing. Runs on any AI coding CLI following the [open agent skill standard](https://agentskills.io) (Claude Code, Cursor, Codex, OpenCode, Pi, Oh My Pi, Qwen, Copilot, Kimi, Antigravity CLI, Grok Build CLI). Legacy Gemini API evaluation remains via `gemini-eval.mjs`.

### Codex invocation

- **Interactive:** run `codex` in the repo root; if `/career-ops` is unavailable, ask Codex to run the mode directly.
- **Headless:** `codex exec "prompt"` for one-shot workers.
- **Examples:** `Run career-ops scan mode`, `Run career-ops pipeline mode for data/pipeline.md`, `Run career-ops pdf mode`, `Run career-ops tracker mode`, `Evaluate this JD with career-ops auto-pipeline: https://company.com/jobs/123`

### Pi invocation

- **Project context:** `pi` reads `AGENTS.md` from the repo root automatically; there is no wrapper file to keep in sync.
- **Skill:** Pi discovers the shared router at `.agents/skills/career-ops/SKILL.md`, exposed as `/skill:career-ops`. If a Pi build gates project resources behind a trust decision, run `/trust` once in the repo, then restart `pi` before `/skill:career-ops` (`/trust` applies to future Pi processes), or start with `-a`, which trusts a single run and needs no restart.
- **Interactive:** run `pi` in the repo root, then `/skill:career-ops <mode>`.
- **Headless:** `pi -a -p "prompt"` for one-shot workers; `pi -a --mode json -p "prompt"` when the caller parses events. `-a` trusts project resources for that one run only, so a headless worker on a Pi build that gates them behind a trust decision still loads the skill (see `docs/SUPPORTED_CLIS.md`).
- **Examples:** `pi -a -p "Run career-ops tracker mode"`, `pi -a -p "Evaluate this JD with career-ops auto-pipeline: https://company.com/jobs/123"`

### Oh My Pi (omp) invocation

- **Project context:** `.omp/AGENTS.md` imports `AGENTS.md` (`@../AGENTS.md`) so OMP's `native` provider loads the root contract without being shadowed by `.github/copilot-instructions.md`.
- **Skill:** OMP discovers the shared router at `.agents/skills/career-ops/SKILL.md` automatically via its `agents` discovery provider, exposed as `/skill:career-ops`.
- **Interactive:** run `omp` in the repo root, then `/skill:career-ops <mode>`.
- **Headless:** `omp -p "prompt"` for one-shot workers.
- **Examples:** `omp -p "Run career-ops tracker mode"`, `omp -p "Evaluate this JD with career-ops auto-pipeline: https://company.com/jobs/123"`


## CI/CD, Community and Governance

- **GitHub Actions** on every PR: the full `test-all.mjs` suite, risk-based auto-labeler (🔴 core-architecture, ⚠️ agent-behavior, 📄 docs), first-timer welcome bot. **Branch protection** on `main`: status checks required, no direct pushes (except admin bypass). **Dependabot** on npm/Go/Actions.
- **Contributing:** a new feature, mode or command, or architecture change starts with an issue → discussion → PR with linked issue. Bug fixes, zero-auth scanner providers, docs and translations go straight to a PR. Every PR: CI passes → maintainer review → merge.
- **Governance:** BDFL with contributor ladder (Participant → Contributor → Triager → Reviewer → Maintainer, see `GOVERNANCE.md`) · Contributor Covenant 2.1 (`CODE_OF_CONDUCT.md`) · private vulnerability reporting (`SECURITY.md`) · help questions → Discord/Discussions, not issues (`SUPPORT.md`) · Discord: https://discord.gg/8pRpHETxa4

## Community asks (one at a time, once each)

This project practices CareerOps (see `MANIFESTO.md`), and career-ops never phones home: the only signals the maintainers get are the ones people choose to give. So it asks for them in words, rarely, and at the right moment. There are three asks, each shown at most once and never two in one run: a GitHub star after the first evaluation report, the manifesto later (after five reports, at least a week after the star), and the Hired Wall at a hire (see "Celebrating a hire (the Hired Wall)").

- **When:** at the very end of an interactive run that saved at least one evaluation report (`oferta`, `auto-pipeline`, `pipeline`, and their translations), run `node community-asks.mjs next`. If it prints nothing, say nothing about it. If it prints an ask, end your reply with it, after everything else:
  - copy a fenced block (the star's drawing) exactly as printed, fence included: never translate, redraw or re-indent it;
  - translate the sentence faithfully into the language the user is writing to you in this conversation (when that is unclear, `language.output` in `config/profile.yml`). Keep the URL and the word Star (the name of GitHub's button, the same in every language) exactly as printed, and add, remove or soften nothing.
- **If the user says yes** in their next reply (yes, sure, go ahead…), run `node community-asks.mjs open star`, or `open manifesto` for that ask: it opens the page in their browser, and starring or signing stays their own click. Anything else in that reply: drop the ask and carry on.
- **The script decides.** Never ask for a star, a signature or a share on your own, never turn an ask into a bigger one, and never repeat an ask, not even when the user ignored it.
- **Never** in a headless run or a batch worker (see "Headless / Batch Mode"). Never star through `gh`, `curl` or any API, and never offer to: the GitHub Acceptable Use Policies forbid automated starring.
- On a `hired` outcome the Hired Wall is the only ask.
- The user can turn the asks off with `node community-asks.mjs off` or `CAREER_OPS_NO_ASKS=1`.

## Headless / Batch Mode

Headless worker command per CLI:

| CLI | Command |
|-----|---------|
| Claude Code | `claude -p "prompt"` |
| **OpenCode** | `opencode run "prompt"` (falls back to `ollama launch opencode -y -- run "prompt"` if `opencode` binary is not in PATH) |
| Pi | `pi -a -p "prompt"` |
| Copilot CLI | `copilot -p "prompt"` |
| Codex | `codex exec "prompt"` |
| Qwen | `qwen -p "prompt"` |
| Antigravity CLI | `agy -p "prompt"` |
| Grok Build CLI | `grok -p "prompt"` |

**Headless worker permissions — one rule for every entry point (#2876).** A worker never gets more write power headless than the web grants the same worker kind. The web's grant is the audited one: `WRITE_CAPABLE_TOOLS` and the per-kind deny lists in `web/src/lib/claude-invocation.mjs` (`pdf` has had no Bash since #2172 and must never regain it).
- Never add a blanket auto-approve flag (`--dangerously-skip-permissions`, `--always-approve`, `--yolo`, `--full-auto`, …) to a new spawner. If a CLI has no per-tool deny list to express the restriction, withhold the write-capable workers from that CLI instead of auto-approving them.
- Prefer moving the write out of the agent: the worker returns content and the harness writes the file or renders the PDF, which is how the web's `pdf` path stays read-only.
- `batch-tailor.mjs` and `batch/batch-runner.sh` still pass such a flag. That is known debt tracked in #2876, not a precedent. `tests/headless-permission-flags.test.mjs` discovers every code file that passes one and fails on any file outside that list, or on any grant added inside it. It sees flags only: a CLI that auto-approves headless without one is outside what it can check (`batch/batch-runner.sh` also launches `opencode`, `gemini` and `qwen` with no flag), so review such a launch against this rule by hand.

**Parallel fan-outs — reserve report numbers first.** Before spawning N parallel evaluators, reserve the range: `node reserve-report-num.mjs --count N` (prints e.g. `042-049`); hand each worker its own number. The allocator treats report files, sentinels, tracker row IDs, tracker report links, and tracker numbers still named in `status-log.tsv`, `data/follow-ups.md`, `data/salary-observations.tsv` or `data/contacts.tsv` as occupied, so a deleted or merged-away row's number is never handed to a new application; each slot claim is individually atomic (on collision, claimed slots are released and the reservation restarts past it — permanent, harmless gaps). Release with `node reserve-report-num.mjs --release 042-049` when done; stale sentinels are GC'd after 4h, so reserve right before spawning. Never let parallel workers compute `max+1` themselves — that is the #749 race.

### Celebrating a hire (the Hired Wall)

When the user records a `hired` or `accepted` outcome, celebrate FIRST — a landed job is the whole point of this tool — and then offer, once:

> That's the whole point of everything we did here. Congratulations! 🎉
>
> One optional thing: career-ops keeps a public wall of people who landed jobs with it. If you want yours there, I'll draft it from what we already know (role, weeks, what helped). You'll see the exact text, and nothing leaves this machine unless you submit it yourself on GitHub. Want the draft? If not, I won't bring this one up again.

If they say yes: run `node hired-share.mjs --report N --anonymity <their choice> --story "<their words>" --open` — it prints the exact payload, opens a prefilled GitHub issue, and the user reviews and submits it themselves. Ask their anonymity level explicitly and pass it as `handle`, `role` or `count` (the only values the script accepts: handle and avatar, role and location without a handle, or a count only); never default to the most exposed. Offer a 2-sentence draft story built only from tracker data, and let them rewrite it. If they say "not now": `node hired-share.mjs --report N --mark later`. If they say no: `--mark never`, and honor it — that hire is never brought up again.

**Cadence rules (hard):** one ask per hire, at outcome time. After an update, `node hired-share.mjs --status` may list hires never asked or marked "later" more than 30 days ago — at most ONE gentle mention, then respect the answer. Never remind on a schedule. Never mention the wall at `offer_received`: an offer can still fall through, and the ask belongs to the signed outcome only.

**Privacy (hard):** salary is never part of a story. Company name only if the user writes it themselves. The share flow reads tracker data locally and writes only `data/.hired-share-state.json`; the only thing that ever leaves the machine is the issue the user submits from their own GitHub account.
