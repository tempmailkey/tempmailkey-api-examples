"""tempmailkey API example: create an inbox, wait for mail, print the code and link, delete the inbox.

Needs Python 3 and requests (pip install requests).
Docs and limits: https://tempmailkey.com/developers
"""
import os

import requests

API = "https://tempmailkey.com/api/v1"
WAITS = int(os.environ.get("TMK_WAITS", "5"))  # each wait lasts up to 25 seconds: 5 waits is about 2 minutes


def call(method, path, key=None):
    headers = {"Authorization": f"Bearer {key}"} if key else {}
    res = requests.request(method, API + path, headers=headers, timeout=40)
    if res.status_code == 204:
        return None  # no new mail in 25 seconds: normal, just wait again
    data = res.json()
    if not res.ok:
        raise RuntimeError(f"{data['error']['code']}: {data['error']['message']}")
    return data


# 1. Create an inbox. The key is shown only in this answer.
inbox = call("POST", "/inbox")
print("Send an email to:", inbox["address"], flush=True)

try:
    # 2. Wait for mail, a few waits in a row.
    mail = None
    for _ in range(WAITS):
        print("Waiting for mail...", flush=True)
        mail = call("GET", "/inbox/wait", inbox["key"])
        if mail:
            break

    # 3. Print the code and the verify link (None when the email has none).
    if mail:
        m = mail["messages"][0]
        print("Subject:    ", m["subject"])
        print("Code:       ", m["code"])
        print("Verify link:", m["verify_link"])
    else:
        print("No mail yet.")
finally:
    # 4. Always delete the inbox.
    call("DELETE", "/inbox", inbox["key"])
    print("Inbox deleted.")
