# Designing a Client API Layer

*System Design For Frontend Engineers › Client Side Data Fetching*

Source: https://algorithmxlr8.io/frontend-system-design/designing-a-client-api-layer

In a small app each screen can call fetch on its own. Then the app grows. Forty screens each know the base URL and read the token and guess at error shapes. A change to any of those turns into a hunt across the codebase. A **client API layer** is the one place in the frontend that knows how to talk to the server. Screens ask it for a lot or a wallet. They never see URLs or headers or tokens or raw error bodies.

![Screens and hooks call lotsApi and walletApi and bidsApi. All three go through one HTTP core that holds the base URL and token and timeout and error handling. Only the core talks to the server](../images/designing-a-client-api-layer/overview.png)

*Many screens. A few resource modules. One door to the server.*

The previous lesson ended with one small wrapper around fetch. This lesson grows it into a full layer. You will see what belongs inside it and how its files are usually split. You will learn to turn every failure into one error shape and to refresh an expired token only once. A raisin auction app in Sangli shows what happens without such a layer and the demo replays its bug.

---

## 1. Understanding the API Layer

These words come up whenever a team designs this layer.

- **API layer:** All the frontend code that talks to the server. Everything else in the app calls it instead of calling fetch.
- **HTTP core:** One request function at the bottom of the layer. It builds the URL and adds headers and sends the call.
- **Resource module:** A small object per area of the server such as lotsApi. Each method is one call with clear inputs and outputs.
- **Cross cutting concern:** Work that every request needs such as the token or a timeout or a request id.
- **ApiError:** The single error type that comes out of the layer. Screens check its kind instead of reading raw replies.
- **Single flight refresh:** When many calls find an expired token at once only one refresh runs and the rest wait for it.

> 💡 **Think of It Like This**
> 
> Think about a company with a travel desk. An engineer who needs to fly to Kolkata does not log into airline sites himself. He fills one request form and the travel desk handles the rest.
> 
> The desk holds the company's booking account and knows the travel policy. When the company switches travel agents only the desk changes its phone numbers. Every problem comes back as one of a few clear answers such as no seats or needs approval or try another date.
> 
> One morning the shared booking password expires. One person at the desk resets it while other requests wait a minute. If ten engineers tried to reset it at the same time the account would be locked for everyone.
> 
> **Your screens are the engineers. The travel desk is the API layer and the request form is a resource method such as `lotsApi.get`. The booking account is the token. One person resetting the password is the single flight refresh. The few clear answers are the kinds of ApiError.**

---

## 2. What the Layer Owns

A good layer has a clear edge. It owns everything about talking to the server and nothing about what the screen does with the answer.

![Inside the API layer are the base URL and common headers and tokens with one refresh and timeouts and request ids and one ApiError shape. Outside it are caching and loading state and messages and layout and business rules and which screen needs what](../images/designing-a-client-api-layer/owns.png)

*The layer knows how to call the server. Screens decide what to do with the answer.*

| Concern | Where It Lives | Why |
|---|---|---|
| Base URL per environment | One config file read by the core | Moving to a new domain is a one line change |
| Token and refresh | An auth module used by the core | No screen reads or writes tokens |
| Timeout and request id | The core | Every call gets them without anyone remembering |
| Server names to app names | Mappers inside each resource module | Screens never see snake case fields |
| Caching and loading flags | The query library above the layer | The layer stays a plain set of async functions |
| Retries for reads | One place only. Often the query library | Two retry loops multiply into many requests |
| User facing text | Components | The same error can need different words on different screens |

The layered architecture lesson already showed why mappers keep server shapes at the edge. Here the focus is the machinery around them. Keeping caching out of the layer matters most. A layer of plain async functions plugs into TanStack Query or SWR or a test with no changes.

---

## 3. The Shape of the Code

Most teams split the layer into a few small files. The exact names matter less than the split.

```plaintext
src/api/
  config.ts      base URL and timeout for each environment
  http.ts        the request function every call goes through
  errors.ts      ApiError and toApiError
  auth.ts        token in memory and refreshOnce
  lots.ts        lotsApi with its DTO types and mappers
  bids.ts        bidsApi
  wallet.ts      walletApi
  index.ts       the only file screens import
```

The core handles the work every call shares.

