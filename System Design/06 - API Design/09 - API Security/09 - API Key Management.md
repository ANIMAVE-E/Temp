# API Key Management

*API Design › API Security*

Source: https://algorithmxlr8.io/api-design/api-key-management

Making a good API key takes an afternoon. Looking after thousands of them for years is the hard part. Customers forget which key runs which app. Staff leave and their keys keep working. A contractor pushes your own secrets to a public repository. **API key management** keeps every key owned and dated and watched from the day it is made until the day it dies.

![An owner creates a key in the portal with an owner and app and end date. Every call records the last use and IP. The key is later rotated after notices or revoked after 90 idle days or revoked at once when leaked](../images/api-key-management/overview.png)

*Every key has a birth and a record and a planned end.*

Module 7 covered key format and hashing and scopes and rotation. This lesson covers the rest: portals and metadata and expiry and sweeps. Then come leak response and secret scanning and where company secrets belong. A story from Bhusawal shows one public repository costing a cold chain startup ₹3.1 lakh.

---

## 1. Understanding the Words

These terms come up whenever a team reviews its keys and secrets.

- **Developer portal:** The dashboard where customers create and revoke keys themselves.
- **Key metadata:** Facts stored beside each key such as its owner and app and last use.
- **Idle key sweep:** A nightly job that revokes keys unused for a set number of days.
- **Leak runbook:** Written steps the team follows when a key is exposed.
- **Secrets manager:** A service such as HashiCorp Vault or AWS Secrets Manager that stores secrets encrypted.
- **Workload identity:** A running service proves who it is and gets credentials that expire within hours.

> 💡 **Think of It Like This**
> 
> Think about the security office of a big IT park in Pune. Companies request and cancel car stickers on the park's portal. Each sticker record names the company and employee and car. The boom barrier camera notes when each sticker last passed.
> 
> Stickers end every March after reminder mails. A sticker unseen for ninety days is cancelled. When a car is stolen the guard blocks its sticker and checks the camera log. Cab drivers get a QR valid until 8 PM. Master keys sit in a sealed cabinet that logs every opening.
> 
> **The portal is the developer portal and the sticker record is key metadata. The camera note is the last use. March is default expiry and the unseen sticker rule is the idle sweep. A stolen car drill is the leak runbook. That QR is a short lived credential and the cabinet is the vault.**

---

## 2. A Portal Where Customers Own Their Keys

If revoking a key needs a mail to support then a leak at 2 AM waits until morning. Customers should manage keys themselves at any hour.

- Create a key with a label such as `chamber panel Raver` and pick scopes and environment.
- List every key with its prefix and owner and last use but never the secret.
- Revoke any key in one click with a reason.
- Transfer a key to a colleague when its owner leaves.

| Route Behind the Portal | What It Does |
|---|---|
| `POST /v1/api-keys` | Creates a key and returns the secret once |
| `GET /v1/api-keys` | Lists keys with metadata only |
| `PATCH /v1/api-keys/{id}` | Changes the label or the owning team |
| `POST /v1/api-keys/{id}/revoke` | Switches the key off on the next call |

Each record must tell you whom to call and what breaks on revoke and whether the key is alive.

```json
{
  "id": "key_8Hq2",
  "prefix": "ctk_live_8Hq2",
  "label": "chamber panel Raver",
  "ownerTeam": "sunrise-it",
  "createdBy": "admin@sunrise.example",
  "app": "chamber-panel",
  "environment": "live",
  "scopes": ["temps:read"],
  "createdAt": "2026-03-02T10:15:00Z",
  "expiresAt": "2026-08-29T10:15:00Z",
  "lastUsedAt": "2026-07-14T06:02:11Z",
  "lastUsedIp": "198.51.100.7",
  "revokedAt": null
}
```

Make the owner a team and not a person. People leave and teams stay.

---

## 3. Expiry by Default and the Idle Key Sweep

A key with no end date is a risk with no end date. Set the date when the key is made.

- Live keys last 180 days and test keys 30. Anything past a year needs a written reason.
- Owners get notices 30 and 7 and 1 days before the end by mail and webhook.
- On the end date the key stops. Never extend it quietly.
- A nightly sweep revokes keys with no calls for 90 days after notices at 60 and 80 idle days.

![A key made on day 0 gets notices on days 150 and 173 and 179 and stops on day 180. A key last called on day 2 gets notices on days 62 and 82 and is swept on day 92](../images/api-key-management/timeline.png)

