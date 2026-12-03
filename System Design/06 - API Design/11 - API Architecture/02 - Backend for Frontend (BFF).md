# Backend for Frontend (BFF)

*API Design › API Architecture*

Source: https://algorithmxlr8.io/api-design/backend-for-frontend-bff

Most products start with one API that every client shares. Soon the phone makes four calls to draw one screen and downloads fields it never shows while the TV wants posters the phone cannot afford. A **Backend for Frontend** or BFF gives each client experience its own small backend. The team that builds that client owns it and shapes every reply for its screens.

![Phone and web and TV apps each call their own BFF owned by their own team. All three BFFs call the same viewer and catalogue services](../images/backend-for-frontend-bff/overview.png)

*A small backend for each client with shared services behind them.*

This lesson takes the backend designer's view of what goes in a BFF and how it compares with a gateway and GraphQL. Then come the token handler and app versions and slow networks and costs. A story from Puttur and a Node.js demo with two BFFs tie it together.

---

## 1. Understanding the Words

These words come up whenever a team discusses a BFF.

- **BFF:** A server built for one client experience that returns replies shaped for its screens.
- **Domain service:** A service that owns one area such as viewers or the catalogue with its data and rules.
- **Screen endpoint:** A BFF route such as `GET /home` that returns everything one screen draws.
- **Token handler:** A web BFF that keeps OAuth tokens on the server and gives the browser only a cookie.

> 💡 **Think of It Like This**
> 
> Think about a cooperative milk dairy. Its lab fixes the fat level and the price per litre. Three packing lines at the back serve different buyers. Homes get half litre pouches and hotels get big cans so each needs one delivery instead of forty pouches.
> 
> Each line has a crew who knows its buyers. No crew adds water or changes the fat.
> 
> **The lab is the domain services and each packing line is a BFF run by its client team. One can for forty pouches is a single call for a whole screen. Fat level is a business rule that stays with the lab.**

---

## 2. The Problem With One API for Every Client

A general API is the right start. Trouble begins when very different devices need different slices of the same data.

| Problem | What It Looks Like |
|---|---|
| Many calls per screen | The phone home calls profile and history and catalogue and access in two waves |
| Over fetching | Cast lists and four poster sizes for a tile that shows one small poster |
| Screen logic everywhere | Android and iOS and TV apps each join the same replies with their own bugs |
| One contract for all | A TV field waits in a shared queue and a web rename breaks old TV apps |

![One general API means four phone calls in two waits with every field. A BFF per client means one call for only what the screen draws and an adapter for old versions](../images/backend-for-frontend-bff/before-after.png)

*Same services underneath with a better deal for each client.*

Each wait on a crowded mobile link costs 200 to 600 ms while a trip between two servers in one data centre costs about a millisecond.

---

## 3. One Backend per Client Experience

Sam Newman described this pattern in 2015 and credited SoundCloud where it began. Each kind of client gets one small backend.

- **One per experience and not per device.** Android and iOS share a mobile BFF when their screens match while the TV gets its own.
- **The client team owns it.** A screen change and its data change ship together and the same team gets the alerts.
- **It sits behind the gateway.** The gateway still handles TLS and keys and limits while the BFF shapes.
- **It calls services and never their databases.**

---

## 4. What Belongs in a BFF and What Stays Out

A BFF knows screens and clients and nothing about how the business decides.

- **Shaping:** The fields one screen draws and the image size it needs and names the client code wants.
- **Combining calls:** Parallel calls to services close by. API Aggregation and API Composition later in this module go further.
- **Client specific auth:** The token handler for browsers or a device code sign in for a TV.
- **Feature flags:** A new card for Android 4.2 users while the website waits.
- **Partial failure:** Drop one card when its service is slow.

```js
app.get("/home", async (req, res) => {
  const [me, history] = await Promise.all([viewers.me(req.token), viewers.continueWatching(req.token)]);
  const ids = history.map((h) => h.showId);
  const [shows, access] = await Promise.all([catalogue.shows(ids), viewers.access(req.token, ids)]);
  res.json({
    hello: me.firstName,
    continue: history.map((h) => ({
      id: h.showId,
      title: shows[h.showId].title,
      poster: shows[h.showId].posters.w320,
      access: access[h.showId],
    })),
    showDownloads: flags.on("downloads", { client: "android", version: req.appVersion }),
  });
});
```

