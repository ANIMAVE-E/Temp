# Stateless APIs

*API Design › REST API Design*

Source: https://algorithmxlr8.io/api-design/stateless-apis

Your API runs on one server and everything works. Then traffic grows and you add a second server and a third. Suddenly users get logged out and forms forget what was typed and uploads go missing. Nearly always some server kept something in its own memory that the next request needed. A **stateless API** avoids this by design. Every request carries who is calling and what it is about. So any server can answer any request.

![The trekker app sends a token and a booking id and the step data. A load balancer picks server A or B or C and all three share one database and file store](../images/stateless-apis/overview.png)

*Servers hold nothing so any of them can answer.*

This lesson covers what stateless means in practice and the two kinds of state. You will see why it makes scaling and failover simple and which habits break it. Then come the ways to carry state and what that costs. A story from a trek company in Uttarkashi shows an autoscaler removing servers in the middle of a booking rush.

---

## 1. Understanding the Words

These terms come up whenever a team scales an API.

- **Stateless API:** Each request holds everything needed to answer it. Nothing about the client is remembered between requests.
- **Application state:** Where a client is in its journey such as the current step or page.
- **Resource state:** Records the server is responsible for such as bookings and places left in a batch.
- **Horizontal scaling:** Handling more traffic with more servers instead of a bigger one.
- **Failover:** Moving traffic to healthy servers when one dies.
- **Autoscaling:** Adding servers when load rises and removing them when it falls.
- **Draft resource:** A half finished thing such as a booking saved on the server under its own URL.

> 💡 **Think of It Like This**
> 
> Think about a metro smart card in any big Indian city. You tap it at the entry gate and the gate writes your entry station onto the card.
> 
> Later you tap out on another line. That gate has never seen you and asks the entry gate nothing. It checks that the card is genuine and reads the entry station and charges the fare. If one gate is broken you use the next. On a festival evening the metro simply opens more gates. Your top ups and trips are also recorded in a central system.
> 
> **The card is a request that carries its own context. The entry station on it is application state held by the client. The genuine card check is the token check. Any gate is any server and the central record is resource state. More gates on a busy evening is horizontal scaling.**

---

## 2. What Stateless Means in Practice

Stateless does not mean the server stores nothing. It means no memory of the conversation survives between two requests.

Compare two ways to send step 2 of a trek booking.

```plaintext
POST /book/step2 HTTP/1.1
Cookie: wizard=W1
Content-Type: application/json

{"age":29}
```

This works only on the server that handled step 1 because the chosen batch sits in its memory under W1.

```plaintext
PATCH /bookings/BK-1 HTTP/1.1
Authorization: Bearer eyJzdWIiOiJUUi01MDEifQ.q1Vh...
Content-Type: application/json

{"age":29}
```

This works on every server. The token names the caller and the URL names the booking. The booking itself sits in a shared database.

- **Stateful conversation**: Step 2 works only where step 1 ran. A restart wipes the memory.
- **Stateless request**: Any server can handle it. A restart loses nothing because nothing lived in the process.

The word is used in two ways. Strict REST allows no server session at all. In daily backend talk a stateless service keeps nothing in its own process but may read a session from a shared store like Redis. Interviewers like it when you know both.

---

## 3. Application State and Resource State

REST thinking splits state into two kinds. Each kind has its own home.

![Application state is the step and page the trekker is on. The app holds it and may lose it. Resource state is bookings and places and certificates kept in the shared database](../images/stateless-apis/two-kinds.png)

*The client owns the journey and the server owns the records.*

| Piece of State | Kind | Where It Lives |
|---|---|---|
| Current step of the booking | Application | The app screen |
| Filters and page number | Application | The query string |
| Who is calling | Identity | A token in the Authorization header |
| Details typed so far | Resource once saved | A draft booking in the database |
| Certificate file and places left | Resource | Object storage and database rows |

The fourth row is the key trick. When the server must remember something between steps, give it a name and a URL. It then becomes ordinary resource state.

> **Golden Rule**
> 
> The client owns where it is in the journey. Nothing the next request needs may live only in the memory of one server.

---

