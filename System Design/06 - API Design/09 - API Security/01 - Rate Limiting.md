# Rate Limiting

*API Design › API Security*

Source: https://algorithmxlr8.io/api-design/rate-limiting

An API without a rate limit trusts every caller to behave. One app stuck in a retry loop or one script guessing passwords can eat the capacity meant for everyone. A rate limit caps how many requests one caller may make in a period of time. It is one of the cheapest guards an API can have.

![The API picks a limit key and checks a shared counter in Redis. Under the limit the call is served with RateLimit headers and over it the answer is 429](../images/rate-limiting/overview.png)

*Every call is counted against a key before any real work starts.*

This lesson covers why limits exist and what to count by. It compares five algorithms and shows the headers clients read and how to count across many servers. A story from a bus booking startup in Chiplun shows an IP limit that blocked real riders and let scrapers through. Then you will build three limiters in plain JavaScript.

---

## 1. Understanding the Words

These terms come up in every rate limit discussion.

- **Rate limit:** A cap on requests per caller in a time window such as 100 a minute.
- **Limit key:** What you count by such as an API key or user id or IP address.
- **Window and quota:** The stretch of time one count covers and the calls allowed in it.
- **NAT:** Many devices sharing one public IP address.

> 💡 **Think of It Like This**
> 
> Think about the water ATM in a small town. Each family card gets 20 litres a day. Tap it again and the screen says come back after 6 AM.
> 
> The machine counts by card and not by house so a joint family with three cards is never short. The hotel pays for a bigger card and the panchayat tanker fills with no limit. All six machines read one central balance or people would simply walk to the next one.
> 
> **The card is the limit key and 20 litres a day is the quota. The screen message is a 429 and 6 AM is Retry-After. Counting by card avoids the NAT trap. The hotel card is a paid plan and the tanker is an allow list. The central balance is a shared counter in Redis.**

---

## 2. Why APIs Need Rate Limits

Every limit protects something. Know what it is before you pick a number.

| Reason | Without a Limit | Limit That Helps |
|---|---|---|
| Brute force | Thousands of password or OTP guesses on one account | Failures per account and per IP |
| Scraping | A rival copies every price every few seconds | Calls per user or key |
| Cost | A bot triggers paid SMS or AI calls | Sends per phone plus an app wide budget |
| Fairness | One noisy client starves the rest | A budget per key or tenant |
| Database | Heavy searches slow every page | Tighter limits on costly routes |

---

## 3. What to Count By

The limit key decides who shares a budget.

| Limit Key | Good For | Watch Out For |
|---|---|---|
| API key | Partners and servers | A leaked key spends the owner's budget |
| User id | Logged in traffic | Works only after login |
| IP address | Anonymous calls and floods | Shared and rotating addresses |
| Tenant | Fairness between companies | Big tenants may need their own number |
| Phone or device | OTP sends and resets | Attackers change numbers |

IP only limits fail both ways on Indian networks.

- **Real Users Get Blocked**: Mobile carriers put thousands of phones behind a few public IPv4 addresses with carrier grade NAT. Campus and office Wi Fi share one address too.
- **Attackers Walk Around It**: Cloud and proxy networks give a script hundreds of cheap addresses that each stay under the limit. Limit IPv6 by its /64 prefix because one device can hold many addresses.

Take the client IP only from your own load balancer because a client can write anything in X-Forwarded-For.

> **Golden Rule**
> 
> Count by who is calling and not by where the packet came from. Keep IP limits for anonymous calls and as a high flood guard.

---

## 4. The Five Algorithms

All five decide whether a call may pass now. They differ in memory and accuracy and bursts.

**Fixed window.** One counter per key per minute that expires when the minute ends. It is the cheapest option and its weak spot is the window edge.

![A limit of 100 a minute. 100 calls at 10:00:59 and 100 more right after the reset at 10:01:00 make 200 calls within two seconds](../images/rate-limiting/edge-burst.png)

*Twice the limit slips through at every boundary.*

Clients also learn the reset time and retry together at second zero.