*Both tracks warn the owner well before anything stops.*

Swept keys are never revived. Making a new one takes a minute and proves someone still needs it.

> **Golden Rule**
> 
> Every key gets an end date and every quiet key gets swept. A key nobody watches is a key nobody misses until it leaks.

---

## 4. The Leak Runbook

Leaks will happen. What matters is how fast you hear and how calmly you act.

You hear about a leak from a scanning partner or a customer report or your own alerts. Watch for a key calling from a new country or at an odd hour or at ten times its usual rate.

![A leak is found and the key is revoked within 15 minutes with a replacement ready. Calls from unfamiliar IPs mean containing damage. Then the customer is told and the cause is fixed](../images/api-key-management/runbook.png)

*Revoke first and investigate after.*

| Step | Target | Who |
|---|---|---|
| Revoke and ready a replacement | 15 minutes | On call engineer or the scanning endpoint |
| Search logs for misuse | 2 hours | Security |
| Tell the customer with a timeline | 24 hours | Support lead |
| Fix the cause and write it up | 1 week | Team that leaked it |

Deleting the file or even the repository does not undo a leak. Forks and clones and scraping bots already have it. Only revoking makes the key useless.

---

## 5. Secret Scanning From the Provider Side

GitHub scans public repositories and gists for known secret formats. A key issuer can join its secret scanning partner program.

1. You give GitHub a regular expression for your key format and an HTTPS endpoint. A fixed prefix keeps false matches rare.
2. When a match is pushed publicly GitHub posts the token to your endpoint.
3. Your endpoint checks the signature against GitHub's published public keys.
4. It hashes each token and looks it up. Known ones start the runbook.

```plaintext
POST /scanning/github HTTP/1.1
Host: api.coldtrack.example
Content-Type: application/json
Github-Public-Key-Identifier: <id of the GitHub key that signed this request>
Github-Public-Key-Signature: <base64 ECDSA signature of the raw body>

[{"token":"ctk_live_8Hq2...","type":"coldtrack_live_key","url":"https://github.com/example/panel-scripts/blob/main/config.js","source":"commit"}]
```

```js
import { createVerify } from "node:crypto";

async function verifyGithubReport(headers, rawBody) {
  const res = await fetch("https://api.github.com/meta/public_keys/secret_scanning");
  const { public_keys } = await res.json();
  const pem = public_keys.find((k) => k.key_identifier === headers["github-public-key-identifier"])?.key;
  if (!pem) return false;
  return createVerify("SHA256").update(rawBody).verify(pem, headers["github-public-key-signature"], "base64");
}
```

Cache those public keys for a few hours. Reply fast and run the runbook in the background.

---

## 6. Where Your Own Secrets Live

Your company also holds keys for other services. The SMS gateway key and the payment secret deserve the same care as the keys you issue.

| Where the Secret Sits | What Goes Wrong | Verdict |
|---|---|---|
| Source code or a committed env file | Every clone keeps it in history forever | Never |
| An env file only on the server | Anyone with shell access reads it | Tiny setups only |
| A vault or cloud secrets manager | Encrypted with access rules and an audit trail | Use this |

```js
import { SecretsManagerClient, GetSecretValueCommand } from "@aws-sdk/client-secrets-manager";

const sm = new SecretsManagerClient({ region: "ap-south-1" });
const out = await sm.send(new GetSecretValueCommand({ SecretId: `${process.env.APP_ENV}/notify-service/sms-gateway` }));
const { apiKey } = JSON.parse(out.SecretString);
```

- **Per environment.** Staging and production hold different SMS keys so a laptop leak sends nothing real.
- **Per service.** Each service gets its own gateway key so one can be revoked alone.
- **Narrow access.** Each service reads only the paths under its own name.
- **Scan before git.** A tool such as gitleaks runs in a pre commit hook and in CI.

---

## 7. Short Lived Credentials Between Services

Inside your own cloud the best key is one nobody stores at all. With workload identity the platform vouches for the running service and a token service hands it credentials that end in about an hour.

![A billing service starts on a VM. The platform vouches for it and a token service checks the role trust rule. It gets credentials ending in one hour for the queue and database and the SDK renews them early](../images/api-key-management/workload.png)

*No access key exists anywhere to leak.*

An EC2 instance with an IAM role works this way. So does a Kubernetes pod using its service account token and a GitHub Actions job using its OIDC token.

- **Long Lived Key**: Pasted into a config once. Works from any machine until rotated.
- **Short Lived Credential**: Issued to a known workload and renewed on its own. A stolen copy dies within the hour.

