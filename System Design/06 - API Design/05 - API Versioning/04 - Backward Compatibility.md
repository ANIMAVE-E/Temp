# Backward Compatibility

*API Design › API Versioning*

Source: https://algorithmxlr8.io/api-design/backward-compatibility

An API with clients is a promise to people you will never meet. A phone in a village may run your app from two years ago. A partner may have coded against your docs once and never looked again. **Backward compatibility** means an old client keeps working against the new server without changing a line.

![Additions such as optional fields and endpoints and open list values are safe. Removals and renames and new types or defaults or meanings break old clients](../images/backward-compatibility/overview.png)

*Additions are usually safe. Changes to what exists usually are not.*

This lesson lists safe and breaking changes and covers the tolerant reader and Postel's law. You will rename a field with expand and contract and meet forward compatibility and Hyrum's law. A story from a temple cab service in Kumbakonam shows how one new status value stranded 34 families.

---

## 1. Understanding the Words

These terms come up whenever a team changes a live API.

- **Breaking change:** A change that makes a working client fail or misbehave with no change on its side.
- **Forward compatible:** An old server that copes with requests from newer clients.
- **Tolerant reader:** A client that reads only the fields it needs and ignores the rest.
- **Open enum:** A list of values that the docs say may grow.
- **Expand and contract:** Adding the new shape beside the old one and removing the old one after every client moves.
- **Contract test:** A check that the server still gives each client what it relies on.

> 💡 **Think of It Like This**
> 
> Think about a house when the corporation renumbers the street and door 7 becomes door 23. The old number sits on the gas booking and the bank passbook.
> 
> A new landmark line hurts nobody because a postman who does not need it skips it. Painting 23 over 7 sends letters astray. Giving 7 to the house next door is worse. So families paint New 23 and Old 7 side by side until no letter carries the old number.
> 
> The cylinder man finds the house by its blue gate though the address never mentions it. Paint it green and he walks past.
> 
> **The address is the contract. The landmark is a new optional field and the postman who skips it is a tolerant reader. Painting over the number is a breaking rename and reusing it changes its meaning. Both numbers on the gate is expand and contract. The blue gate is Hyrum's law.**

---

## 2. What Backward Compatibility Promises

The promise is simple to say and hard to keep.

A client built against yesterday's contract sends the same requests today and gets replies it can still use. It neither crashes nor quietly does the wrong thing.

You control the server but not its clients. Mobile users skip updates for months. Versions exist for the rare change that cannot keep this promise and every other release must keep it.

---

## 3. Changes That Are Safe

Safe changes add something and leave every old behaviour exactly as it was.

| Change | Example | Safe When |
|---|---|---|
| New endpoint | GET /temples | Always |
| New optional input | language in POST /trips | Leaving it out acts like before |
| New query parameter | ?seats=7 on GET /cabs | Its default gives the old result |
| New response field | driverPhone in a trip | Clients ignore unknown fields |
| New enum value | weather_hold | The docs said the list can grow |
| Looser validation | note limit 300 raised to 500 | Old requests stay valid |

Stripe publishes a similar list. It warns that responses may gain fields and that ids and error messages may change length. It also says new webhook event types will arrive. Telling clients early is what makes those changes safe.

---

## 4. Changes That Break Clients

A breaking change alters something a client already uses. Some fail loudly and some fail in silence.

| Change | Example | What Fails |
|---|---|---|
| Remove or rename a field or endpoint | pax becomes guests | Old code reads undefined or gets 404 |
| Change a type | fare 3200 becomes "3200" | Adding 100 gives 3200100 |
| Change a format | startsAt loses its time | Parsers reject it or read midnight |
| Make an optional input required | pickup must be sent | Old requests get 422 |
| Tighten validation | note limit cut to 200 | Yesterday's valid request fails |
| Change a default | pageSize 20 becomes 10 | Screens show half the cabs |
| Change a status or error code | 201 becomes 200 | Success and retry checks misfire |
| Change paging or sort order | Cabs by rating not fare | The first cab is not the cheapest |
| Change what a field means | fare now in paise | Nothing crashes and every number is wrong |
| Add a value to a closed enum | status gains on_request | Branching code takes the wrong path |

The meaning change is the worst row. It passes every type check and corrupts data for weeks.

> **Golden Rule**
> 
> Never change what a published field means. Add a field with a new name and leave the old one alone.

---

## 5. Enums Are Open or Closed

