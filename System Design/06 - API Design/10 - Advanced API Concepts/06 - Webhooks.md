# Webhooks

*API Design › Advanced API Concepts*

Source: https://algorithmxlr8.io/api-design/webhooks

Your app often needs to know when something happens inside another system. A payment is captured or a parcel is delivered. Asking every few seconds wastes calls and still finds out late. A **webhook** flips the direction. The provider sends an HTTP POST to a URL you registered the moment the event happens.

![A captured payment becomes a signed POST to the shop that is retried until a 2xx. A bad signature gets 401. A good one gets 200 and a worker marks the order paid](../images/webhooks/overview.png)

*The provider signs and retries. The consumer verifies and answers fast.*

This lesson covers both sides. You will register an endpoint and design the event and sign every delivery. Then come replays and retries and duplicates and ordering. A story from Bidar shows a slow handler that booked 151 extra courier pickups.

---

## 1. Understanding the Words

These terms appear on both ends of every webhook.

- **Provider:** The system where the event happens. It sends the webhook.
- **Consumer:** The system that receives it and acts.
- **Endpoint:** The HTTPS URL a consumer registers for events.
- **Event type:** A name such as `payment.captured` that says what happened.
- **Event id:** A unique id that stays the same on every retry.
- **Signing secret:** A key per endpoint used to sign deliveries.
- **At least once delivery:** The provider retries until it sees a 2xx so one event can arrive twice.

> 💡 **Think of It Like This**
> 
> Think about the attendant on your child's school bus. Parents give the school one phone number and tick the calls they want such as bus five minutes away.
> 
> She calls from the school's saved number and says the route code. If nobody answers she tries again after two minutes and then ten. After a silent week the school writes in the diary instead. Two calls still mean one walk to the gate. A sensible parent says coming and hangs up before finding slippers.
> 
> **The phone number is the endpoint and the ticked calls are event types. The route code is the signature. Calling again is retry with backoff and the diary note is a disabled endpoint. One walk is idempotency and hanging up first is a fast 2xx.**

---

## 2. Registering an Endpoint

A consumer tells the provider where to send events and which ones it wants. Most providers offer both a dashboard and an API.

```plaintext
POST /v1/webhook_endpoints HTTP/1.1
Authorization: Bearer sk_live_shop_42
Content-Type: application/json

{ "url": "https://api.bidrishop.in/webhooks/gateway",
  "events": ["payment.captured", "payment.refunded"] }

HTTP/1.1 201 Created

{ "id": "ep_7Kq", "status": "enabled",
  "secret": "whsec_MfKQ9r3zR2xVb8nL4tYp6wE1" }
```

- Accept HTTPS URLs only and check them before saving.
- Show the secret once like an API key and allow rotation.
- Let consumers pick event types so a shipping service never gets payout events.
- Allow several endpoints per account such as orders and accounting.
- Send a test event the moment an endpoint is saved.

---

## 3. Designing the Event

Every event should share one envelope so consumers can route all types with the same code.

```json
{
  "id": "evt_2Lw9c",
  "type": "payment.captured",
  "created_at": "2026-12-27T11:42:08Z",
  "api_version": "2026-04-01",
  "data": {
    "object": { "id": "pay_88", "order_id": "ord_9031", "amount": 480000, "currency": "INR", "status": "captured" }
  }
}
```

| Field | Why It Exists |
|---|---|
| id | Lets consumers dedupe and owners replay |
| type | Routes to a handler. Use noun dot past tense like order.shipped |
| created_at | Shows which of two events is newer |
| api_version | Fixes the shape of data for the endpoint |
| data.object | The resource itself with amounts in paise |

The big design choice is how much of the object to send.

- **Snapshot Event**: Carries the full object as it was when the event fired. Easy to use but it can be stale and it spreads personal data into more logs.
- **Thin Event**: Carries only the type and object id so the consumer fetches the latest state. Always fresh but it costs one more call.

