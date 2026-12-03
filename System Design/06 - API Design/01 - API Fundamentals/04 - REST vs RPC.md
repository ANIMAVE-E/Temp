# REST vs RPC

*API Design › API Fundamentals*

Source: https://algorithmxlr8.io/api-design/rest-vs-rpc

Every API designer makes one early choice that shapes everything after it. You can design around **things** such as orders and workers and shifts. Or you can design around **actions** such as place an order or cancel a shift. The first approach is REST. The second is RPC which stands for Remote Procedure Call. Both are used by large companies today and both are right in some places.

![REST thinks in nouns. It reads order 42 and places orders and makes a cancellation under order 42. The status code tells the result. RPC thinks in verbs with methods named getOrder and placeOrder and cancelOrder. The body tells the result](../images/rest-vs-rpc/overview.png)

*Same actions. REST names the thing and RPC names the verb.*

This lesson explains how each approach thinks and what the calls look like. You will see JSON RPC and gRPC and where each style shines. A real story from a workforce app in Bhilai shows how an API full of verbs grew out of control. Then you will run one service that answers both ways.

---

## 1. Understanding the Words

These words show up whenever people compare the two styles.

- **RPC:** Remote Procedure Call. The client calls a function on another machine as if it were a local function.
- **Procedure:** Another word for a function or method such as cancelOrder.
- **Resource:** A thing with its own URL such as an order or a worker. REST is built around resources.
- **JSON RPC:** A small standard for RPC where the request body names the method and its params in JSON.
- **gRPC:** A fast RPC framework from Google that sends binary messages over HTTP/2.
- **Protocol Buffers:** The compact binary format and schema language that gRPC uses.
- **Stub:** Generated code that packs a function call into a network message and unpacks the reply.

> 💡 **Think of It Like This**
> 
> Think about two ways a town office can serve people. The old taluka office has a separate window for each kind of record. One window handles land records and another handles birth certificates. Every window offers the same few things. You can view a record or submit a fresh one or correct one or cancel one.
> 
> A Common Service Centre works differently. You sit with one operator and say what you want done. Pay the electricity bill. Apply for a caste certificate. Book a gas cylinder. The operator runs that exact task for you.
> 
> **The taluka office with one window per record is REST. The same few actions on every window are the HTTP methods. The CSC operator who runs named tasks is RPC.**

---

## 2. Thinking in Resources

A REST designer first lists the things in the system. Each thing gets a URL. Then the standard HTTP methods say what to do with it.

| What You Want | REST Call |
|---|---|
| See one order | GET /orders/42 |
| List placed orders | GET /orders?status=placed |
| Place an order | POST /orders |
| Change the quantity | PATCH /orders/42 |
| Cancel an order | POST /orders/42/cancellation |

Notice the last row. Cancel is a verb but REST turns it into a thing called a cancellation. That trick keeps the API made of nouns. Clients only need to learn the resources because the methods are always the same.

REST also gets free help from the web. Browsers and CDNs can cache GET responses. Status codes like 404 mean the same thing on every REST API in the world.

---

## 3. Thinking in Actions

An RPC designer first lists the operations. Each operation becomes a function that clients can call over the network.

In JSON RPC every call goes to one URL. The body names the method and its params.

```json
{ "jsonrpc": "2.0", "id": 7, "method": "cancelOrder", "params": { "id": 42 } }

{ "jsonrpc": "2.0", "id": 7, "result": { "id": 42, "status": "cancelled" } }
```

In gRPC you describe the functions in a proto file. Tools then generate client and server code in many languages.

```plaintext
service OrderService {
  rpc GetOrder (GetOrderRequest) returns (Order);
  rpc CancelOrder (CancelOrderRequest) returns (Order);
}

message CancelOrderRequest {
  int64 id = 1;
  string reason = 2;
}
```

Under the hood every RPC framework follows the same path. Generated stubs hide the network so the call feels local.

![Client code calls cancelOrder with 42. The client stub packs the name and args. The message travels over the network. The server stub finds the function by name. The function runs and the result comes back](../images/rest-vs-rpc/rpc-flow.png)

*Stubs make a remote call feel like a local one.*

Many public APIs are RPC style even without a framework. The Slack Web API has methods such as chat.postMessage. The Telegram Bot API has methods such as sendMessage. Both are plain HTTP calls that name an action.

---

## 4. REST and RPC Side by Side

Interviewers like this comparison because it shows how you reason about design.

| Point | REST | RPC |
|---|---|---|
| Designed around | Resources and nouns | Actions and verbs |
| URLs | One per resource | One per method or a single URL |
| HTTP methods | Carry meaning | Mostly POST |
| Errors | HTTP status codes | Often status 200 with an error in the body |
| Caching | GET responses cache well | Hard because calls are POST |
| Discoverability | Learn a few resources and the standard methods | Learn every method name |
| Speed | Good with JSON over HTTP | Very fast with gRPC and binary messages |
| Best fit | Public and mobile APIs with clear data | Internal service calls and complex actions |