## 4. Why Stateless Makes Scaling and Failover Simple

When no server holds private memory the servers become interchangeable. That pays off every day.

![A stateful server knows no user when added and its users lose progress when it goes down. Stateless servers take traffic at once and lose nothing on deploys or night scale in](../images/stateless-apis/scaling.png)

*Every operations task gets easier once servers hold nothing.*

- **Scaling out:** A new server takes traffic as soon as it passes its health check.
- **Scaling in and deploys:** Any server can be removed or restarted in any order.
- **Failover:** When a server crashes the client retries and another server gives the same answer.
- **Even load:** Plain round robin works because nobody is pinned to a busy machine.
- **Debugging:** One request and its logs tell the whole story.

---

## 5. What Breaks a Stateless Design

Most stateful bugs start as a shortcut that works fine on one server.

| Habit | What Goes Wrong With Many Servers | Stateless Fix |
|---|---|---|
| Sessions in process memory | Other servers do not know the user | A token or a shared session store |
| Wizard steps held on the server | Step 3 lands where step 1 never ran | A draft resource that each step updates |
| Uploads on local disk | The file dies with its machine | Object storage with the key in the database |
| In process cache treated as truth | Each server sells the same places | One atomic update in a shared store |
| Next page remembered by the server | Page 2 reaches a server that never served page 1 | A cursor in the query string |
| Sticky sessions as the cure | State still dies with its server | Move the state out |

An in process cache is fine for data that may be a little stale such as the trek list. It is a bug when it holds the only copy of something exact. Here is the counter from the story.

```js
const placesLeft = await loadPlacesFromDatabase();

app.post("/batches/:id/places", (req, res) => {
  if (placesLeft[req.params.id] === 0) return res.status(409).json({ error: "batch full" });
  placesLeft[req.params.id] -= 1;
  res.status(201).json({ placesLeft: placesLeft[req.params.id] });
});
```

Three servers mean three copies of placesLeft and each one sells the last place. The fix keeps one shared count and makes the check and the change a single step.

```sql
UPDATE batches
SET places_left = places_left - 1
WHERE id = 'KK-21DEC' AND places_left > 0;
```

Zero changed rows means the batch is full and the API answers 409.

---

## 6. How to Carry State Instead

State does not vanish in a stateless API. It moves into the request or into a shared store.

- **Identity in a header:** A token in `Authorization` on every call. Any server holding the key can verify a signed JWT. An opaque token is looked up in a shared store. Module 7 covers both.
- **Ids in the URL:** `/bookings/BK-1/certificate` says exactly which booking the request is about.
- **Options in the query string:** Filters and sort order and the page cursor travel with each request.
- **State as a resource:** A cart or a draft or an upload session gets its own URL.
- **Request ids for retries:** An `Idempotency-Key` header lets any server spot a retry and return the first answer. Module 10 covers it in depth.

Here is the trek booking rebuilt this way.

![A POST creates draft BK-1 in the database. A PATCH adds details and a PUT stores the certificate. The confirm call carries an Idempotency Key and gets 201 or gets 409 when the batch is full](../images/stateless-apis/draft-flow.png)

*Every step names the draft in its URL.*

If the phone dies after step 2 the app later fetches the draft and resumes from the step it records.

---

## 7. The Costs and How to Reduce Them

Statelessness is not free. Each request repeats what a stateful server would have remembered.

| Cost | Why It Happens | How to Reduce It |
|---|---|---|
| Bigger requests | A JWT with roles is often 500 to 1,000 bytes on every call | Keep claims small. HTTP/2 compresses repeated headers |
| Repeated auth checks | Every server verifies every token | Verify signatures locally with cached public keys |
| Extra database reads | Each step loads the draft again | Keep drafts small and read only what the step needs |
| No quick counters in memory | Exact counts need a shared store | Atomic updates in the database or Redis with memory used only for hints |

A local signature check takes well under a millisecond while a call to an auth service can take 20 ms. Caching gets its own lessons in Module 13.

> **Golden Rule**
> 
> A cache in memory may make a request faster. It must never be the only place a fact lives.

---