The `access` value comes from the viewer service because prices and plans and access rules stay in domain services. A line such as `plan === "yearly"` inside a BFF is a warning sign.

> **Golden Rule**
> 
> A BFF may pick and join and rename and format. Once it decides something the business cares about that logic belongs in a domain service.

---

## 5. The Token Handler BFF for Browsers

A native app keeps tokens in the Android Keystore or iOS Keychain. A browser has no safe place and one XSS bug can steal any token JavaScript reads. So the web BFF becomes the OAuth client. Session Based Authentication covered login and here is every call after it.

![The BFF checks Origin and a CSRF header and finds the session or answers 403 or 401. It refreshes a token close to expiry and calls the service with a Bearer token. The JSON reply holds no token](../images/backend-for-frontend-bff/token-handler.png)

*No token ever reaches the browser.*

```plaintext
HTTP/1.1 302 Found
Location: /
Set-Cookie: __Host-sid=<random session id>; Path=/; Secure; HttpOnly; SameSite=Strict

GET /api/home HTTP/1.1
Host: watch.example.in
Cookie: __Host-sid=<random session id>

GET /viewers/me HTTP/1.1
Host: viewer.internal
Authorization: Bearer <access token from the session store>
```

| Design Choice | Why It Matters |
|---|---|
| HttpOnly and Secure cookie | Script cannot read it and it never travels over plain HTTP |
| `__Host-` prefix and SameSite | The cookie stays on one host and other sites cannot send it |
| Tokens in a server side store | Access and refresh tokens never reach browser storage |
| An allow list of routes | The BFF is never an open proxy for any URL |
| Logout clears the session | The refresh token is revoked so a copied cookie dies |

A token handler does not stop XSS. Injected script can still call the BFF while the tab is open. It stops the token from being carried off and used elsewhere for days.

---

## 6. BFF Versus a General Gateway Versus GraphQL

These three get mixed up in design reviews.

| Option | What It Does | Fits When |
|---|---|---|
| General gateway | Routes and checks keys and limits for every client | Many services need one front door |
| BFF | Shapes and joins replies for one client and is owned by its team | Clients differ in screens or networks or login |
| GraphQL | One schema where each client asks for its fields | Clients read the same graph in flexible ways |

They combine well. BFFs sit behind the gateway and a BFF can expose GraphQL to its client. GraphQL alone can replace thin BFFs when clients differ only in fields but it does not handle client login or old app versions.

---

## 7. Versioning a BFF in Step With App Releases

A website and its BFF ship together. A phone or TV app lives on a device for months or years.

- **Web BFF**: Ships with the site and keeps old fields only briefly for open tabs.
- **Mobile BFF**: Serves many versions at once because rollouts take days and some people never upgrade.
- **Smart TV BFF**: Many TVs refresh apps only when the owner opens the store so versions live for years.
- **Partner API**: Machines call it so it gets no BFF and uses URL versions with long deprecation.

1. The app sends `X-App-Version` and the BFF counts calls per version.
2. Deploy the BFF before the app and only ever add fields.
3. Keep a small adapter for each old shape and delete it once that version drops under 1 percent of calls.
4. Below a minimum version return an error code that every version since 1.0 shows as an update screen.

![Below the minimum of 3.0 a request gets 426 with APP_TOO_OLD. Below 4.0 an adapter builds the old locked field. Newer apps get the access field](../images/backend-for-frontend-bff/versions.png)

*Every installed version gets a reply it understands.*

The adapter also shields old apps from service changes. In the demo the viewer service replaced a locked flag with access and the BFF still builds locked for 3.x installs. Some teams send 400 instead of the demo's 426 because 426 formally means a protocol change.

---

## 8. Fast Screens on Slow Mobile Networks

Most of the speed comes from moving work off the phone link.

| Technique | What It Saves |
|---|---|
| A single call for each screen | Waits on the phone link drop to one |
| Device sized fields and images | A 320 pixel poster and no cast list on a tile |
| gzip or brotli on JSON | Replies often shrink by 70 percent |
| ETag on screen replies | A repeat open with no change gets 304 and no body |
| A time budget per call | Its card is dropped and the screen still draws |

Cache shared data such as titles and posters for minutes. Cache personal data only with the viewer id in the key and send `Cache-Control: private` so a CDN never serves one viewer's home to another.

