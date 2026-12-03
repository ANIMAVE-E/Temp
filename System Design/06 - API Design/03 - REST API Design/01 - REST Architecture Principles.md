# REST Architecture Principles

*API Design › REST API Design*

Source: https://algorithmxlr8.io/api-design/rest-architecture-principles

Ask ten developers what makes an API RESTful and you will hear ten answers. JSON. Plural nouns. Proper use of GET and POST. None of these come from the source. **REST** was defined in 2000 by Roy Fielding in his PhD dissertation as six rules for how the parts of a networked system talk. Each rule buys something real in production. Once you know them you can tell a REST API from one that only looks like it.

![Six boxes. Client server and stateless requests and cacheable responses on top. Uniform interface and layered system and optional code on demand below. Each box names its gain](../images/rest-architecture-principles/overview.png)

*Six rules and the gain each one brings.*

This lesson covers the origin of REST and its six constraints. You will learn the four parts of the uniform interface and the Richardson Maturity Model and why most APIs stop at level 2. A story from a saree marketplace in Maheshwar shows a CDN meeting replies that never said whether they could be shared. Then you will run a small cache layer in front of an API.

---

## 1. Understanding the Words

These terms come up all through this module.

- **REST:** Representational State Transfer. An architectural style which means a named set of constraints.
- **Constraint:** A rule that limits a design. Each one trades a small cost for a useful property.
- **Resource:** Anything worth naming such as a saree or an order.
- **Representation:** The form a resource takes on the wire such as a JSON document.
- **Hypermedia:** Links in a response that tell the client what it can do next.
- **Maturity model:** Leonard Richardson's scale from level 0 to level 3 for how much of REST an HTTP API uses.

> 💡 **Think of It Like This**
> 
> Think about driving on a national highway with a FASTag on your windscreen. Car companies build cars and the highway network runs toll plazas. Neither needs to know how the other works inside.
> 
> Every plaza scans your tag afresh and does not remember last week. One sticker works at every plaza whichever bank issued it. Each plaza keeps a short list of blocked tags so most cars pass without a call to any bank.
> 
> Behind the barrier the plaza talks to its bank and a national switch that you never see. Now and then staff hand you a leaflet on setting up a monthly pass from your phone. It teaches you something new but you can drive on without it.
> 
> **Cars and plazas built apart is client server. A fresh scan each time is stateless. The list of blocked tags is the cache. One sticker for every plaza is the uniform interface of the highway. The banks you never see are the layered system. The optional leaflet is code on demand.**

---

## 2. Where REST Came From

REST began as a chapter in a PhD thesis and not as a framework.

In 2000 Roy Fielding finished his PhD at the University of California at Irvine. Chapter 5 of his dissertation described a style he called REST. Fielding was one of the main authors of the HTTP/1.1 specification and a cofounder of the Apache HTTP Server project. Through the late 1990s he used REST as a yardstick for proposed changes to HTTP. So REST explains why the web grew to billions of pages without falling over.

His method was simple. Start with no rules at all. Add one constraint at a time and write down what it costs and what it gives.

- **What REST Is**: Six constraints on how the parts of a networked system talk. Follow them all and you get scale and parts that change on their own.
- **What REST Is Not**: Not a protocol or a standard. It never says JSON or plural nouns or even HTTP. Those habits grew around it.

---

## 3. The Six Constraints

Each rule earns the system a property you can feel on a busy day.

| Constraint | The Rule | What It Buys in Production |
|---|---|---|
| Client server | The client owns the screens and the server owns the data | Web and mobile teams ship on their own dates. The backend can switch databases with no app update |
| Stateless | Each request carries everything needed to answer it | Any server can answer. Autoscaling and restarts lose nothing |
| Cacheable | Every response says whether it may be reused and for how long | Browsers and CDNs answer repeat reads so you need fewer servers |
| Uniform interface | Every resource is reached the same way with standard verbs and media types | Generic tools such as curl and gateways work with any API |
| Layered system | Each part sees only the next hop | A CDN or gateway can be added later without touching clients |
| Code on demand | The server may send code for the client to run. It is the only optional rule | Web pages gain features with no install. JSON APIs rarely use it |