## 8. A Real Story: 593 Trekkers for 480 Places

Uttarkashi on the Bhagirathi river is the base town for many Garhwal treks.

A trek company there sells fixed batches for winter treks such as Kedarkantha. Each batch takes 20 trekkers because the campsites allow no more. Founder Yashpal Raturi opens the winter batches online on one Sunday morning in October.

Developer Himani Thapliyal had built the booking flow for a single server. Four steps kept the booking in a Map under a cookie id. Certificates went to a folder on the server's disk. Places left were read from the database at boot and counted down in memory.

That autumn a video about the trek went viral. Himani put the API behind a load balancer that could autoscale from 2 to 6 servers. She turned on sticky sessions so each trekker stayed on one server. A test with ten people worked.

On sale day about 9,000 people arrived at 10 AM and six servers were running by 10:08. The four new servers read places left at start and believed every batch was empty. At 10:40 traffic eased and the autoscaler removed three servers. About 1,150 half finished bookings vanished with them. So did the certificates on their disks including 210 for paid bookings.

![About 9,000 people arrive and the autoscaler grows to 6 servers. New servers count places from full so 593 bookings are paid for 480 places. Then 3 servers are removed and 1,150 bookings are lost](../images/stateless-apis/bug.png)

*Growing broke the counts and shrinking broke the bookings.*

By noon the 24 batches held 593 paid bookings for 480 places. The team spent two weeks moving 113 trekkers to other dates.

> 💡 **Step by Step**
> 
> - Each booking became a draft resource that every step updated in the database.
> - Certificates went to object storage through a short lived upload URL.
> - Places were taken with one conditional SQL statement. The count in memory only drove a few places left badge.
> - The confirm call carried an Idempotency-Key so a retry never booked twice.
> - Sticky sessions went off and round robin came back.
> - A load test ran 5,000 fake bookings while a script killed one server every minute.

In March the summer batches for Har Ki Dun drew about 11,600 visitors. The autoscaler went from 2 to 7 servers and back. No draft was lost and 480 places sold exactly 480 times.

---

## 9. Run Both Designs on Three Servers

This demo starts three servers behind a tiny round robin load balancer in one process. A shared object stands in for the database and object storage.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";
import { createHmac, timingSafeEqual } from "node:crypto";

const KEY = "signing-key-shared-by-every-server";
const tokenFor = (trekker) => {
  const body = Buffer.from(JSON.stringify({ sub: trekker })).toString("base64url");
  return `Bearer ${body}.${createHmac("sha256", KEY).update(body).digest("base64url")}`;
};
const whoIs = (header = "") => {
  const [body = "", sig = ""] = header.replace("Bearer ", "").split(".");
  const want = createHmac("sha256", KEY).update(body).digest();
  const got = Buffer.from(sig, "base64url");
  if (!body || got.length !== want.length || !timingSafeEqual(got, want)) return null;
  return JSON.parse(Buffer.from(body, "base64url").toString()).sub;
};

let wizardNo = 0;
const statefulServer = () => {
  const wizards = new Map();
  const disk = new Map();
  const placesLeft = { "KK-14DEC": 20, "KK-21DEC": 3 };
  return (req, body) => {
    if (req.url.startsWith("/batches/")) {
      const batch = req.url.split("/")[2];
      if (placesLeft[batch] === 0) return [409, { error: "batch full" }];
      placesLeft[batch]--;
      return [201, { placesLeft: placesLeft[batch] }];
    }
    if (req.url === "/book/step1") {
      const id = `W${++wizardNo}`;
      wizards.set(id, { batch: body.batch });
      return [200, { wizard: id }];
    }
    const id = (req.headers.cookie ?? "").split("=")[1];
    const wizard = wizards.get(id);
    const file = `/srv/uploads/${id}.pdf`;
    if (!wizard) return [409, { error: "no booking in progress here" }];
    if (req.url === "/book/step2") {
      wizard.age = body.age;
      return [200, { next: "certificate" }];
    }
    if (req.url === "/book/step3") {
      disk.set(file, body.file);
      return [200, { saved: file }];
    }
    if (!disk.has(file)) return [409, { error: "certificate not on this disk" }];
    placesLeft[wizard.batch]--;
    return [201, { status: "confirmed", placesLeft: placesLeft[wizard.batch] }];
  };
};

