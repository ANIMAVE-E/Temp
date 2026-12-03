# Backend for Frontend

*System Design For Frontend Engineers › Client Side Data Fetching*

Source: https://algorithmxlr8.io/frontend-system-design/backend-for-frontend

Most products begin with one general API that every client shares. Then a phone makes six calls to draw one home screen and downloads many fields it never shows. A **Backend for Frontend** or BFF is a thin server layer built for one client experience. It makes those calls near the services and sends the screen one reply in the exact shape it draws. The team that builds the screens usually owns it.

![The electrician app talks to an app BFF owned by the mobile team. The dealer portal talks to a web BFF owned by the web team. Both call the same shared services](../images/backend-for-frontend/overview.png)

*One BFF for each experience. Both sit in front of the same services.*

This lesson looks at a BFF from the frontend side. It covers shaping one reply per screen and who owns the layer. It shows why versioning gets hard once an app sits on thousands of phones and when a BFF is not worth it. A loyalty app for electricians from Haridwar runs through it and the demo replays its home screen.

---

## 1. Understanding Backend for Frontend

These words come up whenever a team talks about a BFF.

- **Backend for Frontend:** A server layer that serves one client such as the Android app. It returns replies shaped for that client's screens.
- **General purpose API:** One API for every client. Its endpoints follow the data such as `/scans` and not any one screen.
- **Downstream service:** A service the BFF calls. It owns its data and its business rules.
- **Installed version:** A copy of the app on a user's phone. Many run at once because people update late or never.
- **Minimum supported version:** The oldest app version the BFF still serves. Anything older is asked to install the latest release.

> 💡 **Think of It Like This**
> 
> Think about the class representative of an engineering batch. The exam cell and the accounts office and the placement cell all put up long notices for every student. The CR reads them and posts one short message in the batch WhatsApp group. Fees are due on Friday. The lab exam moved to Monday.
> 
> The final year CR adds placement news and the first year CR leaves it out. He never decides the fee amount or the exam date. When he switches to sending a PDF he keeps typing the short text for a few weeks because some classmates carry old phones that struggle with PDFs.
> 
> **The offices are the downstream services and their notices are the general API. Each CR is a BFF for one batch. Keeping the short text for old phones is serving installed app versions. A coaching class of six students needs no CR at all.**

---

## 2. Why One General API Hurts a Screen

A general API is a sensible starting point. Every client gets the same clean endpoints. The cost lands on screens that need a little data from many places.

| Problem | What the Screen Feels |
|---|---|
| Many round trips | Six calls for one screen and each trip over a weak link is slow |
| Dependent calls | Schemes need the state from the profile so they wait for a second wave |
| Over fetching | Fifty full scan records arrive for three rows on screen |
| Joins on the phone | A cheap phone stitches five replies together |
| One shared contract | A new field waits for a team that serves five other clients |

![The home screen on a weak 4G link makes one slow trip to the app BFF. The BFF makes fast calls to the services next to it](../images/backend-for-frontend/trips.png)

*The slow phone link is paid once.*

A BFF does not make any service faster. It moves the chatty work off the phone's slow link and onto the fast network inside the data centre. The phone makes one trip and downloads only what it draws.

---

## 3. Shaping a Response for One Screen

A BFF endpoint is designed backwards from the screen. Start from what the home screen draws and return exactly that. Here is one of the fifty scan records the general API sends on every home open.

```json
{
  "scan_id": "sc_9100",
  "product": { "code": "HW1015", "name": "House wire 1.5 sq mm 90 m", "pack_size": 1 },
  "points": 40,
  "batch_no": "B26300",
  "factory_code": "HRD-2",
  "status": "credited",
  "scanned_at": "2026-10-30T10:30:00.000Z",
  "dealer": { "id": "dl_118", "name": "Saini Electricals", "city": "Haridwar" },
  "device": { "model": "Redmi 9A", "app_version": "5.4.0" },
  "location": { "lat": 29.9457, "lng": 78.1642 }
}
```

The home screen shows three scans as one line each. This is the whole home reply from the BFF at 532 bytes.

