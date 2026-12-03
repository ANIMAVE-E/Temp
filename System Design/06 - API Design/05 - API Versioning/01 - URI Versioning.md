# URI Versioning

*API Design › API Versioning*

Source: https://algorithmxlr8.io/api-design/uri-versioning

The day your API gets its first real client it becomes a promise. Apps and partner systems you will never see depend on every field name and status code. Sooner or later the business needs a change that would break them. **URI versioning** puts the major version in the path such as `/v1/orders`. Old clients keep calling v1 while new clients move to v2.

![The old app calls v1 and the new app calls v2. Each path has a small controller and both reach one picking service and one database](../images/uri-versioning/overview.png)

*Two URLs and two shapes over one set of business rules.*

This lesson covers why APIs need versions and which changes break clients. You will put the version in the path and learn what the number should mean. You will serve two versions from one codebase and weigh the cost of old ones. A story from a coffee estate app in Madikeri shows what one silent change did to a harvest.

---

## 1. Understanding the Words

These terms come up in every versioning discussion.

- **API version:** A named and frozen contract for requests and responses.
- **Breaking change:** A change that makes a working client fail with no change on its side.
- **Additive change:** A change that only adds such as an optional field.
- **Major version:** The number that goes up only for a breaking change such as v1 to v2.
- **Controller:** Thin code for one endpoint in one version that shapes the request and reply.
- **Service layer:** The business rules and database calls that every version shares.

> 💡 **Think of It Like This**
> 
> Think about school textbooks. A publisher fixes a typo or adds one more practice question in the next reprint. Page numbers stay the same and teachers change nothing.
> 
> Then the board reorders the chapters and page 42 points to the wrong lesson. So the publisher prints a second edition with the number on the cover. Schools on the first edition keep buying it for a year. Both come from one manuscript.
> 
> **Reprints are additive changes and reordered chapters are a breaking change. The edition on the cover is the version in the URL. A teacher's note that says page 42 is client code. Printing the old edition is the cost of keeping v1 alive. The manuscript is the shared service layer.**

---

## 2. Why an API Needs Versions

Once a client ships you no longer control its code. That is the whole reason versions exist.

Mobile apps stay on phones for months because people skip updates. Partners change their integrations on their own schedule. Change the contract under them and they fail where you cannot fix them.

Not every change hurts.

| Change | Breaking? | Why |
|---|---|---|
| Remove or rename a response field | Yes | Old code reads a field that is gone |
| Change a field type such as number to object | Yes | Parsing and math fail |
| Make a request field required | Yes | Old requests now get 400 or 422 |
| Change the unit or meaning of a field | Yes | Same name and type but a wrong number |
| Change a status code clients check | Yes | Retry and error logic goes wrong |
| Add an optional request field | No | Old requests stay valid |
| Add a response field or a new endpoint | No | Old clients never look at it |

A new response field is safe only if clients ignore unknown fields. Such clients are called **tolerant readers**.

![If no old client could fail the change ships in the current version. If it can become additive you add a field and keep the old one. Otherwise a new major version is released](../images/uri-versioning/decision.png)

*Most changes never need a new version.*

> **Golden Rule**
> 
> A published version is a promise. Never break it in place. Add to it or release the next major version.

The lesson **Backward Compatibility** later in this module covers the full rules for evolving one version.

---

## 3. Putting the Version in the Path

URI versioning puts the major version near the start of every path.

```plaintext
GET https://api.cherrylog.in/v1/pickings/pck_301
GET https://api.cherrylog.in/v2/pickings/pck_301
```

| Pattern | Example | When Teams Use It |
|---|---|---|
| Right after the host | api.cherrylog.in/v1/pickings | The usual choice for a dedicated API host |
| After a base path | cherrylog.in/api/v1/pickings | When the API shares a domain with the website |
| In the host name | v1.api.cherrylog.in/pickings | Rare. Each version can run on its own servers |

A few rules keep it clean.

- Use a lowercase v and a whole number such as /v2.
- Put it once at the start and never in the middle such as /pickings/v2/{id}.
- Links inside a v1 reply point to v1 URLs and never to v2.
- An unversioned path should fail clearly or stay pinned to v1 forever.

---

## 4. What the Version Number Should Mean

Semantic versioning uses three numbers such as 2.3.1. Only the first one belongs in a URL.

![The major number goes up when something breaks and lives in the path. The minor number marks additions and lives in the changelog. Patch numbers mark bug fixes and stay in release notes](../images/uri-versioning/number.png)