Each rule has a price. Stateless requests repeat the same token every time and every layer adds a little delay. REST pays these costs for scale and the freedom to change.

Layering and caching work as a pair. One lets you slip a CDN between client and server and the other tells that CDN what it may keep.

![A buyer app talks to a CDN edge. Behind it sit a gateway and a load balancer and the app servers and a database](../images/rest-architecture-principles/layers.png)

*The app only ever talks to the first hop.*

None of these layers know what an order is. They read only the method and URL and headers. So every response must describe itself.

```plaintext
HTTP/1.1 200 OK
Content-Type: application/json
Cache-Control: public, max-age=60

[{"id":7,"name":"Silk cotton with zari border","price":2400}]
```

A CDN may share this reply with every buyer for a minute. A reply marked `private, no-store` must never be kept by a shared layer.

> **Golden Rule**
> 
> A layer can only follow labels that exist. Put a Cache-Control header on every response so no CDN has to guess.

---

## 4. The Uniform Interface in Four Parts

Fielding called the uniform interface the central feature that sets REST apart. It has four parts.

![Identify each resource such as sarees 7. Change it by sending JSON. Self descriptive messages carry method and status and headers. Links such as track and return drive the next step](../images/rest-architecture-principles/uniform.png)

*Four parts that make every REST API feel familiar.*

| Part | What It Means | In an HTTP API |
|---|---|---|
| Identification of resources | Each resource has a stable identifier | `/sarees/7` names one saree |
| Manipulation through representations | Clients change a resource by sending its new form | A PUT with the new order JSON |
| Self descriptive messages | Each message can be understood on its own | Method and status plus Content-Type and Cache-Control |
| Hypermedia as the engine of application state | Responses link to the actions allowed next | A link to track an order |

Since every API speaks the same verbs and codes and headers, a gateway or curl can work with an API it has never seen. Later lessons in this module cover these parts one at a time.

---

## 5. The Richardson Maturity Model

In 2008 Leonard Richardson sorted HTTP APIs into four levels in a conference talk. Martin Fowler wrote it up in 2010 and the name stuck.

![Four stacked levels. One URL and POST for everything at level 0. A URL per resource at level 1. Real methods and codes at level 2 where most APIs stop. Hypermedia links at level 3](../images/rest-architecture-principles/richardson.png)

*Each level adds one piece of REST on top of the last.*

| Level | What It Adds | Example |
|---|---|---|
| 0 | One URL and one method with HTTP as a tunnel | `POST /api` with `{"op":"getOrder","id":"MH101"}` |
| 1 | A separate URL for each resource | `POST /orders/MH101` with `{"op":"get"}` |
| 2 | Methods and status codes used for their meaning | `GET /orders/MH101` answers 200 or 404 |
| 3 | Links in each reply show the next steps | The order lists links to track or return it |

Here is a level 3 reply for one order.

```plaintext
GET /orders/MH101 HTTP/1.1

HTTP/1.1 200 OK
Content-Type: application/json
Cache-Control: private, no-store

{
  "id": "MH101",
  "status": "shipped",
  "links": {
    "self":   { "href": "/orders/MH101" },
    "track":  { "href": "/orders/MH101/tracking" },
    "return": { "href": "/orders/MH101/returns", "method": "POST" }
  }
}
```

The client reads the links instead of building URLs from the docs. When an order can no longer go back the server leaves out the return link and the button disappears.

---

## 6. Why Most REST APIs Are Really Level 2

Most public payment and cloud APIs use resource URLs with real verbs and status codes but send no links. That is level 2.

Fielding complained about this in a 2008 blog post. He wrote that an API is not RESTful unless hypertext drives it. Teams stop one level short anyway for good reasons.

