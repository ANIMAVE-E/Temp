# HATEOAS

*API Design › REST API Design*

Source: https://algorithmxlr8.io/api-design/hateoas

Open an order in any shopping app and you see buttons such as Pay or Cancel or Track. Somebody decides which buttons show for which order. In most apps the client makes that call. It checks the status and builds each URL from a pattern in the docs. **HATEOAS** moves the decision to the server. Each response carries links for the steps the client may take next.

![A client asks for one order. The reply holds the order data with self and pay and cancel links. No track link appears because the order is not dispatched yet](../images/hateoas/overview.png)

*The server decides which links appear in each response.*

This lesson covers how a client walks an API from one entry URL and how action links follow the state of a resource. You will compare HAL and JSON:API and the Link header and weigh the honest trade offs. A story from a lock order app in Dindigul shows a cancel rule that lived in two places. Then you will run an API whose workflow changes under two apps.

---

## 1. Understanding the Words

These words come up whenever people talk about hypermedia APIs.

- **HATEOAS:** Hypermedia As The Engine Of Application State. The client moves through the API by following links in each response.
- **Hypermedia:** Data that contains links to other data. An HTML page is hypermedia and so is JSON with links.
- **Link relation:** The name of a link such as self or next or cancel. People shorten it to rel.
- **Entry point:** The one URL a client knows in advance. Every other URL comes from links.
- **Action link:** A link for a change such as cancel or pay. It appears only while that action is allowed.

> 💡 **Think of It Like This**
> 
> Think about an old hill fort with arrow boards at every turn. You know only the main gate. At each spot a board names where you stand and arrows point ahead and back.
> 
> A board for the watch tower goes up only when the tower is open. In the monsoon the staff take it down. When a wall is under repair they move the arrows and visitors take the new path without noticing. A visitor using a route from an old travel blog walks into a locked door.
> 
> **The main gate is the entry point. The board naming your spot is the self link and the arrows are next and prev. The tower board is an action link shown only when allowed. Moving arrows is the server changing its workflow. The old blog route is a client that hardcodes URLs.**

---

## 2. One Entry Point and Many Links

A HATEOAS client knows exactly one URL before it starts. Here is an order in the HAL format.

```json
{
  "id": "DL202",
  "kind": "master",
  "status": "confirmed",
  "total": 54000,
  "amountDue": 16200,
  "_links": {
    "self": { "href": "/orders/DL202" },
    "collection": { "href": "/orders" },
    "pay": { "href": "/orders/DL202/payments", "method": "POST" }
  }
}
```

The `_links` object lists where the client can go from here. It finds the pay action by its rel and never builds that URL.

![From the root URL the client follows orders and then next for page two. An item self link opens order DL202 and its pay link leads to a POST](../images/hateoas/walk.png)

*Every URL after the first one comes from a link.*

This is how you already use a website. You type one address and then click. You never guess the URL of the checkout page.

---

## 3. Link Relations

Clients look links up by rel. So a rel must stay stable even when its URL changes.

| Rel | Meaning | Where You See It |
|---|---|---|
| self | The URL of this very resource | Every resource and every page |
| next and prev and first and last | Pages around this one | Lists and search results |
| collection and item | The parent list or one member of it | Moving between a list and its entries |
| related | Another resource tied to this one | An order pointing to its dealer |
| cancel or pay | An action you define yourself | Only while the action is allowed |

The standard names live in the IANA link relations registry. Names such as cancel and pay are your own so document the method and body for each.

---

## 4. Links That Follow the State

The real value of HATEOAS sits in action links. The server adds one only when the current state allows it.

Take an order for door locks. A plain order can be cancelled until it is packed. A master keyed order can be cancelled only before confirmation because the workshop cuts its pins then. Big master keyed orders also need an advance once confirmed.

![A grid of order states against links. Cancel shows on placed orders and on confirmed plain orders. A confirmed master keyed order shows pay when an advance is due. Dispatched orders add track](../images/hateoas/states.png)

*The links change as the order moves through its states.*

```js
const canCancel = (o) => o.status === "placed" || (o.status === "confirmed" && o.kind === "plain");

const linksFor = (o) => {
  const self = `/orders/${o.id}`;
  const links = { self: { href: self } };
  if (canCancel(o)) links.cancel = { href: `${self}/cancel`, method: "POST" };
  if (advanceDue(o) > 0) links.pay = { href: `${self}/payments`, method: "POST" };
  if (o.status === "dispatched") links.track = { href: `${self}/tracking` };
  return links;
};
```

