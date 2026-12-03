# Service-to-Service Communication

*API Design › API Architecture*

Source: https://algorithmxlr8.io/api-design/service-to-service-communication

One order rarely stays inside one service. Stock holds the cards and press queues a print job. Invoice builds a bill and notify sends an SMS. How these services reach each other decides how fast the order feels and what breaks when one of them is down. A service can ask and wait or it can tell the others and move on.

![Orders asks stock and waits then saves an outbox row that a relay publishes to press and invoice and notify](../images/service-to-service-communication/overview.png)

*One call that waits and one event many services hear.*

This lesson covers sync calls and messages and the gap between commands and events. It explains why long chains hurt and how services find and trust each other. Then come request ids and duplicates and the outbox and the mesh. A wedding card printer in Gadag shows what one relay crash printed.

---

## 1. Understanding the Words

These words come up whenever services talk.

- **Synchronous call:** The caller sends a request over REST or gRPC and waits for the answer.
- **Asynchronous message:** The sender hands a message to a broker such as RabbitMQ or Kafka and carries on.
- **Command:** A message that asks one service to do something.
- **Event:** A message that says something already happened.
- **Temporal coupling:** Two services must both be up at the same moment for a task to work.
- **Service discovery:** How a caller finds a live address for another service.
- **Outbox:** A table where a service writes events in the same transaction as its data.

> 💡 **Think of It Like This**
> 
> Think about a film shoot. The director calls out to the cameraman and waits to hear rolling before he says action.
> 
> Other news goes out on the walkie channel. When the next scene moves indoors lights and costume and makeup each act on it without replying. Fetching the blue saree for scene 12 is a job for the costume head alone.
> 
> The clapboard shows scene and take on every shot so the editor can match sound to picture. The script supervisor writes each change in her book before a runner carries it. A team that gets the same note twice checks the scene number and stitches only one costume.
> 
> **Waiting for rolling is a sync call. The walkie news is an event on a topic and the saree job is a command on a queue. The clapboard is the request id. Her book is the outbox and checking the scene number makes an idempotent consumer.**

---

## 2. Ask and Wait or Tell and Move On

Every call between two services is one of these two kinds.

| Concern | Synchronous | Asynchronous |
|---|---|---|
| Other side is down | The call fails now | The message waits in the broker |
| Latency the user feels | Every hop added together | Only the work before the reply |
| Debugging | One request to follow | A flow spread over time |
| Good for | Checks the user must see | Side effects many services share |

The **gRPC** lesson made sync calls fast. This lesson asks when to wait at all.

---

## 3. Commands and Events

Messages come in two kinds and the difference decides who owns the outcome.

| Question | Command | Event |
|---|---|---|
| What it says | Do this | This happened |
| Typical name | SendSms | OrderPlaced |
| Who receives it | Exactly one owner | Zero or many subscribers |
| Can the receiver refuse | Yes | No because it is a fact |

A queue gives each message to one consumer. A topic gives every subscriber its own copy.

![A queue carries commands to one consumer group. A topic carries events and every subscriber group gets a copy](../images/service-to-service-communication/queue-topic.png)

*Commands ride queues and events ride topics.*

Kafka calls each subscriber a consumer group. Copies of one service share a group so each event is handled once per group.

```json
{
  "eventId": "evt_9003",
  "type": "OrderPlaced",
  "version": 1,
  "occurredAt": "2025-11-23T11:05:12Z",
  "orderId": "ORD-8841",
  "design": "D-72",
  "cards": 600,
  "meta": { "requestId": "req_g311", "userId": "fam_311", "source": "orders" }
}
```

Orders publishes this once and never learns who listens. A loyalty service can subscribe later with no change to orders.

---

## 4. Temporal Coupling and the Long Chain

A sync call ties two services together in time. Both must be up and quick at once.

Chains make it worse. Latency adds up hop by hop. Availability multiplies because the request works only when every service works.

![Orders calls stock and press and invoice in turn but notify is down so the family gets 503 after 150 ms](../images/service-to-service-communication/chain.png)

*One sick service at the end fails the whole order.*

| Calls in the Chain | All Work at 99.5% Each | Down in 30 Days |
|---|---|---|
| 1 | 99.50% | About 3.6 hours |
| 4 | 98.01% | About 14.3 hours |
| 10 | 95.11% | About 35.2 hours |

