# Fetch API vs Axios

*System Design For Frontend Engineers › Client Side Data Fetching*

Source: https://algorithmxlr8.io/frontend-system-design/fetch-api-vs-axios

Every screen that shows server data starts with one small decision. Which function sends the HTTP request? In the browser most teams pick one of two answers. The **Fetch API** is built into every modern browser and into Node 18 and newer. **Axios** is a popular library that wraps the older XMLHttpRequest in the browser and adds helpers on top. In a tutorial the two look almost the same. They behave very differently the moment a server returns an error or the network stalls.

![Fetch is built in and resolves on 404 and 500. You handle JSON yourself and time out through an AbortSignal. Axios is installed and rejects outside 2xx. It handles JSON and has a timeout option and interceptors](../images/fetch-api-vs-axios/overview.png)

*Same job. Different defaults and different extras.*

This lesson compares the two on the points that matter in production. You will see what each one treats as an error and how timeouts work. You will see what Axios gives you for free and how a small wrapper gives fetch the same habits. A brass parts maker in Jamnagar learns these differences the hard way and a demo replays its bugs.

---

## 1. Understanding the Two Clients

These words come up whenever teams compare HTTP clients.

- **HTTP client:** The code that sends a request to a server and hands back the reply.
- **Fetch API:** The built in browser function `fetch()`. It returns a promise for a Response object.
- **Response object:** What fetch gives back. It has `status` and `ok` and methods such as `json()` and `text()` to read the body once.
- **Axios:** A third party library with the same promise style. It returns an object whose `data` field already holds the parsed body.
- **Interceptor:** An Axios hook that runs before every request or after every response. Teams use it to add tokens or handle a 401 in one place.
- **AbortController:** A browser object that cancels a request through its `signal`. Both clients accept a signal.

> 💡 **Think of It Like This**
> 
> Think about sending a notice to a tenant who has not paid rent. You can send it yourself by registered post with an AD card. The acknowledgement card comes back to you marked received or refused. The post office counts both as a finished delivery and reading the card is your job. Writing the letter in the right format was your job too.
> 
> Or you can hand it to a lawyer's office. The clerk drafts and posts the notice. When the card comes back refused he calls to say the notice failed. If nothing comes back in fifteen days he follows up. His service costs a fee.
> 
> **Registered post is fetch. It is part of the system and it reports that a reply came back without judging it. Reading the card is checking `res.ok`. Writing the letter in the right format is `JSON.stringify` and the right header. The lawyer's office is Axios. It treats a refusal as a failure and can follow up after a timeout. Its fee is the extra code in your bundle.**

---

## 2. The Same Requests in Both

Here is one list call and one create call written with fetch.

```js
const res = await fetch("/api/orders?status=open", {
  headers: { Accept: "application/json" },
});
if (!res.ok) throw new Error(`Orders failed with ${res.status}`);
const orders = await res.json();

const created = await fetch("/api/orders", {
  method: "POST",
  headers: { "Content-Type": "application/json" },
  body: JSON.stringify({ sku: "BR-PIN-6", qty: 500 }),
});
```

And the same two calls written with Axios.

```js
const { data: orders } = await axios.get("/api/orders", {
  params: { status: "open" },
});

const { data: created } = await axios.post("/api/orders", {
  sku: "BR-PIN-6",
  qty: 500,
});
```

The Axios version is shorter because it does three jobs silently. It turns the params object into a query string. The body object becomes JSON with the right Content-Type header. The JSON reply arrives parsed in `data`. With fetch you do each step yourself and forgetting one causes a quiet bug.

| Feature | Fetch API | Axios |
|---|---|---|
| Where it comes from | Built into browsers and recent Node | An npm package that adds more than 10 KB gzipped |
| HTTP 404 or 500 | Resolves and sets ok to false | Rejects with error.response holding the reply |
| JSON request body | You call JSON.stringify and set the header | Done for you when you pass an object |
| JSON reply | You call res.json() once | Already parsed in data |
| Timeout | None by default. Use AbortSignal.timeout(ms) | The timeout option. Its default of 0 means no timeout |
| Upload progress | No events | onUploadProgress in the browser |
| Reading a reply as it streams | res.body is a ReadableStream | Not with the default browser adapter |
| Request that outlives the page | keepalive: true | Not available through XMLHttpRequest |