The client shows a Cancel button when a cancel link exists and never asks why. When the business changes a rule only `canCancel` changes.

> **Golden Rule**
> 
> Links are hints and not permission. The cancel route must run the same check again because the state can change between the read and the tap.

---

## 5. Three Common Formats

No single hypermedia format won. These three are the ones you will meet most.

![HAL uses _links and _embedded. JSON:API uses links and included. The Link header carries only links outside the body](../images/hateoas/formats.png)

*Two formats put links in the body and one puts them in a header.*

**HAL** stands for Hypertext Application Language with the media type `application/hal+json`. Spring HATEOAS picks it unless told otherwise. HAL has no field for the HTTP method so teams add one as above or document it per rel.

**JSON:API** is a full spec with the media type `application/vnd.api+json`. Lists carry first and prev and next and last links at the top level.

```json
{
  "data": [
    { "type": "orders", "id": "DL201", "links": { "self": "/orders/DL201" } },
    { "type": "orders", "id": "DL202", "links": { "self": "/orders/DL202" } }
  ],
  "links": {
    "self": "/orders?page[number]=1",
    "next": "/orders?page[number]=2",
    "last": "/orders?page[number]=5"
  }
}
```

JSON:API has no built in way to describe actions such as cancel. A rarer format called Siren adds an actions list with a method and form fields.

**The Link header** from RFC 8288 carries links outside the body so it works with any format.

```plaintext
HTTP/1.1 200 OK
Content-Type: application/json
Link: </orders?page=3>; rel="next", </orders?page=1>; rel="prev", </orders?page=9>; rel="last"
```

Module 6 covers offsets and cursors. The point here is that the client reads the next URL and never builds one.

---

## 6. Changing the Workflow Without Breaking Clients

Links put the server in charge of both URLs and rules. So it can change them while old clients keep working.

![Four server changes compared. The app that builds URLs gets a 404 or a 409 or waits for a release or breaks its page math. The app that follows links handles all four](../images/hateoas/evolve.png)

*The app that follows links absorbs every one of these changes.*

A client gets these benefits only with a few habits.

- Keep no URL in the code except the entry point.
- Find links by rel and treat every href as opaque.
- Show an action only when its link is present.
- Ignore any rel you do not know so the server can add more safely.
- Still handle 409 because the order can change between your read and your action.

Links do not remove every tie. The client still has to know what cancel means and what body to send. HATEOAS moves the contract from URL patterns to rel names and those change far less often.

> **Golden Rule**
> 
> Depend on rel names and never on the shape of a URL. A URL can move but a rel is a promise.

---

## 7. The Honest Trade Offs

Fielding counts hypermedia as part of REST. Yet most public APIs send no action links for reasons that hold up.

- **Clients hardcode anyway.** Developers read the docs and write `/orders/${id}/cancel` in their code. The links arrive and nobody follows them.
- **Payload size.** Four links add about 200 bytes to an order or 20 KB to a page of 100 before gzip.
- **Tooling.** OpenAPI and SDK generators are built around fixed paths. Developers ask for a typed `cancelOrder` method and not a link.
- **Meaning still lives in the docs.** A link says where to go but not what the action does. Clients that learn an API at run time are rare outside browsers.

- **Skip It When**: Your own app is the only client and ships every week. Resources are plain records with no workflow. Partners want a typed SDK.
- **Use It When**: Resources move through states with actions that come and go. Old app versions or partner systems stay in use for months. Lists need next and prev links.

Pagination links are the part nearly everyone adopts. GitHub adds a Link header to lists and PayPal's Orders API returns links that each carry a rel and a method. To keep lists light put only self on each item and action links on the single order.

---

## 8. A Real Story: The Locks Cancelled After the Pins Were Cut

Dindigul in Tamil Nadu is known for heavy locks made in small family workshops.

A startup there sold locks from 70 workshops to dealers and hotels across South India. Hotels often ordered master keyed sets where one key opens every room. Once the pins are cut to the master chart those locks suit no other buyer.