---

## 9. The Cost and When to Skip It

Every BFF is one more service to build and run.

| Cost | How Teams Keep It Small |
|---|---|
| Duplicated plumbing | A shared library for service clients and timeouts and logs |
| Duplicated rules that drift | No rules in BFFs because shared rules live in services |
| More services to watch | One BFF template with health checks and alerts ready |
| BFFs that grow fat | Review any pull request that adds a calculation |
| Contracts that break quietly | Contract tests between each BFF and its services |

> **Golden Rule**
> 
> Share plumbing through libraries and share rules through services. Never copy a rule into a BFF.

Skip a BFF for a single client or clients that show the same data. Skip it when the team cannot carry another pager or the callers are partner machines that want one stable API. One BFF shared by everyone is just a second general API.

---

## 10. A Real Story: The Festival Pass the TVs Did Not Know

Puttur in Dakshina Kannada sits among arecanut and rubber plantations. From November to May touring Yakshagana troupes perform there all night with drums and painted faces.

A startup there streams these shows to about 46,000 subscribers in coastal Karnataka and Mumbai and the Gulf. Founder Prathiksha Bangera grew up at night shows with her grandmother.

In early 2025 developer Yatish Kotian replaced one general API with three BFFs for phone and web and TV. The phone home went from six calls and 240 KB to one call of 9 KB.

To grey out locked tiles on slow TV chips without one access call per tile the TV team copied the access rule into the TV BFF. A monthly plan opened live shows and a yearly plan opened everything.

Before Deepavali 2025 Prathiksha launched a ₹149 festival pass for live and archive shows. The phone and web BFFs asked the viewer service and worked but the TV BFF did not know the plan. On opening night about 3,100 pass holders saw Subscribe to watch on every TV tile.

![The festival pass reached the viewer service and the phone and web BFFs. The TV BFF kept its own rule so 3,100 pass holders were locked out on TV](../images/backend-for-frontend-bff/incident.png)

*One copied rule broke the biggest screen in the house.*

Support got 1,400 messages in two hours and 260 people bought a second plan just to watch.

> 💡 **Step by Step**
> 
> - That night Yatish turned off the TV lock with a flag and let the playback service check access.
> - The viewer service got a batch endpoint that answers access for 40 shows in one call.
> - The TV BFF deleted its rule and now shows access from the service like the others.
> - Service clients and timeouts moved into a shared library that allows no rules.
> - Contract tests with a sample viewer for every plan ran in each BFF pipeline.
> - The troupe portal for 30 troupes stayed on the general API because a few report pages needed no BFF.

In November 2026 a season pass worked on every screen on the first night.

---

## 11. Two BFFs Over Two Services in Node.js

This demo puts a mobile BFF and a web BFF in front of a viewer service and a catalogue service. A fixed cost model for a weak link keeps the output the same on every run.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const listen = (handler) =>
  new Promise((resolve) => {
    const server = http.createServer(handler);
    server.listen(0, "127.0.0.1", () => resolve(server));
  });

const send = (res, status, body, headers = {}) => {
  res.writeHead(status, { "content-type": "application/json", ...headers });
  res.end(JSON.stringify(body));
};

const PHONE = { tripMs: 500, bytesPerMs: 25 };
const INSIDE_TRIP_MS = 4;

const VIEWER_TOKENS = new Map([
  ["demo-app-token-v501", "v_501"],
  ["demo-web-token-v501", "v_501"],
]);

const viewers = {
  v_501: {
    id: "v_501",
    first_name: "Sharanya",
    last_name: "K",
    phone: "+91XXXXXX4417",
    language: "kn",
    plan: { code: "festival_pass", name: "Festival pass", valid_till: "2026-11-20", covers: ["live", "archive"] },
    marketing_opt_in: false,
    created_at: "2024-12-02T18:40:11Z",
    devices: [{ kind: "android", model: "Redmi 12", app_version: "4.2.0" }, { kind: "tv", model: "Android TV 43 inch", app_version: "2.8.4" }],
    notifications: { new_shows: true, live_reminders: true, offers: false },
    billing: { method: "UPI", last_paid_on: "2026-11-10", last_amount_rupees: 149, gst_invoice_url: "https://cdn.example.com/inv/v_501-1110.pdf" },
    playback: { autoplay: true, data_saver: true, default_quality: "360p", subtitles: "en" },
  },
};