**Sliding window log.** Store every call time in a sorted set and count those inside the last window. It is exact but a limit of 1,000 a minute stores up to 1,000 entries per key.

**Sliding window counter.** Keep this window's count and the last one's. Weight the old count by how much of it still overlaps.

![80 calls last minute and 30 so far. At 15 seconds 75 percent of the old window overlaps so the estimate is 60 plus 30 which is 90 and the call passes](../images/rate-limiting/sliding-counter.png)

*Two numbers give a smooth estimate of the last minute.*

It assumes old calls were spread evenly so it is an estimate. Cloudflare has written that the error on its traffic was tiny.

**Token bucket.** A bucket holds up to N tokens and refills at a steady rate. Each call takes one and an empty bucket means 429. Bursts up to N pass while the average stays at the refill rate. AWS API Gateway and Stripe describe their limits this way.

![Two tokens drip in every second up to 10. A call that finds a token takes it and is served. A call that finds none gets 429](../images/rate-limiting/token-bucket.png)

*Bursts up to the bucket size and then a steady rate.*

**Leaky bucket.** Calls join a queue that drains at a fixed rate and a full queue refuses new ones. NGINX `limit_req` follows this model. Queueing belongs to the next lesson.

| Algorithm | Stores per Key | Bursts | Best For |
|---|---|---|---|
| Fixed window | One counter | Double at the edge | Daily or monthly quotas |
| Sliding log | Every timestamp | None | Small exact limits |
| Sliding counter | Two counters | Smoothed | General limits at scale |
| Token bucket | Tokens and a time | Up to the bucket size | Public APIs with bursts |
| Leaky bucket | A queue | Flattened | Guarding a slow backend |

---

## 5. Tighter Limits for Costly Endpoints

A seat search may run five queries while a profile read runs one. Give risky and costly routes their own smaller budget on top of the general one.

| Endpoint | Count By | Example |
|---|---|---|
| POST /login | Account and IP | 5 failures in 15 minutes |
| POST /otp/send | Phone and device | 3 in 15 minutes |
| GET /search | User or key | 20 a minute |
| POST /exports | User or tenant | 5 an hour |

Add a global OTP cap too so a bot that rotates numbers still hits a ceiling.

---

## 6. Telling the Client Where It Stands

Earlier lessons covered 429 and Retry-After. The new part is working out the wait. A fixed window waits for the window to end and a token bucket waits for one token.

An IETF draft also lets clients see their budget on every response. RateLimit-Policy names the rule with quota q and window w. RateLimit gives the remaining calls r and the seconds to reset t.

```plaintext
HTTP/1.1 200 OK
RateLimit-Policy: "free";q=5;w=60
RateLimit: "free";r=1;t=42

HTTP/1.1 429 Too Many Requests
RateLimit-Policy: "free";q=5;w=60
RateLimit: "free";r=0;t=42
Retry-After: 42
Content-Type: application/json

{"error":"rate_limited","detail":"Free plan allows 5 seat searches a minute","retryAfter":42}
```

Many APIs still send older X-RateLimit headers as GitHub does. The draft has renamed fields between versions so check the latest before you ship.

---

## 7. Counting Across Many Servers

Memory counters break once several servers sit behind a load balancer.

![One key sends 400 calls in a minute. Four servers each count 100 so all 400 pass a limit of 100](../images/rate-limiting/distributed.png)

*Separate counters multiply the limit.*

Adding servers raises it again and a restart wipes the counts. Every server must ask one shared store. Redis is the usual choice because it runs commands one at a time.

Reading the count and then writing count plus one is a race because two servers can both read 4 and both write 5. INCR adds and returns the new value in one atomic step. Sending EXPIRE as a second command is a trap too because a crash in between leaves a key that never expires. A small Lua script does both in one step. This one uses the ioredis client.

```js
const FIXED_WINDOW = `
local n = redis.call("INCR", KEYS[1])
if n == 1 then redis.call("EXPIRE", KEYS[1], ARGV[1]) end
return n`;

async function allow(redis, apiKey, limit) {
  const minute = Math.floor(Date.now() / 60000);
  const count = await redis.eval(FIXED_WINDOW, 1, `rl:${apiKey}:${minute}`, 60);
  return count <= limit;
}
```

