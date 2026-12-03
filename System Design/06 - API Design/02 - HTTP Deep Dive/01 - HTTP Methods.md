# HTTP Methods

*API Design › HTTP Deep Dive*

Source: https://algorithmxlr8.io/api-design/http-methods

Every HTTP request starts with one word. It might be GET or POST or PUT or one of a few others. That word is the **method** and it tells the server what the client wants done with a resource. Choose well and browsers and caches and retry logic all work in your favour. Choose badly and tools you never thought about will change your data without asking.

![GET and HEAD and OPTIONS are safe and idempotent. PUT and DELETE are idempotent only. By default POST and PATCH are not idempotent](../images/http-methods/overview.png)

*Seven methods sorted by what is safe to repeat.*

This lesson covers the seven methods you will meet in real APIs. You will learn what safe and idempotent mean and why they matter when a network drops. You will see how PUT differs from PATCH and where HEAD and OPTIONS fit. A real story from a milk delivery startup in Mehsana shows how one wrong method left 2,100 homes without milk. Then you will run a small server that tries every method twice.

---

## 1. Understanding the Words

These terms come up whenever people talk about methods.

- **Method:** The verb at the start of a request line such as GET or POST.
- **Resource:** The thing a URL names such as one delivery at /deliveries/D1.
- **Collection:** A URL that holds many resources of one kind such as /deliveries.
- **Safe:** A method that only reads and asks the server to change nothing.
- **Idempotent:** Sending the same request many times leaves the server in the same state as sending it once.
- **Cacheable:** A response that a browser or proxy may keep and reuse later.
- **Allow header:** A response header that lists the methods a URL accepts.

> 💡 **Think of It Like This**
> 
> Think about the grocery list stuck on the fridge door in a big family home. Anyone can read it and reading it ten times changes nothing. Someone may glance at it from the doorway only to see how long it is. A small line at the top says anyone may add items but only the person who shops may strike them off.
> 
> Writing two kilos of onions on a new line creates a fresh entry. Write it twice by mistake and someone comes home with four kilos. Rewriting the full list on a fresh page replaces the old one and doing it twice still leaves one page with the same items. Changing the atta from five kilos to ten touches one line. Striking out biscuits twice is the same as striking them once.
> 
> **The list is the resource. Reading it is GET and glancing at its length is HEAD. The line at the top is OPTIONS. A new line is POST and a fresh page is PUT. Changing one quantity is PATCH and striking an item is DELETE.**

---

## 2. The Seven Methods

Each method asks the server for a different kind of action. Here they are on a small milk delivery API.

| Method | What It Asks | Request Body | Example |
|---|---|---|---|
| GET | Send me this resource | No | GET /deliveries/D1 |
| HEAD | Send only the headers of a GET | No | HEAD /deliveries/D1 |
| OPTIONS | Which methods may I use on this URL | No | OPTIONS /deliveries/D1 |
| POST | Take this data and create something or run an action | Yes | POST /deliveries |
| PUT | Store this complete resource at this URL | Yes | PUT /deliveries/D1 |
| PATCH | Change just these fields | Yes | PATCH /deliveries/D1 |
| DELETE | Remove this resource | Usually no | DELETE /deliveries/D1 |

Here are the same seven as raw request lines. Notice that POST goes to the collection while the others name one delivery.

```plaintext
GET     /deliveries/D1
HEAD    /deliveries/D1
OPTIONS /deliveries/D1
POST    /deliveries      {"home":"H40","litres":1,"slot":"evening"}
PUT     /deliveries/D1   {"home":"H12","litres":2,"slot":"morning","status":"scheduled"}
PATCH   /deliveries/D1   {"status":"skipped"}
DELETE  /deliveries/D1
```

---

## 3. Safe and Idempotent

Two properties decide how clients and tools treat each method.

A method is **safe** when the client only asks to read. The server may still write a log line or bump a view counter. The client simply did not ask for a change.

A method is **idempotent** when sending the same request many times has the same effect as sending it once. Setting litres to 2 is idempotent because the second call finds litres already at 2. Adding one litre is not because each call adds another.

| Method | Safe | Idempotent | Cacheable |
|---|---|---|---|
| GET | Yes | Yes | Yes |
| HEAD | Yes | Yes | Yes |
| OPTIONS | Yes | Yes | No |
| PUT | No | Yes | No |
| DELETE | No | Yes | No |
| POST | No | No | Rarely and only with explicit headers |
| PATCH | No | Not guaranteed | No |