```json
{
  "firstName": "Mukesh",
  "points": 1240,
  "expiring": { "points": 300, "on": "31 Dec" },
  "scheme": { "title": "Double points on 2.5 sq mm wire", "imageUrl": "https://cdn.example.com/s/sch41-360.webp" },
  "lastScans": [
    { "id": "sc_9100", "label": "House wire 1.5 sq mm 90 m", "points": 40 },
    { "id": "sc_9099", "label": "House wire 2.5 sq mm 90 m", "points": 60 },
    { "id": "sc_9098", "label": "Modular switch 6 A", "points": 10 }
  ],
  "redemption": { "amount": 500, "status": "paid" },
  "video": { "title": "Sizing an MCB for a 1.5 ton AC", "thumbUrl": "https://cdn.example.com/v/300-240.webp" }
}
```

| Job | Example on the Home Screen |
|---|---|
| Pick fields | Three scan rows instead of fifty full records |
| Join services | Profile and points and scans and schemes in one reply |
| Pick sizes | A 360 pixel banner instead of four image sizes |
| Name things for the UI | firstName instead of full_name |
| Survive a partial failure | A failed video service leaves one card empty and the rest still draws |

- **Belongs in the BFF**: Which calls a screen needs and in what order. Field names and image sizes for that client. What to send when one service fails.
- **Stays in the Services**: How many points a scan earns and when they expire. Who qualifies for a scheme. Storing the data and keeping it correct.

> **Golden Rule**
> 
> Shape in the BFF and decide in the services. If two BFFs compute the same rule they will soon disagree.

---

## 4. Who Owns the BFF

A BFF works best when the team that builds the screens also builds and runs it. A screen change and its data change then ship together without waiting on another team.

![The mobile team owns the reply shape and the calls and the alerts and old version rules. Service teams own the rules and the data and their API contracts](../images/backend-for-frontend/ownership.png)

*The screen team owns the shape. Service teams own the truth.*

- **One BFF per experience.** The Android app and the website get separate BFFs. An iOS app with the same screens can share the mobile one.
- **Never one BFF for everyone.** A BFF shared by every client grows back into a general API with an extra hop.
- **The pager goes with it.** When the home endpoint fails at night the mobile team is alerted.
- **Thin and boring.** Calls and mapping and error handling with no business rules.

On the web the BFF often lives inside the web app. A Next.js Route Handler or a React Router loader runs on the server and deploys with its pages. It can also keep OAuth tokens on the server while the browser holds only an httpOnly session cookie.

---

## 5. Versioning With App Releases

A web page and its BFF change in one deploy. A mobile app is a copy on someone's phone and that is where the two differ most.

- **Web BFF**: Pages and BFF ship together. A tab opened yesterday may still run yesterday's bundle so keep old fields for a short overlap.
- **Mobile BFF**: Each release passes store review and reaches phones over days through Google Play staged rollouts and App Store phased release. Some phones never install it.

So a mobile BFF follows a few rules.

1. Send the app version on every request in a header such as `X-App-Version`.
2. Add new fields freely because old apps ignore keys they do not know.
3. Never change the type or meaning of a field an installed version reads.
4. When a change cannot be additive shape the reply by version or add `/v2/home`.
5. Below a minimum supported version return `updateRequired` so the app shows a full screen prompt.
6. Retire an old shape once its version falls below an agreed share such as 1 percent.

![A change that only adds fields ships now. Any other change is shaped by app version until the old version drops under 1 percent](../images/backend-for-frontend/versions.png)

*Adding is free. Anything else needs a version check.*

Here is a handler that reads the version. Apps from 6.2 show ten recent scans while older apps keep their layout of three.

```typescript
const MIN_SUPPORTED = "5.0.0";

export async function getHome(req: Request): Promise<Response> {
  const version = req.headers.get("x-app-version") ?? "0.0.0";
  if (compareVersions(version, MIN_SUPPORTED) < 0) {
    return Response.json({ updateRequired: true, minVersion: MIN_SUPPORTED });
  }
  const electrician = await electricianFrom(req);
  const scanCount = compareVersions(version, "6.2.0") >= 0 ? 10 : 3;
  const home = await buildHome(electrician, { scanCount });
  return Response.json(home);
}
```