*Clients need a new URL only when the first number moves.*

A minor release only adds things so a client on v2 gets it without changing a line. A path like `/v2.3` would make clients edit URLs for a change that could never hurt them.

Some APIs use a date instead. Twilio paths carry `/2010-04-01` and Shopify uses dated releases such as `/2024-07`. A date still names one frozen contract.

Good teams bump the major number rarely. Stripe and Razorpay have kept `/v1` for over a decade by making almost every change additive.

---

## 5. Running Several Versions in One Codebase

The tempting way to build v2 is to copy the v1 folder. It works for a week and then every bug fix must be made twice.

The better shape keeps one service layer with all the rules. Each version gets a thin controller that maps between its own JSON and the shared model.

```js
const toV1 = (p) => ({ id: p.id, workerId: p.workerId, kg: p.kg, wage: p.wagePaise / 100 });
const toV2 = (p) => ({ id: p.id, workerId: p.workerId, grade: p.grade, kg: p.kg,
  wage: { amount: p.wagePaise / 100, currency: "INR" } });

const v1 = express.Router();
v1.get("/pickings/:id", async (req, res) => res.json(toV1(await pickings.find(req.params.id))));
v1.post("/pickings", async (req, res) =>
  res.status(201).json(toV1(await pickings.record({ ...req.body, grade: req.estate.usualGrade }))));

const v2 = express.Router();
v2.get("/pickings/:id", async (req, res) => res.json(toV2(await pickings.find(req.params.id))));
v2.post("/pickings", validate(pickingV2Schema), async (req, res) =>
  res.status(201).json(toV2(await pickings.record(req.body))));

app.use("/v1", v1);
app.use("/v2", v2);
```

The v1 controller fills in what old clients never send and turns the wage back into a number. The wage rule itself lives only in the service.

![Copied code means every rule and test is written twice and one copy gets missed. Adapters mean one edit and one write path and a single new file for v3](../images/uri-versioning/copies.png)

*Four concerns compared between copied code and thin adapters.*

For a full rewrite the prefix also makes edge routing simple. One Nginx rule such as `location /v2/` can send all v2 traffic to new servers.

- **Adapters in One Codebase**: Best when v2 reshapes a few resources. One deploy and one home for every rule.
- **Separate Deployments Behind a Gateway**: Best for a rewrite. Each version scales and fails alone.

---

## 6. How Long to Keep an Old Version

Every live version costs money and attention.

| Cost | What It Means |
|---|---|
| Testing | Each release runs the contract tests of every live version |
| Security fixes | A fix must reach every version that still answers |
| Docs and support | Two sets of docs and questions about both shapes |
| Onboarding | New developers learn both shapes before touching the code |

Public APIs publish a support window. Shopify supports each dated version for at least 12 months and Meta keeps each Graph API version for at least two years. Many teams keep no more than two majors live.

Log the version and caller on every request so you can see who still calls v1. The lessons **API Deprecation** and **Version Migration Strategy** cover announcing an end date and moving clients across.

---

## 7. Pros and Cons of URI Versioning

URI versioning is the most common style because it is the easiest to see. It has real costs too.

| Side | Point | Why |
|---|---|---|
| Pro | Visible | Logs and docs and tickets show it in every URL |
| Pro | Easy to test | Paste the URL in a browser with no special headers |
| Pro | Cache friendly | Each version has its own URL so caches keep them apart with no Vary header |
| Pro | Easy routing | A gateway sends each prefix to its own servers |
| Con | URLs change | Saved links and webhook settings must move on a major bump |
| Con | Whole API at once | One breaking endpoint bumps the version of all |
| Con | Not pure REST | One resource gets two URIs for two formats |

Teams soften the whole API problem by pointing unchanged v2 endpoints at the v1 handler.

---

## 8. Real APIs That Version the Path

Many well known APIs use this style.

| API | Example Path | Note |
|---|---|---|
| Stripe | api.stripe.com/v1/charges | The path has said v1 since launch. Dated versions travel in a header |
| Razorpay | api.razorpay.com/v1/orders | One major version in the path |
| Google Drive | www.googleapis.com/drive/v3/files | Each Google API has its own major |
| X | api.x.com/2/tweets | A number with no v in front |
| Meta Graph API | graph.facebook.com/v21.0/me | A dotted release name with a fixed lifetime |