A new enum value looks additive but it lands inside code that branches on the old values.

A strict parser throws on a value it has never seen and an if else chain drops it into its last branch. Decide for each list whether it may grow and say so before the first client ships.

```plaintext
status:
  type: string
  enum: [pending, confirmed, cancelled]
  description: Closed. A new value needs a new API version.
ownerConfirmation:
  type: string
  x-extensible-enum: [not_needed, waiting, accepted, declined]
  description: Open. Treat any value you do not know as waiting.
```

The `x-extensible-enum` key comes from the Zalando API guidelines. Clients should map a value they have not seen to the safest known meaning.

---

## 6. The Tolerant Reader and Postel's Law

Half of compatibility lives in the client.

Martin Fowler named the **tolerant reader**. It takes only the fields it needs and skips extras. It treats a strange status as the safest one and never depends on key order.

```js
const KNOWN = ["pending", "confirmed", "cancelled"];

const readTrip = (json) => ({
  id: json.id,
  fare: json.fare,
  status: KNOWN.includes(json.status) ? json.status : "pending",
});
```

Jon Postel put a related rule in the TCP spec in 1980. Be conservative in what you send and liberal in what you accept. It has limits. A server that accepts sloppy input turns every quirk into contract. One that silently drops an unknown request field lets a newer client think it was applied. RFC 9413 argues that too much tolerance makes bugs permanent.

- **Tolerant When Reading**: Skip extra fields and never rely on key order. Treat a status you cannot place as the safest option.
- **Strict When It Matters**: Reject malformed input with a clear 400. Never guess a unit or an amount of money.

---

## 7. Expand and Contract

A rename is a removal plus an addition. Expand and contract splits it so no client ever sees the removal.

![Expand accepts and returns both names. Migrate moves clients while logs count pax. Contract keeps only guests](../images/backward-compatibility/expand.png)

*The old field leaves only when the logs say nobody uses it.*

1. **Expand.** Accept pax or guests and return both. Two different values in one request get a 400.
2. **Migrate.** Clients move to guests while the server counts calls that still send pax.
3. **Contract.** Drop pax when that count is zero. Public APIs often wait for the next major version.

```js
app.post("/trips", async (req, res) => {
  const { pax, guests } = req.body;
  if (pax !== undefined && guests !== undefined && pax !== guests) {
    return res.status(400).json({ title: "pax and guests disagree" });
  }
  if (pax !== undefined) metrics.increment("trips.input.pax", { app: req.get("X-App-Version") });
  const count = guests ?? pax;
  const trip = await trips.create({ ...req.body, guests: count });
  res.status(201).json({ ...toJson(trip), pax: count, guests: count });
});
```

Danilo Sato calls this parallel change and the same steps rename a database column. The next two lessons cover announcing the last step and moving clients across.

---

## 8. Forward Compatibility

Forward compatibility is the mirror image. An old server must cope with a newer client.

![Backward means an old client on a new server after any deploy. Forward means a new client on an old server during rolling deploys and rollbacks](../images/backward-compatibility/directions.png)

*Both directions happen in a normal week.*

During a rolling deploy half the servers still run old code. A rollback brings old code back while new apps keep calling.

- Ship the server change before the client change.
- Let old servers skip unknown optional fields instead of failing the request.
- Make new clients check that the reply echoes what they sent.
- Never write data the previous release cannot read.

---

## 9. Catching Breaking Changes Before Release

A code diff in review does not look like a contract diff. Tools compare the contract itself.

![oasdiff compares the edited openapi.yaml with main and fails on any breaking change. Consumer contract tests then replay real calls before a merge](../images/backward-compatibility/ci.png)

*Two checks guard every pull request.*

```bash
git show main:openapi.yaml > base.yaml
oasdiff breaking base.yaml openapi.yaml --fail-on ERR
```

oasdiff lists removed fields and new required inputs and narrowed types. Buf runs `buf breaking` for Protocol Buffers and GraphQL Inspector checks GraphQL schemas.

No spec shows a new meaning or a new sort order. **Consumer driven contract tests** cover part of that gap. With Pact each client team records the requests it sends and the fields it reads. The provider build replays them and stops when an expectation no longer holds.

---

## 10. Hyrum's Law

Hyrum Wright at Google named something every API owner learns the hard way.

With enough users it does not matter what your docs promise. Every behaviour a client can observe will be depended on by somebody.