Old apps ignore new keys only if their JSON parser does. JavaScript simply never reads them. Kotlin's `kotlinx.serialization` throws on an unknown key unless `ignoreUnknownKeys` is on. Check this before the very first release.

> **Golden Rule**
> 
> Treat every installed version as a client you still serve. A mobile reply can grow but it can never shrink or change shape.

---

## 6. When Not to Build a BFF

A BFF is one more service to deploy and watch. It earns its place only when the screen pain is real.

| Situation | Better Choice |
|---|---|
| One web client and an API that already fits | Call it through a good client API layer |
| GraphQL where each screen asks for its own fields | Fragments already shape the reply |
| A small team with nobody to carry another pager | Add one screen endpoint to the shared API |
| An internal tool used by a dozen staff | Call the general API directly |
| A plan to share one BFF across every client | Keep the general API and skip the extra hop |

A quick test helps. Count the calls and unused bytes on your slowest screen and the clients that need its data in another shape. If all three are small skip the BFF.

---

## 7. A Real Story: The Balance That Broke on Old Phones

Haridwar in Uttarakhand is known for the evening Ganga aarti at Har Ki Pauri. Away from the ghats it has a large industrial estate.

A maker of house wires and switches there runs a loyalty app for electricians. Every pack hides a QR code. An electrician scans it after a job and earns points that he can send to his bank account by UPI. About 80,000 electricians in small towns use the app on budget Android phones with mobile data only.

The app first shared the general API with the dealer portal. Its home screen made six calls and pulled 67 KB for six small cards. Mobile lead Shweta Uniyal built an app BFF owned by her team and one call of 532 bytes replaced them.

Before Diwali the team wanted to show points close to expiry. Android developer Tarun Kandpal turned the points field from a number into an object in the same pull request as the app change. The BFF went live that evening while the new app sat in a 10 percent staged rollout. Every older install now read `[object Object] points` and electricians rang their dealers in a panic.

> 💡 **Step by Step**
> 
> - Shweta rolled the BFF back within the hour.
> - Every app began sending `X-App-Version` and the BFF logged calls per version.
> - Points went back to a number. Expiry came in a new expiring field that old apps ignored.
> - CI checked the home reply against the shape each of the last six versions expected.
> - Every version since 1.0 could show a full screen update prompt. Shweta set the minimum to 5.0 and 5.x installs kept the old shape.
> - The dealer portal team asked to reuse the home endpoint. Shweta said no and the web team built its own thin layer in Next.js Route Handlers.
> - The warehouse tool used by twelve staff kept calling the general API directly.

![Before the fix six calls pulled 67 KB and a changed points field broke old installs. After it one call returns 532 bytes and CI checks the last six versions](../images/backend-for-frontend/story.png)

*Same services. One reply per screen that never breaks installed apps.*

Three weeks later most phones had 6.0 and expiring points showed with no broken balance anywhere.

---

## 8. A Small BFF in JavaScript

This demo builds the home screen from the story. It fakes the services and a weak 4G link and counts bytes and time without real timers. It needs Node.js 18 or newer and no packages.

```js
const PHONE = { tripMs: 300, bytesPerMs: 50 };
const INSIDE = { tripMs: 8, bytesPerMs: 5000 };
const MIN_SUPPORTED = "5.0.0";

const MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
const short = (iso) => `${Number(iso.slice(8, 10))} ${MONTHS[Number(iso.slice(5, 7)) - 1]}`;
const day = (i) => new Date(Date.UTC(2026, 9, 30 - Math.floor(i / 3), 10, 30)).toISOString();
const cdn = (path) => `https://cdn.example.com/${path}`;

