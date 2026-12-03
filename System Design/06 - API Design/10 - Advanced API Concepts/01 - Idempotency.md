# Idempotency

*API Design › Advanced API Concepts*

Source: https://algorithmxlr8.io/api-design/idempotency

A buyer taps Pay and the spinner keeps turning. After ten seconds the app gives up without knowing whether the money went. A retry may charge twice and silence may lose a paid order. An operation is **idempotent** when running it many times leaves the same result as running it once. Orders and payments are almost always POST and POST is not idempotent. The fix is a small promise. The client names each action with a key and the server remembers what it did for that key.

![Without a key a lost reply makes the app retry and the server charges again for a brand new order. With key k-101 the server finds the key already done and sends the saved response](../images/idempotency/overview.png)

*Only the key decides whether the buyer pays twice.*

This lesson covers the Idempotency-Key header and the record the server keeps per key. You will handle every repeat case and make the check atomic. You will also protect charges and emails and meet designs that need no key. A story from a Kalimpong nursery app shows what one sale cost without keys.

---

## 1. Understanding the Words

These terms come up whenever repeats must be safe.

- **Idempotent:** Many runs leave the same state as one run.
- **Idempotency key:** A unique value the client sends so the server can spot repeats of one action.
- **Fingerprint:** A hash of the method and path and body that proves a repeat is the same request.
- **Key store:** The table that keeps each key with its status and saved response.
- **Replay:** Sending back the saved response instead of running the work again.

> 💡 **Think of It Like This**
> 
> Think about a family that sends its weekly grocery order to the corner shop by phone message. The mother numbers every list. The ticks on list 41 stay grey so she sends it again.
> 
> Before packing the shopkeeper checks his notebook. List 41 is already billed so he sends a photo of that bill. If his boy is still packing it he asks her to wait. If a later list 41 asks for more rice he wants a fresh number. Each Sunday he tears out old pages.
> 
> **The list number is the idempotency key and the notebook is the key store. The items beside each number are the fingerprint and the bill photo is the replay. Still packing is the 409 and a changed list under an old number is the 422. Tearing out pages is the expiry.**

---

## 2. Why a Retry Can Charge Twice

A timeout tells the client only that no answer came. That can happen in three ways.

![A lost request ran nothing so a retry is safe. A crash halfway ran some steps. A lost reply ran everything so a retry charges twice](../images/idempotency/failures.png)

*The client sees the same timeout in all three cases.*

Never retrying loses orders whose request was lost. Always retrying charges twice when the reply was lost. So the server must make repeats harmless and then the client can retry freely.

---

## 3. The Idempotency-Key Header

The common fix is a request header that names the action.

Stripe made the pattern popular with an `Idempotency-Key` header on every POST. The IETF HTTPAPI working group is turning it into a standard in the draft The Idempotency-Key HTTP Header Field. The draft fixes the status codes for the error cases and sends the value as a quoted string.

```plaintext
POST /orders HTTP/1.1
Host: api.orchidbasket.in
Authorization: Bearer eyJhbGciOiJSUzI1NiJ9...
Content-Type: application/json
Idempotency-Key: "5f1c9a2e-8b3d-4c47-9e61-0a7d2b4f8c13"

{"item":"Cymbidium orchid","qty":1}
```

- The client makes one key per user action. A random UUID is the usual choice.
- Every retry of that action resends the same key and body.
- A different action gets a different key even for an identical cart.
- The server scopes keys per account and publishes how long they live. Stripe keeps them at least 24 hours.

```js
async function payForCart(cart) {
  const key = crypto.randomUUID();
  for (let attempt = 1; attempt <= 3; attempt++) {
    try {
      const res = await fetch("/orders", {
        method: "POST",
        headers: { "Content-Type": "application/json", "Idempotency-Key": key },
        body: JSON.stringify(cart),
        signal: AbortSignal.timeout(10000),
      });
      if (res.status !== 409 && res.status < 500) return res;
    } catch {}
    await new Promise((r) => setTimeout(r, attempt * 1000));
  }
  throw new Error("Order status unknown. Check My Orders before paying again.");
}
```

The key is made once outside the loop. The next lesson covers how often to retry and how long to wait.

---

## 4. What the Server Stores

For each key the server keeps a small record.

| Field | Example | Why It Is There |
|---|---|---|
| Owner and key | B7 and 5f1c9a2e | Scopes keys per account and forms the unique key |
| Fingerprint | A SHA 256 hash | Catches a key reused for another request |
| Status | running or done | Tells a repeat to wait or take the saved answer |
| Saved response | 201 and the order JSON | Gives a retry exactly what the first call returned |
| Expiry | 24 hours later | Keeps the table small and must outlast client retries |
| Locked at | When the run started | Lets a stuck running row be taken over |