- The same company writes the server and its apps against fixed docs. Nobody needs to discover URLs at run time.
- Level 2 already brings most production wins such as caching and safe retries and clear errors.
- No hypermedia format ever won. HAL and JSON:API and Siren each need their own client code.

So REST at work nearly always means a level 2 HTTP API. Say so in an interview and add that level 3 pays off when many outside teams write clients that must survive URL changes.

> **Golden Rule**
> 
> Build a clean level 2 API first. Add links only where a real client will follow them.

---

## 7. A Real Story: The Orders Page That Showed a Stranger's Address

Maheshwar on the banks of the Narmada is famous for its handwoven Maheshwari sarees.

A startup there sold sarees from 260 weaver families to buyers across India. Founder Vandana Mandloi planned a Diwali sale at 8 PM. The year before the site had crawled under 12,000 buyers. So developer Harshit Bhawsar put a CDN in front of the API.

The API looked like textbook REST with `GET /api/sarees` and `GET /api/orders/mine`. The token travelled in a header but no response said whether it could be cached. So Harshit added one CDN rule. Keep every GET under /api for 60 seconds and key the cache on the URL alone.

At 8 PM about 34,000 buyers arrived and the CDN answered 96 of every 100 catalogue requests. At 8:09 PM a buyer in Jaipur called support. Her orders page showed a stranger's name and phone number and an address in Kochi.

Every buyer asked for the same URL and the rule ignored the token. So the CDN served one buyer's orders to everyone for a minute and then the next buyer's.