Messages break the time link because the broker holds them. Timeouts and retries and circuit breakers from Module 10 make sync calls safer but cannot wake a dead service.

> **Golden Rule**
> 
> Keep the sync part of a user request short. Anything the user does not need before the reply should travel as a message.

---

## 5. Finding Each Other

Service copies start and stop all day and their IP addresses change. A **service registry** such as Consul or Eureka holds the live addresses and health checks drop dead ones.

- **Client Side Discovery**: The caller asks the registry for every stock copy and picks one itself. One hop less but each caller needs the library.
- **Server Side Discovery**: The caller sends to one stable name. A load balancer or proxy picks the copy.

Kubernetes gives server side discovery out of the box. Each Service gets a DNS name and kube proxy spreads connections across healthy pods.

```plaintext
stock.cards-prod.svc.cluster.local

stock               the Service name
cards-prod          the namespace
svc.cluster.local   the cluster domain
```

With **client side load balancing** the caller holds the list and spreads requests by round robin. gRPC needs it because one HTTP/2 connection carries every call and a connection balancer pins it to one pod. A headless Service returns every pod address instead.

---

## 6. Who Is Calling

Being inside the network proves nothing because a hacked pod is inside too. Check an identity on every call.

- **mTLS:** Both sides show a certificate. Stock reads the caller identity `spiffe://cluster.local/ns/cards-prod/sa/orders` and checks an allow list so orders may create holds and notify may not.
- **Service token:** A short lived token from the client credentials flow in the **OAuth 2.0** lesson. Its audience is stock so no other service accepts it.

Certificates expire within hours or days so many teams let a mesh issue and rotate them.

---

## 7. Passing the Request Id and the User Along

One tap can touch five services. Two things must travel with it.

```plaintext
POST /holds HTTP/1.1
Host: stock.cards-prod.svc.cluster.local
X-Request-Id: req_g311
Authorization: Bearer <short lived service token for orders>
X-User-Context: <signed token that says user fam_311>
Content-Type: application/json

{"orderId": "ORD-8841", "design": "D-72", "cards": 600}
```

- **Request id:** Copy it from the incoming request to every outgoing call and event and log it on every line. Module 14 builds distributed tracing on this habit.
- **User identity:** Pass it as a signed token. A bare user id header is safe only when mTLS proved a trusted caller.
- **Both together:** The service identity says who is calling and the user token says on whose behalf. Stock needs both.

---

## 8. Duplicates Are Normal

Brokers promise **at least once delivery** and not only once. A message comes back when a consumer crashes before its acknowledgement or the acknowledgement is lost or a relay republishes.

Kafka transactions give exactly once only inside Kafka. Across a broker and your database the answer is redelivery plus an idempotent consumer.

```js
const client = await pool.connect();
try {
  await client.query("BEGIN");
  const fresh = await client.query(
    "INSERT INTO processed_events (event_id) VALUES ($1) ON CONFLICT DO NOTHING",
    [evt.eventId],
  );
  if (fresh.rowCount === 1) {
    await client.query(
      "INSERT INTO print_jobs (order_id, cards) VALUES ($1, $2)",
      [evt.orderId, evt.cards],
    );
  }
  await client.query("COMMIT");
  await msg.ack();
} catch (err) {
  await client.query("ROLLBACK");
  throw err;
} finally {
  client.release();
}
```

The event id and the print job commit together and the acknowledgement follows. The **Idempotency** lesson used the same idea for client retries.

> **Golden Rule**
> 
> Assume every message can arrive twice. Check the event id before you act.

---

## 9. The Outbox Pattern

A service often saves data and publishes an event about it. No transaction spans the database and the broker. A crash between the two loses the event or announces an order that never saved. The **Asynchronous APIs** lesson met this with job rows.

1. Write the order row and an outbox row with the event in one transaction.
2. A relay publishes unsent rows in order and marks each one sent after the broker confirms.
3. A crash before marking sends a row again so consumers stay idempotent.

```sql
CREATE TABLE outbox (
  id BIGSERIAL PRIMARY KEY,
  event_id TEXT UNIQUE NOT NULL,
  topic TEXT NOT NULL,
  payload JSONB NOT NULL,
  sent_at TIMESTAMPTZ
);
```

Change data capture with Debezium can replace the polling relay by reading the database log.

---

## 10. The Service Mesh Sidecar

