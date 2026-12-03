# Types of APIs

*API Design › API Fundamentals*

Source: https://algorithmxlr8.io/api-design/types-of-apis

The word API covers a lot of ground. A weather service that any student can call is an API. So is the hidden endpoint that only your company's own mobile app uses. So is the live channel that pushes cricket scores to your phone. They are all APIs but they are built and protected in very different ways. Sorting them into types helps you pick the right one and explain your choice in an interview.

![APIs sorted two ways. By audience there are public and partner and private and composite APIs. By style there are REST and SOAP and GraphQL and gRPC](../images/types-of-apis/overview.png)

*Two simple ways to sort any API you meet.*

This lesson sorts APIs in two ways. First by who is allowed to call them and then by how they talk. You will see where composite APIs fit and how event based APIs like webhooks differ from normal calls. A real story from a bus booking startup in Haldwani shows what happens when one type is used where another was needed. Then you will run a small server that offers all of these doors at once.

---

## 1. Understanding the Words

These terms come up in every discussion about API types.

- **Public API:** An API that any developer can sign up for and call. It is also called an open API.
- **Partner API:** An API shared only with businesses that have signed an agreement.
- **Private API:** An API used only inside the company by its own apps and teams. It is also called an internal API.
- **Composite API:** One endpoint that calls several services behind the scenes and returns one combined answer.
- **API key:** A secret string that tells the server which client is calling.
- **API style:** The rules for how calls look on the wire. REST and SOAP and GraphQL and gRPC are styles.
- **Webhook:** A call the server makes to your URL when something happens on its side.
- **WebSocket:** A connection that stays open so both sides can send messages at any time.

> 💡 **Think of It Like This**
> 
> Picture a famous sweet shop near the main market in your city. The front counter serves anyone who walks in. You point at the kaju katli and pay and leave. Nobody asks who you are.
> 
> Behind the shop there is a bulk order desk for caterers and wedding planners. They have an account and a fixed rate card and a credit limit. A random walk in customer cannot order two hundred kilos there.
> 
> The kitchen door is for staff only. That is where recipes and costs and stock live. During Diwali the shop also sells a gift box that packs sweets from five trays into one neat package.
> 
> **The front counter is a public API. The bulk desk is a partner API. The kitchen door is a private API. The festival gift box is a composite API.**

---

## 2. Types by Who Can Call Them

The first question about any API is who is allowed in. The answer decides how you hand out keys and how much data you show and how strict the limits are.

![Any developer calls the public API with a free key and strict limits. A signed partner calls the partner API with a contract and its own keys. Own apps and teams call the private API inside the company. All three reach the same core services and data](../images/types-of-apis/audience.png)

*Three doors into the same core data. Each door shows a different amount.*

Here is how the three main types compare.

| Type | Who Calls It | How Access Is Controlled | Everyday Example |
|---|---|---|---|
| Public | Any developer who signs up | Self service keys with strict rate limits | A weather or currency rates API |
| Partner | Businesses with a signed agreement | Keys issued by hand and a contract with limits | A payment gateway API for merchants |
| Private | The company's own apps and services | Internal network and service tokens | The API behind a food app's own mobile app |

Most companies run more than one type. The same order data might reach riders through a private API and travel agents through a partner API. Students building hobby projects might see a small slice through a public API.

Each door needs its own design. A private API can change every week because the company controls every caller. A partner API changes slowly because partners need notice. A public API changes slowest of all because you do not even know who is calling it.

> **Golden Rule**
> 
> The wider the audience the smaller and more stable the API should be. Show outsiders only what they need and change it only with plenty of warning.

---

## 3. Composite APIs

Sometimes one screen needs data from several services. Making the client call each one is slow on a mobile network and leaks your internal layout.

![The agent app makes one call to a composite trip summary endpoint. The endpoint calls the trip service and the booking service and the rating service. Their answers are merged into one response](../images/types-of-apis/composite.png)

*One call from the client. Three calls inside the company.*

A composite API takes that work onto the server. The client makes one call and the server fans out to the services it needs. Then it merges the answers. This saves round trips on slow networks and keeps the client code simple.

- **Without a Composite API**: The client calls the trip service and the booking service and the rating service one after another. Three round trips on a hill road network can take two seconds or more.
- **With a Composite API**: The client calls one summary endpoint. The server makes the three calls over its fast internal network and sends back one response.

Composite APIs are a type by shape rather than by audience. A composite endpoint can be open to everyone or only to partners or only to your own apps.

---

## 4. Types by How They Talk

The second way to sort APIs is by style. The style decides what a call looks like and what format the data travels in.

| Style | What a Call Looks Like | Data Format | Where You See It |
|---|---|---|---|
| REST | GET /trips/901 on a resource URL | Usually JSON | Most web and mobile backends |
| SOAP | POST of an XML envelope to one URL | XML only | Banks and insurance and older government systems |
| GraphQL | POST /graphql with a query naming the exact fields | JSON | Apps whose screens need very different data shapes |
| gRPC | A named method call such as GetTrip | Binary Protocol Buffers | Fast calls between internal services |
| WebSocket | One connection that stays open | Any text or binary message | Live chat and live scores and seat maps |
| Webhook | The server sends a POST to your URL | Usually JSON | Payment done and order shipped alerts |