Every safe method is also idempotent. The reverse does not hold. A second DELETE of the same item may answer 404 but the item is gone either way. Idempotency is about the state on the server and not about the response.

These properties tell machines what they may do without asking a person.

- Browsers and crawlers and link preview bots open GET links freely because GET should be harmless.
- Proxies and CDNs store GET responses and serve them again.
- HTTP clients and gateways may retry an idempotent request on their own after a timeout.
- A browser warns before it resends a POST form because a second POST could buy something twice.

Here is what one retry does when the reply never reaches the phone.

![A retried PUT sets litres to 2 twice and leaves one item. A retried POST after a lost reply creates D2 and then D3 so the customer gets two deliveries and two bills](../images/http-methods/retry.png)

*A lost reply is harmless for PUT and costly for POST.*

Making POST safe to repeat needs idempotency keys and a later lesson covers them in full.

---

## 4. POST and PUT and PATCH

These three all write data and most method mistakes happen between them.

- **POST**: Send data to a collection and let the server create a new item with its own id. Each call makes another item. It also fits actions such as sending an OTP or starting a payment.
- **PUT**: Send the complete item to its own URL. The server stores exactly what you sent and clears any field you left out. Sending it again changes nothing.
- **PATCH**: Send only the fields you want to change and everything else stays as it was. It is idempotent when it sets values and not when it adds or appends.

The difference shows up the moment a client sends only one field.

![A stored delivery with home and litres and slot and status. A PUT carrying only litres 2 wipes the other three fields. A PATCH carrying only litres 2 keeps them](../images/http-methods/put-patch.png)

*PUT treats the body as the whole item. PATCH treats it as a list of changes.*

An app that sends PUT with just the edited field will quietly wipe the rest. If your edit screens send partial data the endpoint should be PATCH.

PUT can also create an item when the client chooses the URL. Uploading a profile photo to /users/me/photo is a good fit because a repeat replaces the same photo. The server answers 201 the first time and 200 after that.

---

## 5. HEAD and OPTIONS

These two rarely appear in API docs but tools use them often.

**HEAD** returns the same status and headers a GET would return but no body. A download manager uses it to learn the file size first. A link checker uses it to see if a page still exists.

```plaintext
HEAD /exports/march.pdf HTTP/1.1
Host: files.example.in

HTTP/1.1 200 OK
Content-Type: application/pdf
Content-Length: 4812733
```

**OPTIONS** asks what a URL supports. The server answers with an Allow header that lists its methods. Browsers also send OPTIONS on their own before some calls from one domain to another. That is the preflight and the CORS lesson later in this course explains it.

```plaintext
OPTIONS /deliveries/D1 HTTP/1.1
Host: api.example.in

HTTP/1.1 204 No Content
Allow: GET, HEAD, PUT, PATCH, DELETE, OPTIONS
```

A URL that does not accept a method should reply 405 Method Not Allowed with the same Allow header.

---

## 6. Choosing the Right Method

When you design a new endpoint ask what the call really does. The answer points to the method.

![Each kind of call matched to a method. Reads use GET or HEAD and creates or actions use POST. Removing uses DELETE. A full body uses PUT and a partial body uses PATCH](../images/http-methods/decision.png)

*Find the row that matches your call and the method follows.*

This table shows how common app features usually map.

| Feature | Method and URL | Why |
|---|---|---|
| Show a user's orders | GET /users/42/orders | Read only and cacheable |
| Place an order | POST /orders | The server creates the order and its id |
| Change the delivery address | PATCH /orders/91 | Only one field changes |
| Upload a profile photo | PUT /users/42/photo | The client knows the URL and repeats are harmless |
| Cancel an order | POST /orders/91/cancel | It is an action that triggers refunds and messages |
| Log out | DELETE /sessions/current | It removes the session and must never be a GET link |

Avoid paths like /getOrders or /deleteOrder because the method already says that. Action paths such as /cancel are the usual exception when no method fits.

---

## 7. A Real Story: The Link Preview That Skipped the Milk

Mehsana in north Gujarat is dairy country. Milk from hundreds of village societies passes through the town every day.

A small startup there delivered fresh milk and curd to 3,800 homes before seven every morning. Customers could skip a day when they travelled. Founder Vipul Thakor wanted skipping to take one tap. So developer Dhara Barot added a skip link to the 8 PM reminder message. Opening the link sent a GET and the server marked the next delivery as skipped.