| What You Never Promised | Who Depended on It |
|---|---|
| Cabs came sorted by fare | An agent booked the first cab as the cheapest |
| Ids were 12 characters | A partner column of exactly 12 |
| The error said Cab not found | A script matched the text |
| An optional field was always there | An app never checked for it |

Shrink it instead. Say what is not promised and give stable error codes so nobody parses messages. Go randomises map order on purpose. Treat a hidden behaviour change as breaking.

---

## 11. A Real Story: The Status That Sent 118 Vouchers

Kumbakonam in Thanjavur district is the base for the Navagraha temple circuit. Families hire a cab for a day or two to visit nine temples around the town.

A startup there booked those cabs through 140 owners and about 60 travel agents booked through its API. Founder Gayathri Ramanathan had run temple tours for years and developer Arvind Kathiresan built the API alone.

A trip was pending or confirmed or cancelled. In late December some owners wanted to accept each trip by phone first. Arvind added a fourth status called on_request and shipped it inside v1 with no notice.

The largest agent was a Chennai firm whose code refunded cancelled trips and waited on pending ones. Every other value meant send the voucher. Two smaller agents used strict parsers and their screens crashed.

Over the Pongal long weekend 118 trips sat on request and the firm mailed a voucher for each. Owners turned down 34 because their cabs were out. Those families got off the morning train with a voucher and no cab.

![The agent code checks only cancelled and pending so on_request sends a voucher. That meant 118 early vouchers and 34 families with no cab](../images/backward-compatibility/story.png)

*One new value fell into the last branch of someone else's code.*

Gayathri found cabs for 21 families by noon and refunded the rest. Then Arvind changed how releases worked.

> 💡 **Step by Step**
> 
> - Within an hour those trips showed pending again which was the truth.
> - The owner step moved to a new field `ownerConfirmation` documented as an open list.
> - Every enum in the OpenAPI file was marked open or closed.
> - oasdiff ran on every pull request beside a script that failed when a closed list grew.
> - The five biggest agents shared Pact contracts that every build replayed.
> - New values reached the partner sandbox 30 days before production.

![Before the fix there were 118 early vouchers and 34 stranded families and two crashed screens. After it none of that happened and CI stopped 7 breaking changes in three months](../images/backward-compatibility/results.png)

*The bookings were right. The contract around them had moved.*

Before the next monsoon the team added weather_hold to ownerConfirmation and every agent simply waited.

---

## 12. Check Compatibility in Node.js

This demo diffs three releases of a contract and runs two replies through three client readers. Then it renames pax to guests with expand and contract over real HTTP.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const base = {
  "POST /trips": {
    request: {
      cabId: { type: "string", required: true },
      pax: { type: "integer", required: true, max: 7 },
      pickup: { type: "string", default: "railway station" },
      note: { type: "string", maxLength: 300 },
    },
    response: {
      status: 201,
      fields: {
        id: { type: "string" },
        status: { type: "string", enum: ["pending", "confirmed", "cancelled"] },
        fare: { type: "integer" },
        pax: { type: "integer" },
        startsAt: { type: "string", format: "date-time" },
      },
    },
  },
  "GET /cabs": {
    request: { pageSize: { type: "integer", default: 20 } },
    response: { status: 200, order: "fare low to high", fields: { id: { type: "string" }, fare: { type: "integer" } } },
  },
};

const edit = (fn) => {
  const copy = structuredClone(base);
  fn(copy, copy["POST /trips"]);
  return copy;
};

const temples = { request: {}, response: { status: 200, fields: { id: { type: "string" }, name: { type: "string" } } } };

const inPlace = edit((c, t) => {
  t.request.pickup.required = true;
  t.request.note.maxLength = 200;
  t.request.language = { type: "string" };
  t.response.status = 200;
  t.response.fields.status.enum.push("on_request");
  t.response.fields.startsAt.format = "date";
  t.response.fields.guests = t.response.fields.pax;
  delete t.response.fields.pax;
  c["GET /cabs"].request.pageSize.default = 10;
  c["GET /cabs"].response.order = "rating high to low";
  c["GET /temples"] = temples;
});

const additive = edit((c, t) => {
  t.request.pax.required = false;
  t.request.guests = { type: "integer", max: 7 };
  t.request.language = { type: "string" };
  t.response.fields.guests = { type: "integer" };
  t.response.fields.ownerConfirmation = { type: "string", enum: ["not_needed", "waiting", "accepted", "declined"], open: true };
  c["GET /temples"] = temples;
});