const watching = {
  v_501: [
    { show_id: "s104", position_sec: 5520, updated_at: "2026-11-12T21:05:00Z", device: "tv" },
    { show_id: "s221", position_sec: 1260, updated_at: "2026-11-11T22:40:00Z", device: "android" },
    { show_id: "s317", position_sec: 0, updated_at: "2026-11-10T20:15:00Z", device: "android" },
  ],
};

const poster = (id) => ({
  w320: `https://cdn.example.com/p/${id}-320.webp`,
  w640: `https://cdn.example.com/p/${id}-640.webp`,
  w1280: `https://cdn.example.com/p/${id}-1280.webp`,
  w1920: `https://cdn.example.com/p/${id}-1920.webp`,
});

const shows = {
  s104: { title: "Gadayuddha", troupe: "Kadaba Touring Troupe", kind: "archive", duration_sec: 10800, venue: "Temple ground Uppinangady" },
  s221: { title: "Sudhanva Kalaga", troupe: "Hill Road Troupe", kind: "archive", duration_sec: 9000, venue: "School ground Kadaba" },
  s317: { title: "Abhimanyu Kalaga", troupe: "Kadaba Touring Troupe", kind: "premiere", duration_sec: 11400, venue: "Town hall Puttur" },
};

const fullShow = (id) => ({
  id,
  ...shows[id],
  language: "kn",
  description: `${shows[id].title} performed through the night with the full chende and maddale ensemble and the original story as written for the stage. Recorded with four cameras and a separate audio mix for drums and singer. The troupe performs this story every season and this recording is from the opening week of the tour.`,
  cast: ["Bhagavata", "Chende", "Maddale", "Lead role", "Second lead", "Comic role", "Chorus"].map((role, i) => ({ role, artist: `Artist ${i + 1}`, profile_url: `https://cdn.example.com/a/${id}-${i + 1}` })),
  chapters: ["Opening prayer", "Entry of the king", "Court scene", "Battle", "Dialogue in verse", "Closing"].map((title, i) => ({ title, start_sec: i * 1800 })),
  posters: poster(id),
  trailers: [{ quality: "480p", url: `https://cdn.example.com/t/${id}-480.mp4` }, { quality: "720p", url: `https://cdn.example.com/t/${id}-720.mp4` }],
  qualities: ["240p", "360p", "480p", "720p", "1080p"],
  subtitles: ["kn", "tcy", "en"],
  geo_allowed: ["IN", "AE", "OM", "QA", "SA", "KW", "BH"],
  tags: ["yakshagana", "night show", "epic"],
  stats: { views: 18240, likes: 2210, shares: 390 },
  rating: "U",
  created_at: "2026-01-14T09:00:00Z",
  updated_at: "2026-10-30T11:20:00Z",
});

const accessFor = (plan, show) => (plan.covers.includes(show.kind) ? "full" : "preview");

const viewerService = await listen((req, res) => {
  const token = (req.headers.authorization ?? "").replace("Bearer ", "");
  const viewerId = VIEWER_TOKENS.get(token);
  if (!viewerId) return send(res, 401, { error: "missing or unknown token" });
  const url = new URL(req.url, "http://viewer");
  if (url.pathname === "/viewers/me") return send(res, 200, viewers[viewerId]);
  if (url.pathname === "/viewers/me/continue") return send(res, 200, { items: watching[viewerId] });
  if (url.pathname === "/access") {
    const ids = url.searchParams.get("ids").split(",");
    const plan = viewers[viewerId].plan;
    return send(res, 200, { access: Object.fromEntries(ids.map((id) => [id, accessFor(plan, shows[id])])) });
  }
  send(res, 404, { error: "no such path" });
});

const catalogueService = await listen((req, res) => {
  const url = new URL(req.url, "http://catalogue");
  if (url.pathname !== "/shows") return send(res, 404, { error: "no such path" });
  send(res, 200, { shows: url.searchParams.get("ids").split(",").map(fullShow) });
});

const base = (server) => `http://127.0.0.1:${server.address().port}`;
const VIEWER = base(viewerService);
const CATALOGUE = base(catalogueService);