Founder Karthikeyan Annamalai ran the business through an Android app for 1,800 dealers. Developer Dharani Rajagopal had built its order screen. The app showed Cancel on placed or confirmed orders and built the cancel URL itself. The server checked the same two states.

In July a hotel group in Kodaikanal cancelled 240 master keyed locks two days after confirmation. The pins were already cut and ₹3.1 lakh of stock was stuck. Karthikeyan ruled that master keyed orders could be cancelled only before confirmation.

Dharani updated the server and shipped app version 4.2. Three weeks later about 1,000 dealers still ran older versions that showed Cancel on confirmed master keyed orders. Each tap got a 409 that the old app showed as Something went wrong. Support took 260 calls in those three weeks.

Dharani decided the app should stop knowing the rules at all.

> 💡 **Step by Step**
> 
> - She wrote one server function that returns the allowed actions for an order from its state and kind.
> - Every order response now carried HAL links built from that function.
> - The cancel and pay routes called the same function and answered 409 when needed.
> - App version 5.0 drew one button per known link and stopped building action URLs.
> - The app ignored unknown rels and showed a clear message when an action expired before the tap.

![The order row feeds one rules function. It builds the links that become buttons in the app. It also guards the cancel and pay routes and answers 409 when an action has expired](../images/hateoas/story.png)

*One function now decides both the buttons and the guards.*

In October Karthikeyan asked for a 30 percent advance on master keyed orders above ₹50,000. The server added a pay link on those orders. Dealers on version 5.0 saw Pay ₹16,200 that afternoon with no app release. Cancel calls fell to 9 in all of October.

---

## 9. Follow Links Instead of Building URLs in Node.js

This demo runs a small lock order API that answers in HAL. A link driven app and an old app with its own copy of the rules use it. Then the server changes its workflow.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const orders = new Map([
  ["DL201", { id: "DL201", kind: "plain", status: "confirmed", total: 18000, paid: 0 }],
  ["DL202", { id: "DL202", kind: "master", status: "confirmed", total: 54000, paid: 0 }],
  ["DL203", { id: "DL203", kind: "master", status: "placed", total: 31200, paid: 0 }],
]);
const rules = { cancelPath: "cancel", advance: false };
const PAGE_SIZE = 2;

const canCancel = (o) => o.status === "placed" || (o.status === "confirmed" && o.kind === "plain");
const advanceDue = (o) => {
  const needed = rules.advance && o.kind === "master" && o.status === "confirmed" && o.total > 50000;
  return needed ? Math.round((o.total * 30) / 100) - o.paid : 0;
};

const linksFor = (o) => {
  const self = `/orders/${o.id}`;
  const links = { self: { href: self }, collection: { href: "/orders" } };
  if (canCancel(o)) links.cancel = { href: `${self}/${rules.cancelPath}`, method: "POST" };
  if (advanceDue(o) > 0) links.pay = { href: `${self}/payments`, method: "POST" };
  return links;
};

const view = (o) => ({ id: o.id, kind: o.kind, status: o.status, total: o.total, amountDue: advanceDue(o), _links: linksFor(o) });

const send = (res, status, body, headers = {}) => {
  res.writeHead(status, { ...headers, "Content-Type": "application/hal+json" });
  res.end(JSON.stringify(body));
};

const listPage = (page) => {
  const all = [...orders.values()];
  const last = Math.ceil(all.length / PAGE_SIZE);
  const items = all.slice((page - 1) * PAGE_SIZE, page * PAGE_SIZE).map((o) => ({ id: o.id, _links: { self: { href: `/orders/${o.id}` } } }));
  const links = { self: { href: `/orders?page=${page}` } };
  if (page > 1) links.prev = { href: `/orders?page=${page - 1}` };
  if (page < last) links.next = { href: `/orders?page=${page + 1}` };
  const header = Object.entries(links).filter(([rel]) => rel !== "self").map(([rel, l]) => `<${l.href}>; rel="${rel}"`).join(", ");
  return { body: { page, _embedded: { orders: items }, _links: links }, header };
};