A mesh moves the plumbing of this lesson out of your code.

Each pod gets a sidecar proxy such as Envoy and your service talks plain HTTP to localhost. The sidecar handles discovery and balancing and mTLS and retries and metrics. Istio and Linkerd are common meshes. The price is an extra hop per call and one more system to run. A small team with five services often needs only a library and Kubernetes DNS.

---

## 11. Choosing Sync or Async for a Call

Start with one question. Does the caller need the answer before it can reply?

![Use a sync call with a timeout only when the reply needs the answer within two hops. Otherwise send an event or a command](../images/service-to-service-communication/decision.png)

*Wait only for what the reply needs.*

| Call From Orders | Choice | Why |
|---|---|---|
| Check card stock for design D-72 | Sync | The family must know before paying |
| Queue the print job | Event | Press works in its own time |
| Send the order SMS | Event | It must happen even when SMS is slow |
| Resend one proof to a family | Command | One owner does one job |

---

## 12. A Real Story: The Wedding Cards Printed Twice

Gadag is a town in north Karnataka about sixty kilometres east of Hubballi.

A family business there has printed wedding cards for three generations and began selling online in 2024. Owner Iranna Sankanur runs the presses and developer Rakshita Mudgal built the backend as five services. In season it ships about 1,400 orders a month of 300 to 1,000 cards each.

At first orders called stock and press and invoice and notify in a row before answering. On a Sunday in November 2025 the SMS provider behind notify began to fail. Every order failed at the last step and 212 families saw an error over ninety minutes. Their retries left holds and print jobs for orders that never existed.

Rakshita kept only the stock hold synchronous and moved the rest to an outbox and a topic. Orders answered in about 40 ms and the next notify outage failed nothing.

Two weeks later a deploy killed the relay just after it published a batch of 23 events. It marked batches sent only at the end so the restart published all 23 again. Press made a second job for each and the night shift printed them. About 14,000 cards with couples' names went to scrap.

![The restarted relay sends 23 events again and press prints about 14,000 named cards twice until it checks each event id](../images/service-to-service-communication/story.png)

*The relay did its job. Press trusted every copy.*

Rakshita fixed the consumers that week.

> 💡 **Step by Step**
> 
> - Press saves the event id and the print job in one transaction and skips seen ids.
> - A unique key on order id in the print jobs table became a second guard.
> - Invoice and notify got the same check.
> - The relay marks each row sent right after the broker confirms.
> - A test kills the relay after a publish and counts print jobs per order.

In the January 2026 season the relay restarted eleven times. Press skipped 64 repeated events and printed every order once.

---

## 13. Run Both Paths and Two Crashes in Node.js

This demo plays the lesson in memory with a fixed fake cost for every hop.

The code needs Node.js 18 or newer and uses no packages.