const db = { bookings: new Map(), files: new Map(), placesLeft: { "KK-14DEC": 20, "KK-21DEC": 3 }, replies: new Map(), checks: 0, tokenBytes: 0 };
let bookingNo = 0;
const takePlace = (batch) => {
  if (db.placesLeft[batch] === 0) return false;
  db.placesLeft[batch]--;
  return true;
};
const statelessServer = () => (req, body) => {
  db.checks++;
  db.tokenBytes += (req.headers.authorization ?? "").length;
  const trekker = whoIs(req.headers.authorization);
  if (!trekker) return [401, { error: "token missing or invalid" }];
  const [, root, id, action] = req.url.split("/");
  if (root === "batches") return takePlace(id) ? [201, { placesLeft: db.placesLeft[id] }] : [409, { error: "batch full" }];
  if (req.method === "POST" && !id) {
    const booking = { id: `BK-${++bookingNo}`, trekker, batch: body.batch, step: "details" };
    db.bookings.set(booking.id, booking);
    return [201, { id: booking.id, step: booking.step }];
  }
  const booking = db.bookings.get(id);
  if (!booking || booking.trekker !== trekker) return [404, { error: "no such booking" }];
  if (req.method === "PATCH") {
    Object.assign(booking, { age: body.age, step: "certificate" });
    return [200, { id, step: booking.step }];
  }
  if (action === "certificate") {
    const key = `certs/${id}.pdf`;
    db.files.set(key, body.file);
    Object.assign(booking, { certificate: key, step: "confirm" });
    return [200, { key }];
  }
  const idemKey = req.headers["idempotency-key"];
  if (db.replies.has(idemKey)) return db.replies.get(idemKey);
  if (!db.files.has(booking.certificate)) return [409, { error: "certificate missing" }];
  if (!takePlace(booking.batch)) return [409, { error: "batch full" }];
  booking.status = "confirmed";
  const reply = [201, { id, status: booking.status, placesLeft: db.placesLeft[booking.batch] }];
  db.replies.set(idemKey, reply);
  return reply;
};

const readJson = async (req) => {
  let text = "";
  for await (const chunk of req) text += chunk;
  return text ? JSON.parse(text) : {};
};

const startCluster = async (makeApp) => {
  const nodes = [];
  for (const name of ["A", "B", "C"]) {
    const app = makeApp();
    const server = http.createServer(async (req, res) => {
      const [status, body] = app(req, await readJson(req));
      res.writeHead(status, { "Content-Type": "application/json", "X-Server": name });
      res.end(JSON.stringify(body));
    });
    await new Promise((done) => server.listen(0, done));
    nodes.push({ name, server, up: true, url: `http://localhost:${server.address().port}` });
  }
  let turn = 0;
  const pick = (sticky) => {
    const pinned = nodes.find((n) => n.name === sticky && n.up);
    if (pinned) return pinned;
    let node;
    do node = nodes[turn++ % nodes.length]; while (!node.up);
    return node;
  };
  const shut = (node) => {
    node.up = false;
    node.server.closeAllConnections();
    node.server.close();
  };
  return {
    async send(method, path, { body, headers = {}, sticky } = {}) {
      const node = pick(sticky);
      const res = await fetch(node.url + path, { method, headers: { "Content-Type": "application/json", ...headers }, body: body && JSON.stringify(body) });
      return { server: res.headers.get("x-server"), status: res.status, body: await res.json() };
    },
    remove: (name) => shut(nodes.find((n) => n.name === name)),
    stop: () => nodes.filter((n) => n.up).forEach(shut),
  };
};

const show = (label, r) => console.log(`  ${label.padEnd(34)} ${r.server} ${r.status} ${JSON.stringify(r.body)}`);

const stateful = await startCluster(statefulServer);
let jar = "";
const wizardStep = async (path, body, label, sticky) => {
  const r = await stateful.send("POST", path, { body, headers: jar ? { Cookie: `wizard=${jar}` } : {}, sticky });
  if (r.body.wizard) jar = r.body.wizard;
  show(label, r);
};