Sort the JSON fields before hashing so field order does not matter. Keep the records in your main database or in Redis with a TTL and never in one server's memory. Behind a load balancer the retry often reaches a different server.

---

## 5. The Full Flow and Every Case

Every request with a key follows one path.

![A POST body is hashed into a fingerprint. An inserted key row runs the order and saves 201. Otherwise a different fingerprint gets 422 and a running key gets 409 and a finished key replays](../images/idempotency/flow.png)

*One insert decides who runs.*

| Case | What the Server Does | Response |
|---|---|---|
| First request | Claims the key and runs and saves | 201 Created |
| Repeat after success | Finds a done row with the same fingerprint | Saved 201 with `Idempotent-Replayed: true` |
| Repeat while running | Finds a running row | 409 Conflict with `Retry-After` |
| Same key and a different body | Fingerprints differ | 422 Unprocessable Content |
| No key where one is required | Runs nothing | 400 Bad Request |
| Key past its expiry | The row is gone | Runs as a fresh request |

The 400 and 409 and 422 codes come from the IETF draft and the replay header from Stripe. Some servers hold a repeat until the first run ends and then replay it but that ties up a connection.

> **Golden Rule**
> 
> A repeat with the same key and body gets the same answer and never runs the work again.

---

## 6. Make the Check and the Write Atomic

The flow breaks if checking the key and inserting it are two separate steps.

A retry can leave while the first request is still in flight. Two requests with one key then arrive milliseconds apart.

![With check then insert both retries read no row and both run. With a unique key retry B hits the unique index and gets 409 while A runs once](../images/idempotency/race.png)

*A read followed by a write leaves a gap that two retries can share.*

Let the database decide. A unique constraint on owner and key means only one insert wins.

```sql
CREATE TABLE idempotency_keys (
  account_id    text        NOT NULL,
  idem_key      text        NOT NULL,
  fingerprint   text        NOT NULL,
  status        text        NOT NULL,
  response_code int,
  response_body jsonb,
  locked_at     timestamptz NOT NULL DEFAULT now(),
  expires_at    timestamptz NOT NULL DEFAULT now() + interval '24 hours',
  PRIMARY KEY (account_id, idem_key)
);

INSERT INTO idempotency_keys (account_id, idem_key, fingerprint, status)
VALUES ($1, $2, $3, 'running')
ON CONFLICT (account_id, idem_key) DO NOTHING
RETURNING idem_key;
```

One row back means this request owns the key. Zero rows means another got there first so read its row and follow the flow.

- **Claim the Row First**: Commit a running row before the work and add the response after. It suits work that calls a payment provider. A crash leaves the row running so let a retry take over once `locked_at` is a minute old.
- **One Transaction**: Insert the key row and the order and the response in one transaction so a crash rolls back everything. In PostgreSQL a second insert of the key waits and then fails so the handler replays. All the work must live in one database.

---

## 7. Which Responses to Save

Not every answer deserves a replay.

| Outcome | Save It? | Reason |
|---|---|---|
| 2xx success | Yes | A retry must see the same order |
| 4xx from business rules such as card declined | Yes | The answer would not change |
| 400 for a missing key or broken JSON | No | Nothing ran |
| 409 while running | No | It is temporary |
| 5xx such as a provider timeout | No and release the key | The retry should run the work again |

Releasing a key after a 5xx is safe only when side effects rolled back or carry their own keys. Stripe takes the cautious path and saves the first result of any request that started running even a 500. Document whichever rule you pick.

---

## 8. Side Effects Beyond the Database

A transaction can roll back a row but not a charge or an email.

- **Payment providers:** Send your own key on every charge such as the account plus the client key. A retry after a crash resends it and the provider returns the first charge.
- **Emails and SMS:** Write the message to an outbox table inside the order's transaction with a unique order id and message type. A worker sends it. A crash right after sending can still repeat it so keep messages harmless to receive twice.
- **Your own services:** Forward a key built from yours such as the client key plus a step name.

---

## 9. Idempotency Without Keys

Sometimes the design makes a repeat harmless with no key store at all.

- **PUT to a Client Chosen Id**: The app picks the order id and sends PUT /orders/7f3c9e. A repeat stores the same thing again.
- **Upsert**: Insert with ON CONFLICT DO NOTHING so a repeat adds no row.
- **State Transition**: Ship only when the status is packed. A repeat matches zero rows and returns the current order.
- **Unique Business Key**: A unique invoice id in the payments table stops a second payment for one invoice.