---

## 8. Audit Logs and the People Side

People create keys and people lose them. An audit log and a few habits cover what code cannot.

| Event | Fields to Record |
|---|---|
| Key created or changed | Who and which team and the old and new values |
| Key revoked or expired or swept | The person or job and the reason |
| Leak reported | Source and URL and what the runbook did |
| Secret read from the vault | Which service or person and when |

Keep audit events append only so nobody can edit their own trail.

- **Offboarding.** On the last day remove vault access and rotate shared secrets the person could read.
- **Keys in chat.** A key pasted into Slack or WhatsApp or a ticket counts as leaked.
- **Drills.** Practise the runbook every quarter with a fake key.

---

## 9. A Real Story: The Portfolio Repository

Bhusawal in Jalgaon district is a big railway junction. Bananas from the Raver and Yawal belt leave its sidings for North India.

A startup there tracked ripening chambers and refrigerated trucks for about 210 exporters and traders through its API. Founder Hemangi Attarde grew up on a banana farm near Yawal. Developer Kalpesh Nehete built the API and the driver app.

Kalpesh pasted every new key into a team chat for support to forward. Keys never expired and records showed only a company name. The SMS gateway key sat in a committed env file since only staff could see the repository.

A freelancer kept a clone after his contract and pushed it publicly as a portfolio piece. It held the env file and a test file with an exporter's live key.

Bots found the SMS key within three hours. Over one Navratri weekend they sent 52,000 messages to international numbers for ₹3.1 lakh. The exporter's key had no prefix so no scanner reported it. Four days later the exporter saw a strange IP reading 6,300 trip records. Nobody knew which of its nine keys leaked and revoking the right one took three days.

An audit found 1,460 keys with 840 idle for 90 days and eleven chat threads holding live keys.

> 💡 **Step by Step**
> 
> - Kalpesh rotated every secret in the file because deleting the repository could not undo the leak.
> - Secrets moved to AWS Secrets Manager with one path per service. Servers got IAM roles.
> - A portal gave customers self service keys with team and creator and app and last call on each record.
> - New keys used the `ctk_live_` prefix and the startup joined GitHub's partner program.
> - Keys ended after 180 days and the sweep took keys idle for 90.
> - Hemangi signed off a one page runbook with a 15 minute revoke target.

![Before keys came by mail and chat and never expired and secrets sat in git. After a portal shows team and app and last call IP. Keys end after 180 days and a runbook revokes in 15 minutes](../images/api-key-management/before-after.png)

*Same customers and same API with owners and end dates on everything.*

The first sweep removed 812 keys. In March a customer's intern pushed a live key publicly. GitHub reported it in four minutes and the endpoint revoked it two minutes later.

---

## 10. Model a Key Store in Node.js

This demo runs 200 days on a fake clock. Four keys get daily traffic and a nightly job sends notices and sweeps idle keys. On day 119 a scanning report starts the runbook.

The code needs Node.js 18 or newer and uses no packages.