Stripe added thin events for its newer APIs. Consumers must ignore types and fields they do not know.

---

## 4. Signing Every Delivery

Your endpoint is a public URL. Without a signature anyone who finds it can post a fake `payment.captured`.

So the provider signs each delivery with HMAC SHA256 and the endpoint secret. Standard Webhooks puts it in three headers.

```plaintext
POST /webhooks/gateway HTTP/1.1
Content-Type: application/json
webhook-id: evt_2Lw9c
webhook-timestamp: 1798371728
webhook-signature: v1,<base64 HMAC of id.timestamp.body>
```

![The gateway signs id plus timestamp plus body with HMAC SHA256. The shop checks the 5 minute window and compares in constant time and skips known ids](../images/webhooks/signature.png)

*The id and timestamp sit inside the signed text.*

```js
import { createHmac, timingSafeEqual } from "node:crypto";

const key = Buffer.from(process.env.WEBHOOK_SECRET.split("_")[1], "base64");

export const verify = (headers, rawBody, nowSeconds) => {
  const id = headers["webhook-id"];
  const ts = Number(headers["webhook-timestamp"]);
  if (!id || Math.abs(nowSeconds - ts) > 300) return false;
  const expected = Buffer.from("v1," + createHmac("sha256", key).update(`${id}.${ts}.`).update(rawBody).digest("base64"));
  return String(headers["webhook-signature"] ?? "").split(" ").some((sig) => {
    const given = Buffer.from(sig);
    return given.length === expected.length && timingSafeEqual(given, expected);
  });
};
```

- **Raw bytes.** Parsed and rebuilt JSON can change spacing and numbers so the HMAC never matches. In Express use `express.raw()` here.
- **Constant time.** A normal `===` stops at the first wrong character and its timing leaks the guess.
- **Rotation.** The header can hold several signatures split by spaces. During a rotation the provider signs with both secrets for a day.

> **Golden Rule**
> 
> Verify the signature over the raw request body before you parse it. A failed check gets a 4xx and no work at all.

---

## 5. Blocking Replays

A valid signature only proves the provider made that message. A copied delivery can be sent again.

| Defence | What It Stops |
|---|---|
| Reject timestamps over 5 minutes old | Old copies. The timestamp is signed so it cannot be edited |
| Store every event id you accept | Copies sent inside the window |
| Keep server clocks on NTP | Real deliveries rejected by a drifting clock |

The provider signs at send time and not at event time. A retry ten hours later has a fresh timestamp and the same id. So a late retry passes while an old copy fails.

---

## 6. Retries and Dead Endpoints

The provider counts only a 2xx as delivered. Everything else is a failure to retry.

| What Comes Back | What the Provider Does |
|---|---|
| 2xx | Marks it delivered |
| 3xx | Counts a failure because redirects are never followed |
| 4xx or 5xx | Retries on the backoff schedule |
| No answer in about 15 seconds | Counts a failure |
| 410 Gone | Some providers read it as remove this endpoint |

![Eight attempts spread from right away to 10 hours apart. If all fail the event is kept for replay. Days of failure disable the endpoint and email its owner](../images/webhooks/retries.png)

*About 27 hours before one event is marked failed.*

This is the schedule Svix uses. Stripe retries for up to three days in live mode. Add jitter as the Retry Mechanism lesson showed.

When an endpoint fails for several days the provider disables it. Warn the owner by email first and again when it switches off. Keep the failed events for replay. Send from a queue with a concurrency limit per endpoint so one slow customer never slows the rest.

---

## 7. Duplicates and Events Out of Order

Retries make delivery at least once. Two everyday problems follow on the consumer side.

**Duplicates.** Your handler finishes but the 200 is lost or late so the provider retries. Store each event id under a unique constraint in the same transaction as the work as the Idempotency lesson showed. An outside call such as a courier booking needs its own key.