![A buyer in Jaipur opens My Orders and the reply has no Cache Control label. The CDN keeps it by URL and hands it to the next buyer. 2,300 buyers see a stranger's address](../images/rest-architecture-principles/leak.png)

*The URL was shared and the reply never said it was personal.*

Harshit switched the rule off at 8:23 PM after about 2,300 buyers had seen someone else's orders. Without the CDN the servers choked for the rest of the night. Vandana wrote to every affected buyer before midnight.

The layered rule had let the CDN slip in with no code change. The cacheable rule needs every response to label itself and the API had skipped that part.

> 💡 **Step by Step**
> 
> - He purged the CDN and made its rule follow the headers from the API.
> - Catalogue pages now said `public, max-age=60` so all buyers could share them.
> - Every buyer page and every error now said `private, no-store`.
> - A test failed the build if any GET route had no Cache-Control header.
> - A load test with two buyers checked that neither saw the other's orders.

At the Holi sale in March 41,000 buyers came. The CDN answered 95 of every 100 catalogue requests and no buyer saw a stranger's orders again.

---

## 8. A Generic Cache Layer in Node.js

This demo puts the saree API behind a tiny cache layer that plays the CDN. The layer knows nothing about sarees and reads only the method and status and Cache-Control header.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const sarees = [
  { id: 7, name: "Silk cotton with zari border", price: 2400 },
  { id: 9, name: "Pure cotton in Nimar green", price: 1500 },
];

const orders = {
  tok_asha: [{ id: "MH101", saree: 7, city: "Pune" }],
  tok_farhan: [{ id: "MH102", saree: 9, city: "Kolkata" }],
};

const startOrigin = (labelled) => {
  const stats = { answered: 0 };
  const server = http.createServer((req, res) => {
    stats.answered++;
    const send = (status, body, cacheControl) => {
      const headers = { "Content-Type": "application/json" };
      if (labelled) headers["Cache-Control"] = cacheControl;
      res.writeHead(status, headers);
      res.end(JSON.stringify(body));
    };
    if (req.method === "GET" && req.url === "/sarees") return send(200, sarees, "public, max-age=60");
    if (req.method === "GET" && req.url === "/orders/mine") {
      const token = (req.headers.authorization ?? "").replace("Bearer ", "");
      if (!orders[token]) return send(401, { error: "login needed" }, "no-store");
      return send(200, orders[token], "private, no-store");
    }
    send(404, { error: "not found" }, "no-store");
  });
  return { server, stats };
};

const startLayer = (originUrl, rule) => {
  const store = new Map();
  const stats = { answered: 0 };
  const server = http.createServer(async (req, res) => {
    const key = `${req.method} ${req.url}`;
    const saved = store.get(key);
    if (req.method === "GET" && saved) {
      stats.answered++;
      res.writeHead(saved.status, { ...saved.headers, "X-Cache": "HIT" });
      return res.end(saved.body);
    }
    const auth = req.headers.authorization;
    const upstream = await fetch(originUrl + req.url, { method: req.method, headers: auth ? { authorization: auth } : {} });
    const body = await upstream.text();
    const cacheControl = upstream.headers.get("cache-control") ?? "";
    const headers = { "Content-Type": upstream.headers.get("content-type") };
    if (cacheControl) headers["Cache-Control"] = cacheControl;
    if (req.method === "GET" && upstream.status === 200 && rule(cacheControl)) store.set(key, { status: upstream.status, headers, body });
    res.writeHead(upstream.status, { ...headers, "X-Cache": "MISS" });
    res.end(body);
  });
  return { server, stats };
};

const cacheEveryGet = () => true;
const obeyLabels = (cc) => /\bpublic\b/.test(cc) && /max-age=\d+/.test(cc) && !/private|no-store/.test(cc);

const listen = (server) => new Promise((resolve) => server.listen(0, "127.0.0.1", () => resolve(`http://127.0.0.1:${server.address().port}`)));
const stop = (...servers) => Promise.all(servers.map((s) => new Promise((resolve) => { s.close(resolve); s.closeAllConnections?.(); })));

const summary = (body) => {
  if (!Array.isArray(body)) return body.error;
  return body.map((x) => (x.city ? `${x.id} to ${x.city}` : `#${x.id}`)).join(" ");
};

const visit = async (base, who, path) => {
  const token = who === "Guest" ? null : `tok_${who.toLowerCase()}`;
  const res = await fetch(base + path, { headers: token ? { authorization: `Bearer ${token}` } : {} });
  const body = await res.json();
  const label = res.headers.get("cache-control") ?? "no label";
  const leaked = path === "/orders/mine" && token && Array.isArray(body) && body[0].id !== orders[token][0].id;
  const line = [who.padEnd(7), `GET ${path}`.padEnd(18), String(res.status), res.headers.get("x-cache").padEnd(5), summary(body).padEnd(17), label].join(" ");
  console.log(leaked ? `${line}  LEAK` : line);
};

const round = async (title, labelled, rule, visits) => {
  const origin = startOrigin(labelled);
  const layer = startLayer(await listen(origin.server), rule);
  const base = await listen(layer.server);
  console.log(title);
  for (const [who, path] of visits) await visit(base, who, path);
  console.log(`origin answered ${origin.stats.answered} of ${visits.length} requests`);
  console.log("");
  await stop(layer.server, origin.server);
};

await round("Round 1: the layer caches every GET and the API sends no labels", false, cacheEveryGet, [
  ["Asha", "/sarees"],
  ["Farhan", "/sarees"],
  ["Asha", "/orders/mine"],
  ["Farhan", "/orders/mine"],
]);

await round("Round 2: the API labels every response and the layer obeys the labels", true, obeyLabels, [
  ["Asha", "/sarees"],
  ["Farhan", "/sarees"],
  ["Asha", "/orders/mine"],
  ["Farhan", "/orders/mine"],
  ["Guest", "/orders/mine"],
]);

{
  const origin = startOrigin(true);
  const layer = startLayer(await listen(origin.server), obeyLabels);
  const base = await listen(layer.server);
  for (let i = 0; i < 1000; i++) await (await fetch(`${base}/sarees`)).text();
  console.log("Sale rush: 1000 catalogue views through a fresh layer");
  console.log(`origin answered ${origin.stats.answered} and the layer answered ${layer.stats.answered}`);
  await stop(layer.server, origin.server);
}
```

Save the file as rest_layers.mjs and run `node rest_layers.mjs` in a terminal.

```plaintext
Round 1: the layer caches every GET and the API sends no labels
Asha    GET /sarees        200 MISS  #7 #9             no label
Farhan  GET /sarees        200 HIT   #7 #9             no label
Asha    GET /orders/mine   200 MISS  MH101 to Pune     no label
Farhan  GET /orders/mine   200 HIT   MH101 to Pune     no label  LEAK
origin answered 2 of 4 requests

Round 2: the API labels every response and the layer obeys the labels
Asha    GET /sarees        200 MISS  #7 #9             public, max-age=60
Farhan  GET /sarees        200 HIT   #7 #9             public, max-age=60
Asha    GET /orders/mine   200 MISS  MH101 to Pune     private, no-store
Farhan  GET /orders/mine   200 MISS  MH102 to Kolkata  private, no-store
Guest   GET /orders/mine   401 MISS  login needed      no-store
origin answered 4 of 5 requests

Sale rush: 1000 catalogue views through a fresh layer
origin answered 1 and the layer answered 999
```

Here is what each part of the code does.

1. **startOrigin.** The saree API with or without Cache-Control labels.
2. **startLayer.** The cache in the middle. It stores a reply only when its rule agrees.
3. **cacheEveryGet.** The rule from the story.
4. **obeyLabels.** Keeps only replies marked public with a max age.
5. **visit.** Prints the status and HIT or MISS and the label. It flags LEAK when a buyer gets another buyer's order.
6. **The rush block.** Sends 1000 catalogue requests through a fresh layer.

In round 1 Farhan asked for his own orders and got Asha's. Neither program had a bug but the reply never said it was personal. In round 2 the labels keep orders apart while the catalogue stays shared. In the rush one request reached the API and the layer answered 999. A real CDN also expires replies after max age but the demo skips the clock.

Try these changes yourself.

1. Key the cache on the URL plus the Authorization header and run round 1 again.
2. Put two origin servers behind the layer and alternate between them. Answers stay correct because each request carries its token.
3. Return a reviews link from one saree route and make the visitor follow it.

---

## 9. Common Mistakes

These come from treating REST as a URL style instead of a set of rules.

- Shipping replies with no Cache-Control header and letting a CDN guess.
- Keeping user state in server memory until a second server breaks it.
- Using POST for reads and losing caching and safe retries.
- Chasing level 3 for an internal API that no client will ever explore.

---

## 10. Interview Questions

Interviewers use these to see whether you know REST beyond the buzzword.

| Question | Short Answer |
|---|---|
| What is REST? | An architectural style from Roy Fielding's 2000 dissertation defined by constraints and not by JSON or URL patterns. |
| Name the REST constraints. | Client server and stateless and cacheable. Then uniform interface and layered system plus optional code on demand. |
| What are the four parts of the uniform interface? | Resource identifiers and manipulation through representations. Then self descriptive messages and hypermedia as the engine of application state. |
| What does a layered system give you? | CDNs and gateways can be added without changing any client. |
| Explain Richardson's maturity levels. | One POST endpoint at 0. Resources at 1 and real methods at 2. Hypermedia links at 3. |
| Why are most REST APIs only level 2? | The same company builds the clients from docs. Level 2 already gives caching and good tooling. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- REST is a style from Fielding's 2000 dissertation and not a protocol.
- It has six constraints and only code on demand is optional.
- Statelessness lets any server answer and labelled replies let layers serve reads.
- The uniform interface has four parts that make generic tools possible.
- Richardson's levels run from one endpoint at 0 to hypermedia at 3.
- Most real APIs are level 2 and every reply should label its caching.

The next lesson **Resource-Based Design** shows how to find the resources in a product and shape an API around them.