```typescript
export async function request<T>(method: Method, path: string, opts: RequestOptions = {}, retried = false): Promise<T> {
  const timeout = AbortSignal.timeout(config.timeoutMs);
  let res: Response;
  try {
    res = await fetch(config.apiBaseUrl + path + toQuery(opts.query), {
      method,
      headers: {
        Accept: "application/json",
        Authorization: `Bearer ${tokens.access}`,
        "X-Request-Id": crypto.randomUUID(),
        ...(opts.body !== undefined ? { "Content-Type": "application/json" } : {}),
      },
      body: opts.body === undefined ? undefined : JSON.stringify(opts.body),
      signal: opts.signal ? AbortSignal.any([opts.signal, timeout]) : timeout,
    });
  } catch (e) {
    throw toApiError(e);
  }
  if (res.status === 401 && !retried) {
    await refreshOnce();
    return request<T>(method, path, opts, true);
  }
  return readBody<T>(res);
}
```

Resource modules sit on top and read like a menu of what the server offers. Each method takes plain arguments and returns app models.

```typescript
export const lotsApi = {
  get: (id: string, signal?: AbortSignal) =>
    request<LotDto>("GET", `/lots/${id}`, { signal }).then(toLot),
  list: (filters: LotFilters, signal?: AbortSignal) =>
    request<LotDto[]>("GET", "/lots", { query: filters, signal }).then((rows) => rows.map(toLot)),
  placeBid: (id: string, amountPaise: number) =>
    request<BidDto>("POST", `/lots/${id}/bids`, { body: { amount_paise: amountPaise } }).then(toBid),
};

export function useLot(id: string) {
  return useQuery({ queryKey: ["lots", id], queryFn: ({ signal }) => lotsApi.get(id, signal) });
}
```

Notice the signal passed from the query library down to fetch. When the user leaves the screen the library aborts and the request stops. The request id travels in a header so a support ticket can be matched with the exact call in the server logs.

---

## 4. One Error Shape for Every Failure

Fetch can fail in very different ways. A TypeError when offline and a TimeoutError and a 409 with a JSON body and a 503 with an HTML page all look different. The layer turns each one into an ApiError with a small fixed set of kinds.

```typescript
export type ApiErrorKind = "offline" | "timeout" | "unauthorized" | "rejected" | "server";

export class ApiError extends Error {
  constructor(
    readonly kind: ApiErrorKind,
    readonly status: number | null,
    readonly code: string | null,
    message: string,
  ) {
    super(message);
  }
}
```

| What Went Wrong | Kind | What a Screen Usually Does |
|---|---|---|
| fetch threw a TypeError | offline | Shows an offline banner and keeps the data it has |
| The timeout signal fired | timeout | Offers a retry button |
| 401 even after a refresh | unauthorized | Sends the user to log in and back |
| 400 to 499 with an error code | rejected | Shows a message for that code next to the field |
| 500 and above or a body that is not JSON | server | Shows a calm generic message and logs the request id |

One case is not an error at all. When your own code aborts a request the layer should let the AbortError pass through untouched. Query libraries expect it and simply drop the result.

> **Golden Rule**
> 
> Screens should never parse a raw reply or check a raw status. They get app models on success and an ApiError with a kind on failure.

---

## 5. Tokens and the Single Refresh

Short lived access tokens expire often. When one expires every call in flight gets a 401 at the same moment. If each call refreshes on its own the app sends many refresh requests at once.

That is wasteful and can be fatal. Many auth servers rotate refresh tokens. Each refresh returns a new one and the old one stops working. Some servers treat a second use of an old refresh token as theft and end the whole session. The fix is to share one refresh.

![The lot call and the bids call and the wallet call all get 401. They all wait on one shared refresh promise. A new access token is saved once and each call retries once with it](../images/designing-a-client-api-layer/refresh.png)

*Many 401s and only one refresh.*

```typescript
let refreshing: Promise<void> | null = null;

export function refreshOnce(): Promise<void> {
  refreshing ??= fetch(config.apiBaseUrl + "/auth/refresh", { method: "POST", credentials: "include" })
    .then(async (res) => {
      if (!res.ok) throw new ApiError("unauthorized", 401, "SESSION_ENDED", "Please log in again");
      tokens.access = (await res.json()).accessToken;
    })
    .finally(() => {
      refreshing = null;
    });
  return refreshing;
}
```

Here the refresh token lives in an httpOnly cookie that scripts cannot read and the short lived access token lives only in memory. The retried flag in the core stops a loop if the server still says 401. Several open tabs can still refresh together and the Cross Tab State Sync lesson showed how a Web Lock lets only one tab do it.

- **Without a Layer**: Each screen reads the token and handles 401 its own way. An expiry starts one refresh per call in flight. Fixing it means editing every screen.
- **With a Layer**: Screens never see tokens. One refresh runs per expiry and every waiting call tries again with the new token. A change to the auth flow touches one file.