A token bucket script works the same way with tokens and a time. Also decide what happens when Redis is down. Most routes fail open so a limiter outage is not an API outage. Login and OTP often fail closed.

> **Golden Rule**
> 
> Count in one shared place with one atomic step. A limit counted per server is only a suggestion.

---

## 8. Gateway or App and Who Gets What

Most real systems limit at both the edge and the app.

- **At the Gateway**: Kong or NGINX or a cloud gateway refuses floods before they reach your servers. It knows the IP and key but rarely the plan or a phone number in the body.
- **In the App**: Your code knows the user and plan and the real cost of each route. It can limit OTP per phone and exports per tenant.

Plans set the numbers. Free might get 60 calls a minute and Pro 600. Read the plan at request time so an upgrade works at once. Put internal callers such as a payment callback on an allow list by their signed service identity and never by an IP range.

Then watch the limits.

- Chart 429 answers by key and route and rule.
- Alert when refusals jump or a global budget runs low.
- Run a new limit in log only mode before enforcing it.

---

## 9. A Real Story: The Ganpati Rush That Blocked Real Riders

Chiplun sits on the Mumbai Goa highway in Ratnagiri district. Before Ganpati lakhs of Konkan families travel home from Mumbai and Pune.

A startup there sells seats on private sleeper buses for these routes. Founder Prajakta Shirke knew the festival week made or broke the year. Developer Akshay Parab had one rule of 100 calls a minute per IP address. Each of the four app servers counted in its own memory.

The evening operators released 120 extra buses it failed three ways. At 8 PM 27 percent of real seat searches got 429 because riders on mobile data shared carrier addresses. One chawl committee in Lalbaug was booking for 60 families over one Wi Fi line.

Resellers scraped seat maps from about 400 cloud addresses that each stayed under the limit. Database CPU sat at 97 percent. At 2 AM a bot started hitting `POST /otp/send` with random numbers and sent 2.1 lakh texts by morning. At about 20 paise each that cost ₹42,000. Logs also showed one address making 380 calls in a minute because each server counted only its share.

> 💡 **Step by Step**
> 
> - He moved every counter into one Redis behind a Lua script.
> - Logged in riders got a token bucket of 30 refilling one token a second. Calls before login were counted by device id.
> - The IP rule moved to the gateway as a flood guard at 2,000 a minute.
> - OTP sends were capped at 3 per phone number in 15 minutes with a paging alert past 6,000 texts an hour.
> - Seat maps got 20 calls a minute per rider and resellers moved to paid API keys.
> - Responses carried RateLimit and Retry-After so the app showed a countdown.
> - The operators' seat sync went on an allow list by its service key.

![Refused searches fell from 27 to under 0.3 percent. CPU fell from 97 to 51 percent and the nightly SMS bill from ₹42,000 to about ₹1,100](../images/rate-limiting/story.png)

*Counting the right thing in one place fixed all three problems.*

Prajakta's support phone stayed quiet through the whole festival week.

---

## 10. Build Three Rate Limiters in Node.js

This demo builds three limiters on a fake clock so the output never changes. Then it serves a small seat search API with plans and headers.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const fixedWindow = (limit, windowMs) => {
  const counts = new Map();
  return (key, now) => {
    const start = Math.floor(now / windowMs) * windowMs;
    const id = `${key}:${start}`;
    const n = (counts.get(id) ?? 0) + 1;
    counts.set(id, n);
    return { ok: n <= limit, limit, remaining: Math.max(0, limit - n), reset: Math.ceil((start + windowMs - now) / 1000) };
  };
};

const slidingCounter = (limit, windowMs) => {
  const counts = new Map();
  return (key, now) => {
    const win = Math.floor(now / windowMs);
    const prev = counts.get(`${key}:${win - 1}`) ?? 0;
    const cur = counts.get(`${key}:${win}`) ?? 0;
    const weight = 1 - (now - win * windowMs) / windowMs;
    if (prev * weight + cur + 1 > limit) return { ok: false };
    counts.set(`${key}:${win}`, cur + 1);
    return { ok: true };
  };
};