```js
import { createHash, randomBytes } from "node:crypto";

const EXPIRY_NOTICES = [30, 7, 1];
const IDLE_NOTICES = [60, 80];
const IDLE_LIMIT = 90;
const LOOKBACK = 14;
const KEY_PATTERN = /^ctk_(live|test)_[A-Za-z0-9_-]{32}$/;

let today = 0;
let seq = 0;
const keys = new Map();
const byHash = new Map();
const calls = [];
const audit = [];

const sha = (s) => createHash("sha256").update(s).digest("hex");
const pad = (v, n) => String(v).padEnd(n);
const say = (text) => console.log(`day ${String(today).padStart(3)}  ${text}`);
const show = (r) => `${r.status} ${r.reason}`;

function record(key, action, actor, detail = "") {
  audit.push({ day: today, key: key.id, action, actor, detail });
}

function createKey({ owner, app, env, scopes, ttl, by }) {
  const id = `k${String(++seq).padStart(2, "0")}`;
  const token = `ctk_${env}_${randomBytes(24).toString("base64url")}`;
  const key = { id, owner, app, env, scopes, createdBy: by, createdAt: today, expiresAt: today + ttl, lastUsedAt: null, lastUsedIp: null, status: "active" };
  keys.set(id, key);
  byHash.set(sha(token), id);
  record(key, "created", by, `${app} ${env} ends day ${key.expiresAt}`);
  return { id, token };
}

function revoke(key, actor, reason) {
  key.status = "revoked";
  record(key, "revoked", actor, reason);
}

function call(token, ip, path) {
  const key = keys.get(byHash.get(sha(token)));
  if (!key) return { status: 401, reason: "unknown key" };
  let result = { status: 200, reason: "ok" };
  if (key.status === "revoked") result = { status: 401, reason: "key revoked" };
  else if (key.status === "expired" || today >= key.expiresAt) result = { status: 401, reason: "key expired" };
  calls.push({ day: today, key: key.id, ip, path, status: result.status });
  if (result.status === 200) Object.assign(key, { lastUsedAt: today, lastUsedIp: ip });
  return result;
}

function dailyJob() {
  for (const key of keys.values()) {
    if (key.status !== "active" || today === key.createdAt) continue;
    const left = key.expiresAt - today;
    const idle = today - (key.lastUsedAt ?? key.createdAt);
    if (left <= 0) {
      key.status = "expired";
      record(key, "expired", "daily job");
      say(`${key.id} ${key.app} reached its end date and stops working`);
    } else if (idle >= IDLE_LIMIT) {
      revoke(key, "idle sweep", `no calls for ${idle} days`);
      say(`${key.id} ${key.app} revoked by the sweep after ${idle} idle days`);
    } else if (EXPIRY_NOTICES.includes(left)) {
      record(key, "expiry_notice", "daily job", `${left} days left`);
      say(`notice to ${key.owner}: ${key.id} ${key.app} expires in ${left} ${left === 1 ? "day" : "days"}`);
    } else if (IDLE_NOTICES.includes(idle)) {
      record(key, "idle_notice", "daily job", `${idle} idle days`);
      say(`notice to ${key.owner}: ${key.id} ${key.app} idle ${idle} days and goes on day ${today + IDLE_LIMIT - idle}`);
    }
  }
}

function leakRunbook(key, item) {
  say(`  ${key.id} ${key.app} of ${key.owner} found in a public ${item.source}`);
  revoke(key, "leak runbook", "found in public code");
  say(`  step 1 revoked ${key.id}`);
  const fresh = createKey({ owner: key.owner, app: key.app, env: key.env, scopes: key.scopes, ttl: 180, by: "leak runbook" });
  record(key, "replaced", "leak runbook", `by ${fresh.id}`);
  say(`  step 2 replacement ${fresh.id} waits in the portal for ${key.owner}`);
  const from = today - LOOKBACK;
  const mine = calls.filter((c) => c.key === key.id);
  const known = new Set(mine.filter((c) => c.day < from).map((c) => c.ip));
  const odd = mine.filter((c) => c.day >= from && !known.has(c.ip));
  say(`  step 3 calls from unfamiliar IPs in the last ${LOOKBACK} days: ${odd.length}`);
  for (const c of odd) say(`         day ${c.day} ${c.ip} ${c.path} ${c.status}`);
  say(`  step 4 mail to ${key.owner} with the revoke time and ${odd.length} odd calls and ${fresh.id}`);
  return fresh;
}

function onScanReport(items) {
  say(`secret scanning report with ${items.length} matches`);
  let fresh = null;
  for (const item of items) {
    const key = KEY_PATTERN.test(item.token) ? keys.get(byHash.get(sha(item.token))) : undefined;
    if (!key) {
      say(`  one match fits the pattern but is not a key we issued`);
      continue;
    }
    record(key, "leak_reported", "github", item.url);
    fresh = leakRunbook(key, item);
  }
  return fresh;
}

console.log("== Day 0: customers create keys in the portal ==");
const truck = createKey({ owner: "greenleaf", app: "truck-sync", env: "live", scopes: ["trips:read"], ttl: 180, by: "it-head@greenleaf" });
const ci = createKey({ owner: "greenleaf", app: "ci-tests", env: "test", scopes: ["trips:read"], ttl: 30, by: "dev@greenleaf" });
const panel = createKey({ owner: "sunrise", app: "chamber-panel", env: "live", scopes: ["temps:read"], ttl: 180, by: "admin@sunrise" });
const report = createKey({ owner: "ripehub", app: "old-report", env: "live", scopes: ["trips:read"], ttl: 365, by: "intern@ripehub" });
for (const k of keys.values()) console.log(`${k.id}  ${pad(k.owner, 10)} ${pad(k.app, 14)} ${k.env}  by ${pad(k.createdBy, 18)} ends day ${k.expiresAt}`);

console.log("\n== Days 0 to 200: traffic, the daily job and one leak ==");
let truckToken = truck.token;
let panelToken = panel.token;
for (let d = 0; d <= 200; d++) {
  today = d;
  call(truckToken, "203.0.113.10", "GET /v1/trips");
  call(panelToken, "198.51.100.7", "GET /v1/temps");
  if (d < 30) call(ci.token, "192.0.2.5", "GET /v1/trips");
  if (d === 2) call(report.token, "198.51.100.40", "GET /v1/trips");
  if (d === 31) say(`ci-tests calls with k02 and gets ${show(call(ci.token, "192.0.2.5", "GET /v1/trips"))}`);
  if (d === 117) call(panel.token, "203.0.113.99", "GET /v1/temps");
  if (d === 118) call(panel.token, "203.0.113.99", "GET /v1/temps?days=90");
  if (d === 119) {
    const fresh = onScanReport([
      { token: `ctk_live_${"A1b2C3d4".repeat(4)}`, type: "coldtrack_live_key", url: "https://github.com/example/demo/blob/main/sample.env", source: "commit" },
      { token: panel.token, type: "coldtrack_live_key", url: "https://github.com/example/panel-scripts/blob/main/config.js", source: "commit" },
    ]);
    say(`the stranger tries k03 again and gets ${show(call(panel.token, "203.0.113.99", "GET /v1/temps"))}`);
    panelToken = fresh.token;
  }
  if (d === 175) {
    const next = createKey({ owner: "greenleaf", app: "truck-sync", env: "live", scopes: ["trips:read"], ttl: 180, by: "it-head@greenleaf" });
    say(`greenleaf creates ${next.id} for truck-sync while k01 still works`);
    truckToken = next.token;
  }
  if (d === 178) {
    revoke(keys.get("k01"), "it-head@greenleaf", "rotated");
    say(`greenleaf revokes k01 because its last call was on day ${keys.get("k01").lastUsedAt}`);
  }
  dailyJob();
}

console.log("\n== Day 200: the key list in the portal ==");
console.log(`${pad("id", 4)} ${pad("owner", 10)} ${pad("app", 14)} ${pad("env", 5)} ${pad("status", 8)} ${pad("last call", 23)} ends`);
for (const k of keys.values()) {
  const last = k.lastUsedAt === null ? "never" : `day ${k.lastUsedAt} ${k.lastUsedIp}`;
  console.log(`${pad(k.id, 4)} ${pad(k.owner, 10)} ${pad(k.app, 14)} ${pad(k.env, 5)} ${pad(k.status, 8)} ${pad(last, 23)} day ${k.expiresAt}`);
}

console.log("\n== Audit log for k03 ==");
for (const e of audit.filter((e) => e.key === "k03")) console.log(`day ${String(e.day).padStart(3)}  ${pad(e.action, 14)} ${pad(e.actor, 14)} ${e.detail}`);
const counts = {};
for (const e of audit) counts[e.action] = (counts[e.action] ?? 0) + 1;
console.log(`\nAudit events stored: ${audit.length}`);
console.log(Object.entries(counts).map(([a, n]) => `${a} ${n}`).join("  "));
```