---

## 6. A Real Story: Logged Out in the Last Minute

Sangli in western Maharashtra is a big trading centre for turmeric and for raisins from the grape farms of the district. A startup there runs live online auctions. Traders from across India bid on raisin lots kept in cold storage and each lot closes at a fixed time.

The app had grown fast. Each screen called fetch on its own. The base URL was typed in 23 files and the token was read from storage in 14 places. In one month two changes arrived. The backend moved to a new subdomain and screens that still used the old address broke one by one over a week. Then the security team asked for 15 minute access tokens with rotating refresh tokens.

The auction screen loads the lot and its bids and the trader's wallet and watchlist together. When the token expired all four calls got 401 and each one refreshed on its own. The first refresh rotated the token. The second sent the old one and the server ended the session as a precaution. Traders were thrown to the login page in the last minute of an auction and lost lots they were winning. Founder Ajinkya Mohite asked frontend developer Sayali Kumbhar to fix it for good.

> 💡 **Step by Step**
> 
> - She searched the code for fetch and found 140 calls spread over 61 files.
> - She wrote one request function that read the base URL from config and added the token and a request id and a timeout to every call.
> - A refreshOnce function shared one refresh promise. Every 401 waited on it and retried once.
> - She grouped the calls into lotsApi and bidsApi and walletApi with mappers at the edge.
> - Every failure became an ApiError. The auction screen showed Reconnecting when offline and kept the bid box filled.
> - A lint rule blocked fetch anywhere outside the api folder.

![Before the fix fetch calls sat in 61 files and the old base URL was left in 23 of them. Four refreshes ran at once and traders were logged out in the last minute. After it one api folder holds every call and the base URL lives in one config. One shared refresh runs and the auction screen stays live](../images/designing-a-client-api-layer/story.png)

*Same server. Same tokens. One door instead of sixty.*

Token expiry now caused one refresh and no visible change for traders. The next base URL change was a one line edit. New screens also got shorter because a developer wrote one call to lotsApi instead of twenty lines of fetch.

---

## 7. Build a Small API Layer in JavaScript

This demo fakes the auction server with expiring and rotating tokens. It loads the four parts of the auction screen in two ways. Then it sends four failing calls through the layer and prints the error each screen would receive.

The code needs Node.js 18 or newer and uses no packages.