const later = structuredClone(additive);
later["POST /trips"].response.fields.ownerConfirmation.enum.push("weather_hold");

const diff = (a, b) => {
  const out = [];
  const add = (safe, where, text) => out.push([safe, where, text]);
  for (const ep of Object.keys(a)) if (!b[ep]) add(false, ep, "endpoint removed");
  for (const [ep, next] of Object.entries(b)) {
    const old = a[ep];
    if (!old) {
      add(true, ep, "new endpoint");
      continue;
    }
    if (old.response.status !== next.response.status) add(false, ep, `success status ${old.response.status} became ${next.response.status}`);
    if (old.response.order !== next.response.order) add(false, ep, `order ${old.response.order} became ${next.response.order}`);
    for (const [name, f] of Object.entries(old.request)) {
      const g = next.request[name];
      const where = `${ep} input ${name}`;
      if (!g) add(false, where, "removed while old clients still send it");
      else {
        if (g.type !== f.type) add(false, where, `type ${f.type} became ${g.type}`);
        if (g.required && !f.required) add(false, where, "optional input is now required");
        if (f.required && !g.required) add(true, where, "required input is now optional");
        for (const k of ["max", "maxLength"]) if ((g[k] ?? Infinity) < (f[k] ?? Infinity)) add(false, where, `${k} ${f[k]} lowered to ${g[k]}`);
        if (g.default !== f.default) add(false, where, `default ${f.default} became ${g.default}`);
      }
    }
    for (const [name, g] of Object.entries(next.request)) if (!old.request[name]) add(!g.required, `${ep} input ${name}`, g.required ? "new required input" : "new optional input");
    for (const [name, f] of Object.entries(old.response.fields)) {
      const g = next.response.fields[name];
      const where = `${ep} reply ${name}`;
      if (!g) add(false, where, "removed from the reply");
      else {
        if (g.type !== f.type) add(false, where, `type ${f.type} became ${g.type}`);
        if (g.format !== f.format) add(false, where, `format ${f.format} became ${g.format}`);
        for (const v of g.enum ?? []) if (!f.enum.includes(v)) add(Boolean(f.open), where, f.open ? `new value ${v} in an open list` : `new value ${v} that clients never expected`);
      }
    }
    for (const name of Object.keys(next.response.fields)) if (!old.response.fields[name]) add(true, `${ep} reply ${name}`, "new field in the reply");
  }
  return out;
};

const ci = (title, a, b) => {
  console.log(title);
  const lines = diff(a, b);
  for (const [safe, where, text] of lines) console.log(`  ${(safe ? "SAFE" : "BREAKING").padEnd(9)} ${where.padEnd(36)} ${text}`);
  const breaking = lines.filter(([safe]) => !safe).length;
  console.log(`  ${"CI".padEnd(9)} ${breaking ? `fail with ${breaking} breaking changes` : "pass"}\n`);
};

ci("In place December release", base, inPlace);
ci("Additive December release", base, additive);
ci("Next season adds a value to an open list", additive, later);

const trips = new Map([
  ["trp_501", { id: "trp_501", status: "confirmed", fare: 3200, pax: 4, driverPhone: "+91 90000 11111" }],
  ["trp_502", { id: "trp_502", status: "on_request", fare: 2900, pax: 2 }],
]);
let phase = "before";
let nextId = 601;
const paxUse = { sent: 0, total: 0 };

const createTrip = (body) => {
  const hasPax = body.pax !== undefined;
  const hasGuests = body.guests !== undefined;
  if (phase === "before" && !hasPax) return [422, { title: "pax is required" }];
  if (phase === "contract" && !hasGuests) return [422, { title: "guests is required" }];
  if (phase === "expand") {
    if (!hasPax && !hasGuests) return [422, { title: "send guests or pax" }];
    if (hasPax && hasGuests && body.pax !== body.guests) return [400, { title: "pax and guests disagree" }];
    paxUse.total++;
    if (hasPax) paxUse.sent++;
  }
  const count = phase === "before" ? body.pax : body.guests ?? body.pax;
  const trip = { id: `trp_${nextId++}`, status: "pending", fare: 800 * count };
  if (phase !== "contract") trip.pax = count;
  if (phase !== "before") trip.guests = count;
  return [201, trip];
};