const tokenBucket = (capacity, perSecond) => {
  const buckets = new Map();
  return (key, now) => {
    const b = buckets.get(key) ?? { tokens: capacity, at: now };
    b.tokens = Math.min(capacity, b.tokens + ((now - b.at) / 1000) * perSecond);
    b.at = now;
    buckets.set(key, b);
    if (b.tokens < 1) return { ok: false, retry: Math.ceil((1 - b.tokens) / perSecond) };
    b.tokens -= 1;
    return { ok: true };
  };
};

const makeAll = () => [
  ["fixed window", fixedWindow(5, 10000)],
  ["sliding window counter", slidingCounter(5, 10000)],
  ["token bucket", tokenBucket(5, 0.5)],
];

console.log("== The window edge with a limit of 5 calls per 10 seconds");
console.log("5 calls at 9.9 s and 5 more at 10.1 s");
for (const [name, limiter] of makeAll()) {
  const times = [9900, 9900, 9900, 9900, 9900, 10100, 10100, 10100, 10100, 10100];
  const results = times.map((t) => limiter("app_1", t));
  const allowed = results.filter((r) => r.ok).length;
  const retry = results.at(-1).retry ? `  retry in ${results.at(-1).retry} s` : "";
  console.log(`${name.padEnd(24)}allowed ${allowed} of 10${retry}`);
}

console.log("\n== Two calls every second for 20 seconds (+ allowed and x refused)");
for (const [name, limiter] of makeAll()) {
  const marks = [];
  for (let t = 0; t < 20000; t += 500) marks.push(limiter("app_1", t).ok ? "+" : "x");
  const pairs = marks.join("").match(/../g).join(" ");
  console.log(`${name.padEnd(24)}${pairs}  total ${marks.filter((m) => m === "+").length}`);
}

console.log("\n== Three passengers behind one shared mobile address with a limit of 4 a minute");
const passengers = [["asha", "100.64.9.21"], ["bilal", "100.64.9.21"], ["chitra", "100.64.9.21"]];
for (const by of ["IP", "user"]) {
  const limiter = fixedWindow(4, 60000);
  const line = passengers.map(([user, ip]) => {
    const codes = [0, 1].map(() => (limiter(by === "IP" ? ip : user, 5000).ok ? 200 : 429));
    return `${user} ${codes.join(" ")}`;
  });
  console.log(`limit by ${by.padEnd(6)}${line.join("   ")}`);
}

const fakeRedis = () => {
  const data = new Map();
  const hop = () => new Promise((r) => setImmediate(r));
  return {
    get: async (k) => { await hop(); return data.get(k) ?? 0; },
    set: async (k, v) => { await hop(); data.set(k, v); },
    incr: async (k) => { await hop(); const n = (data.get(k) ?? 0) + 1; data.set(k, n); return n; },
  };
};

console.log("\n== One key sends 20 calls across 4 servers with a limit of 5 a minute");
const servers = [0, 1, 2, 3].map(() => fixedWindow(5, 60000));
const alone = Array.from({ length: 20 }, (_, i) => servers[i % 4]("k_77", 1000).ok).filter(Boolean).length;
console.log(`each server counts alone      allowed ${alone}`);
const r1 = fakeRedis();
const racy = await Promise.all(Array.from({ length: 20 }, async () => {
  const n = await r1.get("rl:k_77:0");
  await r1.set("rl:k_77:0", n + 1);
  return n + 1 <= 5;
}));
console.log(`shared store with GET then SET allowed ${racy.filter(Boolean).length}`);
const r2 = fakeRedis();
const atomic = await Promise.all(Array.from({ length: 20 }, async () => (await r2.incr("rl:k_77:0")) <= 5));
console.log(`shared store with INCR        allowed ${atomic.filter(Boolean).length}`);

let now = 0;
const KEYS = { k_free_31: "free", k_paid_08: "paid", k_sync_01: "internal" };
const ALLOW = new Set(["internal"]);
const PLANS = { free: fixedWindow(5, 60000), paid: fixedWindow(60, 60000) };
const otp = fixedWindow(3, 900000);