The first four follow the normal pattern where the client asks and the server answers. The last two break that pattern. A WebSocket keeps a line open both ways. A webhook flips the direction so the server calls you.

![Request and response means the client asks every time. It suits trip details and bookings. A WebSocket keeps one line open both ways for a live seat map and chat. A webhook means the server calls your URL later for alerts like payment done](../images/types-of-apis/styles.png)

*Who starts the conversation is the big difference between these styles.*

Later modules teach each style in depth. For now it is enough to name them and know when each one fits. The next two lessons compare REST with SOAP and with RPC.

---

## 5. A Real Story: The Travel Agent Who Saw Too Much

Haldwani is the gateway to the Kumaon hills. Every morning buses leave from there for Nainital and Almora and Ranikhet.

A small bus booking startup in Haldwani sold seats on these routes through its own app. Founder Deepika Pant built a private API for that app and it worked well for two years.

Then a large travel agency in Nainital wanted to sell the same seats to tourists. The deal had to go live before the Diwali holiday rush. Developer Kunal Negi had no partner API ready. So he gave the agency the same token the mobile app used.

Three things went wrong within a month. The agency saw every field the private API returned. That included the cost per seat that the startup paid bus owners. The agency used it to demand a bigger commission. Their booking script also asked for every trip once a second. On the Sunday before Diwali the app slowed down for every rider. Finally the token could not be taken back without breaking the startup's own app.

Kunal stopped sharing the private API and split the doors properly.

> 💡 **Step by Step**
> 
> - He built a partner API under a separate path with its own keys for each agency.
> - The partner API returned only route and time and fare and seats left. Cost data stayed inside.
> - Each partner key got a limit of 60 calls a minute.
> - He added a composite trip summary endpoint so agents made one call instead of three.
> - He put a small public API on the startup's website that listed only route names for tourism blogs.

The change made the difference plain on both sides of the table.

![Before the agent used the app token and saw cost price and every field. Its script called every second and the app slowed down for everyone. After the agent got its own partner key and saw only fares and seats. A limit of 60 calls a minute kept the app fast for riders](../images/types-of-apis/split.png)

*Same data. A separate door with its own key and fields and limits.*

Bookings from agents grew in the next season. Riders never saw a slow app again and the commission talks went back to normal.

---

## 6. See All the Doors in Node.js

This demo runs one server with a public door and a partner door and a private door. It also has a composite summary endpoint. Then it calls each door with different keys.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const RANK = { public: 1, partner: 2, private: 3 };
const KEYS = { pub_8f2a: "public", prt_lakeview_travels: "partner", int_app_v3: "private" };

const trips = new Map([
  [901, { id: 901, route: "Haldwani to Nainital", departs: "07:30", fare: 180, seatsLeft: 6, costPerSeat: 120 }],
  [902, { id: 902, route: "Haldwani to Almora", departs: "08:15", fare: 260, seatsLeft: 0, costPerSeat: 170 }],
]);
const bookedToday = new Map([[901, 34], [902, 41]]);
const ratings = new Map([[901, 4.4], [902, 4.1]]);

const partnerView = (t) => ({ id: t.id, route: t.route, departs: t.departs, fare: t.fare, seatsLeft: t.seatsLeft });

const routes = [
  { level: "public", pattern: /^\/public\/routes$/, handle: () => [...trips.values()].map((t) => t.route) },
  { level: "partner", pattern: /^\/partner\/trips\/(\d+)$/, handle: (t) => partnerView(t) },
  { level: "partner", pattern: /^\/partner\/trips\/(\d+)\/summary$/, handle: (t) => ({ ...partnerView(t), bookedToday: bookedToday.get(t.id), rating: ratings.get(t.id) }) },
  { level: "private", pattern: /^\/internal\/trips\/(\d+)$/, handle: (t) => t },
];

const send = (res, status, body) => {
  res.writeHead(status, { "Content-Type": "application/json" });
  res.end(JSON.stringify(body));
};

const server = http.createServer((req, res) => {
  const route = routes.find((r) => r.pattern.test(req.url));
  if (!route) return send(res, 404, { error: "Route not found" });
  const kind = KEYS[req.headers["x-api-key"]];
  if (!kind) return send(res, 401, { error: "Missing or unknown API key" });
  if (RANK[kind] < RANK[route.level]) return send(res, 403, { error: `A ${kind} key cannot call a ${route.level} API` });
  const id = req.url.match(route.pattern)[1];
  const trip = id ? trips.get(Number(id)) : null;
  if (id && !trip) return send(res, 404, { error: "Trip not found" });
  send(res, 200, route.handle(trip));
});

const calls = [
  ["/public/routes", "pub_8f2a"],
  ["/partner/trips/901", "pub_8f2a"],
  ["/partner/trips/901", "prt_lakeview_travels"],
  ["/partner/trips/901/summary", "prt_lakeview_travels"],
  ["/internal/trips/901", "prt_lakeview_travels"],
  ["/internal/trips/901", undefined],
  ["/internal/trips/901", "int_app_v3"],
];