Queues deliver at least once and webhook senders retry until they see a 2xx. An idempotent consumer records each message id under a unique constraint in the same transaction as the work and skips duplicates. The Webhooks lesson goes further.

```sql
BEGIN;
INSERT INTO processed_events (event_id) VALUES ('evt_9Qx2');
UPDATE orders SET status = 'paid' WHERE id = 'ord_41' AND status = 'pending';
COMMIT;
```

---

## 10. A Real Story: The Diwali Sale That Charged Twice

Kalimpong sits on a ridge above the Teesta river in North Bengal and its nurseries have grown orchids for generations.

A startup there lets about 90 nurseries sell plants across India through an app. Founder Dikshya Gurung grew up in her family's orchid nursery and developer Bikram Thapa built the order API. Tapping Pay sent one POST that charged a saved card and created the order. The app gave up after 10 seconds and retried once on its own while many buyers tapped Pay again.

On the Diwali sale weekend 7,400 orders came in and the provider slowed to about 12 seconds per charge. Every charge went through after the app had given up. Each retry and each fresh tap became another order with another charge.

![The Diwali rush slows the provider to 12 seconds while the app gives up at 10. Every retry and tap makes another order and that leads to 560 extra charges and 212 extra parcels](../images/idempotency/bug.png)

*Every charge worked. The app simply could not tell.*

By Monday 438 buyers had paid twice and 61 three times. That was 560 extra charges worth about ₹6,44,000. Nurseries had packed 212 duplicate parcels and orchids rarely survive a return trip. Refunds took a week.

> 💡 **Step by Step**
> 
> - The app made one UUID at the first tap on Pay and reused it for every retry.
> - A key table with a primary key on buyer and key held the fingerprint and status and response for 24 hours.
> - The key row went in before any work so a repeat got the saved answer or a 409.
> - A 5xx was not saved so the next retry ran again. The provider had the buyer and key as its own key and returned the first charge.
> - Packing slips went through an outbox with one slip per order.

At the spring sale in March the provider was slow again. Logs showed 1,340 retried payment calls and not one double charge.

---

## 11. Build an Order API That Never Charges Twice

This demo runs an order API with a fake payment provider. It shows the double charge and then every case with keys including two parallel retries.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";
import { createHash } from "node:crypto";

const PRICE = 1150;
const wait = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
const rupees = (n) => `₹${n.toLocaleString("en-IN")}`;

const makeProvider = () => {
  const charges = new Map();
  let loseReply = false;
  let held = null;
  return {
    charges,
    loseNextReply: () => (loseReply = true),
    hold: () => {
      let release;
      let started;
      const gate = new Promise((resolve) => (release = resolve));
      const reached = new Promise((resolve) => (started = resolve));
      held = { gate, started };
      return { reached, release };
    },
    charge: async (ref, buyer, amount) => {
      await wait(30);
      if (held) {
        const h = held;
        held = null;
        h.started();
        await h.gate;
      }
      if (amount > 5000) return { declined: true };
      if (!charges.has(ref)) charges.set(ref, { id: `ch_${charges.size + 1}`, buyer, amount });
      if (loseReply) {
        loseReply = false;
        throw new Error("provider timed out");
      }
      return charges.get(ref);
    },
  };
};