const limited = (res, policy, r) => {
  res.setHeader("RateLimit-Policy", `"${policy}";q=${r.limit};w=${policy === "otp" ? 900 : 60}`);
  res.setHeader("RateLimit", `"${policy}";r=${r.remaining};t=${r.reset}`);
  if (r.ok) return false;
  res.writeHead(429, { "Retry-After": String(r.reset), "Content-Type": "application/json" });
  res.end(JSON.stringify({ error: "rate_limited", retryAfter: r.reset }));
  return true;
};

const server = http.createServer(async (req, res) => {
  const plan = KEYS[req.headers["x-api-key"]];
  if (!plan) return res.writeHead(401).end();
  if (req.url === "/otp/send") {
    let body = "";
    for await (const chunk of req) body += chunk;
    if (limited(res, "otp", otp(`otp:${JSON.parse(body).phone}`, now))) return;
  } else if (!ALLOW.has(plan) && limited(res, plan, PLANS[plan](req.headers["x-api-key"], now))) return;
  res.writeHead(200, { "Content-Type": "application/json" }).end('{"ok":true}');
});
await new Promise((r) => server.listen(0, r));
const base = `http://127.0.0.1:${server.address().port}`;
const call = async (key, path = "/seats?route=mumbai-chiplun", body) => {
  const res = await fetch(base + path, body ? { method: "POST", headers: { "x-api-key": key }, body: JSON.stringify(body) } : { headers: { "x-api-key": key } });
  await res.text();
  const extra = res.headers.get("retry-after") ? `  Retry-After ${res.headers.get("retry-after")}` : "";
  return `${res.status}  RateLimit ${res.headers.get("ratelimit") ?? "none"}${extra}`;
};

console.log("\n== The API over HTTP with plans and headers at 18 s into a minute");
now = 18000;
console.log(`policy sent        ${(await fetch(`${base}/seats`, { headers: { "x-api-key": "k_paid_08" } })).headers.get("ratelimit-policy")}`);
for (let i = 1; i <= 6; i++) console.log(`free key call ${i}    ${await call("k_free_31")}`);
for (let i = 1; i < 6; i++) await call("k_paid_08");
console.log(`paid key call 7    ${await call("k_paid_08")}`);
let synced = 0;
for (let i = 0; i < 100; i++) if ((await call("k_sync_01")).startsWith("200")) synced++;
console.log(`sync key           ${synced} of 100 allowed with RateLimit ${(await call("k_sync_01")).split("RateLimit ")[1]}`);
now = 60000;
console.log(`free key at 60 s   ${await call("k_free_31")}`);

console.log("\n== OTP send limited per phone number at 3 in 15 minutes");
now = 120000;
for (const [i, key] of ["k_free_31", "k_paid_08", "k_free_31", "k_paid_08"].entries()) {
  console.log(`send ${i + 1} to 98xxxx1204  ${await call(key, "/otp/send", { phone: "98xxxx1204" })}`);
}
console.log(`send 1 to 98xxxx5531  ${await call("k_free_31", "/otp/send", { phone: "98xxxx5531" })}`);
server.close();
```

Save the file as rate_limits.mjs and run `node rate_limits.mjs` in a terminal.

```plaintext
== The window edge with a limit of 5 calls per 10 seconds
5 calls at 9.9 s and 5 more at 10.1 s
fixed window            allowed 10 of 10
sliding window counter  allowed 5 of 10
token bucket            allowed 5 of 10  retry in 2 s

== Two calls every second for 20 seconds (+ allowed and x refused)
fixed window            ++ ++ +x xx xx xx xx xx xx xx ++ ++ +x xx xx xx xx xx xx xx  total 10
sliding window counter  ++ ++ +x xx xx xx xx xx xx xx xx xx +x xx +x xx +x xx +x xx  total 9
token bucket            ++ ++ ++ xx +x xx +x xx +x xx +x xx +x xx +x xx +x xx +x xx  total 14