GitHub takes another road and sends the version in a request header. The next lesson covers that style.

---

## 9. A Real Story: The Harvest Entries the Server Refused

Madikeri is the hill town at the heart of Kodagu where coffee estates cover the slopes. From December to February pickers strip cherries by hand and are paid by the kilo.

A startup there ran an app for 180 estates. Each evening supervisors weighed every picker's bags and typed the kilos into a phone so wages were ready by Saturday. Founder Dechamma Ponnappa grew up on her family's estate and developer Ullas Achar built the API and the Android app alone.

In December the estates wanted a higher rate for ripe cherries. Ullas made `grade` a required field on POST /pickings and turned `wage` into an object with an amount and currency. He shipped app 3.0 that evening and changed the API in place.

The next morning about 60 percent of supervisors were still on app 2.6 because many estates share one old phone on weak signal. Every entry from app 2.6 got a 422 and the app dropped it. A payroll firm serving 40 estates read the wage as a number and its sheets filled with blank cells.

For three days about 21,000 entries went into paper notebooks and 3,400 pickers got their Saturday wages two days late.

![Before the fix most old app users were blocked and wages came two days late. After it nobody was blocked and v1 fell to 3 percent of calls](../images/uri-versioning/story.png)

*The data was right all along. The contract changed under the clients.*

Ullas rebuilt the release around versions that week.

> 💡 **Step by Step**
> 
> - Within hours he put the old contract back at /v1 and the new one at /v2.
> - The gateway sent unversioned paths to /v1 so every installed copy of app 2.6 worked again.
> - He split the code into thin v1 and v2 controllers over one picking service. Entries from app 2.6 got the estate's usual grade.
> - App 3.1 called /v2 while the payroll firm stayed on /v1 until it was ready.
> - He saved real v1 requests and replies as contract tests that run on every release.
> - Logs now record the version and estate. Dechamma promised v1 until the end of the next harvest.

By the monsoon only 3 percent of calls still reached v1. They came from nine estates with very old phones.

---

## 10. Serve Two Versions From One Service in Node.js

This demo serves v1 and v2 over one service. It also checks which planned change needs a new major version.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const RATE_PAISE = { mixed: 700, ripe: 900 };
const pickings = new Map([["pck_301", { id: "pck_301", workerId: "wkr_77", grade: "mixed", kg: 80, wagePaise: 56000 }]]);
let nextId = 302;
const callsByVersion = { v1: 0, v2: 0 };

const service = {
  find: (id) => pickings.get(id) ?? null,
  record({ workerId, grade, kg }) {
    const picking = { id: `pck_${nextId++}`, workerId, grade, kg, wagePaise: kg * RATE_PAISE[grade] };
    pickings.set(picking.id, picking);
    return picking;
  },
};

const problem = (status, title, detail) => [status, { status, title, detail }];

const v1 = {
  toJson: (p) => ({ id: p.id, workerId: p.workerId, kg: p.kg, wage: p.wagePaise / 100 }),
  "GET /pickings/:id": (id) => {
    const p = service.find(id);
    return p ? [200, v1.toJson(p)] : problem(404, "Picking not found", `No picking ${id}.`);
  },
  "POST /pickings": (_, body) => [201, v1.toJson(service.record({ workerId: body.workerId, grade: "mixed", kg: body.kg }))],
};

const v2 = {
  toJson: (p) => ({ id: p.id, workerId: p.workerId, grade: p.grade, kg: p.kg, wage: { amount: p.wagePaise / 100, currency: "INR" } }),
  "GET /pickings/:id": (id) => {
    const p = service.find(id);
    return p ? [200, v2.toJson(p)] : problem(404, "Picking not found", `No picking ${id}.`);
  },
  "POST /pickings": (_, body) => {
    if (!(body.grade in RATE_PAISE)) return problem(422, "grade is required", "Send ripe or mixed.");
    return [201, v2.toJson(service.record(body))];
  },
};

const versions = { v1, v2 };

const route = (method, url, body) => {
  const match = url.match(/^\/(v[^/]+)(\/.*)$/);
  if (!match) return problem(404, "Missing API version", "Start the path with a version such as /v2.");
  const [, version, rest] = match;
  if (!/^v\d+$/.test(version)) return problem(404, "Paths carry the major version only", "Use /v2 and read minor changes in the changelog.");
  const controller = versions[version];
  if (!controller) return problem(404, `Unknown API version ${version}`, `Supported versions are ${Object.keys(versions).join(" and ")}.`);
  callsByVersion[version]++;
  const [, resource, id] = rest.split("/");
  const handler = controller[`${method} /${resource}${id ? "/:id" : ""}`];
  return handler ? handler(id, body) : problem(404, "No such endpoint", `Nothing lives at ${rest}.`);
};