const fetchJson = async (url, headers, meter) => {
  const res = await fetch(url, { headers });
  const text = await res.text();
  if (meter) {
    meter.requests += 1;
    meter.bytes += Buffer.byteLength(text);
  }
  return JSON.parse(text);
};

const loadScreenData = async (token, meter) => {
  const auth = { authorization: `Bearer ${token}` };
  const [me, cont] = await Promise.all([
    fetchJson(`${VIEWER}/viewers/me`, auth, meter),
    fetchJson(`${VIEWER}/viewers/me/continue`, auth, meter),
  ]);
  const ids = cont.items.map((item) => item.show_id).join(",");
  const [catalogue, access] = await Promise.all([
    fetchJson(`${CATALOGUE}/shows?ids=${ids}`, {}, meter),
    fetchJson(`${VIEWER}/access?ids=${ids}`, auth, meter),
  ]);
  const byId = Object.fromEntries(catalogue.shows.map((show) => [show.id, show]));
  return { me, items: cont.items.map((item) => ({ ...item, show: byId[item.show_id], access: access.access[item.show_id] })), waves: 2 };
};

const minutesLeft = (item) => Math.round((item.show.duration_sec - item.position_sec) / 60);

const versionOf = (text) => (text ?? "0.0.0").split(".").map(Number);
const older = (a, b) => {
  for (let i = 0; i < 3; i++) if (a[i] !== b[i]) return a[i] < b[i];
  return false;
};
const MIN_SUPPORTED = "3.0.0";
const ACCESS_FIELD_FROM = "4.0.0";

const calls = new Map();

const mobileBff = await listen(async (req, res) => {
  if (req.url !== "/home") return send(res, 404, { error: "no such screen" });
  const versionText = req.headers["x-app-version"];
  calls.set(versionText, (calls.get(versionText) ?? 0) + 1);
  const version = versionOf(versionText);
  if (older(version, versionOf(MIN_SUPPORTED))) {
    return send(res, 426, { error: { code: "APP_TOO_OLD", minVersion: MIN_SUPPORTED } });
  }
  const token = (req.headers.authorization ?? "").replace("Bearer ", "");
  const inside = { requests: 0, bytes: 0 };
  const data = await loadScreenData(token, inside);
  const legacy = older(version, versionOf(ACCESS_FIELD_FROM));
  const rows = data.items.map((item) => ({
    id: item.show_id,
    title: item.show.title,
    poster: item.show.posters.w320,
    minutesLeft: minutesLeft(item),
    ...(legacy ? { locked: item.access !== "full" } : { access: item.access }),
  }));
  send(res, 200, { hello: data.me.first_name, plan: data.me.plan.name, continue: rows }, {
    "x-inside-calls": String(inside.requests),
    "x-inside-waves": String(data.waves),
  });
});

const sessions = new Map([["sid_demo_7f3a", { viewer: "v_501", accessToken: "demo-web-token-v501" }]]);
const SITE = "https://watch.example.in";

const webBff = await listen(async (req, res) => {
  if (req.url !== "/api/home") return send(res, 404, { error: "not handled by this BFF" });
  const sid = /__Host-sid=([\w]+)/.exec(req.headers.cookie ?? "")?.[1];
  const session = sessions.get(sid);
  if (!session) return send(res, 401, { error: "please sign in" });
  if (req.headers.origin && req.headers.origin !== SITE) return send(res, 403, { error: "wrong origin" });
  const inside = { requests: 0, bytes: 0 };
  const data = await loadScreenData(session.accessToken, inside);
  const rows = data.items.map((item) => ({
    id: item.show_id,
    title: item.show.title,
    troupe: item.show.troupe,
    venue: item.show.venue,
    summary: item.show.description.split(". ")[0],
    poster: item.show.posters.w1280,
    durationMin: Math.round(item.show.duration_sec / 60),
    progressPercent: Math.round((item.position_sec / item.show.duration_sec) * 100),
    access: item.access,
  }));
  send(res, 200, { viewer: `${data.me.first_name} ${data.me.last_name}`, plan: data.me.plan, continue: rows }, {
    "x-inside-calls": String(inside.requests),
    "x-inside-waves": String(data.waves),
  });
});

const phoneMs = (trips, bytes, insideWaves = 0) => trips * PHONE.tripMs + insideWaves * INSIDE_TRIP_MS + Math.round(bytes / PHONE.bytesPerMs);
const fmt = (n) => n.toLocaleString("en-IN");
const summary = [];