const PRODUCTS = [
  ["HW1015", "House wire 1.5 sq mm 90 m", 40], ["HW1025", "House wire 2.5 sq mm 90 m", 60], ["SW0006", "Modular switch 6 A", 10],
  ["FN1200", "Ceiling fan 1200 mm", 120], ["MC0032", "MCB 32 A double pole", 50], ["LB0020", "LED batten 20 W", 20],
];

const ME = {
  electrician_id: "el_2207", full_name: "Mukesh Saini", state_code: "UK", district: "Haridwar", tier: "gold", language: "hi",
  address: { line1: "Shop 4 Station Road", line2: "Jwalapur", city: "Haridwar", pin: "249407" },
  kyc: { status: "verified", document: "aadhaar", last4: "4410", verified_at: "2025-04-02T06:10:00Z" },
  payout: { upi_id: "mukesh.saini@upi", account_last4: "8812" }, dealer_id: "dl_118", joined_at: "2023-02-11T09:00:00Z",
  devices: [{ model: "Redmi 9A", os: "Android 10", app_version: "5.4.0", last_seen: day(0) }],
};

const POINTS = {
  electrician_id: "el_2207", balance: 1240, expiring: [{ points: 300, expires_on: "2026-12-31" }],
  ledger: Array.from({ length: 120 }, (_, i) => ({
    entry_id: `pl_${7000 - i}`, type: i % 9 ? "earn" : "redeem", points: i % 9 ? PRODUCTS[i % 6][2] : -500,
    reference: `sc_${9100 - i}`, created_at: day(i), note: "Credited after QR check against the dealer invoice",
  })),
};

const SCANS = Array.from({ length: 50 }, (_, i) => ({
  scan_id: `sc_${9100 - i}`, product: { code: PRODUCTS[i % 6][0], name: PRODUCTS[i % 6][1], pack_size: 1 },
  points: PRODUCTS[i % 6][2], batch_no: `B26${300 + i}`, factory_code: "HRD-2", status: "credited", scanned_at: day(i),
  dealer: { id: "dl_118", name: "Saini Electricals", city: "Haridwar" }, device: { model: "Redmi 9A", app_version: "5.4.0" },
  location: { lat: 29.9457, lng: 78.1642 },
}));

const REDEMPTIONS = Array.from({ length: 20 }, (_, i) => ({
  redemption_id: `rd_${880 - i}`, amount_rupees: 500, method: "upi", upi_id: "mukesh.saini@upi", status: "paid",
  utr: `630214${400 + i}`, requested_at: day(i * 9), paid_at: day(i * 9),
}));

const TERMS = "Points are credited only for packs bought from an authorised dealer and scanned within 90 days of the invoice. ";
const SCHEMES = ["Double points on 2.5 sq mm wire", "Fan fitting bonus of 50 points", "Refer a friend and earn 200", "Gold tier yearly gift",
  "Switch board combo points", "Training quiz reward", "Winter heater wiring bonus", "Dealer meet lucky draw"].map((title, i) => ({
  id: `sch_${41 + i}`, title, states: ["UK", "UP"], tiers: ["gold", "silver"], active: i === 0, ends_on: "2026-11-15",
  body: `${title}. `.repeat(12), terms: TERMS.repeat(8),
  images: Object.fromEntries([["s", 360], ["m", 720], ["l", 1080], ["banner", 1600]].map(([k, w]) => [k, cdn(`s/sch${41 + i}-${w}.webp`)])),
}));

const VIDEO_TITLES = ["Sizing an MCB for a 1.5 ton AC", "Earthing a new flat", "Wiring a fan regulator", "Reading a wire gauge"];
const VIDEOS = Array.from({ length: 12 }, (_, i) => ({
  video_id: `v_${300 + i}`, title: VIDEO_TITLES[i % 4], language: "hi", duration_sec: 240 + i * 30,
  description: "A senior electrician shows each step on a real board with safety checks. ".repeat(6),
  chapters: [0, 60, 120, 180].map((at, k) => ({ at, title: `Step ${k + 1}` })),
  sources: Object.fromEntries(["240p", "360p", "480p", "720p"].map((q) => [q, cdn(`v/${300 + i}-${q}.m3u8`)])),
  thumbnails: { s: cdn(`v/${300 + i}-240.webp`), m: cdn(`v/${300 + i}-480.webp`), l: cdn(`v/${300 + i}-960.webp`) },
}));