const server = http.createServer(async (req, res) => {
  let raw = "";
  for await (const chunk of req) raw += chunk;
  const [status, payload] = route(req.method, req.url, raw ? JSON.parse(raw) : {});
  res.writeHead(status, { "Content-Type": "application/json" });
  res.end(JSON.stringify(payload));
});
await new Promise((r) => server.listen(0, r));
const base = `http://localhost:${server.address().port}`;

const call = async (method, path, body) => {
  const res = await fetch(base + path, { method, headers: { "Content-Type": "application/json" }, body: body && JSON.stringify(body) });
  const json = await res.json();
  console.log(`${method.padEnd(4)} ${path.padEnd(23)} ${res.status} ${JSON.stringify(json)}`);
  return json;
};

console.log("Same picking through both versions");
const oldShape = await call("GET", "/v1/pickings/pck_301");
const newShape = await call("GET", "/v2/pickings/pck_301");

console.log("\nOld app 2.6 sends only workerId and kg");
await call("POST", "/v1/pickings", { workerId: "wkr_81", kg: 64 });
await call("POST", "/v2/pickings", { workerId: "wkr_81", kg: 64 });

console.log("\nNew app 3.0 sends the grade");
await call("POST", "/v2/pickings", { workerId: "wkr_81", grade: "ripe", kg: 50 });
await call("GET", "/v1/pickings/pck_303");

console.log("\nPaths the router turns away");
await call("GET", "/v3/pickings/pck_301");
await call("GET", "/v2.1/pickings/pck_301");
await call("GET", "/pickings/pck_301");

console.log("\nWhat the old app screen shows");
const oldScreen = (p) => `wage ₹${p.wage} for ${p.kg} kg is ₹${p.wage / p.kg} a kg`;
console.log(`v1 reply          ${oldScreen(oldShape)}`);
console.log(`v2 shape in place ${oldScreen(newShape)}`);

const contracts = {
  v1: { request: { workerId: "required", kg: "required" }, response: { id: "string", workerId: "string", kg: "number", wage: "number" } },
  "v1 with extras": { request: { workerId: "required", kg: "required", note: "optional" }, response: { id: "string", workerId: "string", kg: "number", wage: "number", ratePerKg: "number" } },
  v2: { request: { workerId: "required", kg: "required", grade: "required" }, response: { id: "string", workerId: "string", grade: "string", kg: "number", wage: "object" } },
};

const check = (from, to) => {
  const a = contracts[from];
  const b = contracts[to];
  const lines = [];
  for (const [field, rule] of Object.entries(b.request)) {
    if (rule === "required" && a.request[field] !== "required") lines.push(["BREAKING", `request field ${field} is now required`]);
    if (rule === "optional" && !a.request[field]) lines.push(["SAFE", `request field ${field} is optional`]);
  }
  for (const [field, type] of Object.entries(a.response)) {
    if (!(field in b.response)) lines.push(["BREAKING", `response field ${field} was removed`]);
    else if (b.response[field] !== type) lines.push(["BREAKING", `response field ${field} changed from ${type} to ${b.response[field]}`]);
  }
  for (const field of Object.keys(b.response)) if (!(field in a.response)) lines.push(["SAFE", `response field ${field} was added`]);
  console.log(`\nChange check from ${from} to ${to}`);
  for (const [kind, text] of lines) console.log(`  ${kind.padEnd(9)} ${text}`);
  const breaking = lines.some(([kind]) => kind === "BREAKING");
  console.log(`  ${"VERDICT".padEnd(9)} ${breaking ? "needs a new major version" : "ships inside v1"}`);
};
check("v1", "v1 with extras");
check("v1", "v2");

console.log(`\nCalls by version: v1 ${callsByVersion.v1} and v2 ${callsByVersion.v2}`);
server.closeAllConnections();
server.close();
```

Save the file as uri_versioning.mjs and run `node uri_versioning.mjs` in a terminal.

```plaintext
Same picking through both versions
GET  /v1/pickings/pck_301    200 {"id":"pck_301","workerId":"wkr_77","kg":80,"wage":560}
GET  /v2/pickings/pck_301    200 {"id":"pck_301","workerId":"wkr_77","grade":"mixed","kg":80,"wage":{"amount":560,"currency":"INR"}}