console.log("1. The phone app calls the general services itself");
const direct = { requests: 0, bytes: 0 };
const data = await loadScreenData("demo-app-token-v501", direct);
const screen = data.items.map((item) => `${item.show.title} (${minutesLeft(item)} min left, ${item.access})`);
console.log(`requests ${direct.requests} in ${data.waves} waves  bytes ${fmt(direct.bytes)}`);
console.log(`the phone joins four replies to draw: ${screen.join(" | ")}`);
summary.push(["Phone app to services", direct.requests, data.waves, direct.bytes, phoneMs(data.waves, direct.bytes)]);

const callMobile = async (version) => {
  const res = await fetch(`${base(mobileBff)}/home`, {
    headers: { authorization: "Bearer demo-app-token-v501", "x-app-version": version },
  });
  const text = await res.text();
  return { status: res.status, text, body: JSON.parse(text), inside: res.headers.get("x-inside-calls"), waves: res.headers.get("x-inside-waves") };
};

console.log("\n2. The phone app calls the mobile BFF once");
const mobile = await callMobile("4.2.0");
const mobileBytes = Buffer.byteLength(mobile.text);
console.log(`GET /home  ${mobile.status}  bytes ${fmt(mobileBytes)}  BFF made ${mobile.inside} calls in ${mobile.waves} waves inside the data centre`);
console.log(JSON.stringify(mobile.body, null, 2));
summary.push(["Phone app to mobile BFF", 1, 1, mobileBytes, phoneMs(1, mobileBytes, Number(mobile.waves))]);

console.log("\n3. The browser calls the web BFF with only a cookie");
const callWeb = (headers) => fetch(`${base(webBff)}/api/home`, { headers });
const noCookie = await callWeb({ origin: SITE });
console.log(`no cookie         ${noCookie.status}  ${(await noCookie.json()).error}`);
const webRes = await callWeb({ cookie: "__Host-sid=sid_demo_7f3a", origin: SITE });
const webText = await webRes.text();
const web = JSON.parse(webText);
const webBytes = Buffer.byteLength(webText);
console.log(`with __Host-sid   ${webRes.status}  bytes ${fmt(webBytes)}  token in the reply ${webText.includes("token") ? "yes" : "no"}`);
console.log(JSON.stringify(web.continue[0], null, 2));
summary.push(["Browser to web BFF", 1, 1, webBytes, phoneMs(1, webBytes, Number(webRes.headers.get("x-inside-waves")))]);

console.log("\n4. The mobile BFF serves every app version still in the field");
for (const version of ["4.2.0", "3.6.1", "2.9.0"]) {
  const r = await callMobile(version);
  const pick = ({ poster, minutesLeft, ...rest }) => rest;
  const tail = r.status === 200 ? JSON.stringify(pick(r.body.continue[2])) : `${r.body.error.code}  needs ${r.body.error.minVersion} or newer`;
  console.log(`app ${version}  ${r.status}  ${tail}`);
}
console.log(`calls by version  ${[...calls].map(([v, n]) => `${v}: ${n}`).join("  ")}`);

console.log(`\n5. Cost on a weak link with ${PHONE.tripMs} ms per trip and ${PHONE.bytesPerMs} KB a second`);
console.log(`${"path".padEnd(26)}${"requests".padStart(9)}${"waits".padStart(7)}${"bytes".padStart(8)}${"about ms".padStart(10)}`);
for (const [name, requests, waits, bytes, ms] of summary) {
  console.log(`${name.padEnd(26)}${String(requests).padStart(9)}${String(waits).padStart(7)}${fmt(bytes).padStart(8)}${fmt(ms).padStart(10)}`);
}

for (const server of [viewerService, catalogueService, mobileBff, webBff]) {
  server.closeAllConnections();
  server.close();
}
```

Save the file as two_bffs.mjs and run `node two_bffs.mjs` in a terminal.

```plaintext
1. The phone app calls the general services itself
requests 4 in 2 waves  bytes 7,181
the phone joins four replies to draw: Gadayuddha (88 min left, full) | Sudhanva Kalaga (129 min left, full) | Abhimanyu Kalaga (190 min left, preview)