- **REST Shines When**: The domain is made of clear things like users and orders. Many outside clients call you. You want caching and well known status codes.
- **RPC Shines When**: The work is mostly actions like run a payroll or recalculate a cart. Your own services call each other thousands of times a second. Both sides share generated code.

---

## 5. Using Both in One System

Most large systems do not pick one style for everything. A common pattern is REST at the edge and RPC inside.

![The mobile app and partner systems call an API gateway with REST and JSON. The gateway calls the attendance service and the payroll service with gRPC. The attendance service also calls payroll with gRPC](../images/rest-vs-rpc/hybrid.png)

*REST for outside callers. gRPC between internal services.*

Outside callers get simple REST with clear resources. Internal services talk over gRPC because they need speed and share the proto files. The gateway translates between the two.

Even inside a REST API a few actions never fit a noun well. Some teams accept a small RPC style endpoint such as `POST /orders/42:cancel`. Google uses this colon style for custom methods in its own APIs. The rule is to keep such endpoints rare and clearly named.

> **Golden Rule**
> 
> Model the data as resources first. Reach for an action endpoint only when a noun would feel forced.

---

## 6. A Real Story: The API With Three Ways to Change a Shift

Bhilai has a large industrial belt where thousands of contract workers run shifts at plants and workshops.

A workforce startup in Bhilai built an app to track their shifts and attendance and wages. Product head Pooja Sahu needed new features every month. Each time the team added a fresh RPC endpoint. After three years the API had 140 endpoints and every one of them used POST.

Nobody could say which endpoint was the right one. There were three ways to read a worker and three ways to change a shift. Only one of them also recalculated overtime.

A new developer named Rohit Chandrakar wired the supervisor screen to changeShift because the name looked right. For a whole month shift changes skipped the overtime step. Three hundred workers were underpaid and the startup had to pay the gap plus a penalty to one contractor.

A second problem hit every morning at six. Two thousand workers opened the app at shift change. Every read was a POST so nothing could be cached. The servers struggled for twenty minutes each day.

> 💡 **Step by Step**
> 
> - Rohit listed every endpoint and grouped them by the thing they touched.
> - He found five real resources. Workers and shifts and attendance and wages and sites.
> - He gave each resource one URL with the standard methods.
> - All shift changes went through PATCH on one shift URL with the overtime logic in one place.
> - GET responses for rosters were cached for thirty seconds at shift change.
> - The attendance and payroll services kept talking to each other over gRPC.

![Before there were three RPC endpoints to read a worker and three to change a shift and two to mark attendance. There were 140 endpoints and all used POST. After there is GET workers 77 and PATCH shifts 310 and POST attendance. There are 34 endpoints and reads can be cached](../images/rest-vs-rpc/cleanup.png)

*Five resources replaced a long list of verbs.*

The public API shrank from 140 endpoints to 34. Wage mistakes stopped because only one path could change a shift. The morning rush became a non event.

---

## 7. One Service Two Ways in Node.js

This demo runs one order service and exposes it both as REST and as JSON RPC. Both doors call the same functions so you can compare only the shape of the calls.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const orders = new Map([
  [42, { id: 42, item: "Safety Boots", qty: 20, status: "placed" }],
  [43, { id: 43, item: "Welding Gloves", qty: 50, status: "placed" }],
]);

const service = {
  getOrder: ({ id }) => orders.get(id) ?? null,
  cancelOrder: ({ id }) => {
    const order = orders.get(id);
    if (!order) return null;
    order.status = "cancelled";
    return order;
  },
};

const json = (res, status, body) => {
  res.writeHead(status, { "Content-Type": "application/json" });
  res.end(JSON.stringify(body));
};

const readBody = async (req) => {
  let raw = "";
  for await (const chunk of req) raw += chunk;
  return raw ? JSON.parse(raw) : {};
};

const restRoutes = [
  { method: "GET", pattern: /^\/orders\/(\d+)$/, run: (id) => service.getOrder({ id }) },
  { method: "POST", pattern: /^\/orders\/(\d+)\/cancellation$/, run: (id) => service.cancelOrder({ id }) },
];

const server = http.createServer(async (req, res) => {
  if (req.method === "POST" && req.url === "/rpc") {
    const call = await readBody(req);
    const fn = service[call.method];
    if (!fn) return json(res, 200, { jsonrpc: "2.0", id: call.id, error: { code: -32601, message: "Method not found" } });
    const result = fn(call.params);
    if (!result) return json(res, 200, { jsonrpc: "2.0", id: call.id, error: { code: 1001, message: "Order not found" } });
    return json(res, 200, { jsonrpc: "2.0", id: call.id, result });
  }
  const route = restRoutes.find((r) => r.method === req.method && r.pattern.test(req.url));
  if (!route) return json(res, 404, { error: "Route not found" });
  const result = route.run(Number(req.url.match(route.pattern)[1]));
  if (!result) return json(res, 404, { error: "Order not found" });
  json(res, 200, result);
});

