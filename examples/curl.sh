#!/usr/bin/env bash
# tempmailkey API example: create an inbox, wait for mail, print the code and link, delete the inbox.
# Needs bash, curl and sed. Docs and limits: https://tempmailkey.com/developers
set -u

API="https://tempmailkey.com/api/v1"
WAITS="${TMK_WAITS:-5}"   # each wait lasts up to 25 seconds: 5 waits is about 2 minutes

# 1. Create an inbox. The key is shown only in this answer.
INBOX=$(curl -s -X POST "$API/inbox")
KEY=$(echo "$INBOX" | sed -n 's/.*"key":"\([^"]*\)".*/\1/p')
ADDRESS=$(echo "$INBOX" | sed -n 's/.*"address":"\([^"]*\)".*/\1/p')
if [ -z "$KEY" ]; then
  echo "Could not create an inbox: $INBOX" >&2
  exit 1
fi
echo "Send an email to: $ADDRESS"

# Always delete the inbox at the end, even after Ctrl+C.
cleanup() {
  DELETED=$(curl -s -o /dev/null -w '%{http_code}' -X DELETE -H "Authorization: Bearer $KEY" "$API/inbox")
  if [ "$DELETED" = "200" ]; then echo "Inbox deleted."; else echo "Could not delete the inbox (HTTP $DELETED)." >&2; fi
}
trap cleanup EXIT

# 2. Wait for mail. 200 = new mail, 204 = nothing in 25 seconds (normal: just wait again).
MAIL=""
for _ in $(seq 1 "$WAITS"); do
  echo "Waiting for mail..."
  BODY=$(curl -s -m 40 -w '\n%{http_code}' -H "Authorization: Bearer $KEY" "$API/inbox/wait")
  STATUS=$(echo "$BODY" | tail -n 1)
  if [ "$STATUS" = "200" ]; then
    MAIL=$(echo "$BODY" | sed '$d')
    break
  fi
done

# 3. Print the code and the verify link (null when the email has none).
if [ -n "$MAIL" ]; then
  echo "Subject:     $(echo "$MAIL" | sed -n 's/.*"subject":\("[^"]*"\|null\).*/\1/p')"
  echo "Code:        $(echo "$MAIL" | sed -n 's/.*"code":\("[^"]*"\|null\).*/\1/p')"
  echo "Verify link: $(echo "$MAIL" | sed -n 's/.*"verify_link":\("[^"]*"\|null\).*/\1/p')"
else
  echo "No mail yet."
fi