2. The phone app calls the mobile BFF once
GET /home  200  bytes 429  BFF made 4 calls in 2 waves inside the data centre
{
  "hello": "Sharanya",
  "plan": "Festival pass",
  "continue": [
    {
      "id": "s104",
      "title": "Gadayuddha",
      "poster": "https://cdn.example.com/p/s104-320.webp",
      "minutesLeft": 88,
      "access": "full"
    },
    {
      "id": "s221",
      "title": "Sudhanva Kalaga",
      "poster": "https://cdn.example.com/p/s221-320.webp",
      "minutesLeft": 129,
      "access": "full"
    },
    {
      "id": "s317",
      "title": "Abhimanyu Kalaga",
      "poster": "https://cdn.example.com/p/s317-320.webp",
      "minutesLeft": 190,
      "access": "preview"
    }
  ]
}

3. The browser calls the web BFF with only a cookie
no cookie         401  please sign in
with __Host-sid   200  bytes 1,206  token in the reply no
{
  "id": "s104",
  "title": "Gadayuddha",
  "troupe": "Kadaba Touring Troupe",
  "venue": "Temple ground Uppinangady",
  "summary": "Gadayuddha performed through the night with the full chende and maddale ensemble and the original story as written for the stage",
  "poster": "https://cdn.example.com/p/s104-1280.webp",
  "durationMin": 180,
  "progressPercent": 51,
  "access": "full"
}

4. The mobile BFF serves every app version still in the field
app 4.2.0  200  {"id":"s317","title":"Abhimanyu Kalaga","access":"preview"}
app 3.6.1  200  {"id":"s317","title":"Abhimanyu Kalaga","locked":true}
app 2.9.0  426  APP_TOO_OLD  needs 3.0.0 or newer
calls by version  4.2.0: 2  3.6.1: 1  2.9.0: 1

5. Cost on a weak link with 500 ms per trip and 25 KB a second
path                       requests  waits   bytes  about ms
Phone app to services             4      2   7,181     1,287
Phone app to mobile BFF           1      1     429       525
Browser to web BFF                1      1   1,206       556
```

Here is what each part of the code does.

1. **viewerService and catalogueService.** Domain services where only the viewer service decides access.
2. **loadScreenData.** Four calls in two waves since show ids come from the history.
3. **mobileBff.** Refuses apps below 3.0 and builds locked for 3.x and access for newer apps.
4. **webBff.** Turns the `__Host-sid` cookie into a token from its own store.
5. **phoneMs.** 500 ms per phone wait and 4 ms per inside wave plus download time.

Notice the phone path pulls 7,181 bytes over two waits while the mobile BFF sends 429 bytes in one. The web reply holds a 1280 pixel poster and no token. App 3.6.1 still works and app 2.9.0 gets a clear error.

Try these changes yourself.

1. Set tripMs to 900 and compare the paths.
2. Make the catalogue service fail and return the mobile home without posters.
3. Add a TV BFF that sends the 1920 pixel poster.

---

## 12. Common Mistakes

These mistakes turn a BFF into a burden.

- Business rules such as access copied into a BFF.
- One BFF shared by every client.
- A separate BFF team that every screen change waits on.
- Breaking reply changes while old versions are in use.
- Token handlers that forward any path.
- Personal screens in a shared cache.

---

## 13. Interview Questions

BFF questions come up in system design rounds about products with many clients.

| Question | Short Answer |
|---|---|
| What is a BFF? | A backend for one client experience that shapes replies from shared services. |
| What stays out of a BFF? | Core business rules such as pricing and access. |
| How does a BFF differ from an API gateway? | A gateway is one door for all clients. A BFF shapes replies for one client. |
| When would you pick GraphQL instead? | When clients differ only in fields. A BFF also covers login and old versions. |
| How do you serve old app versions? | Read the version header and keep adapters plus a minimum version error. |
| How does a token handler protect tokens? | Tokens stay on the server and the browser gets an HttpOnly cookie. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- A BFF is one small backend for each client experience owned by its team.
- It shapes and joins replies while rules stay in domain services.
- A token handler keeps OAuth tokens on the server behind an HttpOnly cookie.
- Mobile and TV BFFs serve old versions with adapters and a minimum version.
- Skip a BFF when clients do not really differ.

The next lesson **GraphQL** shows another answer to the same problem where each client writes a query for the fields it needs.