const server = http.createServer(async (req, res) => {
  let raw = "";
  for await (const chunk of req) raw += chunk;
  const id = req.url.split("/")[2];
  const [status, payload] = req.method === "POST" ? createTrip(JSON.parse(raw)) : trips.has(id) ? [200, trips.get(id)] : [404, { title: "No such trip" }];
  res.writeHead(status, { "Content-Type": "application/json" });
  res.end(JSON.stringify(payload));
});
await new Promise((r) => server.listen(0, r));
const url = `http://localhost:${server.address().port}`;

const KNOWN = ["pending", "confirmed", "cancelled"];
const ACTION = { pending: "wait for the owner", confirmed: "send the voucher", cancelled: "refund the guest" };

const readers = {
  strict(trip) {
    const extra = Object.keys(trip).find((k) => !["id", "status", "fare", "pax"].includes(k));
    if (extra) throw new Error(`unknown field ${extra}`);
    if (!KNOWN.includes(trip.status)) throw new Error(`unknown status ${trip.status}`);
    return ACTION[trip.status];
  },
  "if else": (trip) => (trip.status === "cancelled" ? ACTION.cancelled : trip.status === "pending" ? ACTION.pending : ACTION.confirmed),
  tolerant: (trip) => ACTION[KNOWN.includes(trip.status) ? trip.status : "pending"],
};

for (const id of ["trp_501", "trp_502"]) {
  const trip = await (await fetch(`${url}/trips/${id}`)).json();
  console.log(`Agent systems read ${JSON.stringify(trip)}`);
  for (const [name, read] of Object.entries(readers)) {
    let result;
    try {
      result = read(trip);
    } catch (err) {
      result = `crash with ${err.message}`;
    }
    console.log(`  ${`${name} reader`.padEnd(16)} ${result}`);
  }
  console.log("");
}

const oldApp = { name: "old app 2.3", send: (n) => ({ pax: n }), read: (t) => t.pax };
const newApp = { name: "new app 3.0", send: (n) => ({ guests: n }), read: (t) => t.guests };
const mixed = { name: "buggy build", send: () => ({ pax: 4, guests: 5 }), read: (t) => t.guests };

const book = async (app, n, quiet) => {
  const res = await fetch(`${url}/trips`, { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ cabId: "cab_14", ...app.send(n) }) });
  const body = await res.json();
  if (quiet) return;
  const shown = res.status === 201 ? `${JSON.stringify(body)} screen shows ${app.read(body)} guests` : body.title;
  console.log(`  ${app.name.padEnd(12)} ${JSON.stringify(app.send(n)).padEnd(20)} ${res.status} ${shown}`);
};

const week = async (label, oldCalls, newCalls) => {
  paxUse.sent = 0;
  paxUse.total = 0;
  for (let i = 0; i < oldCalls; i++) await book(oldApp, 3, true);
  for (let i = 0; i < newCalls; i++) await book(newApp, 3, true);
  const verdict = paxUse.sent ? "so keep pax" : "so pax can go";
  console.log(`  ${label.padEnd(12)} pax sent in ${paxUse.sent} of ${paxUse.total} bookings ${verdict}`);
};

console.log("Rename pax to guests with expand and contract");
console.log("Phase before");
await book(oldApp, 4);
await book(newApp, 5);
phase = "expand";
console.log("Phase expand");
await book(oldApp, 4);
await book(newApp, 5);
await book(mixed, 0);
await week("week 1", 3, 6);
await week("week 6", 0, 9);
phase = "contract";
console.log("Phase contract");
await book(newApp, 5);
await book(oldApp, 4);

server.closeAllConnections();
server.close();
```

Save the file as backward_compat.mjs and run `node backward_compat.mjs` in a terminal.

```plaintext
In place December release
  BREAKING  POST /trips                          success status 201 became 200
  BREAKING  POST /trips input pickup             optional input is now required
  BREAKING  POST /trips input note               maxLength 300 lowered to 200
  SAFE      POST /trips input language           new optional input
  BREAKING  POST /trips reply status             new value on_request that clients never expected
  BREAKING  POST /trips reply pax                removed from the reply
  BREAKING  POST /trips reply startsAt           format date-time became date
  SAFE      POST /trips reply guests             new field in the reply
  BREAKING  GET /cabs                            order fare low to high became rating high to low
  BREAKING  GET /cabs input pageSize             default 20 became 10
  SAFE      GET /temples                         new endpoint
  CI        fail with 8 breaking changes