**Order.** Providers send events in parallel and retries reshuffle them. A refund can arrive before the capture it follows.

![A capture waits 5 minutes for a retry while a later refund arrives at once. The consumer skips the late capture because it is older than the last change](../images/webhooks/order.png)

*Never assume events arrive in the order they happened.*

- Save the `created_at` of the last event applied to each object and skip anything older.
- Treat the event as a signal and fetch the current object.
- Allow only legal state moves. A refunded payment never becomes captured again.

---

## 8. Answer Fast and Work in the Background

Providers wait between 5 and 30 seconds before giving up. A good handler finishes in milliseconds.

1. Read the raw body and verify the signature and timestamp.
2. Insert the event id and raw event into an inbox table with a unique key.
3. Push a job onto a queue or let a worker poll the inbox.
4. Answer 200 at once.
5. A worker makes the slow calls with its own retries.

> **Golden Rule**
> 
> A webhook handler only verifies and stores and answers. Every slow call belongs in a worker.

Also run a nightly reconcile job that lists recent objects from the provider API and fixes anything a missed webhook left behind.

---

## 9. What a Good Provider Gives Its Customers

Consumers fix most bugs with tools the provider builds.

- **Delivery log:** Every attempt with its request and status and the start of the response.
- **Replay button:** Resend one event or every failed one since a chosen time.
- **Test events:** A sample of any type sent from the dashboard.
- **Endpoint health:** Success rate and latency and why an endpoint was disabled.
- **Events API:** Recent events so consumers can catch up after an outage.

The provider also calls URLs its customers typed. Someone could register `http://169.254.169.254/` and read your cloud metadata through the delivery log. Apply the SSRF gate from the Input Sanitization lesson. Never follow redirects and cap the response you store. Send from fixed outgoing IPs that customers can allow.

---

## 10. Testing Locally and the Standard Webhooks Spec

A provider cannot reach localhost on your laptop. A tunnel gives your local server a public HTTPS URL for the day.

```bash
node server.mjs
ngrok http 3000
cloudflared tunnel --url http://localhost:3000
stripe listen --forward-to localhost:3000/webhooks
```

Register the printed URL as a test endpoint and fire test events. The Stripe CLI forwards events without a tunnel. In unit tests sign saved payloads with a test secret.

**Standard Webhooks** is an open specification led by Svix. It fixes the three headers and the signed text and the `v1` prefix and the `whsec_` secret format. Its `v1a` option signs with ed25519 so consumers hold only a public key. The demo below follows it.

---

## 11. A Real Story: The Courier Pickups That Doubled in the Gifting Rush

Bidar in north east Karnataka gives its name to Bidriware. Craftsmen there inlay silver into a blackened alloy of zinc and copper.

A startup there sells Bidri boxes and vases from about 120 workshops. Founder Rizwana Nadaf grew up in her father's workshop and developer Mahantesh Kalburgi built the backend. Its payment gateway sent `payment.captured` webhooks.

The handler marked the order paid and built a GST invoice and booked a courier pickup and sent an SMS before answering. That took about 3 seconds and the gateway waited 10.

On a December Saturday full of New Year gift orders the courier API slowed to 20 seconds. Each delivery timed out and every retry ran the whole handler again. By evening the courier had billed 151 extra pickups at ₹90 each for 118 orders. Buyers got duplicate invoices.

A late retry also marked a refunded ₹7,200 vase order paid and the vase shipped. That night Mahantesh found a worse gap. The endpoint never checked signatures so anyone who learned the URL could post a fake payment.

> 💡 **Step by Step**
> 
> - He checked the signature on the exact bytes received and rejected timestamps older than five minutes.
> - Event ids went into an inbox table with a unique key. Repeats got 200 and no work.
> - The endpoint only verified and stored and queued in about 40 ms.
> - A worker did the slow calls. It booked the courier with the order id as reference so a repeat returned the first pickup.
> - The worker skipped any capture older than the last change to its order.
> - A nightly job compared the day's captured payments with pending orders.

