#!/usr/bin/env python3
"""List recent Inbox + Spam mail (Spam lines start with [SPAM]) for YOUR_EMAIL@gmail.com over IMAP (read-only).

Usage: replies.py [--days 2] [--body]   -> one line per message: date | from | subject [| first 400 chars]
Opens the mailbox read-only (EXAMINE), so nothing is marked read, moved or deleted.
"""
import argparse, email, imaplib, os, re
from datetime import date, timedelta
from email.header import decode_header, make_header

USER = "YOUR_EMAIL@gmail.com"
ap = argparse.ArgumentParser()
ap.add_argument("--days", type=int, default=2)
ap.add_argument("--body", action="store_true")
a = ap.parse_args()

pw = re.sub(r"\s", "", open(os.path.expanduser("~/.config/jobmail/app-password")).read())
since = (date.today() - timedelta(days=a.days)).strftime("%d-%b-%Y")
m = imaplib.IMAP4_SSL("imap.gmail.com")
m.login(USER, pw)
# Spam too: Gmail filed the Jobconnect reply (2026-11-02) there and the scan missed it.
for box, tag in (("INBOX", ""), ('"[Gmail]/Spam"', "[SPAM] ")):
    m.select(box, readonly=True)
    _, ids = m.search(None, "SINCE", since)
    for i in ids[0].split():
        _, data = m.fetch(i, "(BODY.PEEK[])")
        msg = email.message_from_bytes(data[0][1])
        h = lambda k: str(make_header(decode_header(msg.get(k, "")))).replace("\n", " ")
        line = f"{tag}{h('Date')} | {h('From')} | {h('Subject')}"
        if a.body:
            part = next((p for p in msg.walk() if p.get_content_type() == "text/plain"), None)
            text = part.get_payload(decode=True).decode(part.get_content_charset() or "utf-8", "replace") if part else ""
            line += " | " + re.sub(r"\s+", " ", text)[:400]
        print(line)
m.logout()
