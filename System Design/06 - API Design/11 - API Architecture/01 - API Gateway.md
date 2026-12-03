# API Gateway

*API Design › API Architecture*

Source: https://algorithmxlr8.io/api-design/api-gateway

When a company runs one backend service its apps call it directly. After a split into catalogue and orders and payments every app must know many addresses and every service repeats the same checks. An **API gateway** fixes that. It is one front door between all clients and all backend services and it decides where each request goes.

![Three kinds of clients call one API gateway for TLS and keys and limits. It sends each path to the catalogue or orders or payments service](../images/api-gateway/overview.png)

*Many clients and many services meet at one door.*

This lesson covers why gateways appear and their main jobs. You will see what must stay out of one and how it compares with a proxy and a load balancer and a mesh. Then come popular products and uptime and safe changes. A story from Palakkad shows one offer rule taking five healthy services offline and you finish by building a tiny gateway in Node.js.

---

## 1. Understanding the Words

These words come up in every gateway discussion.

- **API gateway:** A server in front of your services that runs shared checks and forwards each request.
- **Upstream:** The backend service a gateway forwards to.
- **Route:** A rule that matches a request by path or host or header and names its upstream.
- **Consumer:** The app or partner behind an API key. Limits and logs are kept per consumer.
- **North south traffic:** Calls from outside into your system. East west traffic flows between your own services.

> 💡 **Think of It Like This**
> 
> Think about the main gate of a big APMC mandi in harvest season. Every truck enters there and no driver needs to know where each yard sits.
> 
> The clerk checks the trader's card and writes a gate slip with a number. He sends onions to yard 2 and tomatoes to yard 5. A trader allowed ten trucks a day is stopped at the eleventh. The clerk never fixes a price because auctions happen in the yards.
> 
> **The gate is the API gateway and each yard is a service. The card check is the key check and the slip number is the request id. Sending onions to yard 2 is routing and the ten truck rule is a limit per consumer. Prices stay with the auctions just as business logic stays in the services.**

---

## 2. Why Companies Add a Gateway

A gateway rarely appears on day one. It shows up when one service becomes many.

After a split the app has to know five hosts. Each service copies the same code for keys and limits and CORS and logs. The copies drift apart and a fix in one never reaches the others.

![Before a gateway the app knows five hosts and every service repeats key checks and limits and CORS and logs. After it the app knows one host and these run once at the door](../images/api-gateway/before-after.png)

*Five copies of the same work become one.*

It also hides your layout. You can split or move a service while clients keep the same public paths.

Earlier lessons met the gateway in passing for request ids and limits and CORS and version routing. This lesson gathers those jobs in one place.

---

## 3. Routing Requests to the Right Service

Routing comes first. The gateway reads each request and picks an upstream.