Additive December release
  SAFE      POST /trips input pax                required input is now optional
  SAFE      POST /trips input guests             new optional input
  SAFE      POST /trips input language           new optional input
  SAFE      POST /trips reply guests             new field in the reply
  SAFE      POST /trips reply ownerConfirmation  new field in the reply
  SAFE      GET /temples                         new endpoint
  CI        pass

Next season adds a value to an open list
  SAFE      POST /trips reply ownerConfirmation  new value weather_hold in an open list
  CI        pass

Agent systems read {"id":"trp_501","status":"confirmed","fare":3200,"pax":4,"driverPhone":"+91 90000 11111"}
  strict reader    crash with unknown field driverPhone
  if else reader   send the voucher
  tolerant reader  send the voucher

Agent systems read {"id":"trp_502","status":"on_request","fare":2900,"pax":2}
  strict reader    crash with unknown status on_request
  if else reader   send the voucher
  tolerant reader  wait for the owner

Rename pax to guests with expand and contract
Phase before
  old app 2.3  {"pax":4}            201 {"id":"trp_601","status":"pending","fare":3200,"pax":4} screen shows 4 guests
  new app 3.0  {"guests":5}         422 pax is required
Phase expand
  old app 2.3  {"pax":4}            201 {"id":"trp_602","status":"pending","fare":3200,"pax":4,"guests":4} screen shows 4 guests
  new app 3.0  {"guests":5}         201 {"id":"trp_603","status":"pending","fare":4000,"pax":5,"guests":5} screen shows 5 guests
  buggy build  {"pax":4,"guests":5} 400 pax and guests disagree
  week 1       pax sent in 3 of 9 bookings so keep pax
  week 6       pax sent in 0 of 9 bookings so pax can go
Phase contract
  new app 3.0  {"guests":5}         201 {"id":"trp_622","status":"pending","fare":4000,"guests":5} screen shows 5 guests
  old app 2.3  {"pax":4}            422 guests is required
```

Here is what each part of the code does.

1. **base and edit.** The live contract and a helper that applies one release of changes to a copy.
2. **diff.** Inputs break when they get stricter and replies break when they lose or change something.
3. **ci.** Prints a verdict per change and fails on any breaking one.
4. **readers.** Strict and if else and tolerant readers handle the same two trips.
5. **createTrip.** The server side of each phase with a count of bookings that still send pax.

Notice that the in place release fails with eight breaks while the additive one ships the same features and passes. The if else reader sends a voucher just like the story. The old app fails only in contract which is why contract waits for zero.

Try these changes yourself.

1. Mark the status list as open and rerun the in place release.
2. Raise the note limit to 500 and check the verdict.
3. Let the strict reader skip unknown fields.

---

## 13. Common Mistakes

These mistakes turn a small release into broken clients.

- Adding values to a closed enum because additions feel safe.
- Renaming a field in one release instead of using expand and contract.
- Changing a default or sort order because the docs never mentioned it.
- Reusing an old field name for a new meaning.
- Writing clients that fail on unknown fields.
- Running the contract step before the logs show zero use.

---

## 14. Interview Questions

Interviewers use these to check that you can evolve an API without hurting its clients.

| Question | Short Answer |
|---|---|
| What does backward compatible mean? | An old client keeps working against the new server unchanged. |
| Which changes are usually safe? | New endpoints and optional inputs and response fields. New enum values only in open lists. |
| Which breaking changes are easy to miss? | A new default or sort order or status code. Tighter validation. A new meaning. |
| How do you rename a field safely? | Expand and contract. Return both and remove the old one at zero use. |
| What is a tolerant reader? | A client that reads only what it needs and ignores unknown fields and values. |
| What are the limits of Postel's law? | Sloppy input becomes contract and ignored inputs hide requests that were not applied. |
| How do you catch breaking changes automatically? | An OpenAPI diff such as oasdiff in CI plus contract tests such as Pact. |
| What is Hyrum's law? | With enough users every observable behaviour becomes a dependency. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- Old clients keep working with no change.
- Additions are safe when clients ignore what they do not recognise.
- Removals and renames and new types or defaults or meanings break clients.
- New enum values are safe only in open lists.
- Rename with expand and contract.
- Diff the spec in CI because every visible behaviour is a contract.

The next lesson **API Deprecation** shows how to announce that an old field or version is going away and give clients time to move.
