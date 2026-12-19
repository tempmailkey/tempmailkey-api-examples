// tempmailkey API example: create an inbox, wait for mail, print the code and link, delete the inbox.
// Node.js 18 or newer: uses the built-in fetch, no dependencies.
// Docs and limits: https://tempmailkey.com/developers
const API = "https://tempmailkey.com/api/v1";
const WAITS = Number(process.env.TMK_WAITS ?? 5); // each wait lasts up to 25 seconds: 5 waits is about 2 minutes

async function call(method, path, key) {
  const headers = key ? { Authorization: `Bearer ${key}` } : {};
  const res = await fetch(API + path, { method, headers, signal: AbortSignal.timeout(40_000) });
  if (res.status === 204) return null; // no new mail in 25 seconds: normal, just wait again
  const data = await res.json();
  if (!res.ok) throw new Error(`${data.error.code}: ${data.error.message}`);
  return data;
}

// 1. Create an inbox. The key is shown only in this answer.
const inbox = await call("POST", "/inbox");
console.log("Send an email to:", inbox.address);

try {
  // 2. Wait for mail, a few waits in a row.
  let mail = null;
  for (let i = 0; i < WAITS && !mail; i++) {
    console.log("Waiting for mail...");
    mail = await call("GET", "/inbox/wait", inbox.key);
  }

  // 3. Print the code and the verify link (null when the email has none).
  if (mail) {
    const m = mail.messages[0];
    console.log("Subject:    ", m.subject);
    console.log("Code:       ", m.code);
    console.log("Verify link:", m.verify_link);
  } else {
    console.log("No mail yet.");
  }
} finally {
  // 4. Always delete the inbox.
  await call("DELETE", "/inbox", inbox.key);
  console.log("Inbox deleted.");
}