== Three passengers behind one shared mobile address with a limit of 4 a minute
limit by IP    asha 200 200   bilal 200 200   chitra 429 429
limit by user  asha 200 200   bilal 200 200   chitra 200 200

== One key sends 20 calls across 4 servers with a limit of 5 a minute
each server counts alone      allowed 20
shared store with GET then SET allowed 20
shared store with INCR        allowed 5

== The API over HTTP with plans and headers at 18 s into a minute
policy sent        "paid";q=60;w=60
free key call 1    200  RateLimit "free";r=4;t=42
free key call 2    200  RateLimit "free";r=3;t=42
free key call 3    200  RateLimit "free";r=2;t=42
free key call 4    200  RateLimit "free";r=1;t=42
free key call 5    200  RateLimit "free";r=0;t=42
free key call 6    429  RateLimit "free";r=0;t=42  Retry-After 42
paid key call 7    200  RateLimit "paid";r=53;t=42
sync key           100 of 100 allowed with RateLimit none
free key at 60 s   200  RateLimit "free";r=4;t=60

== OTP send limited per phone number at 3 in 15 minutes
send 1 to 98xxxx1204  200  RateLimit "otp";r=2;t=780
send 2 to 98xxxx1204  200  RateLimit "otp";r=1;t=780
send 3 to 98xxxx1204  200  RateLimit "otp";r=0;t=780
send 4 to 98xxxx1204  429  RateLimit "otp";r=0;t=780  Retry-After 780
send 1 to 98xxxx5531  200  RateLimit "otp";r=2;t=780
```

Here is what each part of the code does.

1. **fixedWindow.** One counter per key per window that also returns the calls left and the reset time.
2. **slidingCounter.** Adds this window's count to the weighted count of the last one.
3. **tokenBucket.** Refills from the time passed and works out the wait when empty.
4. **fakeRedis.** Each command waits one tick like a network hop which exposes the GET then SET race.
5. **The server.** Picks a plan from the API key and skips the allow listed sync key. OTP sends are counted by phone number.

The fixed window let all 10 edge calls through in 0.2 seconds. The token bucket allowed a burst of six and then one call every two seconds. Behind the shared address chitra was refused after only two calls. Separate servers and the GET then SET race let 20 calls pass a limit of 5. The paid key shows 53 left because the policy check was its first call.

Try these changes yourself.

1. Add a sliding window log and compare its timeline row.
2. Give the token bucket 10 tokens and a refill of 1 per second.
3. Add a global OTP budget of 5 sends a minute across all numbers.

---

## 11. Common Mistakes

These mistakes block real users or let abuse through.

- Limiting logged in traffic by IP alone.
- Counting in each server's memory.
- Reading then writing the count instead of one atomic step.
- Setting EXPIRE in a separate command.
- One budget shared by OTP and search and cheap reads.
- Rate limiting your own payment callbacks.

---

## 12. Interview Questions

Rate limiting is a favourite in API and system design rounds.

| Question | Short Answer |
|---|---|
| Why rate limit an API? | To stop brute force and scraping and runaway costs and to keep clients fair. |
| What is wrong with a fixed window? | Up to double the limit passes across a window edge. |
| How does a token bucket work? | N tokens refill at a steady rate and each call takes one. Bursts up to N pass. |
| Token bucket or leaky bucket? | Token bucket allows bursts. Leaky bucket drains at a fixed rate. |
| Why not limit by IP only? | NAT groups real users together while attackers rotate addresses. |
| How do you limit across servers? | A shared Redis counter changed with INCR or a Lua script. |
| What should a 429 include? | Retry-After and ideally the RateLimit headers. |
| What if Redis goes down? | Fail open for normal routes and closed for login and OTP. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- Limits stop brute force and scraping and runaway costs.
- Count by key or user and keep IP for anonymous calls.
- Fixed window bursts at the edge and a sliding counter smooths it.
- Token bucket allows bursts and leaky bucket drains steadily.
- Login and OTP and search and exports need tighter limits.
- Send Retry-After and the RateLimit headers.
- Count in one Redis with one atomic step.

The next lesson **Throttling** looks at slowing calls down and queueing them instead of refusing them outright.