const startShop = async (mode) => {
  const provider = makeProvider();
  const keys = new Map();
  const orders = [];
  let attempts = 0;
  let dropReplies = 0;

  const claim = async (id, fingerprint) => {
    await wait(20);
    const row = keys.get(id);
    if (row) return row;
    if (mode === "check-then-insert") await wait(20);
    keys.set(id, { fingerprint, status: "running", expiresInHours: 24 });
    return null;
  };

  const placeOrder = async (buyer, ref, body) => {
    const amount = body.qty * PRICE;
    let charge;
    try {
      charge = await provider.charge(ref, buyer, amount);
    } catch {
      return { status: 503, body: { error: "payment provider timed out" } };
    }
    if (charge.declined) return { status: 402, body: { error: "card declined" } };
    const order = { id: `ord_${orders.length + 1}`, item: body.item, qty: body.qty, amount, charge: charge.id };
    orders.push(order);
    return { status: 201, body: order };
  };

  const server = http.createServer(async (req, res) => {
    let raw = "";
    for await (const chunk of req) raw += chunk;
    const body = JSON.parse(raw);
    const buyer = req.headers["x-buyer"];
    const key = req.headers["idempotency-key"];
    const send = (status, payload, extra = {}) => {
      if (dropReplies > 0) {
        dropReplies--;
        return req.socket.destroy();
      }
      res.writeHead(status, { "content-type": "application/json", ...extra });
      res.end(JSON.stringify(payload));
    };

    if (mode === "no-keys") {
      const result = await placeOrder(buyer, `attempt_${++attempts}`, body);
      return send(result.status, result.body);
    }
    if (!key) return send(400, { error: "Idempotency-Key header is required" });

    const id = `${buyer}:${key}`;
    const canonical = JSON.stringify(body, Object.keys(body).sort());
    const fingerprint = createHash("sha256").update(`POST /orders ${canonical}`).digest("hex").slice(0, 16);
    const row = await claim(id, fingerprint);
    if (row) {
      if (row.fingerprint !== fingerprint) return send(422, { error: "key already used with a different body" });
      if (row.status === "running") return send(409, { error: "a request with this key is still running" }, { "retry-after": "1" });
      return send(row.response.status, row.response.body, { "idempotent-replayed": "true" });
    }

    const result = await placeOrder(buyer, id, body);
    if (result.status >= 500) keys.delete(id);
    else Object.assign(keys.get(id), { status: "done", response: result });
    send(result.status, result.body);
  });

  await new Promise((resolve) => server.listen(0, resolve));
  const url = `http://127.0.0.1:${server.address().port}/orders`;
  return {
    provider,
    keys,
    orders,
    dropNextReply: () => dropReplies++,
    close: () => {
      server.closeAllConnections();
      server.close();
    },
    post: async ({ key, qty = 1, buyer = "B7" }) => {
      const headers = { "content-type": "application/json", "x-buyer": buyer };
      if (key) headers["idempotency-key"] = key;
      try {
        const res = await fetch(url, { method: "POST", headers, body: JSON.stringify({ item: "Cymbidium orchid", qty }) });
        const data = await res.json();
        return { status: res.status, data, replayed: res.headers.get("idempotent-replayed") === "true", retryAfter: res.headers.get("retry-after") };
      } catch {
        return { status: "no reply" };
      }
    },
  };
};

const show = (label, r) => {
  const parts = [String(r.status).padEnd(3)];
  if (r.data?.id) parts.push(`${r.data.id} charge ${r.data.charge}`);
  if (r.data?.error) parts.push(r.data.error);
  if (r.replayed) parts.push("(replayed)");
  if (r.retryAfter) parts.push(`(retry after ${r.retryAfter}s)`);
  console.log(`  ${label.padEnd(22)} ${parts.join("  ")}`);
};

const totals = (shop) => {
  const paid = [...shop.provider.charges.values()].reduce((sum, c) => sum + c.amount, 0);
  console.log(`  orders ${shop.orders.length}  charges ${shop.provider.charges.size}  buyer paid ${rupees(paid)}`);
};

console.log("Part 1. No idempotency key and the reply is lost");
let shop = await startShop("no-keys");
shop.dropNextReply();
show("try 1", await shop.post({}));
show("try 2", await shop.post({}));
totals(shop);
shop.close();

console.log("\nPart 2. The same lost reply with a key");
shop = await startShop("unique");
shop.dropNextReply();
show("try 1", await shop.post({ key: "k-101" }));
show("try 2", await shop.post({ key: "k-101" }));
totals(shop);
shop.close();

console.log("\nPart 3. Every case with keys");
shop = await startShop("unique");
show("first request", await shop.post({ key: "k-101" }));
show("repeat after success", await shop.post({ key: "k-101" }));
const held = shop.provider.hold();
const slow = shop.post({ key: "k-102" });
await held.reached;
show("repeat while running", await shop.post({ key: "k-102" }));
held.release();
show("first one finishes", await slow);
show("same key new body", await shop.post({ key: "k-101", qty: 2 }));
show("card declined", await shop.post({ key: "k-103", qty: 5 }));
show("declined again", await shop.post({ key: "k-103", qty: 5 }));
shop.provider.loseNextReply();
show("provider timed out", await shop.post({ key: "k-104" }));
console.log(`  charges so far         ${shop.provider.charges.size}`);
show("retry after the 503", await shop.post({ key: "k-104" }));
show("no key at all", await shop.post({}));
totals(shop);
const row = shop.keys.get("B7:k-101");
console.log(`  stored row B7:k-101  fingerprint ${row.fingerprint}  status ${row.status}  response ${row.response.status} ${row.response.body.id}  expires in ${row.expiresInHours} hours`);
shop.close();