server.listen(0, async () => {
  const base = `http://localhost:${server.address().port}`;
  for (const [path, key] of calls) {
    const res = await fetch(base + path, { headers: key ? { "x-api-key": key } : {} });
    console.log(`GET ${path}  key=${key ?? "none"}`);
    console.log(`${res.status} ${JSON.stringify(await res.json())}`);
    console.log("");
  }
  server.close();
});
```

Save the file as api_doors.mjs and run `node api_doors.mjs` in a terminal.

```plaintext
GET /public/routes  key=pub_8f2a
200 ["Haldwani to Nainital","Haldwani to Almora"]

GET /partner/trips/901  key=pub_8f2a
403 {"error":"A public key cannot call a partner API"}

GET /partner/trips/901  key=prt_lakeview_travels
200 {"id":901,"route":"Haldwani to Nainital","departs":"07:30","fare":180,"seatsLeft":6}

GET /partner/trips/901/summary  key=prt_lakeview_travels
200 {"id":901,"route":"Haldwani to Nainital","departs":"07:30","fare":180,"seatsLeft":6,"bookedToday":34,"rating":4.4}

GET /internal/trips/901  key=prt_lakeview_travels
403 {"error":"A partner key cannot call a private API"}

GET /internal/trips/901  key=none
401 {"error":"Missing or unknown API key"}

GET /internal/trips/901  key=int_app_v3
200 {"id":901,"route":"Haldwani to Nainital","departs":"07:30","fare":180,"seatsLeft":6,"costPerSeat":120}
```

Here is what each part of the code does.

1. **RANK and KEYS.** Each key belongs to one kind of caller. A higher rank can open every door below it.
2. **partnerView.** Picks only the fields partners may see. The cost per seat is left out.
3. **routes.** Lists every endpoint with the level it needs. The summary route is the composite endpoint.
4. **The key checks.** No key gives 401. A key of the wrong level gives 403.
5. **calls.** Tries each door with a public key and a partner key and an internal key.

Compare the third and the last results. Both show trip 901 but only the internal call includes costPerSeat. The fourth result is the composite call with bookings and rating merged in.

Try these changes yourself.

1. Add a public endpoint that lists only the departure times for one route.
2. Count calls per key and send status 429 after five calls from the partner key.
3. Add a driver field to the trips and make sure it never appears in the partner view.

---

## 7. How to Pick the Right Type

In interviews you are often asked which kind of API you would build for a need. This table covers the usual cases.

| Situation | Good Choice | Why |
|---|---|---|
| Your own app talks to your backend | Private REST API | You control both sides and can change it often |
| Travel agents resell your seats | Partner API with its own keys | Only signed businesses need it and each needs limits |
| Anyone may build on your public data | Public API with self service keys | Wide reach with strict limits and a stable contract |
| One screen needs data from three services | Composite endpoint | One round trip for the client |
| The client needs updates every second | WebSocket | The server can push without being asked again |
| A partner must hear when a payment succeeds | Webhook | The server calls the partner the moment it happens |
| Two internal services talk thousands of times a second | gRPC | Small binary messages and fast calls |

---

## 8. Common Mistakes

These mistakes are common in growing teams.

- Handing partners the token your own mobile app uses.
- Returning the full internal record to outsiders when they need three fields.
- Changing a public API as often as a private one.
- Making a mobile client call five services when one composite call is enough.
- Polling every few seconds for news that a webhook could push.
- Picking a style because it is popular and not because the use case needs it.

> **Golden Rule**
> 
> Decide who is calling before you decide how the calls look. The audience shapes the keys and the fields and the limits.

---

## 9. Interview Questions

These questions test whether the two ways of sorting APIs are clear in your head.

| Question | Short Answer |
|---|---|
| What are the main types of APIs by access? | Public and partner and private. Composite APIs combine several calls into one. |
| What is the difference between a public and a partner API? | Anyone can sign up for a public API. A partner API is only for businesses with a signed agreement. |
| Why should a partner not use your private API? | It exposes internal fields and cannot be limited or revoked on its own. |
| What is a composite API? | One endpoint that calls several services and returns a merged answer. |
| Name four API styles. | REST and SOAP and GraphQL and gRPC. |
| How is a webhook different from a normal API call? | The server calls the client's URL when an event happens instead of waiting to be asked. |
| When would you use a WebSocket? | When the server must push frequent updates such as live scores or chat. |
| Which API should change the slowest? | A public API because you do not know all of its callers. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Sort APIs by audience and by style.
- Public APIs are open to any developer with a key.
- Partner APIs are for signed businesses and private APIs are for your own apps.
- A composite API turns many internal calls into one client call.
- REST and SOAP and GraphQL and gRPC follow the ask and answer pattern.
- WebSockets keep a line open and webhooks let the server call you.
- The wider the audience the smaller and more stable the API.

The next lesson **REST vs SOAP** compares the two oldest web API styles side by side.