Both send cookies to your own origin and need a flag for other origins. Newer Axios versions can also run on top of fetch through an adapter setting.

---

## 3. The Biggest Difference Is What Counts as an Error

Most production bugs in this area come from one rule. Fetch rejects only when no HTTP reply arrives at all. Axios also rejects when a reply arrives with a status outside 200 to 299.

![A request is sent. If no reply comes back both clients reject with a network error. If a reply comes back with a status from 200 to 299 both resolve with the data. For any other status fetch resolves with ok false while Axios rejects with error.response](../images/fetch-api-vs-axios/outcomes.png)

*Fetch asks whether a reply arrived. Axios also asks whether the reply was a success.*

That rule decides what lands in your `catch` block.

| What Happens | Fetch API | Axios |
|---|---|---|
| Server replies 201 | Resolves. ok is true | Resolves. data holds the body |
| Server replies 409 with a JSON error | Resolves. ok is false and the body is still readable | Rejects with ERR_BAD_REQUEST |
| A gateway replies 502 with an HTML page | Resolves. Calling res.json() then throws a SyntaxError | Rejects with ERR_BAD_RESPONSE |
| Phone is offline or the CORS check fails | Rejects with a TypeError | error.code is ERR_NETWORK |
| Your code aborts the request | Rejects with an AbortError | error.code is ERR_CANCELED |
| The timeout passes | A TimeoutError if you used AbortSignal.timeout | ECONNABORTED if you set the timeout option |

Fetch is not being careless here. At the HTTP level a 409 is a successful exchange because the server understood the request and answered clearly. Fetch leaves the meaning to you. Axios decides through its `validateStatus` setting and you can change it if a 404 should count as an empty result.

> **Golden Rule**
> 
> With fetch always check `res.ok` before you trust the body. A request that resolved has only proven that some reply came back.

---

## 4. Timeouts and Cancelling

Out of the box neither client gives up on a slow request. Fetch has no timeout option and the Axios timeout starts at zero which means wait forever. On a weak signal that becomes a spinner that never ends.

```js
const res = await fetch("/api/stock", { signal: AbortSignal.timeout(15000) });
const { data } = await axios.get("/api/stock", { timeout: 15000 });

const controller = new AbortController();
fetch(`/api/search?q=${q}`, { signal: controller.signal });
axios.get(`/api/search?q=${q}`, { signal: controller.signal });
controller.abort();
```

`AbortSignal.timeout()` works in all current major browsers. One AbortController can cancel a request in either client when the user leaves the screen or types a new query. A later lesson in this module covers cancelling and retrying in depth.

Progress is where Axios still has a clear edge in the browser. Its `onUploadProgress` callback reports bytes sent for a large file and fetch has no such event. Fetch can read a download chunk by chunk through `res.body` instead.

---

## 5. Interceptors and a Small Fetch Wrapper

Axios apps usually create one configured instance. Every request then shares a base URL and a timeout and the same token logic.

```js
const api = axios.create({ baseURL: "/api", timeout: 15000 });

api.interceptors.request.use((config) => {
  config.headers.Authorization = `Bearer ${getToken()}`;
  return config;
});

api.interceptors.response.use(
  (res) => res,
  (error) => {
    if (error.response?.status === 401) redirectToLogin();
    return Promise.reject(error);
  },
);
```

Fetch has no interceptors. You get the same result by sending every call through one function of your own.

```js
export class HttpError extends Error {
  constructor(status, body) {
    super(`HTTP ${status}`);
    this.name = "HttpError";
    this.status = status;
    this.body = body;
  }
}

export async function http(path, { method = "GET", body, timeoutMs = 15000 } = {}) {
  const headers = { Accept: "application/json", Authorization: `Bearer ${getToken()}` };
  if (body) headers["Content-Type"] = "application/json";
  const res = await fetch(`/api${path}`, {
    method,
    headers,
    body: body ? JSON.stringify(body) : undefined,
    signal: AbortSignal.timeout(timeoutMs),
  });
  const isJson = res.headers.get("content-type")?.includes("application/json");
  const data = isJson ? await res.json() : await res.text();
  if (res.status === 401) redirectToLogin();
  if (!res.ok) throw new HttpError(res.status, data);
  return data;
}
```