const server = http.createServer((req, res) => {
  const url = new URL(req.url, "http://local");
  const [, name, id, action] = url.pathname.split("/");
  if (url.pathname === "/") return send(res, 200, { _links: { self: { href: "/" }, orders: { href: "/orders" } } });
  if (name === "orders" && !id) {
    const { body, header } = listPage(Number(url.searchParams.get("page") ?? 1));
    return send(res, 200, body, { Link: header });
  }
  const o = orders.get(id);
  if (name !== "orders" || !o) return send(res, 404, { error: "Not found" });
  if (!action && req.method === "GET") return send(res, 200, view(o));
  if (action === rules.cancelPath && req.method === "POST") {
    if (!canCancel(o)) return send(res, 409, { error: "This order can no longer be cancelled" });
    o.status = "cancelled";
    return send(res, 200, view(o));
  }
  if (action === "payments" && req.method === "POST") {
    const due = advanceDue(o);
    if (due === 0) return send(res, 409, { error: "Nothing is due on this order" });
    o.paid += due;
    return send(res, 201, view(o));
  }
  return send(res, 404, { error: "Not found" });
});

await new Promise((resolve) => server.listen(0, resolve));
const base = `http://127.0.0.1:${server.address().port}`;

const call = async (method, path) => {
  const res = await fetch(base + path, { method });
  return { status: res.status, link: res.headers.get("link"), body: await res.json() };
};
const fromLinkHeader = (header) => Object.fromEntries([...(header ?? "").matchAll(/<([^>]+)>;\s*rel="([^"]+)"/g)].map((m) => [m[2], m[1]]));
const rupees = (n) => `₹${new Intl.NumberFormat("en-IN").format(n)}`;
const LABELS = { cancel: () => "Cancel", pay: (o) => `Pay ${rupees(o.amountDue)}` };
const buttons = (o) => Object.keys(o._links).filter((rel) => LABELS[rel]).map((rel) => LABELS[rel](o));
const show = (o) => console.log(`  ${o.id}  ${o.kind.padEnd(6)}  ${o.status.padEnd(9)}  buttons: ${buttons(o).join(", ") || "none"}`);

const compact = (obj) => JSON.stringify(obj, null, 2).replace(/\{\s+("href": "[^"]+")\s*(?:,\s+("method": "[^"]+")\s*)?\}/g, (_, h, m) => `{ ${h}${m ? `, ${m}` : ""} }`);

const linkApp = async (log) => {
  const root = await call("GET", "/");
  if (log) console.log(`  GET / -> ${root.status}  links: ${Object.keys(root.body._links).join(", ")}`);
  const found = [];
  let next = root.body._links.orders.href;
  while (next) {
    const page = await call("GET", next);
    if (log) console.log(`  GET ${next} -> ${page.status}  Link: ${page.link}`);
    for (const item of page.body._embedded.orders) found.push((await call("GET", item._links.self.href)).body);
    next = fromLinkHeader(page.link).next;
  }
  found.forEach(show);
  return found;
};

const follow = async (order, rel) => {
  const link = order._links[rel];
  const r = await call(link.method, link.href);
  console.log(`  ${link.method} ${link.href} -> ${r.status}  status ${r.body.status}  due ${rupees(r.body.amountDue)}`);
};

const oldAppButtons = (o) => (o.status === "placed" || o.status === "confirmed" ? ["Cancel"] : []);
const oldAppCancel = async (id) => {
  const r = await call("POST", `/orders/${id}/cancel`);
  console.log(`  POST /orders/${id}/cancel -> ${r.status}  ${r.body.error ?? r.body.status}`);
};

console.log("1. The link driven app starts from the entry point");
await linkApp(true);

console.log("\n2. The old app keeps its own copy of the rules");
const dl202 = orders.get("DL202");
console.log(`  DL202 buttons in the old app: ${oldAppButtons(dl202).join(", ")}`);
await oldAppCancel("DL202");

console.log("\n3. The server changes its workflow");
rules.cancelPath = "cancellation";
rules.advance = true;
console.log("  cancel moves to /cancellation and big master keyed orders need a 30% advance");
const fresh = await linkApp(false);
console.log(compact(fresh[1]).replace(/^/gm, "  "));

console.log("\n4. Each app tries the new workflow");
await oldAppCancel("DL203");
await follow(fresh[2], "cancel");
await follow(fresh[1], "pay");
show((await call("GET", fresh[1]._links.self.href)).body);