It worked for months. Then the chat app used for reminders began showing link previews in business messages. To build each preview its servers opened the link the moment a message arrived. By morning 2,100 deliveries were marked skipped and the riders left the dairy with half empty crates.

![An 8 PM reminder carries a skip link and a chat app fetches it for a preview. That GET skips the next delivery so 2,100 homes get no milk at dawn](../images/http-methods/bug.png)

*No customer tapped anything. A preview bot did it for them.*

Vipul's phone started ringing at six. Dhara found thousands of GET requests in the logs from one preview service within a minute of 8 PM. Blocking that bot would only wait for the next one. The real fix was to stop using GET for a change.

> 💡 **Step by Step**
> 
> - The reminder link now opened a page that only showed tomorrow's order and a Skip button.
> - The button sent PATCH /deliveries/{id} with a status of skipped. Pressing it twice did no harm.
> - Dhara checked all 46 routes and found two more GET links that changed data. Logout and clear cart moved to DELETE.
> - Every route now answered 405 with an Allow header when called with the wrong method.
> - A new test called every GET route twice and failed if any row in the database changed.
> - The team ran a second round at nine for homes that called and credited the missed day to all other homes.

> **Golden Rule**
> 
> A GET must never change data. Crawlers and link previews and browser prefetch will all call it for you without asking anyone.

No bot has skipped a delivery since. Vipul now asks one question in every design review. What happens if a machine opens this link?

---

## 8. Try Every Method in Node.js

This demo runs a tiny delivery API with all seven methods. It sends each request twice and checks the store after every call. From that it works out which methods are safe and which are idempotent.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const store = new Map([["D1", { id: "D1", home: "H12", litres: 1, slot: "morning", status: "scheduled" }]]);
let nextId = 2;
const ALLOW_ITEM = "GET, HEAD, PUT, PATCH, DELETE, OPTIONS";
const ALLOW_LIST = "GET, HEAD, POST, OPTIONS";

const send = (req, res, status, headers, body) => {
  const text = body === undefined ? "" : JSON.stringify(body);
  const extra = text ? { "Content-Type": "application/json", "Content-Length": Buffer.byteLength(text) } : {};
  res.writeHead(status, { ...headers, ...extra });
  res.end(req.method === "HEAD" ? undefined : text);
};

const itemMethods = {
  GET: (item) => [200, item],
  HEAD: (item) => [200, item],
  PUT: (item, body, id) => {
    const next = { id, ...body };
    store.set(id, next);
    return [item ? 200 : 201, next];
  },
  PATCH: (item, body) => {
    const { addLitres, ...fields } = body;
    const next = { ...item, ...fields, litres: item.litres + (addLitres ?? 0) };
    store.set(item.id, next);
    return [200, next];
  },
  DELETE: (item) => {
    store.delete(item.id);
    return [204];
  },
};

const server = http.createServer(async (req, res) => {
  let raw = "";
  for await (const chunk of req) raw += chunk;
  const body = raw ? JSON.parse(raw) : {};
  const [, base, id] = req.url.split("/");
  if (base !== "deliveries") return send(req, res, 404, {}, { error: "No such resource" });

  if (!id) {
    if (req.method === "OPTIONS") return send(req, res, 204, { Allow: ALLOW_LIST });
    if (req.method === "GET" || req.method === "HEAD") return send(req, res, 200, {}, [...store.values()]);
    if (req.method === "POST") {
      const item = { id: `D${nextId++}`, ...body, status: "scheduled" };
      store.set(item.id, item);
      return send(req, res, 201, { Location: `/deliveries/${item.id}` }, item);
    }
    return send(req, res, 405, { Allow: ALLOW_LIST }, { error: `${req.method} is not allowed here` });
  }

  if (req.method === "OPTIONS") return send(req, res, 204, { Allow: ALLOW_ITEM });
  const handler = itemMethods[req.method];
  if (!handler) return send(req, res, 405, { Allow: ALLOW_ITEM }, { error: `${req.method} is not allowed here` });
  const item = store.get(id);
  if (!item && req.method !== "PUT") return send(req, res, 404, {}, { error: `Delivery ${id} not found` });
  const [status, out] = handler(item, body, id);
  send(req, res, status, {}, out);
});