![Answers fell from up to 20 seconds to 40 ms and extra pickups from 151 to none. Forged posts get 401 and late captures are skipped. Missed events are replayed from the log](../images/webhooks/story.png)

*Answering fast fixed the cost. Signatures and ids fixed the risk.*

In March a bad deploy broke the endpoint for 40 minutes and Rizwana replayed 23 failed events. Through the Holi and Eid gift weeks no order got a second pickup.

---

## 12. Build a Webhook Provider and Consumer in Node.js

This demo runs a gateway that signs and retries and two consumers that verify and dedupe. A fake clock squeezes 27 hours of retries into a moment.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";
import { createHmac, timingSafeEqual } from "node:crypto";

const clock = { now: 1800000000 };
const TOLERANCE = 300;
const SCHEDULE = [0, 5, 300, 1800, 7200, 18000, 36000, 36000];
const SHOP_SECRET = "whsec_" + Buffer.from("ep_1 key for the bidri shop").toString("base64");
const BOOKS_SECRET = "whsec_" + Buffer.from("ep_2 key for the accounts app").toString("base64");
const GUESS = "whsec_" + Buffer.from("a guessed key").toString("base64");

const rupees = (n) => `₹${n.toLocaleString("en-IN")}`;
const log = (who, msg) => console.log(`  ${who.padEnd(8)} ${msg}`);
const ago = (s) => {
  const h = Math.floor(s / 3600);
  const m = Math.floor((s % 3600) / 60);
  const r = s % 60;
  return "+" + [h && `${h}h`, m && `${m}m`, (r || !(h || m)) && `${r}s`].filter(Boolean).join(" ");
};
const signer = (secret) => {
  const key = Buffer.from(secret.split("_")[1], "base64");
  return (id, ts, raw) => "v1," + createHmac("sha256", key).update(`${id}.${ts}.`).update(raw).digest("base64");
};

const startConsumer = async (name, secret) => {
  const sign = signer(secret);
  const seen = new Set();
  const queue = [];
  const orders = new Map(["ord_501", "ord_502", "ord_503", "ord_504"].map((id) => [id, { status: "pending", changedAt: 0 }]));
  const state = { failNext: 0, dropNext: false, broken: false };
  const server = http.createServer(async (req, res) => {
    const chunks = [];
    for await (const c of req) chunks.push(c);
    const raw = Buffer.concat(chunks);
    const reply = (status, body) => {
      res.writeHead(status, { "content-type": "application/json" });
      res.end(JSON.stringify(body));
    };
    if (state.broken) return reply(500, { error: "config missing" });
    if (state.failNext > 0) {
      state.failNext--;
      return reply(503, { error: "deploying" });
    }
    const id = req.headers["webhook-id"];
    const ts = Number(req.headers["webhook-timestamp"]);
    const sigs = String(req.headers["webhook-signature"] ?? "").split(" ");
    if (!id || !ts) return reply(400, { error: "missing webhook headers" });
    if (Math.abs(clock.now - ts) > TOLERANCE) return reply(400, { error: "timestamp outside 5 minutes" });
    const expected = Buffer.from(sign(id, ts, raw));
    const ok = sigs.some((s) => Buffer.byteLength(s) === expected.length && timingSafeEqual(Buffer.from(s), expected));
    if (!ok) return reply(401, { error: "bad signature" });
    if (seen.has(id)) {
      log(name, `${id} duplicate ignored`);
      return reply(200, { duplicate: true });
    }
    seen.add(id);
    queue.push(JSON.parse(raw));
    log(name, `${id} signature ok and queued`);
    if (state.dropNext) {
      state.dropNext = false;
      return req.socket.destroy();
    }
    reply(200, { received: true });
  });
  await new Promise((resolve) => server.listen(0, resolve));
  const work = () => {
    while (queue.length) {
      const e = queue.shift();
      const o = e.data.object;
      if (e.type === "payout.settled") {
        log("worker", `payout ${o.id} of ${rupees(o.amount)} recorded`);
        continue;
      }
      const order = orders.get(o.order_id);
      if (order.changedAt > e.created_at) {
        log("worker", `${e.id} skipped because ${o.order_id} changed after it`);
        continue;
      }
      order.status = e.type === "payment.refunded" ? "refunded" : "paid";
      order.changedAt = e.created_at;
      log("worker", `${o.order_id} marked ${order.status} for ${rupees(o.amount)}`);
    }
  };
  const close = () => {
    server.closeAllConnections?.();
    server.close();
  };
  return { url: `http://127.0.0.1:${server.address().port}/webhooks`, state, orders, work, close };
};