Save the file as key_lifecycle.mjs and run `node key_lifecycle.mjs` in a terminal.

```plaintext
== Day 0: customers create keys in the portal ==
k01  greenleaf  truck-sync     live  by it-head@greenleaf  ends day 180
k02  greenleaf  ci-tests       test  by dev@greenleaf      ends day 30
k03  sunrise    chamber-panel  live  by admin@sunrise      ends day 180
k04  ripehub    old-report     live  by intern@ripehub     ends day 365

== Days 0 to 200: traffic, the daily job and one leak ==
day  23  notice to greenleaf: k02 ci-tests expires in 7 days
day  29  notice to greenleaf: k02 ci-tests expires in 1 day
day  30  k02 ci-tests reached its end date and stops working
day  31  ci-tests calls with k02 and gets 401 key expired
day  62  notice to ripehub: k04 old-report idle 60 days and goes on day 92
day  82  notice to ripehub: k04 old-report idle 80 days and goes on day 92
day  92  k04 old-report revoked by the sweep after 90 idle days
day 119  secret scanning report with 2 matches
day 119    one match fits the pattern but is not a key we issued
day 119    k03 chamber-panel of sunrise found in a public commit
day 119    step 1 revoked k03
day 119    step 2 replacement k05 waits in the portal for sunrise
day 119    step 3 calls from unfamiliar IPs in the last 14 days: 2
day 119           day 117 203.0.113.99 GET /v1/temps 200
day 119           day 118 203.0.113.99 GET /v1/temps?days=90 200
day 119    step 4 mail to sunrise with the revoke time and 2 odd calls and k05
day 119  the stranger tries k03 again and gets 401 key revoked
day 150  notice to greenleaf: k01 truck-sync expires in 30 days
day 173  notice to greenleaf: k01 truck-sync expires in 7 days
day 175  greenleaf creates k06 for truck-sync while k01 still works
day 178  greenleaf revokes k01 because its last call was on day 175

== Day 200: the key list in the portal ==
id   owner      app            env   status   last call               ends
k01  greenleaf  truck-sync     live  revoked  day 175 203.0.113.10    day 180
k02  greenleaf  ci-tests       test  expired  day 29 192.0.2.5        day 30
k03  sunrise    chamber-panel  live  revoked  day 119 198.51.100.7    day 180
k04  ripehub    old-report     live  revoked  day 2 198.51.100.40     day 365
k05  sunrise    chamber-panel  live  active   day 200 198.51.100.7    day 299
k06  greenleaf  truck-sync     live  active   day 200 203.0.113.10    day 355

== Audit log for k03 ==
day   0  created        admin@sunrise  chamber-panel live ends day 180
day 119  leak_reported  github         https://github.com/example/panel-scripts/blob/main/config.js
day 119  revoked        leak runbook   found in public code
day 119  replaced       leak runbook   by k05

Audit events stored: 18
created 6  expiry_notice 4  expired 1  idle_notice 2  revoked 3  leak_reported 1  replaced 1
```