```js
function createServer({ tokenExpired }) {
  const s = { access: "a1", refresh: "r1", expired: new Set(tokenExpired ? ["a1"] : []), alive: true, refreshCalls: 0 };
  const json = (status, data) => new Response(JSON.stringify(data), { status, headers: { "content-type": "application/json" } });
  const routes = {
    "GET /lots/88": () => json(200, { lot_id: "lot_88", title: "Green raisins 15 kg", reserve_paise: 345000, closes_at: "2026-11-06T11:30:00Z" }),
    "GET /lots/88/bids": () => json(200, [{ bid_id: "b1", amount_paise: 352000 }]),
    "GET /wallet": () => json(200, { balance_paise: 5000000 }),
    "GET /watchlist": () => json(200, ["lot_88", "lot_91"]),
    "POST /lots/88/bids": () => json(409, { error: { code: "BID_TOO_LOW", message: "Bid must beat 352000" } }),
    "GET /reports": () => new Response("<html>503 Service Unavailable</html>", { status: 503, headers: { "content-type": "text/html" } }),
  };
  s.fetch = async (path, init = {}) => {
    await null;
    if (path === "/auth/refresh") {
      s.refreshCalls++;
      const { refreshToken } = JSON.parse(init.body);
      if (!s.alive) return json(401, { error: { code: "SESSION_ENDED" } });
      if (refreshToken !== s.refresh) {
        s.alive = false;
        return json(401, { error: { code: "TOKEN_REUSED" } });
      }
      const n = Number(s.refresh.slice(1)) + 1;
      s.access = `a${n}`;
      s.refresh = `r${n}`;
      return json(200, { accessToken: s.access, refreshToken: s.refresh });
    }
    if (path === "/offline") throw new TypeError("Failed to fetch");
    if (path === "/slow") throw new DOMException("The operation was aborted due to timeout", "TimeoutError");
    const token = init.headers?.Authorization?.replace("Bearer ", "");
    if (!s.alive || token !== s.access || s.expired.has(token)) return json(401, { error: { code: "UNAUTHORIZED" } });
    return routes[`${init.method ?? "GET"} ${path}`]();
  };
  return s;
}

const AUCTION_SCREEN = ["/lots/88", "/lots/88/bids", "/wallet", "/watchlist"];

async function naiveScreen(server, storage) {
  const load = async (path) => {
    const call = () => server.fetch(path, { headers: { Authorization: `Bearer ${storage.access}` } });
    let res = await call();
    if (res.status === 401) {
      const r = await server.fetch("/auth/refresh", { method: "POST", body: JSON.stringify({ refreshToken: storage.refresh }) });
      if (r.ok) Object.assign(storage, await r.json().then((t) => ({ access: t.accessToken, refresh: t.refreshToken })));
      res = await call();
    }
    return res.status;
  };
  return Promise.all(AUCTION_SCREEN.map(load));
}

class ApiError extends Error {
  constructor(kind, status, code, message) {
    super(message);
    this.name = "ApiError";
    this.kind = kind;
    this.status = status;
    this.code = code;
  }
}

function toApiError(e) {
  if (e instanceof ApiError) return e;
  if (e.name === "TimeoutError") return new ApiError("timeout", null, null, "The server took too long");
  if (e instanceof TypeError) return new ApiError("offline", null, null, "No connection");
  return new ApiError("server", null, null, e.message);
}

function createApi(server, storage) {
  let refreshing = null;
  const refreshOnce = () => {
    refreshing ??= server
      .fetch("/auth/refresh", { method: "POST", body: JSON.stringify({ refreshToken: storage.refresh }) })
      .then(async (r) => {
        if (!r.ok) throw new ApiError("unauthorized", 401, "SESSION_ENDED", "Please log in again");
        const t = await r.json();
        storage.access = t.accessToken;
        storage.refresh = t.refreshToken;
      })
      .finally(() => (refreshing = null));
    return refreshing;
  };

  async function request(method, path, body, retried = false) {
    try {
      const res = await server.fetch(path, {
        method,
        headers: { Authorization: `Bearer ${storage.access}`, "X-Request-Id": `req_${++storage.requestCount}` },
        body: body && JSON.stringify(body),
      });
      if (res.status === 401 && !retried) {
        await refreshOnce();
        return request(method, path, body, true);
      }
      const isJson = res.headers.get("content-type")?.includes("json");
      const data = isJson ? await res.json() : null;
      if (res.ok) return data;
      const code = data?.error?.code ?? null;
      if (res.status === 401) throw new ApiError("unauthorized", 401, code, "Please log in again");
      if (res.status < 500) throw new ApiError("rejected", res.status, code, data?.error?.message ?? "Request rejected");
      throw new ApiError("server", res.status, code, "Something went wrong on our side");
    } catch (e) {
      throw toApiError(e);
    }
  }

  const toLot = (dto) => ({ id: dto.lot_id, title: dto.title, reservePaise: dto.reserve_paise, closesAt: new Date(dto.closes_at) });

  return {
    lots: {
      get: (id) => request("GET", `/lots/${id}`).then(toLot),
      bids: (id) => request("GET", `/lots/${id}/bids`),
      placeBid: (id, amountPaise) => request("POST", `/lots/${id}/bids`, { amount_paise: amountPaise }),
    },
    wallet: { get: () => request("GET", "/wallet") },
    watchlist: { get: () => request("GET", "/watchlist") },
    raw: (path) => request("GET", path),
  };
}

const settled = (promises) => Promise.allSettled(promises).then((rs) => rs.map((r) => (r.status === "fulfilled" ? 200 : r.reason.status)));

console.log("1. The auction screen loads four things after the access token expired");
{
  const server = createServer({ tokenExpired: true });
  const storage = { access: "a1", refresh: "r1" };
  const statuses = await naiveScreen(server, storage);
  console.log(`   each call refreshes alone   refresh calls ${server.refreshCalls}   results ${statuses.join(" ")}   session ${server.alive ? "alive" : "ended"}`);
}
{
  const server = createServer({ tokenExpired: true });
  const storage = { access: "a1", refresh: "r1", requestCount: 0 };
  const api = createApi(server, storage);
  const statuses = await settled([api.lots.get("88"), api.lots.bids("88"), api.wallet.get(), api.watchlist.get()]);
  console.log(`   one shared refresh          refresh calls ${server.refreshCalls}   results ${statuses.join(" ")}   session ${server.alive ? "alive" : "ended"}`);
}

console.log("\n2. Every failure reaches the screen as one ApiError shape");
{
  const server = createServer({ tokenExpired: false });
  const storage = { access: "a1", refresh: "r1", requestCount: 0 };
  const api = createApi(server, storage);
  const cases = [
    ["phone offline", () => api.raw("/offline")],
    ["no reply in time", () => api.raw("/slow")],
    ["bid below the top bid", () => api.lots.placeBid("88", 350000)],
    ["gateway HTML page", () => api.raw("/reports")],
  ];
  for (const [label, run] of cases) {
    const e = await run().catch((err) => err);
    console.log(`   ${label.padEnd(22)} kind ${e.kind.padEnd(9)} status ${String(e.status ?? "none").padEnd(5)} code ${e.code ?? "none"}`);
  }

  console.log("\n3. What a screen receives from lots.get");
  const lot = await api.lots.get("88");
  console.log(`   ${JSON.stringify(lot)}`);
  console.log(`   closesAt is a Date: ${lot.closesAt instanceof Date}   request ids attached so far: ${storage.requestCount}`);
}
```