const ROUTES = {
  "/electricians/me": () => ME,
  "/points": () => POINTS,
  "/scans": () => SCANS,
  "/redemptions": () => REDEMPTIONS,
  "/schemes": (q) => SCHEMES.filter((s) => s.states.includes(q.state) && s.tiers.includes(q.tier)),
  "/videos": (q) => VIDEOS.filter((v) => v.language === q.language),
};

const createServices = (down = []) => (path) => {
  const url = new URL(path, "http://services.internal");
  if (down.includes(url.pathname)) throw new Error(`${url.pathname} is down`);
  return ROUTES[url.pathname](Object.fromEntries(url.searchParams));
};

function createLink(spec) {
  const link = { requests: 0, waves: 0, bytes: 0, ms: 0 };
  link.wave = (calls) => {
    link.waves++;
    let bytes = 0;
    const results = calls.map((call) => {
      link.requests++;
      try {
        const body = JSON.stringify(call());
        bytes += Buffer.byteLength(body);
        return { ok: true, data: JSON.parse(body) };
      } catch (e) {
        return { ok: false, error: e.message };
      }
    });
    link.bytes += bytes;
    link.ms += spec.tripMs + Math.round(bytes / spec.bytesPerMs);
    return results;
  };
  return link;
}

function loadAll(link, services) {
  const [me, points, scans, redemptions] = link.wave([
    () => services("/electricians/me"),
    () => services("/points?electricianId=el_2207"),
    () => services("/scans?electricianId=el_2207&limit=50"),
    () => services("/redemptions?electricianId=el_2207"),
  ]);
  const [schemes, videos] = link.wave([
    () => services(`/schemes?state=${me.data.state_code}&tier=${me.data.tier}`),
    () => services(`/videos?language=${me.data.language}`),
  ]);
  return { me, points, scans, redemptions, schemes, videos };
}

function toHome({ me, points, scans, redemptions, schemes, videos }) {
  const scheme = schemes?.find((s) => s.active);
  const soon = points.expiring[0];
  return {
    firstName: me.full_name.split(" ")[0],
    points: points.balance,
    expiring: soon ? { points: soon.points, on: short(soon.expires_on) } : null,
    scheme: scheme ? { title: scheme.title, imageUrl: scheme.images.s } : null,
    lastScans: scans.slice(0, 3).map((s) => ({ id: s.scan_id, label: s.product.name, points: s.points })),
    redemption: redemptions?.[0] ? { amount: redemptions[0].amount_rupees, status: redemptions[0].status } : null,
    video: videos?.[0] ? { title: videos[0].title, thumbUrl: videos[0].thumbnails.s } : null,
  };
}

function directHome(services) {
  const phone = createLink(PHONE);
  const r = loadAll(phone, services);
  if (!Object.values(r).every((x) => x.ok)) return { phone, home: null };
  return { phone, home: toHome(Object.fromEntries(Object.entries(r).map(([k, v]) => [k, v.data]))) };
}

const cmp = (a, b) => {
  const x = a.split(".").map(Number);
  const y = b.split(".").map(Number);
  for (let i = 0; i < 3; i++) if (x[i] !== y[i]) return x[i] - y[i];
  return 0;
};

const createBff = (services, release) => (appVersion) => {
  if (cmp(appVersion, MIN_SUPPORTED) < 0) return { body: { updateRequired: true, minVersion: MIN_SUPPORTED }, inside: null };
  const inside = createLink(INSIDE);
  const r = loadAll(inside, services);
  if (![r.me, r.points, r.scans].every((x) => x.ok)) return { body: { error: "HOME_UNAVAILABLE" }, inside };
  const missing = [];
  const optional = (name, x) => {
    if (!x.ok) missing.push(name);
    return x.ok ? x.data : null;
  };
  const home = toHome({
    me: r.me.data, points: r.points.data, scans: r.scans.data,
    redemptions: optional("redemption", r.redemptions), schemes: optional("scheme", r.schemes), videos: optional("video", r.videos),
  });
  const body = release === "A" ? { ...home, points: { total: home.points, expiring: home.expiring }, expiring: undefined } : home;
  return { body: missing.length ? { ...body, missing } : body, inside };
};