Old app 2.6 sends only workerId and kg
POST /v1/pickings            201 {"id":"pck_302","workerId":"wkr_81","kg":64,"wage":448}
POST /v2/pickings            422 {"status":422,"title":"grade is required","detail":"Send ripe or mixed."}

New app 3.0 sends the grade
POST /v2/pickings            201 {"id":"pck_303","workerId":"wkr_81","grade":"ripe","kg":50,"wage":{"amount":450,"currency":"INR"}}
GET  /v1/pickings/pck_303    200 {"id":"pck_303","workerId":"wkr_81","kg":50,"wage":450}

Paths the router turns away
GET  /v3/pickings/pck_301    404 {"status":404,"title":"Unknown API version v3","detail":"Supported versions are v1 and v2."}
GET  /v2.1/pickings/pck_301  404 {"status":404,"title":"Paths carry the major version only","detail":"Use /v2 and read minor changes in the changelog."}
GET  /pickings/pck_301       404 {"status":404,"title":"Missing API version","detail":"Start the path with a version such as /v2."}

What the old app screen shows
v1 reply          wage ₹560 for 80 kg is ₹7 a kg
v2 shape in place wage ₹[object Object] for 80 kg is ₹NaN a kg

Change check from v1 to v1 with extras
  SAFE      request field note is optional
  SAFE      response field ratePerKg was added
  VERDICT   ships inside v1

Change check from v1 to v2
  BREAKING  request field grade is now required
  BREAKING  response field wage changed from number to object
  SAFE      response field grade was added
  VERDICT   needs a new major version

Calls by version: v1 3 and v2 3
```

Here is what each part of the code does.

1. **service.** Holds the wage rule and data and knows nothing about versions.
2. **v1 and v2.** Thin controllers that shape a picking per version. The v1 POST fills in mixed for old clients.
3. **route.** Reads the version from the first segment and sends a clear 404 for a missing or dotted or unknown one.
4. **callsByVersion.** Counts calls per version so you know when v1 can retire.
5. **check.** Compares two contracts and marks each change as safe or breaking.

Look at pck_303. It went in through v2 and came back through v1 with a plain number wage because one service sits behind both. The screen lines show an in place change hitting an old app as `[object Object]` and NaN. The checker lets the extras ship inside v1 but sends the required grade to v2.

Try these changes yourself.

1. Add a v3 controller that splits the wage into base pay and a bonus over the same service.
2. Mark grade as optional in the v2 contract and see which line of the check disappears.
3. Send unversioned paths to v1 in the router the way the gateway did in the story.

---

## 11. Common Mistakes

These mistakes turn a simple version number into broken clients or a heavy codebase.

- Changing a live contract in place and calling it a small fix.
- Bumping the major number for an additive change.
- Putting minor numbers like /v2.3 in the path.
- Copying the whole codebase into a v2 folder.
- Sending unversioned paths to the latest version so every bump breaks those callers.
- Keeping old versions forever with no usage numbers and no end date.

---

## 12. Interview Questions

Interviewers ask these to see whether you can change an API without hurting its clients.

| Question | Short Answer |
|---|---|
| Why do APIs need versions? | Clients you do not control depend on the contract. Breaking changes go into a new version so they keep working. |
| What counts as a breaking change? | Removing or renaming a field or changing its type or unit. Also a newly required request field. |
| Is adding a response field breaking? | No when clients are tolerant readers that ignore unknown fields. |
| Why put only the major version in the URL? | Minor releases are additive so clients should not change URLs for them. |
| How do you serve v1 and v2 from one codebase? | Thin controllers per version over one shared service layer. |
| What are the pros and cons of URI versioning? | Visible and easy to test and cache and route. But URLs change and the whole API moves at once. |
| How long should an old version live? | Until the promised date passes and usage is near zero. Often 12 to 24 months. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- A version is a frozen contract that unseen clients depend on.
- Removed fields and changed types break clients while additions ship in place.
- Only the major number goes in the path such as /v1/orders.
- Thin controllers per version sit over one shared service layer.
- Old versions cost tests and fixes and support so track usage and set an end date.
- It is visible and easy to route but every URL changes on a major bump.

The next lesson **Header Versioning** keeps every URL the same and moves the version into a request header.
