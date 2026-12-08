#!/usr/bin/env node
// One-time login capture for the server's headless browser.
// Opens a visible Chromium on the Mac; Omar logs in to LinkedIn and Naukrigulf HIMSELF
// (Claude never types credentials). Pressing Enter saves the session cookies and copies
// them to YOUR_SERVER, where the scans' Playwright MCP loads them (--storage-state).
// Re-run when a scan reports "LinkedIn/Naukrigulf signed out".
import { chromium } from 'playwright';
import { execFileSync } from 'node:child_process';
import { mkdirSync, writeFileSync, chmodSync } from 'node:fs';
import { homedir } from 'node:os';
import { join } from 'node:path';
import readline from 'node:readline/promises';

const dir = join(homedir(), '.config', 'jobbrowser');
const statePath = join(dir, 'state.json');
const uaPath = join(dir, 'user-agent.txt');
mkdirSync(dir, { recursive: true });

const browser = await chromium.launch({ headless: false });
const context = await browser.newContext({ viewport: { width: 1280, height: 860 } });
for (const url of ['https://www.linkedin.com/login', 'https://arabic.naukrigulf.com/']) {
  await (await context.newPage()).goto(url).catch(() => {});
}
const rl = readline.createInterface({ input: process.stdin, output: process.stdout });
await rl.question('\nLog in to LinkedIn and Naukrigulf in the browser window, then press Enter here… ');
rl.close();

const pages = context.pages();
const ua = await pages[0].evaluate(() => navigator.userAgent);
const state = await context.storageState();
await browser.close();

const has = (domain, name) => state.cookies.some(c => c.domain.includes(domain) && (!name || c.name === name));
console.log(`LinkedIn session (li_at): ${has('linkedin.com', 'li_at') ? 'yes' : 'NO — not logged in'}`);
console.log(`Naukrigulf cookies:       ${has('naukrigulf.com') ? 'yes' : 'NO'}`);

writeFileSync(statePath, JSON.stringify(state));
writeFileSync(uaPath, ua + '\n');
chmodSync(statePath, 0o600);
execFileSync('ssh', ['YOUR_SERVER', 'mkdir -p ~/.config/jobbrowser && chmod 700 ~/.config/jobbrowser'], { stdio: 'inherit' });
execFileSync('scp', ['-q', statePath, uaPath, 'YOUR_SERVER:.config/jobbrowser/'], { stdio: 'inherit' });
execFileSync('ssh', ['YOUR_SERVER', 'chmod 600 ~/.config/jobbrowser/state.json'], { stdio: 'inherit' });
console.log('Saved and copied to YOUR_SERVER:~/.config/jobbrowser/ — the server scans can use it now.');