```js
const COST = { orders: 10, stock: 30, press: 45, invoice: 60, notify: 25 };
const DOWN_MS = 5;
const UPTIME = 0.995;
const CHAIN = [
  ["stock", "POST /holds"],
  ["press", "POST /print-jobs"],
  ["invoice", "POST /invoices"],
  ["notify", "POST /sms"],
];

const counters = { req: 100, order: 500, evt: 9000, job: 0, inv: 0 };
const nextId = (key, prefix) => `${prefix}${++counters[key]}`;
const say = (...parts) => console.log(parts.join(" "));

const system = ({ idempotent }) => {
  const up = { stock: true, press: true, invoice: true, notify: true };
  const db = { orders: new Map(), outbox: [], holds: [], jobs: [], invoices: [], handled: new Set() };
  const queues = { press: [], invoice: [], notify: [] };

  const makeJob = (orderId, cards) => {
    const job = { id: nextId("job", "PJ-"), orderId, cards };
    db.jobs.push(job);
    return job;
  };
  const makeInvoice = (orderId) => {
    const inv = { id: nextId("inv", "INV-"), orderId };
    db.invoices.push(inv);
    return inv;
  };

  const handlers = {
    stock: (headers, body) => (db.holds.push(body.orderId), 200),
    press: (headers, body) => (makeJob(body.orderId, body.cards), 201),
    invoice: (headers, body) => (makeInvoice(body.orderId), 201),
    notify: () => 200,
  };

  const call = (headers, to, path, body) => {
    const status = up[to] ? handlers[to](headers, body) : 503;
    const ms = up[to] ? COST[to] : DOWN_MS;
    say(`  ${headers["x-request-id"]} orders -> ${to.padEnd(7)} ${path.padEnd(16)} ${String(ms).padStart(3)} ms  ${status}`);
    if (body.show) say(`  ${to} saw ${headers["x-request-id"]} from service ${headers.caller} for user ${headers.user}`);
    return { status, ms };
  };

  const newRequest = (user) => ({ "x-request-id": nextId("req", "req_g"), caller: "orders", user });

  const placeSync = (user, cards, show = false) => {
    const headers = newRequest(user);
    const orderId = nextId("order", "ORD-");
    let ms = COST.orders;
    for (const [to, path] of CHAIN) {
      const res = call(headers, to, path, { orderId, cards, show: show && to === "stock" });
      ms += res.ms;
      if (res.status >= 500) {
        say(`  ${orderId} failed with 503 after ${ms} ms`);
        const holds = db.holds.filter((id) => id === orderId).length;
        const jobs = db.jobs.filter((j) => j.orderId === orderId).length;
        const invoices = db.invoices.filter((i) => i.orderId === orderId).length;
        say(`  left behind for ${orderId}: ${holds} stock hold and ${jobs} print job and ${invoices} invoice`);
        return;
      }
    }
    db.orders.set(orderId, { user, cards });
    say(`  ${orderId} placed in ${ms} ms`);
  };

  const holdStock = (user, cards) => {
    const headers = newRequest(user);
    const orderId = nextId("order", "ORD-");
    const res = call(headers, "stock", "POST /holds", { orderId, cards });
    return { headers, orderId, ms: COST.orders + res.ms };
  };

  const placeAsync = (user, cards) => {
    const { headers, orderId, ms } = holdStock(user, cards);
    const event = { eventId: nextId("evt", "evt_"), type: "OrderPlaced", orderId, cards, user, requestId: headers["x-request-id"] };
    db.orders.set(orderId, { user, cards });
    db.outbox.push({ event, sent: false });
    say(`  commit ${orderId} and outbox row ${event.eventId} in one transaction`);
    say(`  ${orderId} placed in ${ms} ms`);
    return orderId;
  };

  const placeWithoutOutbox = (user, cards) => {
    const { orderId } = holdStock(user, cards);
    db.orders.set(orderId, { user, cards });
    say(`  saved ${orderId} then the process died before it could publish`);
    return orderId;
  };

  const consumers = {
    press: (evt) => {
      const job = makeJob(evt.orderId, evt.cards);
      say(`  press   got ${evt.eventId} -> ${job.id} for ${evt.orderId} (${evt.cards} cards)`);
    },
    invoice: (evt) => say(`  invoice got ${evt.eventId} -> ${makeInvoice(evt.orderId).id}`),
    notify: (evt) => say(`  notify  got ${evt.eventId} -> SMS to ${evt.user} (${evt.requestId})`),
  };

  const consume = (group, evt) => {
    const key = `${group}:${evt.eventId}`;
    if (idempotent && db.handled.has(key)) return say(`  ${group.padEnd(7)} skipped ${evt.eventId} already handled`);
    db.handled.add(key);
    consumers[group](evt);
  };

  const deliver = () => {
    for (const group of Object.keys(queues)) {
      while (queues[group].length && up[group]) {
        consume(group, queues[group][0]);
        queues[group].shift();
      }
      if (queues[group].length) say(`  ${group.padEnd(7)} is down so ${queues[group].length} event waits in its queue`);
    }
  };

  const relay = ({ dieAfterPublish = false } = {}) => {
    const unsent = db.outbox.filter((row) => !row.sent);
    say(`  relay found ${unsent.length} unsent outbox row`);
    for (const row of unsent) {
      for (const group of Object.keys(queues)) queues[group].push(row.event);
      say(`  relay published ${row.event.eventId} to order.placed`);
      if (dieAfterPublish) return say(`  relay died before marking ${row.event.eventId} as sent`);
      row.sent = true;
    }
  };

  const jobsFor = (orderId) => db.jobs.filter((j) => j.orderId === orderId);

  return { up, placeSync, placeAsync, placeWithoutOutbox, deliver, relay, jobsFor };
};

say("1. Sync chain with every service up");
const a = system({ idempotent: true });
a.placeSync("fam_311", 600, true);

say("");
say("2. Sync chain with notify down");
a.up.notify = false;
a.placeSync("fam_312", 400);
for (const n of [1, 4, 10]) {
  const works = UPTIME ** n;
  const hours = ((1 - works) * 30 * 24).toFixed(1);
  say(`  chain of ${String(n).padStart(2)} at 99.5% each: ${(works * 100).toFixed(2)}% works and ${hours} hours down in 30 days`);
}

say("");
say("3. Outbox and topic with notify still down");
const b = system({ idempotent: true });
b.up.notify = false;
b.placeAsync("fam_313", 500);
b.relay();
b.deliver();
say("  notify is back up");
b.up.notify = true;
b.deliver();

say("");
say("4. A crash right after saving the order");
const c = system({ idempotent: true });
const lost = c.placeWithoutOutbox("fam_314", 300);
say(`  no outbox: print jobs for ${lost} = ${c.jobsFor(lost).length}`);
const kept = c.placeAsync("fam_315", 800);
say("  the process died before the relay ran");
c.relay();
c.deliver();
say(`  outbox: print jobs for ${kept} = ${c.jobsFor(kept).length}`);

for (const [step, idempotent, user] of [[5, false, "fam_316"], [6, true, "fam_317"]]) {
  say("");
  say(`${step}. Relay dies after publish with ${idempotent ? "idempotent" : "naive"} consumers`);
  const s = system({ idempotent });
  const id = s.placeAsync(user, 600);
  s.relay({ dieAfterPublish: true });
  s.deliver();
  say("  relay restarts");
  s.relay();
  s.deliver();
  const jobs = s.jobsFor(id);
  say(`  print jobs for ${id} = ${jobs.length} and cards printed = ${jobs.reduce((t, j) => t + j.cards, 0)}`);
}
```