![A screen asks for the orders. The wrapper adds headers and a timeout signal and calls fetch. If res.ok is true it returns the parsed data. Otherwise it throws an HttpError with the status](../images/fetch-api-vs-axios/wrapper.png)

*About twenty lines give fetch the habits most teams want from Axios.*

Small libraries such as ky do the same job on top of fetch. Whichever you pick the rule stays the same. Components never call the raw client directly.

- **Fetch Fits When**: You want zero extra bundle weight. You need streamed replies or keepalive for analytics on page exit. Your code runs in a service worker where XMLHttpRequest does not exist.
- **Axios Fits When**: You need upload progress for large files. The team already relies on instances and interceptors. You want sensible JSON and error rules on day one.

---

## 6. A Real Story: The Orders That Said Placed

Jamnagar in Gujarat is often called the brass city of India. Thousands of small units there turn brass rods into pins and fittings. One maker of electrical pins sells to hardware dealers across Gujarat and Maharashtra through a web ordering portal. Most dealers order from a phone at the shop counter.

In a cleanup sprint the team removed Axios to make the order page lighter. Each `api.post(url, body)` became `fetch(url, { method: "POST", body })` by search and replace. The tests that mocked Axios were deleted with it.

Two days later founder Nilesh Nakum had a problem. Dealers had seen Order placed with a blank order number and none of those orders had reached the factory. Each body had gone out as `[object Object]` with a plain text header and the server rejected it with 400. Because fetch resolved the screen showed success. Dealers who asked for more pins than the stock saw the same message. In small towns the stock check spun for a minute or more because the new code had no timeout.

![After the swap the body went as plain text and a 400 showed as Order placed. Spinners ran for a minute and no stock warning appeared. After the fix one wrapper stringifies the body and throws when the reply is not ok. Requests time out and OUT_OF_STOCK shows as a clear message](../images/fetch-api-vs-axios/story.png)

*Nothing was wrong with fetch. The team lost what Axios had been doing silently.*

Frontend developer Mitali Vyas was asked to fix it without bringing Axios back.

> 💡 **Step by Step**
> 
> - She listed what the old Axios instance had done unnoticed. It sent JSON with the right header and rejected non 2xx replies. It gave up after 15 seconds and added the dealer's token.
> - She wrote one http function around fetch that did those four jobs and threw an HttpError with the status and the error body.
> - Every call in the portal went through that function. An ESLint `no-restricted-globals` rule stopped components from calling fetch directly.
> - The order screen mapped OUT_OF_STOCK to a message that named the stock left and kept the form filled.
> - She wrote tests against a fake server for 400 and 409 and 502 replies plus a timeout and an offline phone.

The page stayed lighter because the wrapper was a few dozen lines instead of a library. Silent failures stopped and a dealer who asked for too many pins now saw how many were left.

---

## 7. Replay the Bugs in JavaScript

This demo uses the real Request and Response classes built into Node. A fake network answers from a table of routes with a set delay. A pretend clock moves time forward so the output never changes. Each case runs through the naive code from the story and then through the wrapper.

The code needs Node.js 18 or newer and uses no packages.