const snapshot = () => JSON.stringify([...store.values()]);

const call = async (base, method, path, body) => {
  const before = snapshot();
  const init = body ? { method, body: JSON.stringify(body), headers: { "Content-Type": "application/json" } } : { method };
  const res = await fetch(base + path, init);
  const text = await res.text();
  return { status: res.status, allow: res.headers.get("allow"), length: res.headers.get("content-length"), text, changed: snapshot() !== before };
};

const scenarios = [
  ["GET", "GET", "/deliveries/D1"],
  ["HEAD", "HEAD", "/deliveries/D1"],
  ["OPTIONS", "OPTIONS", "/deliveries/D1"],
  ["PUT", "PUT", "/deliveries/D1", { home: "H12", litres: 2, slot: "morning", status: "scheduled" }],
  ["PATCH set", "PATCH", "/deliveries/D1", { status: "skipped" }],
  ["DELETE", "DELETE", "/deliveries/D1"],
  ["POST", "POST", "/deliveries", { home: "H40", litres: 1, slot: "evening" }],
  ["PATCH add", "PATCH", "/deliveries/D2", { addLitres: 1 }],
];

server.listen(0, async () => {
  const base = `http://localhost:${server.address().port}`;
  const summary = [];
  for (const [label, method, path, body] of scenarios) {
    console.log(`== ${method} ${path}${body ? ` ${JSON.stringify(body)}` : ""} ==`);
    const changes = [];
    for (const n of [1, 2]) {
      const r = await call(base, method, path, body);
      changes.push(r.changed);
      const detail = r.allow ? `allow: ${r.allow}` : method === "HEAD" ? `content-length ${r.length} body bytes ${r.text.length}` : r.text || "(no body)";
      console.log(`call ${n}  ${r.status}  store changed: ${r.changed ? "yes" : "no "}  ${detail}`);
    }
    summary.push([label, ...changes]);
    console.log("");
  }

  console.log("== PUT with only one field ==");
  const before = await call(base, "GET", "/deliveries/D2");
  console.log(`before  ${before.text}`);
  const partial = await call(base, "PUT", "/deliveries/D2", { litres: 2 });
  console.log(`after   ${partial.text}`);
  console.log("");

  console.log("== wrong method on an item ==");
  const wrong = await call(base, "POST", "/deliveries/D2", { litres: 5 });
  console.log(`${wrong.status}  allow: ${wrong.allow}  ${wrong.text}`);
  console.log("");

  console.log("== summary ==");
  console.log("method     call 1 changed  call 2 changed  verdict");
  for (const [label, first, second] of summary) {
    const verdict = !first && !second ? "safe and idempotent" : !second ? "idempotent" : "not idempotent";
    console.log(`${label.padEnd(11)}${(first ? "yes" : "no").padEnd(16)}${(second ? "yes" : "no").padEnd(16)}${verdict}`);
  }
  server.close();
  server.closeAllConnections();
});
```

Save the file as methods.mjs and run `node methods.mjs` in a terminal.

```plaintext
== GET /deliveries/D1 ==
call 1  200  store changed: no   {"id":"D1","home":"H12","litres":1,"slot":"morning","status":"scheduled"}
call 2  200  store changed: no   {"id":"D1","home":"H12","litres":1,"slot":"morning","status":"scheduled"}

== HEAD /deliveries/D1 ==
call 1  200  store changed: no   content-length 73 body bytes 0
call 2  200  store changed: no   content-length 73 body bytes 0

== OPTIONS /deliveries/D1 ==
call 1  204  store changed: no   allow: GET, HEAD, PUT, PATCH, DELETE, OPTIONS
call 2  204  store changed: no   allow: GET, HEAD, PUT, PATCH, DELETE, OPTIONS

== PUT /deliveries/D1 {"home":"H12","litres":2,"slot":"morning","status":"scheduled"} ==
call 1  200  store changed: yes  {"id":"D1","home":"H12","litres":2,"slot":"morning","status":"scheduled"}
call 2  200  store changed: no   {"id":"D1","home":"H12","litres":2,"slot":"morning","status":"scheduled"}

== PATCH /deliveries/D1 {"status":"skipped"} ==
call 1  200  store changed: yes  {"id":"D1","home":"H12","litres":2,"slot":"morning","status":"skipped"}
call 2  200  store changed: no   {"id":"D1","home":"H12","litres":2,"slot":"morning","status":"skipped"}

