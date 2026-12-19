# tempmailkey API examples

Small, ready-to-run examples for the free [tempmailkey](https://tempmailkey.com) temporary email API.
No API key and no sign-up. Receive-only: nothing in the API sends email.

Each example does the same thing:

1. Creates an inbox and prints its address.
2. Waits for mail with `GET /inbox/wait`, a few waits in a row (about 2 minutes in total).
3. Prints the verification code and the verify link if an email arrives, or `No mail yet` if not.
   A timeout is normal, not an error.
4. Always deletes the inbox with `DELETE /inbox`.

## Quick start

```bash
# Create an inbox. The answer has the address and its inbox key (shown once).
curl -s -X POST https://tempmailkey.com/api/v1/inbox

# Wait for mail (up to 25 seconds per call; 204 means no mail yet).
curl -s -m 40 -H "Authorization: Bearer YOUR_INBOX_KEY" https://tempmailkey.com/api/v1/inbox/wait
```

## Run the examples

While an example is waiting, send an email to the address it printed.

| Example | Needs | Run |
|---|---|---|
| `examples/curl.sh` | bash, curl, sed | `bash examples/curl.sh` |
| `examples/node.mjs` | Node.js 18 or newer (built-in `fetch`, no dependencies) | `node examples/node.mjs` |
| `examples/python.py` | Python 3 and `requests` (`pip install requests`) | `python examples/python.py` |

On Windows, run `curl.sh` in Git Bash or WSL.

## Good to know

- **Limits:** the API has rate limits per IP address. See the current numbers at
  [tempmailkey.com/developers](https://tempmailkey.com/developers#limits), or call `GET /limits`.
- **Blocked domains:** the free API uses the same public domains as the website, and some sites block them.
  If an email doesn't arrive, create an inbox on another domain (`GET /domains`). For tests of your own app,
  allow these domains in your sign-up form.
- **The inbox key** is the only way to read the mail. Send it as `Authorization: Bearer <key>`;
  a key in the URL is ignored. Don't commit real keys.
- **Emails are deleted 24 hours after they arrive.**

## openapi.json

`openapi.json` is a copy of the live OpenAPI 3.1 file, taken on **2026-12-19 (UTC)**.
The live file is the source of truth: https://tempmailkey.com/api/v1/openapi.json

## Links

- API docs: https://tempmailkey.com/developers
- Postman collection: https://www.postman.com/tempmailkey/tempmailkey/collection/60942370-95d4b7d0-78c2-4439-846f-952634a6078b
- Support: support@tempmailkey.com

## License

MIT