```js
const clock = { now: 0, tasks: [] };
const later = (ms, fn) => clock.tasks.push({ at: clock.now + ms, fn });
const settle = async () => {
  for (let i = 0; i < 200; i++) await null;
};

async function run(start) {
  clock.now = 0;
  clock.tasks = [];
  let outcome = null;
  start().then(
    (value) => (outcome = { value }),
    (error) => (outcome = { error }),
  );
  await settle();
  while (!outcome && clock.tasks.length) {
    clock.tasks.sort((a, b) => a.at - b.at);
    const task = clock.tasks.shift();
    clock.now = task.at;
    task.fn();
    await settle();
  }
  return { ...outcome, at: clock.now };
}

const STOCK = { "BR-PIN-6": 4000 };
let nextOrder = 101;
let offline = false;
const received = [];

const json = (status, data) => new Response(JSON.stringify(data), { status, headers: { "content-type": "application/json" } });

const ROUTES = {
  "GET /api/orders": { ms: 120, reply: () => json(200, [{ id: "ord_99" }, { id: "ord_100" }]) },
  "GET /api/price-list": { ms: 90, reply: () => new Response("<html><h1>502 Bad Gateway</h1></html>", { status: 502, headers: { "content-type": "text/html" } }) },
  "GET /api/stock": { ms: 60000, reply: () => json(200, { sku: "BR-PIN-6", left: 4000 }) },
  "POST /api/orders": {
    ms: 150,
    reply(req, text) {
      if (!req.headers.get("content-type")?.startsWith("application/json")) return json(400, { error: { code: "BAD_BODY" } });
      const { sku, qty } = JSON.parse(text);
      if (qty > STOCK[sku]) return json(409, { error: { code: "OUT_OF_STOCK" } });
      return json(201, { id: `ord_${nextOrder++}`, sku, qty });
    },
  },
};

async function fakeFetch(path, init = {}) {
  const req = new Request(new URL(path, "https://parts.example"), init);
  const text = await req.text();
  return new Promise((resolve, reject) => {
    const signal = init.signal;
    signal?.addEventListener("abort", () => reject(signal.reason));
    if (offline) return reject(new TypeError("Failed to fetch"));
    const route = ROUTES[`${req.method} ${new URL(req.url).pathname}`];
    later(route.ms, () => {
      received.push({ type: req.headers.get("content-type"), text });
      resolve(route.reply(req, text));
    });
  });
}

async function naive(method, path, body) {
  const res = await fakeFetch(path, { method, body });
  return res.json();
}

class HttpError extends Error {
  constructor(status, body) {
    super(`HTTP ${status}`);
    this.name = "HttpError";
    this.status = status;
    this.body = body;
  }
}

async function http(method, path, body, { timeoutMs = 15000 } = {}) {
  const controller = new AbortController();
  later(timeoutMs, () => controller.abort(new DOMException(`No reply in ${timeoutMs} ms`, "TimeoutError")));
  const res = await fakeFetch(path, {
    method,
    headers: body ? { Accept: "application/json", "Content-Type": "application/json" } : { Accept: "application/json" },
    body: body ? JSON.stringify(body) : undefined,
    signal: controller.signal,
  });
  const text = await res.text();
  const data = res.headers.get("content-type")?.includes("json") ? JSON.parse(text) : text;
  if (!res.ok) throw new HttpError(res.status, data);
  return data;
}

const describe = (e) => [e.name, e.status, e.body?.error?.code, e.name === "TimeoutError" ? e.message : ""].filter(Boolean).join(" ");

const CASES = [
  { title: "order 500 pins", method: "POST", path: "/api/orders", body: { sku: "BR-PIN-6", qty: 500 }, show: (d) => `Order placed ${d.id}` },
  { title: "order 9000 pins with 4000 in stock", method: "POST", path: "/api/orders", body: { sku: "BR-PIN-6", qty: 9000 }, show: (d) => `Order placed ${d.id}` },
  { title: "load the price list while the gateway fails", method: "GET", path: "/api/price-list", show: (d) => `${d.items.length} prices` },
  { title: "load stock on a weak signal", method: "GET", path: "/api/stock", show: (d) => `${d.left} pins left` },
  { title: "load orders with the phone offline", method: "GET", path: "/api/orders", offline: true, show: (d) => `${d.length} orders` },
];

console.log("1. What the server receives for a POST with a plain object body");
await run(() => naive("POST", "/api/orders", { sku: "BR-PIN-6", qty: 500 }));
await run(() => http("POST", "/api/orders", { sku: "BR-PIN-6", qty: 500 }));
console.log(`   naive fetch     content-type ${received[0].type}   body ${received[0].text}`);
console.log(`   fetch wrapper   content-type ${received[1].type}   body ${received[1].text}`);

console.log("\n2. Five calls through naive fetch and through the wrapper");
for (const [i, c] of CASES.entries()) {
  console.log(`   Case ${i + 1}  ${c.title}`);
  for (const [name, client] of [["naive fetch  ", naive], ["fetch wrapper", http]]) {
    offline = Boolean(c.offline);
    const r = await run(() => client(c.method, c.path, c.body));
    const shown = r.error ? `error  ${describe(r.error)}` : `shows  ${c.show(r.value)}`;
    console.log(`     ${name}  after ${String(r.at).padStart(5)} ms  ${shown}`);
  }
}
```

Save the file as fetch_vs_wrapper.mjs and run `node fetch_vs_wrapper.mjs` in a terminal.