Here is what each part of the code does.

1. **createKey.** Builds a random `ctk_` token and keeps only its hash with the metadata.
2. **call.** Finds the key by hash and refuses dead keys. Good calls store the day and IP.
3. **dailyJob.** Ends keys on their date and sweeps keys idle for 90 days with notices before both.
4. **onScanReport.** Takes a report shaped like GitHub's and ignores matches we never issued.
5. **leakRunbook.** Revokes and prepares a replacement. It lists calls from IPs the key never used before the 14 day window.
6. **The audit log.** Every lifecycle event lands in one list and the last block prints the k03 trail.

Notice that the runbook caught both stranger calls and the second one asked for 90 days of readings. The test key died on day 30 and the report key went on day 92. Greenleaf rotated k01 early so its last notice never went out.

Try these changes yourself.

1. Add a `transfer` function that moves one creator's keys to a colleague.
2. Alert when a key calls from a new IP and check it fires on day 117.
3. Give the replacement key a 7 day end until the owner confirms it.

---

## 11. Common Mistakes

These mistakes turn thousands of keys into thousands of open doors.

- Keys that never expire and are never reviewed.
- Revoking only through support so leaks wait for office hours.
- Keys owned by one person who has since left.
- Company secrets committed to git.
- One shared key across every environment and service.
- Deleting a leaked file instead of rotating the secret.
- Pasting keys into team chats and tickets.

---

## 12. Interview Questions

These come up in security rounds and in design rounds for public APIs.

| Question | Short Answer |
|---|---|
| How would you manage keys for a public API? | A self service portal and default expiry and idle sweeps. Add audit logs and a leak runbook. |
| What metadata should a key carry? | Team and creator and app and environment and scopes plus its dates and last use. |
| Why expire keys by default? | It caps how long a forgotten or leaked key works and makes rotation routine. |
| What do you do when a customer's key leaks? | Revoke it and ready a replacement. Then check logs and tell the customer and fix the cause. |
| How does GitHub secret scanning help a key issuer? | You register a pattern and an endpoint and GitHub posts leaked tokens to you within minutes. |
| Where should a service keep a third party key? | In a vault or secrets manager with access per service. Never in code or git. |
| What is workload identity? | The platform vouches for a service and it gets credentials that expire within hours. |
| Is removing a leaked secret from git history enough? | No. Clones and forks keep it so it must be rotated. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- A self service portal holds every key with its owner and last use.
- Keys end on a date after notices and idle keys are swept.
- A leak runbook revokes in minutes and then checks logs.
- Register your key pattern with GitHub so leaks reach you fast.
- Company secrets live in a vault per environment and service.
- Services use short lived credentials and every key event is audited.

This completes Module 9. The next lesson **Idempotency** starts Module 10 and shows how to make a repeated request safe to run twice.