Save the file as service_to_service.mjs and run `node service_to_service.mjs` in a terminal.

```plaintext
1. Sync chain with every service up
  req_g101 orders -> stock   POST /holds       30 ms  200
  stock saw req_g101 from service orders for user fam_311
  req_g101 orders -> press   POST /print-jobs  45 ms  201
  req_g101 orders -> invoice POST /invoices    60 ms  201
  req_g101 orders -> notify  POST /sms         25 ms  200
  ORD-501 placed in 170 ms

2. Sync chain with notify down
  req_g102 orders -> stock   POST /holds       30 ms  200
  req_g102 orders -> press   POST /print-jobs  45 ms  201
  req_g102 orders -> invoice POST /invoices    60 ms  201
  req_g102 orders -> notify  POST /sms          5 ms  503
  ORD-502 failed with 503 after 150 ms
  left behind for ORD-502: 1 stock hold and 1 print job and 1 invoice
  chain of  1 at 99.5% each: 99.50% works and 3.6 hours down in 30 days
  chain of  4 at 99.5% each: 98.01% works and 14.3 hours down in 30 days
  chain of 10 at 99.5% each: 95.11% works and 35.2 hours down in 30 days

3. Outbox and topic with notify still down
  req_g103 orders -> stock   POST /holds       30 ms  200
  commit ORD-503 and outbox row evt_9001 in one transaction
  ORD-503 placed in 40 ms
  relay found 1 unsent outbox row
  relay published evt_9001 to order.placed
  press   got evt_9001 -> PJ-3 for ORD-503 (500 cards)
  invoice got evt_9001 -> INV-3
  notify  is down so 1 event waits in its queue
  notify is back up
  notify  got evt_9001 -> SMS to fam_313 (req_g103)

4. A crash right after saving the order
  req_g104 orders -> stock   POST /holds       30 ms  200
  saved ORD-504 then the process died before it could publish
  no outbox: print jobs for ORD-504 = 0
  req_g105 orders -> stock   POST /holds       30 ms  200
  commit ORD-505 and outbox row evt_9002 in one transaction
  ORD-505 placed in 40 ms
  the process died before the relay ran
  relay found 1 unsent outbox row
  relay published evt_9002 to order.placed
  press   got evt_9002 -> PJ-4 for ORD-505 (800 cards)
  invoice got evt_9002 -> INV-4
  notify  got evt_9002 -> SMS to fam_315 (req_g105)
  outbox: print jobs for ORD-505 = 1

5. Relay dies after publish with naive consumers
  req_g106 orders -> stock   POST /holds       30 ms  200
  commit ORD-506 and outbox row evt_9003 in one transaction
  ORD-506 placed in 40 ms
  relay found 1 unsent outbox row
  relay published evt_9003 to order.placed
  relay died before marking evt_9003 as sent
  press   got evt_9003 -> PJ-5 for ORD-506 (600 cards)
  invoice got evt_9003 -> INV-5
  notify  got evt_9003 -> SMS to fam_316 (req_g106)
  relay restarts
  relay found 1 unsent outbox row
  relay published evt_9003 to order.placed
  press   got evt_9003 -> PJ-6 for ORD-506 (600 cards)
  invoice got evt_9003 -> INV-6
  notify  got evt_9003 -> SMS to fam_316 (req_g106)
  print jobs for ORD-506 = 2 and cards printed = 1200

6. Relay dies after publish with idempotent consumers
  req_g107 orders -> stock   POST /holds       30 ms  200
  commit ORD-507 and outbox row evt_9004 in one transaction
  ORD-507 placed in 40 ms
  relay found 1 unsent outbox row
  relay published evt_9004 to order.placed
  relay died before marking evt_9004 as sent
  press   got evt_9004 -> PJ-7 for ORD-507 (600 cards)
  invoice got evt_9004 -> INV-7
  notify  got evt_9004 -> SMS to fam_317 (req_g107)
  relay restarts
  relay found 1 unsent outbox row
  relay published evt_9004 to order.placed
  press   skipped evt_9004 already handled
  invoice skipped evt_9004 already handled
  notify  skipped evt_9004 already handled
  print jobs for ORD-507 = 1 and cards printed = 600
```