const makeGateway = () => {
  const endpoints = [];
  const deliveries = [];
  let n = 100;
  const send = async (ep, event) => {
    const raw = JSON.stringify(event);
    const headers = {
      "content-type": "application/json",
      "webhook-id": event.id,
      "webhook-timestamp": String(clock.now),
      "webhook-signature": ep.sign(event.id, clock.now, raw),
    };
    let status = "no reply";
    try {
      const r = await fetch(ep.url, { method: "POST", headers, body: raw, redirect: "manual", signal: AbortSignal.timeout(5000) });
      await r.text();
      status = r.status;
    } catch {}
    deliveries.push({ ep: ep.id, event: event.id, headers, raw, status });
    return status;
  };
  return {
    deliveries,
    register: (url, secret, events) => {
      const ep = { id: `ep_${endpoints.length + 1}`, url, sign: signer(secret), events, enabled: true };
      endpoints.push(ep);
      return ep;
    },
    event: (type, object) => ({ id: `evt_${++n}`, type, created_at: clock.now, api_version: "v3", data: { object } }),
    deliver: async (event) => {
      for (const ep of endpoints.filter((e) => e.enabled && e.events.includes(event.type))) {
        const start = clock.now;
        const offsets = [];
        let status;
        for (const wait of SCHEDULE) {
          clock.now += wait;
          status = await send(ep, event);
          offsets.push(ago(clock.now - start));
          log("gateway", `${event.id} ${event.type} attempt ${offsets.length} at ${offsets.at(-1)} got ${status}`);
          if (status >= 200 && status < 300) break;
        }
        if (!(status >= 200 && status < 300)) {
          ep.enabled = false;
          log("gateway", `${ep.id} disabled after ${offsets.length} failed attempts and the owner was emailed`);
        }
      }
    },
    replay: async (event, ep) => {
      ep.enabled = true;
      log("gateway", `replay of ${event.id} to ${ep.id} got ${await send(ep, event)}`);
    },
  };
};

const shop = await startConsumer("shop", SHOP_SECRET);
const books = await startConsumer("books", BOOKS_SECRET);
const gateway = makeGateway();
gateway.register(shop.url, SHOP_SECRET, ["payment.captured", "payment.refunded"]);
const booksEp = gateway.register(books.url, BOOKS_SECRET, ["payout.settled"]);

console.log("Part 1: a signed delivery");
const e1 = gateway.event("payment.captured", { id: "pay_71", order_id: "ord_501", amount: 4800 });
await gateway.deliver(e1);
shop.work();
log("gateway", `signature header starts ${gateway.deliveries[0].headers["webhook-signature"].slice(0, 16)}`);

