# Secrets That Must Never Ship to the Client

*System Design For Frontend Engineers › Frontend Security*

Source: https://algorithmxlr8.io/frontend-system-design/secrets-that-must-never-ship-to-the-client

**PKCE Auth Flow in SPAs** showed that a browser app cannot hold a client secret. The same truth covers every other key your app touches. If the browser receives it then every visitor can read it.

![Anything sent to the browser can be read so real secrets stay on the server behind a proxy that enforces limits](../images/secrets-that-must-never-ship-to-the-client/overview.png)

*The browser holds a session and the server holds the keys.*

This lesson sorts real secrets from keys meant to be seen. It covers leak paths beyond build variables and a safe design. A Node script then scans sample build output.

---

## 1. Understanding the Terms

Learn these words first.

- **Secret:** A value that grants power on its own such as charging cards or reading a database.
- **Publishable key:** A key built to sit in the browser with limits set by the provider.
- **Key restriction:** A provider rule that ties a key to domains or app ids or API scopes.
- **Proxy:** Your own server or serverless function that holds the key and calls the paid service.
- **Scoped token:** A short lived credential your server mints for one task like one upload.
- **Rotation:** Issuing a new key and revoking the old one so the leaked copy stops working.

> 💡 **Think of It Like This**
> 
> Think of a coaching centre in a small town. Its phone number is printed on posters across every street. It only reaches the front desk.
> 
> The answer key for the Sunday test stays locked in the director's cupboard. If one photocopy gets out the test must be set again. A teacher gets a signed slip for one print run today.
> 
> **The poster number is a publishable key and the answer key is a real secret.** The signed slip is a scoped token.

---

## 2. The Rule: The Browser Is a Glass Box

Every byte you send ends up on a machine you do not control.

Bundles and source maps can be downloaded. HTML and API replies sit in the network tab. Service worker caches keep copies on disk. Encoding a key does not hide it because the code must decode it to use it.

**Environment Variables in Frontend Builds** covered how build prefixes bake values into the bundle. This lesson asks a different question. Which values are safe to be seen at all?

> **Golden Rule**
> 
> Golden Rule: If a value lets someone spend your money or read data without logging in then it belongs on the server.

---

## 3. Real Secrets Versus Keys Made to Be Seen

Some keys look scary but are designed for the browser.

![Real secrets on the left beside public by design keys on the right in four rows](../images/secrets-that-must-never-ship-to-the-client/classify.png)

*The left column never leaves the server.*

A payment secret key starting with `sk_live_` can issue refunds. A publishable key starting with `pk_live_` can only start a checkout. The Firebase web `apiKey` just names your project. Your security rules and App Check protect the data. A Maps browser key is safe only when it is limited to your HTTP referrers and the Maps APIs.

---

## 4. Leak Paths Beyond Build Variables

Most leaks come from places nobody checks.

![Leak paths inside the bundle beside leak paths around it in a two column grid](../images/secrets-that-must-never-ship-to-the-client/leaks.png)

*A clean env file does not mean a clean deploy.*

- **Hard coded strings.** A developer pastes a key into a component to test and it ships.
- **Public source maps.** They carry the original code with comments and old keys.
- **Over fetching.** A profile reply returns `passwordHash` or internal ids or other users' emails and the UI just ignores them.
- **Error messages.** Stack traces reveal file paths and library versions.
- **Feature flag payloads.** The full flag list names unreleased features and admin routes.
- **Git history and artefacts.** A deleted key still lives in old commits. So can a `.env` file left in a deploy zip.

---

## 5. Safe Patterns

Move the power to the server and hand the browser only narrow access.

![The browser sends a question with a session cookie and the proxy checks quota then calls the AI API with its own key](../images/secrets-that-must-never-ship-to-the-client/proxy.png)

*The key never travels to the browser.*

Your frontend calls its own endpoint with a session and never a key.

```js
export async function askCropHelper(question) {
  const res = await fetch("/api/ai/ask", {
    method: "POST",
    credentials: "include",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ question }),
  });
  if (res.status === 429) throw new Error("daily limit reached");
  if (!res.ok) throw new Error("ask failed");
  return res.json();
}
```