== DELETE /deliveries/D1 ==
call 1  204  store changed: yes  (no body)
call 2  404  store changed: no   {"error":"Delivery D1 not found"}

== POST /deliveries {"home":"H40","litres":1,"slot":"evening"} ==
call 1  201  store changed: yes  {"id":"D2","home":"H40","litres":1,"slot":"evening","status":"scheduled"}
call 2  201  store changed: yes  {"id":"D3","home":"H40","litres":1,"slot":"evening","status":"scheduled"}

== PATCH /deliveries/D2 {"addLitres":1} ==
call 1  200  store changed: yes  {"id":"D2","home":"H40","litres":2,"slot":"evening","status":"scheduled"}
call 2  200  store changed: yes  {"id":"D2","home":"H40","litres":3,"slot":"evening","status":"scheduled"}

== PUT with only one field ==
before  {"id":"D2","home":"H40","litres":3,"slot":"evening","status":"scheduled"}
after   {"id":"D2","litres":2}

== wrong method on an item ==
405  allow: GET, HEAD, PUT, PATCH, DELETE, OPTIONS  {"error":"POST is not allowed here"}

== summary ==
method     call 1 changed  call 2 changed  verdict
GET        no              no              safe and idempotent
HEAD       no              no              safe and idempotent
OPTIONS    no              no              safe and idempotent
PUT        yes             no              idempotent
PATCH set  yes             no              idempotent
DELETE     yes             no              idempotent
POST       yes             yes             not idempotent
PATCH add  yes             yes             not idempotent
```

Here is what each part of the code does.

1. **itemMethods.** One function per method for a single delivery. PUT stores the body as the whole item and PATCH merges fields or adds litres.
2. **The server.** OPTIONS returns the Allow list and any method missing from that list gets 405.
3. **send.** For HEAD it sets the length header but sends no body.
4. **call.** Compares a snapshot of the store before and after the request.
5. **The summary.** Neither call changing the store means safe and idempotent. Only the first call changing it means idempotent.

Look at the two PATCH rows. Setting the status is idempotent but adding one litre is not so the body matters too. The second DELETE answers 404 yet the store did not change. Finally the PUT with one field wiped home and slot and status from D2.

Try these changes yourself.

1. Make PUT reject a body that is missing any field with a 400 instead of wiping data.
2. Add a GET route that skips a delivery like the old reminder link and watch the summary catch it.
3. Send POST with an Idempotency-Key header and make the server return the first result when the key repeats.

---

## 9. Common Mistakes

These mistakes show up in code reviews again and again.

- Changing data in a GET handler such as skip or logout or confirm links.
- Sending PUT with only the edited fields and wiping all the others.
- Using POST for everything so caches and safe retries cannot help.
- Putting verbs in paths like /getDelivery when the method already says it.
- Retrying a POST after a timeout with no idempotency key.
- Sending a body with GET. Many proxies and libraries drop it.
- Replying 404 or 500 for a wrong method instead of 405 with an Allow header.

---

## 10. Interview Questions

Method questions are a favourite warm up in backend interviews.

| Question | Short Answer |
|---|---|
| What is the difference between safe and idempotent? | Safe means the client only reads. Idempotent means repeating the request leaves the same server state as sending it once. |
| Which methods are idempotent? | GET and HEAD and OPTIONS and PUT and DELETE. POST is not and PATCH is not guaranteed. |
| PUT or PATCH for an edit profile screen? | PATCH when the screen sends only changed fields. PUT only when the client sends the full profile. |
| Is DELETE idempotent if the second call returns 404? | Yes. Idempotency is about server state and the item is gone after both calls. |
| Why should GET never change data? | Crawlers and previews and prefetch call GET freely. Caches may also answer it without reaching your server. |
| What are HEAD and OPTIONS used for? | HEAD fetches headers without the body. OPTIONS lists allowed methods and is used for CORS preflight. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- The method is the verb of a request and says what to do with the resource.
- GET reads and HEAD reads only headers and OPTIONS lists what is allowed.
- POST creates or runs an action and is not idempotent.
- PUT replaces the whole resource and DELETE removes it. Both are idempotent.
- PATCH changes some fields and is idempotent only when it sets values.
- Safe methods must never change data because machines call them freely.

The next lesson **HTTP Status Codes** looks at the numbers a server sends back to say how each of these requests went.