function viaBff(bff, appVersion) {
  const phone = createLink(PHONE);
  let inside = null;
  const [res] = phone.wave([() => {
    const out = bff(appVersion);
    inside = out.inside;
    return out.body;
  }]);
  phone.ms += inside?.ms ?? 0;
  return { phone, inside, home: res.data };
}

const APP_5_4 = (h) => `Balance ${h.points} points`;
const APP_6_0 = {
  A: (h) => `Balance ${h.points.total} points. ${h.points.expiring.points} expire on ${h.points.expiring.on}`,
  B: (h) => `Balance ${h.points} points. ${h.expiring.points} expire on ${h.expiring.on}`,
};

const drawHome = (h) => [
  `Hello ${h.firstName}  ${APP_6_0.B(h)}`,
  h.scheme && `Scheme   ${h.scheme.title}`,
  `Scans    ${h.lastScans.map((s) => `${s.label} +${s.points}`).join("  ")}`,
  h.redemption && `Payout   ₹${h.redemption.amount} by UPI ${h.redemption.status}`,
  h.video && `Video    ${h.video.title}`,
].filter(Boolean);

const kb = (bytes) => `${(bytes / 1024).toFixed(1)} KB`.padEnd(9);
const row = (label, link) => `   ${label.padEnd(27)} requests ${link.requests}  waves ${link.waves}  ${kb(link.bytes)} about ${link.ms.toLocaleString("en-IN")} ms`;

console.log("1. The home screen on a weak 4G link with 300 ms per trip and 50 KB per second");
const direct = directHome(createServices());
const bffB = createBff(createServices(), "B");
const viaB = viaBff(bffB, "6.0.0");
console.log(row("app calls the general API", direct.phone));
console.log(row("app calls the BFF", viaB.phone));
console.log(row("BFF inside the data centre", viaB.inside));
console.log(`   same screen from both       ${JSON.stringify(direct.home) === JSON.stringify(viaB.home)}`);
for (const line of drawHome(viaB.home)) console.log(`   ${line}`);

console.log("\n2. Old apps are still installed when the BFF changes");
const bffA = createBff(createServices(), "A");
console.log("   release A turns points into an object");
console.log(`     app 6.0.0   ${APP_6_0.A(viaBff(bffA, "6.0.0").home)}`);
console.log(`     app 5.4.0   ${APP_5_4(viaBff(bffA, "5.4.0").home)}`);
console.log("   release B keeps points and adds expiring");
console.log(`     app 6.0.0   ${APP_6_0.B(viaBff(bffB, "6.0.0").home)}`);
console.log(`     app 5.4.0   ${APP_5_4(viaBff(bffB, "5.4.0").home)}`);
const old = viaBff(bffB, "4.9.0");
console.log(`   app 4.9.0     ${JSON.stringify(old.home)}  service calls ${old.inside?.requests ?? 0}`);

console.log("\n3. The video service is down");
const broken = directHome(createServices(["/videos"]));
console.log(`   app calls the general API   ${broken.home ? "home drawn" : "Could not load home. Try again"}`);
const partial = viaBff(createBff(createServices(["/videos"]), "B"), "6.0.0");
const cards = drawHome(partial.home);
console.log(`   app calls the BFF           ${cards.length} cards drawn  missing ${partial.home.missing.join(" ")}`);
for (const line of cards) console.log(`   ${line}`);
```

Save the file as bff_home.mjs and run `node bff_home.mjs` in a terminal.

```plaintext
1. The home screen on a weak 4G link with 300 ms per trip and 50 KB per second
   app calls the general API   requests 6  waves 2  67.3 KB   about 1,978 ms
   app calls the BFF           requests 1  waves 1  0.5 KB    about 341 ms
   BFF inside the data centre  requests 6  waves 2  67.3 KB   about 30 ms
   same screen from both       true
   Hello Mukesh  Balance 1240 points. 300 expire on 31 Dec
   Scheme   Double points on 2.5 sq mm wire
   Scans    House wire 1.5 sq mm 90 m +40  House wire 2.5 sq mm 90 m +60  Modular switch 6 A +10
   Payout   ₹500 by UPI paid
   Video    Sizing an MCB for a 1.5 ton AC