- **Proxy with limits.** Check auth and apply rate limits and a daily quota per user.
- **Restrict public keys.** Lock them by domain and app id and API scope in the provider console.
- **Scoped short lived tokens.** For uploads the server signs a URL valid for one file and a few minutes.
- **Return only needed fields.** Shape each reply for the page and keep error text generic.

---

## 6. After a Leak

Treat a leaked key as copied the moment it went live.

1. Rotate the key at once and revoke the old one.
2. Check usage logs and billing for calls you did not make.
3. Remove it from the code and redeploy with the key on the server.
4. Add a secret scan so the same pattern fails the next build.

Deleting the commit is not enough. Bots scan repos and bundles within minutes.

---

## 7. A Real Story: The Farm Advice Bill

A small startup in Betul in Madhya Pradesh runs a web app where farmers ask crop questions and get SMS alerts about weather.

Frontend lead Devashish Satpathy owned the chat screen. Developer Ritwik Bhowmick built the alerts page. Sohail Ranade handled the cloud bills.

> 💡 **Step by Step**
> 
> - Sohail saw the AI bill jump tenfold overnight while daily users stayed flat.
> - Devashish found the AI key hard coded in the chat component from a quick test.
> - Ritwik found the SMS key in a config JSON inside the public folder.
> - The team rotated both keys and moved the calls to a proxy with per user quotas.
> - Sohail then saw password hashes in the profile reply and the backend trimmed it.

![Three leaks at the Betul farm advice app with what was found and what changed](../images/secrets-that-must-never-ship-to-the-client/story.png)

*Each fix moved power back to the server.*

---

## 8. Scanning Build Output in Node

This Node.js 18 script uses no packages. It scans four sample artefacts held in memory. Every key in it is fake.

```js
const artefacts = {
  "dist/assets/index-4f2a.js": `const pay=new Pay("pk_live_FAKE0000PUBLIC");const ai={key:"sk_live_FAKE0000SECRET"};fetch("/api/weather");`,
  "dist/assets/index-4f2a.js.map": JSON.stringify({
    version: 3,
    sources: ["src/admin/Upload.jsx"],
    sourcesContent: [`const s3 = { id: "AKIAFAKE000000000000", region: "ap-south-1" };\nconst webhookSecret = "a1b2c3d4e5f60718293a4b5c6d7e8f90";`],
  }),
  "public/config.json": JSON.stringify({
    firebase: { apiKey: "AIzaFAKE0000000000000000000000000000000", projectId: "demo-app" },
    signing: "-----BEGIN PRIVATE KEY-----FAKE0000-----END PRIVATE KEY-----",
  }),
  "GET /api/me": JSON.stringify({
    id: 41,
    name: "Demo Farmer",
    passwordHash: "FAKEHASH0000",
    internalNotes: "FAKE note",
    otherUsers: [{ email: "user1@example.in" }, { email: "user2@example.in" }],
  }),
};

const secretRules = [
  { name: "payment secret key", re: /sk_live_[A-Za-z0-9]+/g, severity: "CRITICAL" },
  { name: "cloud access key id", re: /AKIA[A-Z0-9]{16}/g, severity: "CRITICAL" },
  { name: "private key block", re: /-----BEGIN [A-Z ]*PRIVATE KEY-----/g, severity: "CRITICAL" },
  { name: "hex token near secret", re: /(\w*secret\w*)["'\s:=]+["']?[a-f0-9]{32,}/gi, severity: "HIGH" },
];

const publicRules = [
  { name: "publishable payment key", re: /pk_live_[A-Za-z0-9]+/g, note: "public by design so restrict it by domain" },
  { name: "Firebase web apiKey", re: /AIza[A-Za-z0-9]{35}/g, note: "public by design so lock data with rules and App Check" },
];

const sensitiveFields = new Set(["passwordHash", "otherUsers", "internalNotes"]);
const order = { CRITICAL: 0, HIGH: 1, INFO: 2 };

function textOf(name, raw) {
  if (!name.endsWith(".map")) return raw;
  return JSON.parse(raw).sourcesContent.join("\n");
}

function mask(value) {
  return value.length > 14 ? value.slice(0, 12) + "..." : value;
}

function scanText(file, text, findings) {
  for (const rule of secretRules) {
    for (const m of text.matchAll(rule.re)) findings.push({ severity: rule.severity, file, what: rule.name, value: m[1] ? m[1] + " holds a long hex value" : mask(m[0]) });
  }
  for (const rule of publicRules) {
    for (const m of text.matchAll(rule.re)) findings.push({ severity: "INFO", file, what: rule.name, value: mask(m[0]) + " " + rule.note });
  }
}

function scanFields(file, value, path, findings) {
  if (Array.isArray(value)) return value.forEach((v, i) => scanFields(file, v, path + "[" + i + "]", findings));
  if (value === null || typeof value !== "object") return;
  for (const [key, child] of Object.entries(value)) {
    const here = path ? path + "." + key : key;
    if (sensitiveFields.has(key)) findings.push({ severity: "HIGH", file, what: "over fetched field", value: here });
    else scanFields(file, child, here, findings);
  }
}

const findings = [];
for (const [file, raw] of Object.entries(artefacts)) {
  scanText(file, textOf(file, raw), findings);
  if (file.startsWith("GET ")) scanFields(file, JSON.parse(raw), "", findings);
}

findings.sort((a, b) => order[a.severity] - order[b.severity] || a.file.localeCompare(b.file));
for (const f of findings) console.log(`${f.severity.padEnd(8)} ${f.file.padEnd(30)} ${f.what}: ${f.value}`);

const blocking = findings.filter((f) => f.severity !== "INFO").length;
console.log("");
console.log(`scanned ${Object.keys(artefacts).length} artefacts and found ${findings.length} items`);
console.log(blocking > 0 ? `deploy blocked by ${blocking} findings so rotate the keys first` : "deploy allowed");
```