console.log("\nPart 2: someone copies that delivery and plays with it");
const copy = gateway.deliveries[0];
const attack = async (label, headers, raw) => {
  const r = await fetch(shop.url, { method: "POST", headers, body: raw });
  const body = await r.json();
  log("attacker", `${label.padEnd(36)} got ${r.status} ${body.error ?? (body.duplicate ? "duplicate" : "ok")}`);
};
await attack("copy with the amount edited to ₹48", copy.headers, copy.raw.replace('"amount":4800', '"amount":48'));
await attack("copy signed with a guessed secret", { ...copy.headers, "webhook-timestamp": String(clock.now), "webhook-signature": signer(GUESS)(e1.id, clock.now, copy.raw) }, copy.raw);
clock.now += 120;
await attack("exact copy 2 minutes later", copy.headers, copy.raw);
clock.now += 480;
await attack("exact copy 10 minutes later", copy.headers, copy.raw);

console.log("\nPart 3: the shop is deploying and fails twice");
shop.state.failNext = 2;
const e2 = gateway.event("payment.captured", { id: "pay_72", order_id: "ord_502", amount: 2350 });
await gateway.deliver(e2);
shop.work();
const sent = gateway.deliveries.filter((d) => d.event === e2.id);
log("gateway", `${sent.length} attempts with ${new Set(sent.map((d) => d.headers["webhook-id"])).size} webhook-id and ${new Set(sent.map((d) => d.headers["webhook-timestamp"])).size} timestamps`);

console.log("\nPart 4: the work is done but the reply is lost");
shop.state.dropNext = true;
await gateway.deliver(gateway.event("payment.captured", { id: "pay_73", order_id: "ord_503", amount: 1200 }));
shop.work();

console.log("\nPart 5: a refund overtakes its capture");
const e4 = gateway.event("payment.captured", { id: "pay_74", order_id: "ord_504", amount: 3600 });
clock.now += 60;
const e5 = gateway.event("payment.refunded", { id: "pay_74", order_id: "ord_504", amount: 3600 });
await gateway.deliver(e5);
await gateway.deliver(e4);
shop.work();

console.log("\nPart 6: an endpoint that always fails");
books.state.broken = true;
const e6 = gateway.event("payout.settled", { id: "po_9", amount: 62400 });
await gateway.deliver(e6);
books.state.broken = false;
await gateway.replay(e6, booksEp);
books.work();

console.log("\nOrders at the end");
for (const [id, o] of shop.orders) log("shop", `${id} ${o.status}`);

shop.close();
books.close();
```

Save the file as webhooks.mjs and run `node webhooks.mjs` in a terminal.

```plaintext
Part 1: a signed delivery
  shop     evt_101 signature ok and queued
  gateway  evt_101 payment.captured attempt 1 at +0s got 200
  worker   ord_501 marked paid for ₹4,800
  gateway  signature header starts v1,1K1eQAlH0QKVP

Part 2: someone copies that delivery and plays with it
  attacker copy with the amount edited to ₹48   got 401 bad signature
  attacker copy signed with a guessed secret    got 401 bad signature
  shop     evt_101 duplicate ignored
  attacker exact copy 2 minutes later           got 200 duplicate
  attacker exact copy 10 minutes later          got 400 timestamp outside 5 minutes

Part 3: the shop is deploying and fails twice
  gateway  evt_102 payment.captured attempt 1 at +0s got 503
  gateway  evt_102 payment.captured attempt 2 at +5s got 503
  shop     evt_102 signature ok and queued
  gateway  evt_102 payment.captured attempt 3 at +5m 5s got 200
  worker   ord_502 marked paid for ₹2,350
  gateway  3 attempts with 1 webhook-id and 3 timestamps

Part 4: the work is done but the reply is lost
  shop     evt_103 signature ok and queued
  gateway  evt_103 payment.captured attempt 1 at +0s got no reply
  shop     evt_103 duplicate ignored
  gateway  evt_103 payment.captured attempt 2 at +5s got 200
  worker   ord_503 marked paid for ₹1,200

Part 5: a refund overtakes its capture
  shop     evt_105 signature ok and queued
  gateway  evt_105 payment.refunded attempt 1 at +0s got 200
  shop     evt_104 signature ok and queued
  gateway  evt_104 payment.captured attempt 1 at +0s got 200
  worker   ord_504 marked refunded for ₹3,600
  worker   evt_104 skipped because ord_504 changed after it