console.log("Round 1: booking steps kept in server memory");
await wizardStep("/book/step1", { batch: "KK-14DEC" }, "step 1 pick the batch");
await wizardStep("/book/step2", { age: 29 }, "step 2 trekker details");
await wizardStep("/book/step3", { file: "fitness.pdf" }, "step 3 upload certificate");
await wizardStep("/book/step4", {}, "step 4 pay and confirm");

console.log("\nRound 2: sticky sessions keep the trekker on server A");
jar = "";
await wizardStep("/book/step1", { batch: "KK-14DEC" }, "step 1 pick the batch", "A");
await wizardStep("/book/step2", { age: 29 }, "step 2 trekker details", "A");
await wizardStep("/book/step3", { file: "fitness.pdf" }, "step 3 upload certificate", "A");
stateful.remove("A");
console.log("  autoscaler removes server A");
await wizardStep("/book/step4", {}, "step 4 pay and confirm", "A");
stateful.stop();

const stateless = await startCluster(statelessServer);
const auth = { Authorization: tokenFor("TR-501") };
const call = async (method, path, label, { body, headers = auth } = {}) => {
  const r = await stateless.send(method, path, { body, headers });
  show(label, r);
  return r;
};

console.log("\nRound 3: booking kept as a draft resource in the shared database");
const { body: draft } = await call("POST", "/bookings", "POST /bookings", { body: { batch: "KK-14DEC" } });
await call("PATCH", `/bookings/${draft.id}`, `PATCH /bookings/${draft.id}`, { body: { age: 29 } });
await call("PUT", `/bookings/${draft.id}/certificate`, `PUT /bookings/${draft.id}/certificate`, { body: { file: "fitness.pdf" } });
stateless.remove("B");
console.log("  autoscaler removes server B");
const once = { ...auth, "Idempotency-Key": "confirm-TR-501-1" };
await call("POST", `/bookings/${draft.id}/confirm`, `POST /bookings/${draft.id}/confirm`, { headers: once });
await call("POST", `/bookings/${draft.id}/confirm`, "same confirm retried with its key", { headers: once });
await call("GET", `/bookings/${draft.id}`, `GET /bookings/${draft.id} with no token`, { headers: {} });

console.log("\nRound 4: five trekkers want the last 3 places on KK-21DEC");
const rush = async (cluster, label) => {
  const results = [];
  for (let n = 1; n <= 5; n++) {
    const r = await cluster.send("POST", "/batches/KK-21DEC/places", { headers: { Authorization: tokenFor(`TR-60${n}`) } });
    results.push(`${r.server} ${r.status} ${r.status === 201 ? `left ${r.body.placesLeft}` : "full"}`);
  }
  console.log(`  ${label.padEnd(26)} ${results.join(" | ")}`);
  console.log(`  ${"".padEnd(26)} confirmed ${results.filter((x) => x.includes("201")).length} for 3 places`);
};
const fresh = await startCluster(statefulServer);
await rush(fresh, "count kept in each server");
fresh.stop();
await rush(stateless, "one shared count");

console.log("\nThe cost of carrying state");
console.log(`  requests to the stateless servers  ${db.checks}`);
console.log(`  token checks                       ${db.checks}`);
console.log(`  token size                         ${auth.Authorization.length} bytes`);
console.log(`  token bytes sent in all            ${db.tokenBytes}`);
stateless.stop();
```

Save the file as stateless_apis.mjs and run `node stateless_apis.mjs` in a terminal.

```plaintext
Round 1: booking steps kept in server memory
  step 1 pick the batch              A 200 {"wizard":"W1"}
  step 2 trekker details             B 409 {"error":"no booking in progress here"}
  step 3 upload certificate          C 409 {"error":"no booking in progress here"}
  step 4 pay and confirm             A 409 {"error":"certificate not on this disk"}