const restCalls = [
  ["GET", "/orders/42"],
  ["POST", "/orders/42/cancellation"],
  ["GET", "/orders/99"],
];

const rpcCalls = [
  { method: "getOrder", params: { id: 43 } },
  { method: "cancelOrder", params: { id: 43 } },
  { method: "getOrder", params: { id: 99 } },
  { method: "refundOrder", params: { id: 43 } },
];

server.listen(0, async () => {
  const base = `http://localhost:${server.address().port}`;
  console.log("REST: the URL names the thing and the method names the action");
  for (const [method, path] of restCalls) {
    const res = await fetch(base + path, { method });
    console.log(`${method} ${path} -> ${res.status} ${JSON.stringify(await res.json())}`);
  }
  console.log("");
  console.log("RPC: one URL and the body names the function");
  for (const [i, call] of rpcCalls.entries()) {
    const res = await fetch(`${base}/rpc`, { method: "POST", body: JSON.stringify({ jsonrpc: "2.0", id: i + 1, ...call }) });
    console.log(`${call.method} ${JSON.stringify(call.params)} -> ${res.status} ${JSON.stringify(await res.json())}`);
  }
  server.close();
});
```

Save the file as rest_vs_rpc.mjs and run `node rest_vs_rpc.mjs` in a terminal.

```plaintext
REST: the URL names the thing and the method names the action
GET /orders/42 -> 200 {"id":42,"item":"Safety Boots","qty":20,"status":"placed"}
POST /orders/42/cancellation -> 200 {"id":42,"item":"Safety Boots","qty":20,"status":"cancelled"}
GET /orders/99 -> 404 {"error":"Order not found"}

RPC: one URL and the body names the function
getOrder {"id":43} -> 200 {"jsonrpc":"2.0","id":1,"result":{"id":43,"item":"Welding Gloves","qty":50,"status":"placed"}}
cancelOrder {"id":43} -> 200 {"jsonrpc":"2.0","id":2,"result":{"id":43,"item":"Welding Gloves","qty":50,"status":"cancelled"}}
getOrder {"id":99} -> 200 {"jsonrpc":"2.0","id":3,"error":{"code":1001,"message":"Order not found"}}
refundOrder {"id":43} -> 200 {"jsonrpc":"2.0","id":4,"error":{"code":-32601,"message":"Method not found"}}
```

Here is what each part of the code does.

1. **service.** Plain functions for reading and cancelling an order. Both styles reuse them.
2. **restRoutes.** Maps a method and a URL pattern to a function. The cancellation is modelled as a resource.
3. **The rpc branch.** Reads the body and looks up the function by its name.
4. **The error paths.** REST answers 404. JSON RPC answers 200 with an error object inside the body.
5. **The two loops.** Call the same operations through each door and print the results.

Look at the missing order in each run. REST says 404 in the status line. JSON RPC says 200 and you must read the body to learn it failed. Monitoring tools that count status codes will miss those RPC errors unless you teach them to look inside.

Try these changes yourself.

1. Add a changeQuantity function and expose it as PATCH on the order URL and as an RPC method.
2. Send three RPC calls in one array body and answer them all in one response.
3. Make the REST cancellation return 409 when the order is already cancelled.

---

## 8. Common Mistakes

These mistakes show up in both styles.

- Adding a fresh verb endpoint for every feature until nobody knows which one to call.
- Putting verbs in REST URLs like POST /createOrder and calling the API RESTful.
- Sending reads as POST so nothing can be cached.
- Returning status 200 for RPC errors and forgetting to alert on them.
- Forcing awkward nouns for actions that are clearly actions.
- Exposing internal gRPC methods straight to mobile apps.

---

## 9. Interview Questions

These questions check that you can explain the trade off clearly.

| Question | Short Answer |
|---|---|
| What is the core difference between REST and RPC? | REST is designed around resources and nouns. RPC is designed around actions and verbs. |
| What does RPC stand for? | Remote Procedure Call. The client calls a function that runs on another machine. |
| How would you model cancel order in REST? | As a resource such as POST /orders/42/cancellation or a status change with PATCH. |
| Why is gRPC popular between internal services? | Binary messages over HTTP/2 are fast and the proto files generate typed clients. |
| How do RPC APIs often report errors? | With status 200 and an error object in the body which makes monitoring harder. |
| Which caches better and why? | REST because GET responses on resource URLs can be cached. RPC calls are usually POST. |
| Can one system use both? | Yes. A common pattern is REST for outside clients and gRPC between internal services. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- REST designs around things and RPC designs around actions.
- REST uses one URL per resource and the standard HTTP methods.
- RPC names the function in the URL or the body and mostly uses POST.
- JSON RPC and gRPC are common RPC styles.
- REST caches well and RPC with gRPC is very fast.
- Many systems use REST outside and gRPC inside.

The next lesson **HTTP Fundamentals** opens up the protocol that both styles travel on.