2. Old apps are still installed when the BFF changes
   release A turns points into an object
     app 6.0.0   Balance 1240 points. 300 expire on 31 Dec
     app 5.4.0   Balance [object Object] points
   release B keeps points and adds expiring
     app 6.0.0   Balance 1240 points. 300 expire on 31 Dec
     app 5.4.0   Balance 1240 points
   app 4.9.0     {"updateRequired":true,"minVersion":"5.0.0"}  service calls 0

3. The video service is down
   app calls the general API   Could not load home. Try again
   app calls the BFF           4 cards drawn  missing video
   Hello Mukesh  Balance 1240 points. 300 expire on 31 Dec
   Scheme   Double points on 2.5 sq mm wire
   Scans    House wire 1.5 sq mm 90 m +40  House wire 2.5 sq mm 90 m +60  Modular switch 6 A +10
   Payout   ₹500 by UPI paid
```

Here is what each part of the code does.

1. **ROUTES.** Fake services with full general API records.
2. **createLink.** Each wave of parallel calls costs one trip plus download time.
3. **loadAll.** Makes six calls in two waves because schemes and videos need the profile first.
4. **directHome.** The app calls the general API and builds the screen on the phone.
5. **createBff.** Makes the same calls on the fast link and returns one small reply. It checks the app version and empties a failed section.
6. **APP_5_4 and APP_6_0.** The old and new app drawing the balance.

In part 1 both paths draw the same screen. The direct path costs about 1,978 ms and the BFF path about 341 ms. Part 2 replays the Diwali bug. Release A breaks the old app and release B works for both. App 4.9 sits below the minimum and gets only the update prompt. In part 3 the video service fails. The direct app loses the whole screen while the BFF drops one card.

Try these changes yourself.

1. Set tripMs in PHONE to 600 and see which path suffers more.
2. Make the scans service fail and decide whether the home screen should still draw.

---

## 9. Common Mistakes

These mistakes turn a helpful BFF into a burden.

- Putting business rules such as points expiry inside the BFF.
- Sharing one BFF across the app and the website.
- Changing the type of a field and shipping the app change in the same release.
- Adding the force update prompt only after many versions are already installed.
- Handing the BFF to a separate team so every screen change waits in their queue.
- Building a BFF for one web client whose API already fits.

---

## 10. Interview Questions

These questions check whether the BFF idea is clear from the frontend side.

| Question | Short Answer |
|---|---|
| What is a Backend for Frontend? | A thin server layer for one client that calls shared services and returns replies shaped for its screens. |
| Why does a BFF help a mobile screen? | One trip from the phone and only the bytes it draws. The many calls run near the services. |
| Who should own the BFF? | The team that owns the screens. They decide the reply shape and carry the pager. |
| What stays out of a BFF? | Business rules and stored data. Those belong to the services. |
| How do you change a mobile BFF reply safely? | Add fields and keep old ones. Shape by app version when you must. |
| What happens below the minimum version? | The BFF returns updateRequired and the app shows a full screen prompt. |
| When would you skip a BFF? | One client with a fitting API or GraphQL with fragments or a very small team. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- A BFF is a thin layer built for one client experience.
- It joins many service calls and returns one reply shaped for a screen.
- The screen team owns its BFF and the services keep the business rules.
- Each experience gets its own BFF and no BFF serves every client.
- Mobile replies may only grow because old versions stay installed.
- Skip it when one client and a fitting API or GraphQL already serve the screens.

The next lesson **Loading, Error and Empty States** shows what a screen should draw while that reply is on its way or when part of it fails.