```plaintext
1. What the server receives for a POST with a plain object body
   naive fetch     content-type text/plain;charset=UTF-8   body [object Object]
   fetch wrapper   content-type application/json   body {"sku":"BR-PIN-6","qty":500}

2. Five calls through naive fetch and through the wrapper
   Case 1  order 500 pins
     naive fetch    after   150 ms  shows  Order placed undefined
     fetch wrapper  after   150 ms  shows  Order placed ord_102
   Case 2  order 9000 pins with 4000 in stock
     naive fetch    after   150 ms  shows  Order placed undefined
     fetch wrapper  after   150 ms  error  HttpError 409 OUT_OF_STOCK
   Case 3  load the price list while the gateway fails
     naive fetch    after    90 ms  error  SyntaxError
     fetch wrapper  after    90 ms  error  HttpError 502
   Case 4  load stock on a weak signal
     naive fetch    after 60000 ms  shows  4000 pins left
     fetch wrapper  after 15000 ms  error  TimeoutError No reply in 15000 ms
   Case 5  load orders with the phone offline
     naive fetch    after     0 ms  error  TypeError
     fetch wrapper  after     0 ms  error  TypeError
```

Here is what each part of the code does.

1. **clock and run.** A pretend clock that runs tasks in time order until the request settles. A 60 second wait takes no real time.
2. **ROUTES.** The fake server. Orders reject a body that is not JSON and return 409 when stock is short. The price list fails with an HTML 502 page and stock takes 60 seconds.
3. **fakeFetch.** Builds a real Request so the body is converted exactly as fetch converts it. It honours the abort signal and fails with a TypeError when offline.
4. **naive.** The code after search and replace. It passes the object as the body and parses whatever comes back.
5. **http.** The wrapper. It stringifies the body and sets headers and arms a timeout on the pretend clock where a real app would use AbortSignal.timeout. It throws HttpError when the reply is not ok.

Part 1 shows the root cause. A plain object body reaches the server as `[object Object]` with a text/plain header. In part 2 the naive code shows Order placed undefined for both orders because the 400 reply resolved. The wrapper places the first order as ord_102 since part 1 already placed ord_101 and it reports the short stock as a 409. The HTML 502 page makes the naive code fail with a SyntaxError that hides the real status. The stock call hangs for 60 seconds without a timeout. Offline both versions reject because fetch already treats that as a failure.

Try these changes yourself.

1. Set the timeout to 5000 ms in the stock case and watch the error arrive sooner.
2. Make the wrapper turn a TypeError into its own NetworkError with a friendly message.
3. Add a 404 route and decide whether the wrapper should return an empty list for it.

---

## 8. Common Mistakes

These mistakes show up whenever a team mixes or swaps the two clients.

- Trusting a resolved fetch promise without checking `res.ok`.
- Passing a plain object as the fetch body instead of a JSON string.
- Calling `res.json()` on an HTML error page and showing a parse error to the user.
- Leaving both clients without a timeout because the default looked safe.
- Swapping Axios for fetch without listing what the old instance did silently.

---

## 9. Interview Questions

These questions check whether the differences are clear.

| Question | Short Answer |
|---|---|
| Does fetch reject on a 404 or 500? | No. It resolves with ok set to false. It rejects only when no reply arrives or the request is aborted. |
| Does Axios reject on a 404? | Yes by default. Any status outside 200 to 299 rejects unless validateStatus says otherwise. |
| How do you set a timeout with fetch? | Pass a signal from AbortSignal.timeout(ms) or abort an AbortController yourself. |
| What happens if you pass an object as the fetch body? | It becomes the string you get from calling toString on it and goes out as plain text. |
| Where does Axios still win in the browser? | Upload progress events and ready made interceptors and JSON handling. |
| Where does fetch win? | No bundle cost and streamed replies and keepalive and it works inside service workers. |
| How do you get interceptor behaviour with fetch? | Send every request through one wrapper function that adds headers and handles errors. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Fetch is built in. Axios is a library that adds bundle weight.
- Fetch resolves on any reply. Axios rejects non 2xx replies unless told otherwise.
- With fetch you stringify the body and set the header and check ok yourself.
- Neither client times out by default so always set a timeout.
- Both cancel through an AbortController signal.
- Axios has upload progress. Fetch has streams and keepalive.
- Wrap whichever client you choose in one function that every screen uses.

The next lesson **Designing a Client API Layer** turns that one wrapper into a full layer that every screen in the app talks through.