Save it as scan.mjs and run `node scan.mjs` to see this output.

```plaintext
CRITICAL dist/assets/index-4f2a.js      payment secret key: sk_live_FAKE...
CRITICAL dist/assets/index-4f2a.js.map  cloud access key id: AKIAFAKE0000...
CRITICAL public/config.json             private key block: -----BEGIN P...
HIGH     dist/assets/index-4f2a.js.map  hex token near secret: webhookSecret holds a long hex value
HIGH     GET /api/me                    over fetched field: passwordHash
HIGH     GET /api/me                    over fetched field: internalNotes
HIGH     GET /api/me                    over fetched field: otherUsers
INFO     dist/assets/index-4f2a.js      publishable payment key: pk_live_FAKE... public by design so restrict it by domain
INFO     public/config.json             Firebase web apiKey: AIzaFAKE0000... public by design so lock data with rules and App Check

scanned 4 artefacts and found 9 items
deploy blocked by 7 findings so rotate the keys first
```

Both secret keys and the hex secret were caught along with three over fetched fields. The publishable key and Firebase config passed as info. Values are masked so the report does not leak them again.

---

## 9. Common Mistakes

These show up in most frontend security reviews.

- **Hiding a key with base64 or splitting it.** The code reassembles it for anyone.
- **A proxy with no auth or quota.** Attackers just call your proxy instead.
- **Unrestricted public keys.** Anyone can reuse them on their own site.
- **Trusting the UI to hide fields.** The network tab shows the full reply.
- **Deleting the commit after a leak.** The key still works until you rotate it.

---

## 10. Interview Questions

Expect these in a frontend security round.

| Question | Short Answer |
|---|---|
| Can obfuscation protect a key in the bundle? | No because the code must decode it to use it. |
| Is a Firebase apiKey a secret? | No and data is guarded by rules and App Check. |
| How do you call a paid AI API from an SPA? | Through your proxy with auth and per user quotas. |
| How does the browser upload to cloud storage safely? | With a short lived signed URL from your server. |
| Name a leak path that is not an env variable. | Over fetched API replies or public source maps. |
| What is the first step after a leak? | Rotate and revoke then check usage and billing. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- Anything sent to the browser can be read by anyone.
- Secret keys and database or cloud credentials stay on the server.
- Publishable keys are fine only with domain and scope limits.
- Use a proxy with auth and quotas for paid APIs.
- After a leak rotate first and assume the key was copied.

The next lesson is **Client Side Input Validation Limits**.