server.close();
server.closeAllConnections?.();
```

Save the file as hateoas.mjs and run `node hateoas.mjs` in a terminal.

```plaintext
1. The link driven app starts from the entry point
  GET / -> 200  links: self, orders
  GET /orders -> 200  Link: </orders?page=2>; rel="next"
  GET /orders?page=2 -> 200  Link: </orders?page=1>; rel="prev"
  DL201  plain   confirmed  buttons: Cancel
  DL202  master  confirmed  buttons: none
  DL203  master  placed     buttons: Cancel

2. The old app keeps its own copy of the rules
  DL202 buttons in the old app: Cancel
  POST /orders/DL202/cancel -> 409  This order can no longer be cancelled

3. The server changes its workflow
  cancel moves to /cancellation and big master keyed orders need a 30% advance
  DL201  plain   confirmed  buttons: Cancel
  DL202  master  confirmed  buttons: Pay ₹16,200
  DL203  master  placed     buttons: Cancel
  {
    "id": "DL202",
    "kind": "master",
    "status": "confirmed",
    "total": 54000,
    "amountDue": 16200,
    "_links": {
      "self": { "href": "/orders/DL202" },
      "collection": { "href": "/orders" },
      "pay": { "href": "/orders/DL202/payments", "method": "POST" }
    }
  }

4. Each app tries the new workflow
  POST /orders/DL203/cancel -> 404  Not found
  POST /orders/DL203/cancellation -> 200  status cancelled  due ₹0
  POST /orders/DL202/payments -> 201  status confirmed  due ₹0
  DL202  master  confirmed  buttons: none
```

Here is what each part of the code does.

1. **canCancel and linksFor.** Keep the rules in one place and build the HAL links from them. The cancel and payments routes run the same rules again.
2. **listPage.** Sends next and prev in the body and in the Link header.
3. **linkApp.** Follows orders and next and self from the root. It draws a button only for rels it knows.
4. **oldAppButtons and oldAppCancel.** Copy the first cancel rule into the client and build the URL by hand.
5. **The rules object.** Its two fields stand in for a release that moves the cancel URL and adds the advance step.

Notice that the link driven app holds no URL except the root. After the server change it found the new cancellation URL and the pay step with no code change. The old app got a 409 and then a 404.

Try these changes yourself.

1. Add a dispatched order with a track link and teach the app one more label.
2. Add an unknown rel such as split and check that the app ignores it.
3. Set the page size to 1 and watch the app follow two next links with no other change.

---

## 10. Common Mistakes

These mistakes turn links into extra bytes that help nobody.

- Treating a link as permission and skipping the server check when the action arrives.
- Building links in one place and checking rules in another so the two drift apart.
- Parsing ids out of href values instead of reading them from the data.
- Putting every action link on every item of a long list.
- Crashing or hiding a screen when an unknown rel shows up.
- Calling an API level 3 when each resource has only a self link.

---

## 11. Interview Questions

Interviewers ask about HATEOAS to see if you know REST beyond verbs and status codes.

| Question | Short Answer |
|---|---|
| What does HATEOAS stand for? | Hypermedia As The Engine Of Application State. The client moves by following links in responses. |
| What is a link relation? | The name of a link such as self or cancel. Clients find links by rel and never by URL. |
| How do you show which actions are allowed on an order? | Add an action link only when the state allows it. The client shows a button only for links that are present. |
| Can the route skip its check when the link was hidden? | No. The state can change between read and click so the route checks again and answers 409. |
| How does GitHub paginate its REST API? | With a Link header that holds next and prev and first and last URLs. |
| Why do so few public APIs use full HATEOAS? | Developers hardcode URLs from docs anyway. Links add bytes and tooling expects fixed paths. |
| Where does HATEOAS pay off? | Workflow heavy resources such as orders and loans. Also pagination and clients you cannot force to update. |

---

## 12. Quick Revision

Here is the whole lesson in a few lines.

- With HATEOAS the client follows links from responses instead of building URLs.
- A client knows one entry point and finds every other URL by rel.
- Standard rels include self and next and prev while cancel and pay are your own.
- Action links appear only when the state allows them and the server still checks every action.
- HAL uses _links and JSON:API uses links and the Link header sits outside the body.
- Pagination links and state driven actions are worth adding even when full HATEOAS is not.

This completes Module 3. The next lesson **Request DTOs** starts Module 4 with the shape of the data a client sends into your API.