Round 2: sticky sessions keep the trekker on server A
  step 1 pick the batch              A 200 {"wizard":"W2"}
  step 2 trekker details             A 200 {"next":"certificate"}
  step 3 upload certificate          A 200 {"saved":"/srv/uploads/W2.pdf"}
  autoscaler removes server A
  step 4 pay and confirm             B 409 {"error":"no booking in progress here"}

Round 3: booking kept as a draft resource in the shared database
  POST /bookings                     A 201 {"id":"BK-1","step":"details"}
  PATCH /bookings/BK-1               B 200 {"id":"BK-1","step":"certificate"}
  PUT /bookings/BK-1/certificate     C 200 {"key":"certs/BK-1.pdf"}
  autoscaler removes server B
  POST /bookings/BK-1/confirm        A 201 {"id":"BK-1","status":"confirmed","placesLeft":19}
  same confirm retried with its key  C 201 {"id":"BK-1","status":"confirmed","placesLeft":19}
  GET /bookings/BK-1 with no token   A 401 {"error":"token missing or invalid"}

Round 4: five trekkers want the last 3 places on KK-21DEC
  count kept in each server  A 201 left 2 | B 201 left 2 | C 201 left 2 | A 201 left 1 | B 201 left 1
                             confirmed 5 for 3 places
  one shared count           C 201 left 2 | A 201 left 1 | C 201 left 0 | A 409 full | C 409 full
                             confirmed 3 for 3 places

The cost of carrying state
  requests to the stateless servers  11
  token checks                       11
  token size                         73 bytes
  token bytes sent in all            730
```

Here is what each part of the code does.

1. **tokenFor and whoIs.** Sign a tiny token with HMAC and verify it on any server.
2. **statefulServer.** Keeps wizards and uploads and places left in its own Maps.
3. **statelessServer.** Reads the caller from the token and the booking from the URL and saves into the shared db.
4. **startCluster.** Routes round robin across A and B and C. The sticky option pins a client to one server and `remove` takes a server away.
5. **rush.** Sends five requests for the last three places through each design.

In round 2 sticky sessions protected the trekker only until server A was removed. In round 3 server B vanished between steps and the booking never noticed. The retried confirm got the same answer with 19 places still left. In round 4 three private counts sold five places while one shared count stopped at three. The last block shows the price of a token on every request.

Try these changes yourself.

1. Retry the confirm with a fresh Idempotency-Key and watch a second place disappear.
2. Give each server its own files Map and run round 3 again.
3. Cache the trek list in memory for 30 seconds and explain why that cache is safe.

---

## 10. Common Mistakes

These mistakes stay hidden until the second server arrives.

- Testing on one server and calling the API stateless.
- Keeping wizard steps or carts in process memory.
- Saving uploads to the local disk of an app server.
- Counting stock or places or rate limits per process.
- Treating sticky sessions as a cure.
- Calling the auth service on every request instead of checking signatures locally.

---

## 11. Interview Questions

These check whether you can design an API that scales.

| Question | Short Answer |
|---|---|
| What is a stateless API? | Each request carries all it needs and no client memory is kept between requests. |
| Does stateless mean no database? | No. Resource state lives in the database. Only conversation state is banned from servers. |
| Application state versus resource state? | Application state is where the client is in its flow and stays on the client. Resource state is the records the server stores. |
| Why does it help horizontal scaling? | Any server can answer any request so servers come and go freely. |
| Do sticky sessions make an API stateless? | No. They hide the state and users lose it when their server dies. |
| How do you build a multi step form statelessly? | Make the draft a resource with its own URL that each step updates. |
| What does statelessness cost? | Bigger requests and repeated auth checks. Keep tokens small and verify them locally. |

---

## 12. Quick Revision

Here is the whole lesson in a few lines.

- A stateless API puts identity and context in every request.
- Application state belongs to the client and resource state belongs to the database.
- Stateless servers make scaling out and scaling in and failover and deploys simple.
- Memory sessions and server side wizards and local uploads and in process truth all break it.
- Carry state with tokens and URL ids and draft resources and idempotency keys.
- The price is bigger requests and repeated checks so keep both small.

The next lesson **HATEOAS** shows how links in each response can guide the client to its next step.