console.log("\nPart 4. Two retries arrive at the same moment");
for (const mode of ["check-then-insert", "unique"]) {
  shop = await startShop(mode);
  const both = await Promise.all([shop.post({ key: "k-201" }), shop.post({ key: "k-201" })]);
  const statuses = both.map((r) => r.status).sort().join(" and ");
  console.log(`  ${mode.padEnd(18)} statuses ${statuses}  orders ${shop.orders.length}  charges ${shop.provider.charges.size}`);
  shop.close();
}
```

Save the file as idempotency.mjs and run `node idempotency.mjs` in a terminal.

```plaintext
Part 1. No idempotency key and the reply is lost
  try 1                  no reply
  try 2                  201  ord_2 charge ch_2
  orders 2  charges 2  buyer paid ₹2,300

Part 2. The same lost reply with a key
  try 1                  no reply
  try 2                  201  ord_1 charge ch_1  (replayed)
  orders 1  charges 1  buyer paid ₹1,150

Part 3. Every case with keys
  first request          201  ord_1 charge ch_1
  repeat after success   201  ord_1 charge ch_1  (replayed)
  repeat while running   409  a request with this key is still running  (retry after 1s)
  first one finishes     201  ord_2 charge ch_2
  same key new body      422  key already used with a different body
  card declined          402  card declined
  declined again         402  card declined  (replayed)
  provider timed out     503  payment provider timed out
  charges so far         3
  retry after the 503    201  ord_3 charge ch_3
  no key at all          400  Idempotency-Key header is required
  orders 3  charges 3  buyer paid ₹3,450
  stored row B7:k-101  fingerprint 8717dcf5445029cc  status done  response 201 ord_1  expires in 24 hours

Part 4. Two retries arrive at the same moment
  check-then-insert  statuses 201 and 201  orders 2  charges 1
  unique             statuses 201 and 409  orders 1  charges 1
```

Here is what each part of the code does.

1. **makeProvider.** A fake provider that charges each reference once. It can lose a reply after charging or hold a charge.
2. **claim.** Unique mode reads and inserts with no wait between them. Check then insert mode adds a database trip in between.
3. **The fingerprint.** A SHA 256 hash of the method and path and sorted body.
4. **The handler.** Sends 400 and 422 and 409 for the error cases and replays finished keys.
5. **placeOrder.** Uses the scoped key as the provider reference. A 5xx deletes the key row.
6. **dropNextReply.** Finishes the work and then cuts the connection.

Part 1 charged ₹2,300 for one orchid while Part 2 replayed ord_1. The charge count in Part 3 stayed at 3 after the retry of the 503 because the provider knew that reference. In Part 4 check then insert made two orders. The provider key saved the money but two parcels would ship.

Try these changes yourself.

1. Stop deleting the key on a 5xx and watch the retry after the 503 get the old error.
2. Give the provider a fresh reference on each call in check then insert mode and watch Part 4 charge twice.
3. Add a fake clock that drops rows after 24 hours and retry k-101 at hour 25.

---

## 12. Common Mistakes

These mistakes turn keys into decoration.

- Making a fresh key on every retry.
- Checking the key with one query and inserting it with another.
- Keeping keys in one server's memory or sharing them across accounts.
- Ignoring the body so a reused key with a changed cart gets the old answer.
- Expiring keys before clients stop retrying.
- Releasing a key after a 5xx when the charge had no key of its own.

---

## 13. Interview Questions

Payment and order design rounds ask these often.

| Question | Short Answer |
|---|---|
| Why does POST need idempotency keys? | A timed out POST may have run. A blind retry creates a second order or charge. |
| What does the server store per key? | A fingerprint and status and saved response with an expiry. |
| Same key with a different body? | 422. Replaying the old answer would mislead the client. |
| A retry arrives while the first is running? | 409 with Retry After or wait for the first. Never run it twice. |
| How do you stop parallel retries from both running? | A unique constraint on owner and key so only one insert wins. |
| Should 5xx responses be saved? | Usually not. Release the key if side effects rolled back or have keys. |
| How do you make a queue consumer idempotent? | Store message ids under a unique constraint in the same transaction and skip duplicates. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- A timeout hides whether a POST ran.
- One Idempotency-Key per action is reused on every retry.
- The server stores a fingerprint and status and response with an expiry.
- Repeats get a replay or 409 while running or 422 for a changed body.
- A unique constraint stops parallel retries.
- Save successes and business errors but not 5xx. Give charges and messages their own keys.

The next lesson **Retry Mechanism** shows when a client should try again and how long it should wait.
