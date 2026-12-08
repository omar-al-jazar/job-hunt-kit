#!/usr/bin/env python3
"""Send one application email from YOUR_EMAIL@gmail.com over Gmail SMTP.

Usage: sendmail.py --to ADDR --subject TEXT --body-file FILE --attach PDF [--dry-run]
       sendmail.py --alert --to ADDR --subject TEXT --body-file FILE   (internal notice, no CV)
The app password is read from ~/.config/jobmail/app-password (written by Omar, never by Claude).
Exactly one PDF attachment is required, so a CV can never go out missing or doubled.
--alert is the one exception: an internal notice to Omar himself (e.g. the scan wrote no
report). It takes no attachment and skips the body minimum, and must never be used to send
an application.
"""
import argparse, mimetypes, os, re, smtplib, ssl, sys
from email.message import EmailMessage

FROM = "YOUR_EMAIL@gmail.com"
PW_FILE = os.path.expanduser("~/.config/jobmail/app-password")

ap = argparse.ArgumentParser()
ap.add_argument("--to", required=True)
ap.add_argument("--subject", required=True)
ap.add_argument("--body-file", required=True)
ap.add_argument("--attach")
ap.add_argument("--alert", action="store_true",
                help="internal notice to Omar: no attachment, no body minimum")
ap.add_argument("--dry-run", action="store_true")
a = ap.parse_args()

if not re.fullmatch(r"[^@\s,;]+@[^@\s,;]+\.[A-Za-z]{2,}", a.to):
    sys.exit(f"refused: bad recipient {a.to!r}")
if a.alert:
    if a.attach:
        sys.exit("refused: --alert takes no attachment")
elif not a.attach:
    sys.exit("refused: --attach is required (one PDF), or pass --alert for an internal notice")
elif not (a.attach.endswith(".pdf") and os.path.isfile(a.attach)):
    sys.exit(f"refused: attachment must be an existing .pdf: {a.attach}")
body = open(a.body_file, encoding="utf-8").read().strip()
if not a.alert and len(body) < 200:
    sys.exit("refused: body shorter than 200 characters")

msg = EmailMessage()
msg["From"], msg["To"], msg["Subject"] = f"YOUR NAME <{FROM}>", a.to, a.subject
msg.set_content(body)
if a.attach:
    with open(a.attach, "rb") as f:
        msg.add_attachment(f.read(), maintype="application", subtype="pdf",
                           filename=os.path.basename(a.attach))

shown = os.path.basename(a.attach) if a.attach else "none"
if a.dry_run:
    print(f"dry-run ok: to={a.to} subject={a.subject!r} attachments={int(bool(a.attach))} ({shown}) body={len(body)} chars")
    sys.exit(0)

pw = re.sub(r"\s", "", open(PW_FILE).read())
with smtplib.SMTP_SSL("smtp.gmail.com", 465, context=ssl.create_default_context()) as s:
    s.login(FROM, pw)
    s.send_message(msg)
print(f"sent: to={a.to} subject={a.subject!r} attachment={shown}")