| Match On | Example | Typical Use |
|---|---|---|
| Path prefix | /orders/* to the orders service | Splitting services |
| Host | partners.example.in to the partner cluster | Separate partner traffic |
| Header | X-Api-Version 2 to the v2 servers | Header versioning |
| Weight | 90 percent to v1 and 10 to v2 | Canary releases |

Here is a route file. Each product has its own syntax for the same shape.

```plaintext
routes:
  - name: catalogue
    match: { pathPrefix: /catalogue }
    stripPrefix: true
    upstream: http://catalogue.internal:8080
  - name: orders
    match: { pathPrefix: /orders }
    stripPrefix: true
    upstreams:
      - url: http://orders-v1.internal:8080
        weight: 90
      - url: http://orders-v2.internal:8080
        weight: 10
    plugins: [key-auth, rate-limit, request-id]
```

For a canary the new version gets ten percent of calls. If its errors and latency stay healthy you raise the weight step by step. If not you set it to zero with no app release.

Be careful with prefixes. A prefix rule for `/pay` also catches `/payouts`. Match whole path segments and test every route.

---

## 4. The Other Jobs at the Door

Most gateways also run a chain of checks before any service sees a request.

![No matching route gives 404 and a bad key gives 401 and a key over its limit gives 429. Otherwise a weighted pick sends the call to orders v1 or the canary v2](../images/api-gateway/pipeline.png)

*Cheap checks at the door keep bad traffic away from every service.*

| Job | What the Gateway Does | Where You Met It |
|---|---|---|
| TLS termination | Decrypts HTTPS and holds the certificates | Request and Response Lifecycle |
| Authentication | Checks API keys or JWT signatures | API Key Authentication |
| Limits and quotas | Counts calls per key per minute or month | Rate Limiting |
| Transformation | Strips path prefixes and adds or removes headers | This lesson |
| CORS | Answers preflights from one allow list | CORS |
| Caching | Keeps public GET answers for a short time | HTTP Headers |
| Request ids and logs | Stamps each call and logs it in one format | Request and Response Lifecycle |

The gateway passes the caller's identity on in a trusted header such as `X-Consumer` and removes the raw key so services never log it. Services accept that header only from the gateway.

---

## 5. What Must Never Live in a Gateway

Every request passes the gateway so teams keep adding logic to it. That turns it into a new monolith.

- **Belongs at the Gateway**: Work that is the same for every service and needs no business data. Routing and TLS and keys and limits and logs.
- **Belongs in the Services**: Anything that knows your business such as prices and discounts and stock and order states.

A quick test helps. If a rule changes when the business changes then it stays out of the gateway.

> **Golden Rule**
> 
> A gateway checks who is calling and where the call goes. It never decides what the business does with the call.

Shaping responses per screen comes next and joining data across services comes later in this module.

---

## 6. Gateway Versus Proxy and Load Balancer and Mesh

These tools overlap but each has one main job.

| Tool | Main Job | Traffic | Examples |
|---|---|---|---|
| Reverse proxy | Forwards requests to servers with TLS and caching | Clients to one app | NGINX and HAProxy |
| Load balancer | Spreads connections across copies of one service | Any traffic to many copies | AWS ALB and NLB |
| API gateway | A proxy that knows routes and keys and limits per consumer | Clients to many services | Kong and Apigee |
| Service mesh | Sidecar proxies for retries and mutual TLS between services | Service to service | Istio and Linkerd |

A common setup chains three. A cloud load balancer feeds the gateways and a mesh carries calls between services inside the cluster. Those internal calls get their own lesson later in this module.

---

## 7. Popular Gateway Products

Few teams write their own gateway for production. These names come up most.

| Product | What It Is | Good Fit |
|---|---|---|
| Kong | Open source gateway on NGINX and OpenResty with many plugins | Self hosting with plugins |
| NGINX | Fast reverse proxy turned into a gateway with config files | A few services |
| Envoy based | Envoy Gateway and Gloo and Emissary. Envoy config can change live over its xDS API | Kubernetes and meshes |
| AWS API Gateway | Managed and billed per request with usage plans and a 29 second default integration timeout | Serverless on Lambda |
| Apigee | Google Cloud API management with analytics and a portal | Selling APIs to partners |
| Azure API Management | Managed gateway with XML policies and subscription keys | Teams on Azure |
| Traefik | Reads routes from Docker labels and Kubernetes resources and gets certificates itself | Containers that change often |

---

## 8. Keeping the Front Door Up and Fast

Every request passes this one component. If it stops then everything stops even with healthy services.

- Run at least three stateless instances across two zones and give each a health check.
- Keep limit counters in Redis and decide whether calls pass or fail if Redis is down.
- Keep headroom of twice the normal peak and upgrade one instance at a time.

![A cloud load balancer spreads calls over gateways 1 and 2 in zone A and gateway 3 in zone B. All three forward to the private services](../images/api-gateway/high-availability.png)

*One lost gateway or zone still leaves the door open.*

Each call also pays for one more hop.

| Work at the Gateway | Rough Added Time |
|---|---|
| Network hop inside one zone | 0.2 to 1 ms |
| Key or JWT check from a local cache | Under 0.5 ms |
| Limit check in Redis | 0.5 to 1 ms |
| Auth service called on every request | 5 to 50 ms |

Aim for under 5 ms of gateway time at p99 and reuse upstream connections with keep alive.

> **Golden Rule**
> 
> Treat the gateway as the most important service you run. When it goes down every service goes down with it.

---

## 9. Configuration as Code

One bad gateway change can break every route in seconds. Treat its config like code.

1. Keep routes and plugins in Git as declarative files such as Kong decK files or Terraform.
2. Merge changes only after a second engineer reviews them.
3. In CI replay recorded requests and compare status codes and upstreams.
4. Roll each change to one instance first and keep a one command rollback.
5. Make the production admin UI read only.

---

## 10. Developer Portals and API Products

Many gateways have an API management layer on top for partners.

- **Developer portal:** A site where partners read docs and get a key on their own.
- **API product:** Routes bundled with a plan such as 10 calls a second and 100,000 a month.

Apigee and Azure API Management and Kong Enterprise ship both. Small teams start with OpenAPI docs and keys issued by hand.

---

## 11. A Real Story: The Onam Offer That Jammed the Front Door

Palakkad sits at the Palakkad Gap where the highway and railway cross the Western Ghats into Kerala. Its fields grow red Matta rice.

A wholesaler there sold Matta rice and Onam kits to 420 grocery stores in Kerala and the Gulf. Founder Athira Mohandas had grown its API from one Node.js service to five.

Each service copied the key check. When developer Sajith Govindan revoked a reseller's key in orders, two other services kept serving it for 19 days. So in May 2025 he put an open source gateway on one virtual machine in front of all five.

Before Onam Athira launched a free payasam mix pack on orders above 25 kg. A teammate wrote it as a gateway plugin that called the catalogue for prices on every order.

On the first evening of the rush traffic jumped from 50 to 1,600 calls a second. At 8:40 PM the gateway ran out of memory and restarted in a loop. All five services were healthy but unreachable for 47 minutes and about 2,900 orders failed.

![A gateway plugin made each order call ask the catalogue for prices. At 1,600 calls a second the single gateway ran out of memory and five healthy services were cut off for 47 minutes](../images/api-gateway/incident.png)

*Business logic on one machine turned the door into a wall.*

> 💡 **Step by Step**
> 
> - The offer rule moved into the orders service next to prices.
> - Three gateway instances now ran in two zones.
> - Limit counters and keys moved to Redis so a revoked key stopped everywhere within a minute.
> - Gateway config went into Git with review and a CI job replaying 200 recorded requests.
> - Each change ran on one instance for ten minutes before the rest.
> - An alert fired when gateway time passed 10 ms at p99.

At Onam 2026 traffic peaked at 2,300 calls a second. One instance was replaced mid rush and no store noticed.

---

## 12. Build a Tiny Gateway in Node.js

This demo puts a small gateway in front of a catalogue service and two versions of an orders service. It checks keys and adds request ids and counts calls per key. A seeded random number splits order calls 90 to 10 so the output never changes.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const listen = (handler) =>
  new Promise((resolve) => {
    const server = http.createServer(handler);
    server.listen(0, "127.0.0.1", () => resolve(server));
  });

const service = (name, version) =>
  listen((req, res) => {
    res.writeHead(200, { "content-type": "application/json" });
    res.end(JSON.stringify({
      service: `${name} ${version}`,
      path: req.url,
      consumer: req.headers["x-consumer"],
      requestId: req.headers["x-request-id"],
      sawKey: "x-api-key" in req.headers,
    }));
  });

const catalogue = await service("catalogue", "v1");
const ordersStable = await service("orders", "v1");
const ordersCanary = await service("orders", "v2");

const port = (server) => server.address().port;
const routes = [
  { prefix: "/catalogue", targets: [{ port: port(catalogue), weight: 100 }] },
  { prefix: "/orders", targets: [{ port: port(ordersStable), weight: 90 }, { port: port(ordersCanary), weight: 10 }] },
];

const consumers = new Map([
  ["demo-key-shop-app", { name: "shop-app", limit: 1000 }],
  ["demo-key-reseller-17", { name: "reseller-17", limit: 4 }],
]);

let seed = 2025;
const random = () => {
  seed = (Math.imul(seed, 1103515245) + 12345) >>> 0;
  return (seed >>> 8) / 16777216;
};

const pick = (targets) => {
  let roll = random() * targets.reduce((sum, t) => sum + t.weight, 0);
  for (const target of targets) {
    if (roll < target.weight) return target;
    roll -= target.weight;
  }
  return targets.at(-1);
};

const used = new Map();
let nextId = 0;

const gateway = await listen((req, res) => {
  const requestId = req.headers["x-request-id"] ?? `req_${String(++nextId).padStart(4, "0")}`;
  const reply = (status, error, extra = {}) => {
    if (res.headersSent) return res.destroy();
    res.writeHead(status, { "content-type": "application/json", "x-request-id": requestId, ...extra });
    res.end(JSON.stringify({ error }));
  };

  const route = routes.find((r) => req.url === r.prefix || req.url.startsWith(`${r.prefix}/`));
  if (!route) return reply(404, "no route matched");

  const consumer = consumers.get(req.headers["x-api-key"]);
  if (!consumer) return reply(401, "missing or unknown API key");

  const count = (used.get(consumer.name) ?? 0) + 1;
  used.set(consumer.name, count);
  if (count > consumer.limit) return reply(429, "limit reached", { "retry-after": "60" });

  const target = pick(route.targets);
  const headers = { ...req.headers, "x-request-id": requestId, "x-consumer": consumer.name };
  delete headers["x-api-key"];

  const upstream = http.request(
    {
      host: "127.0.0.1",
      port: target.port,
      method: req.method,
      path: req.url.slice(route.prefix.length) || "/",
      headers,
    },
    (up) => {
      res.writeHead(up.statusCode, {
        ...up.headers,
        "x-request-id": requestId,
        "x-ratelimit-remaining": String(consumer.limit - count),
      });
      up.pipe(res);
    },
  );
  upstream.on("error", () => reply(502, "upstream not reachable"));
  req.pipe(upstream);
});

const base = `http://127.0.0.1:${port(gateway)}`;
const keys = { app: "demo-key-shop-app", reseller: "demo-key-reseller-17", wrong: "demo-key-guess" };

const call = async (path, who, extra = {}) => {
  const headers = { ...extra };
  if (who) headers["x-api-key"] = keys[who];
  const res = await fetch(base + path, { headers });
  return { status: res.status, id: res.headers.get("x-request-id"), left: res.headers.get("x-ratelimit-remaining"), body: await res.json() };
};

const show = (path, who, r) => {
  const head = `${(who ?? "no key").padEnd(9)}${path.padEnd(28)}${r.status}`;
  const tail = r.body.error
    ? r.body.error
    : `${r.body.service} got ${r.body.path} for ${r.body.consumer}  key ${r.body.sawKey ? "seen" : "hidden"}  left ${r.left}`;
  console.log(`${head}  ${r.id}  ${tail}`);
};

console.log("Routing and key checks");
for (const [path, who] of [
  ["/catalogue/rice?type=matta", "reseller"],
  ["/orders/ORD-5521", "reseller"],
  ["/orders/ORD-5521", null],
  ["/orders/ORD-5521", "wrong"],
  ["/payments/PAY-90", "reseller"],
]) show(path, who, await call(path, who));

console.log("\nPer key limit for reseller-17 (4 calls a minute)");
for (const n of [3, 4, 5]) {
  const path = `/catalogue/kits?page=${n}`;
  show(path, "reseller", await call(path, "reseller"));
}

console.log("\nCanary at 90 to 10 over 200 order calls from shop-app");
const tally = new Map();
for (let i = 0; i < 200; i++) {
  const r = await call(`/orders/ORD-${6000 + i}`, "app");
  tally.set(r.body.service, (tally.get(r.body.service) ?? 0) + 1);
}
for (const [name, n] of [...tally].sort()) console.log(`${name.padEnd(10)} ${String(n).padStart(3)} calls`);

console.log("\nA request id sent by the client is kept");
show("/orders/ORD-7001", "app", await call("/orders/ORD-7001", "app", { "x-request-id": "req_app_77" }));

console.log("\nCatalogue service stopped");
catalogue.closeAllConnections();
await new Promise((resolve) => catalogue.close(resolve));
show("/catalogue/rice?type=matta", "app", await call("/catalogue/rice?type=matta", "app"));

for (const server of [gateway, ordersStable, ordersCanary]) {
  server.closeAllConnections();
  server.close();
}
```

Save the file as tiny_gateway.mjs and run `node tiny_gateway.mjs` in a terminal.

```plaintext
Routing and key checks
reseller /catalogue/rice?type=matta  200  req_0001  catalogue v1 got /rice?type=matta for reseller-17  key hidden  left 3
reseller /orders/ORD-5521            200  req_0002  orders v1 got /ORD-5521 for reseller-17  key hidden  left 2
no key   /orders/ORD-5521            401  req_0003  missing or unknown API key
wrong    /orders/ORD-5521            401  req_0004  missing or unknown API key
reseller /payments/PAY-90            404  req_0005  no route matched

Per key limit for reseller-17 (4 calls a minute)
reseller /catalogue/kits?page=3      200  req_0006  catalogue v1 got /kits?page=3 for reseller-17  key hidden  left 1
reseller /catalogue/kits?page=4      200  req_0007  catalogue v1 got /kits?page=4 for reseller-17  key hidden  left 0
reseller /catalogue/kits?page=5      429  req_0008  limit reached

Canary at 90 to 10 over 200 order calls from shop-app
orders v1  176 calls
orders v2   24 calls

A request id sent by the client is kept
app      /orders/ORD-7001            200  req_app_77  orders v1 got /ORD-7001 for shop-app  key hidden  left 799

Catalogue service stopped
app      /catalogue/rice?type=matta  502  req_0209  upstream not reachable
```

Here is what each part of the code does.

1. **service.** An upstream that echoes what it received and whether it saw the key.
2. **routes and consumers.** Weighted upstreams per path prefix and a key store with a limit per key.
3. **random and pick.** A seeded generator and a weighted choice.
4. **The gateway handler.** Matches a route and checks the key and counts the call. Then it drops the key and adds X-Request-Id and X-Consumer and strips the prefix.
5. **The error handler.** Turns a refused connection into 502.

Notice that no service sees the key and every reply carries an id. The 404 comes first because a missing route has nothing to protect. The canary got 24 of 200 calls because a weight sets odds per call and not an exact count.

Try these changes yourself.

1. Route a partners host to its own upstream using the Host header.
2. Reset the counts every 60 seconds with a fake clock.
3. Send calls with an X-Canary header to v2 and keep weights for the rest.

---

## 13. Common Mistakes

These mistakes turn a helpful gateway into a problem.

- Business rules such as discounts in gateway plugins.
- One gateway instance in one zone.
- Services that trust identity headers from anyone.
- Calling a remote auth service on every request.
- Editing routes by hand with no review.
- Retries at the gateway and in the app and in the service.
- Forwarding the raw API key to upstreams.

---

## 14. Interview Questions

Gateways come up in almost every system design round about microservices.

| Question | Short Answer |
|---|---|
| What is an API gateway? | One entry point in front of many backend services that routes calls and runs shared checks. |
| What should not go in a gateway? | Business logic such as prices and discounts. It belongs in the services. |
| How does a gateway differ from a load balancer? | A load balancer spreads traffic over copies of one service. A gateway routes by API rules and checks keys. |
| How does it differ from a service mesh? | A gateway handles outside traffic at the edge. A mesh handles internal calls with sidecars. |
| How do you avoid a single point of failure? | Several stateless instances across zones with health checks and shared Redis counters. |
| How do you change gateway config safely? | Files in Git with review and CI tests and a staged rollout. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- An API gateway is one front door for every client and every service.
- It routes by path and host and header and weight.
- It ends TLS and checks keys and limits and stamps request ids.
- Business logic stays in the services so the gateway never becomes a monolith.
- Run several instances across zones and keep the added time small.
- Keep gateway config in Git with review.

The next lesson **Backend for Frontend (BFF)** gives phones and websites each their own small backend behind the gateway.