Save the file as api_layer.mjs and run `node api_layer.mjs` in a terminal.

```plaintext
1. The auction screen loads four things after the access token expired
   each call refreshes alone   refresh calls 4   results 401 401 401 401   session ended
   one shared refresh          refresh calls 1   results 200 200 200 200   session alive

2. Every failure reaches the screen as one ApiError shape
   phone offline          kind offline   status none  code none
   no reply in time       kind timeout   status none  code none
   bid below the top bid  kind rejected  status 409   code BID_TOO_LOW
   gateway HTML page      kind server    status 503   code none

3. What a screen receives from lots.get
   {"id":"lot_88","title":"Green raisins 15 kg","reservePaise":345000,"closesAt":"2026-11-06T11:30:00.000Z"}
   closesAt is a Date: true   request ids attached so far: 5
```

Here is what each part of the code does.

1. **createServer.** A fake server whose first access token can start out expired. Refresh rotates the token. Reusing an old refresh token ends the session.
2. **naiveScreen.** Each of the four calls checks for 401 and refreshes on its own with the token it read at the start.
3. **ApiError and toApiError.** One error type with a kind and a status and a code.
4. **createApi.** The layer. The request function adds the token and a request id. It waits on refreshOnce after a 401 and retries once. It sorts every failure into a kind. The resource methods map server fields to app fields.

Part 1 shows the bug from the story. Four separate refreshes reused an old token and the server ended the session so every call failed. The layer sent one refresh and all four calls succeeded. In part 2 a TypeError and a TimeoutError and a 409 and an HTML 503 all arrive as one shape with a clear kind. Part 3 shows that the screen gets camel case fields and a real Date. The request id counter shows that every call got one without any screen asking.

Try these changes yourself.

1. Remove the retried flag and make the server always return 401 to see why the flag matters.
2. Add a cancelled kind and decide whether a screen should ever see it.
3. Add a walletApi.topUp method that sends a body and maps the reply.

---

## 8. Common Mistakes

These mistakes make an API layer leaky or fragile.

- Letting components call fetch next to the layer for one quick feature.
- Returning raw Response objects so every screen parses replies again.
- Throwing different error shapes from different modules.
- Refreshing the token once per failed call instead of once per expiry.
- Putting caching and loading flags inside the layer so it cannot be reused or tested alone.
- Retrying reads in the layer and again in the query library.

---

## 9. Interview Questions

These questions check whether you can design the layer and defend it.

| Question | Short Answer |
|---|---|
| Why add an API layer at all? | One place owns the base URL and auth and errors. Screens stay simple and changes touch one file. |
| What should stay out of the layer? | Caching and loading state and user facing text and business rules. |
| How do you handle many 401s at once? | Share one refresh promise. Every failed call waits on it and retries once. |
| Why is refreshing per call dangerous? | With rotating refresh tokens a second refresh can reuse an old token and end the session. |
| What should screens receive on failure? | One ApiError with a kind such as offline or rejected and a code they can map to text. |
| How does cancelling work through the layer? | Each method accepts a signal that the core passes to fetch. Query libraries supply it. |
| Why add a request id header? | It links a failure on the client to the exact call in the server logs. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Every call to the server goes through one API layer.
- A core request function adds the base URL and token and timeout and request id.
- Resource modules list what the server can do and return app models.
- Every failure becomes one ApiError with a small set of kinds.
- One shared refresh handles many 401s and each call retries once.
- Caching and messages and rules stay outside the layer.

The next lesson **Typed API Contracts on the Client** shows how to give this layer types that match what the server really sends.