Here is what each part of the code does.

1. **call.** One sync hop carrying the request id and caller and user. A down service answers 503 after 5 ms.
2. **placeSync.** Calls all four services in a row and stops at the first failure.
3. **placeAsync.** Holds stock and then saves the order with its outbox row.
4. **relay.** Copies unsent rows into one queue per group and marks them sent unless told to die first.
5. **deliver and consume.** A group drains its queue only while up and removes a message after the work. Idempotent mode remembers each group and event id.

Notice that the failed sync order still left a hold and a print job and an invoice. The outbox order answered in 40 ms with notify down. Without the outbox the crashed order never reached press. The naive consumers printed 1,200 cards for a 600 card order.

Try these changes yourself.

1. Mark press down in step 3 and watch invoice still run.
2. Set `UPTIME` to 0.999 and compare the chain of ten.
3. Make only press idempotent in step 5 and count the SMS messages.

---

## 14. Common Mistakes

These mistakes turn a set of services into a fragile chain.

- Calling four services in a row inside one user request.
- Hard coding the IP addresses of other services.
- Trusting a call because it came from inside the network.
- Dropping the request id at the broker.
- Acknowledging a message before the work commits.
- Saving data and publishing its event as two separate steps.

---

## 15. Interview Questions

These questions check whether you can design the links between services.

| Question | Short Answer |
|---|---|
| Sync or async between services? | Sync waits for a reply and needs both sides up. Async leaves a message on a broker for later. |
| Command or event? | A command asks one owner to act. An event states a fact for any number of subscribers. |
| What is temporal coupling? | Both services must be up at once. Long sync chains add latency and multiply failures. |
| Five services in a chain at 99.5% each. How available is the request? | About 97.5% since 0.995 to the power 5 is 0.975. |
| Client side or server side discovery? | Client side asks the registry and picks a copy. Server side calls a stable name and a balancer picks. |
| How do services prove who they are? | mTLS certificates with an allow list or short lived service tokens with an audience. |
| Why must consumers be idempotent? | Delivery is at least once so a message can arrive twice after a crash. |
| What does the outbox pattern solve? | Saving data and its event in one transaction. A relay publishes later. |

---

## 16. Quick Revision

Here is the whole lesson in a few lines.

- Sync calls wait for a reply and messages let the sender move on.
- Commands go to one owner and events reach every subscriber.
- Long sync chains add latency and multiply failure.
- A registry or Kubernetes DNS finds services.
- mTLS or service tokens prove which service is calling.
- The request id and a signed user token travel on every hop.
- Consumers check event ids because delivery is at least once.
- The outbox saves data and its event together and a sidecar mesh can carry the plumbing.

The next lesson **API Aggregation** shows how one endpoint gathers answers from several services into a single reply.