Part 6: an endpoint that always fails
  gateway  evt_106 payout.settled attempt 1 at +0s got 500
  gateway  evt_106 payout.settled attempt 2 at +5s got 500
  gateway  evt_106 payout.settled attempt 3 at +5m 5s got 500
  gateway  evt_106 payout.settled attempt 4 at +35m 5s got 500
  gateway  evt_106 payout.settled attempt 5 at +2h 35m 5s got 500
  gateway  evt_106 payout.settled attempt 6 at +7h 35m 5s got 500
  gateway  evt_106 payout.settled attempt 7 at +17h 35m 5s got 500
  gateway  evt_106 payout.settled attempt 8 at +27h 35m 5s got 500
  gateway  ep_2 disabled after 8 failed attempts and the owner was emailed
  books    evt_106 signature ok and queued
  gateway  replay of evt_106 to ep_2 got 200
  worker   payout po_9 of ₹62,400 recorded

Orders at the end
  shop     ord_501 paid
  shop     ord_502 paid
  shop     ord_503 paid
  shop     ord_504 refunded
```

Here is what each part of the code does.

1. **signer.** Decodes the `whsec_` secret and signs in the Standard Webhooks format.
2. **startConsumer.** Checks the window and then the signature with `timingSafeEqual`. Only then does it look up the id and queue the event.
3. **work.** The worker. It skips an event older than its order's last change.
4. **send.** Signs at send time and refuses redirects and stops waiting after 5 seconds. Each attempt goes into the delivery log.
5. **deliver.** Follows the backoff schedule and disables an endpoint when every attempt fails. Real providers wait days.
6. **attack.** Edits and replays a copied delivery.

Notice that edits and guessed secrets got 401. A copy inside the window was a duplicate and an older copy failed on its timestamp. In Part 4 the lost reply caused a retry yet order 503 was paid once. Order 504 stayed refunded.

Try these changes yourself.

1. Remove the `seen` check and watch Part 4 queue order 503 twice.
2. Add a second signature from a new secret to rehearse a rotation.
3. Make the worker fetch a fake current payment instead of comparing created times.

---

## 13. Common Mistakes

These show up in most webhook code.

- Skipping signature checks because the URL feels secret.
- Verifying a parsed and rebuilt body instead of the raw bytes.
- Doing slow work before answering so timeouts cause retries.
- Assuming each event arrives once and in order.
- Following redirects or calling private addresses from the sender.
- Disabling an endpoint without telling the owner or keeping failed events.

---

## 14. Interview Questions

These questions check real production experience.

| Question | Short Answer |
|---|---|
| How do you know a webhook came from the provider? | Recompute the HMAC of the raw body with the shared secret and compare in constant time. |
| How do you stop a replayed webhook? | Sign a timestamp and reject old ones. Store event ids for copies inside the window. |
| Why can one webhook arrive twice and what do you do? | A lost or late 2xx causes a retry. Save event ids under a unique constraint and skip known ones. |
| Why answer a webhook quickly? | Slow handlers hit the timeout and cause retries. Store and queue and answer 200. |
| What if events arrive out of order? | Compare created times per object or fetch the current state. |
| How should a provider retry? | Backoff with jitter over hours or days. Then disable the endpoint and email the owner. |
| What risk does a provider face when sending? | SSRF. Allow HTTPS only and block private addresses and redirects. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- A webhook is a POST from the provider to an endpoint the consumer registered.
- Every event has an id and a type and a created time and an API version.
- Sign with HMAC and verify raw bytes in constant time inside a 5 minute window.
- Providers retry with backoff for hours or days and then disable the endpoint.
- Consumers dedupe by event id and skip older events.
- Answer 2xx fast and let a worker do the rest.

The next lesson **Asynchronous APIs** shows how an API accepts long running work and lets the client follow it until the result is ready.
