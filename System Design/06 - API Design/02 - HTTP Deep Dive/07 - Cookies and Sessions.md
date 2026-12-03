# Cookies and Sessions

*API Design › HTTP Deep Dive*

Source: https://algorithmxlr8.io/api-design/cookies-and-sessions

HTTP forgets you the moment it answers. Yet a shopping site keeps you logged in for days and remembers your cart. That memory comes from **cookies** and **sessions**. A cookie is a small value the server asks the browser to keep and send back. A session keeps the real data on the server and puts only a random id in the cookie.

![After login the server stores a session and sends Set-Cookie with only the id. The browser returns it in a Cookie header and the server finds the shop and its cart](../images/cookies-and-sessions/overview.png)

*The cookie carries a key and the server keeps the rest.*

This lesson covers cookie headers and attributes and first and third party cookies. Then come session stores and fixation and logout and expiry and many servers and mobile tokens. A story from Khambhat shows a load balancer cookie emptying 740 carts in one night.

---

## 1. Understanding the Words

These terms come up in every session design.

- **Cookie:** A small name and value the browser stores for a site and sends back.
- **Set-Cookie:** The response header that stores or changes or deletes a cookie.
- **Cookie header:** The request header that carries matching cookies back.
- **Session:** Data the server keeps about one visitor between requests.
- **Session id:** A long random value naming one session. It is all the browser holds.
- **Session store:** Where sessions live such as process memory or Redis or a database.
- **Sticky session:** A load balancer setting that keeps one visitor on one server.

> 💡 **Think of It Like This**
> 
> Think about the shoe stand outside a busy temple. You hand over your shoes and get a small metal token stamped 214. Your pair sits on rack 214 behind the counter.
> 
> On the way out the token gets your shoes back. It is useless at the temple across the road and dies when the stand closes at night. A careful attendant never accepts a token a stranger slipped you and gives a fresh one from his own box. When a second gate opens both stands share one rack.
> 
> **The token is the cookie and 214 is the session id. The rack is the session store. One temple only is Domain and closing time is expiry. A fresh token is rotating the id at login. Two gates on one rack is a shared store.**

---

## 2. How Cookies Give HTTP a Memory

A cookie is two headers working together. The server sends one and the browser answers with the other on later requests.

```plaintext
HTTP/1.1 200 OK
Content-Type: application/json
Set-Cookie: __Host-sid=q7Lm2Xc9RtA0vPz4WkN8bE; Path=/; Max-Age=43200; Secure; HttpOnly; SameSite=Lax
Set-Cookie: theme=dark; Domain=kiteorders.in; Path=/; Max-Age=31536000; SameSite=Lax

{"shop":"K-104"}
```

Every later request to the site carries both values on one line.

```plaintext
GET /cart HTTP/1.1
Host: kiteorders.in
Cookie: __Host-sid=q7Lm2Xc9RtA0vPz4WkN8bE; theme=dark
```

- Each cookie gets its own Set-Cookie line because an Expires date already contains a comma.
- The Cookie header carries only names and values. Attributes never come back.
- Browsers keep about 4 KB per cookie and every matching request carries them all. Keep them small.

HTTP stays stateless because each request still brings everything the server needs.

---

## 3. Cookie Attributes

Attributes decide where a cookie goes and how long it lives and who can read it.

| Attribute | Example | What It Does |
|---|---|---|
| Domain | Domain=kiteorders.in | Adds every subdomain. Without it only the exact host gets the cookie |
| Path | Path=/admin | Limits it to URLs under that path. A filter and not a security wall |
| Expires | Expires=Sun, 11 Jan 2026 18:30:00 GMT | Ends it at a fixed date |
| Max-Age | Max-Age=43200 | Ends it after that many seconds and wins over Expires |
| Secure | Secure | Sends it only over HTTPS |
| HttpOnly | HttpOnly | Hides it from page JavaScript but still sends it |
| SameSite | SameSite=Lax | Decides whether requests from other sites carry it |

- With no Expires or Max-Age the cookie dies when the browser closes. Max-Age=0 deletes it if Path and Domain match.
- HttpOnly stops an XSS script from reading the id.
- The `__Host-` prefix forces Secure and Path=/ and no Domain so no subdomain can overwrite the cookie.

> **Golden Rule**
> 
> A session cookie always carries Secure and HttpOnly and SameSite. Give it the `__Host-` prefix so nothing can widen or replace it.

---

## 4. SameSite and Third Party Cookies

SameSite decides whether requests started by other sites carry your cookie.

A site is the scheme plus the registered domain. So api.kiteorders.in and kiteorders.in are one site while evil.example is another.

![Strict sends the cookie only within the same site. Lax adds links from other sites but not their form posts or fetches. None always sends it](../images/cookies-and-sessions/samesite.png)

*Lax suits most session cookies.*

- With **Strict** a user who taps your link in a chat app arrives logged out.
- **Lax** allows GET links from other sites and blocks their forms and fetches. That stops most CSRF which Module 9 covers.
- **None** must come with Secure and suits only widgets embedded on other sites.
- Chrome treats a cookie without SameSite as Lax but Firefox and Safari do not. Always set SameSite yourself.

A **first party** cookie belongs to the site in the address bar. A **third party** cookie belongs to another site whose pixel or script or iframe the page loads.

- **First party**: Set by kiteorders.in while you are on kiteorders.in. Holds logins and carts. Every browser allows it.
- **Third party**: Set by adsnet.example through a pixel on kiteorders.in to track people across sites. Safari blocks it and Firefox gives each top site its own jar.

Serve your API from a subdomain such as api.kiteorders.in so its cookies stay same site.

---

## 5. Server Side Sessions

Anyone at the keyboard can read or edit a cookie. So real data stays on the server and the cookie carries only a key.

1. At login the server makes an id of at least 128 random bits such as 16 bytes from `crypto.randomBytes`.
2. It saves the shop and role and login time under that id.
3. It returns the id in Set-Cookie and nothing more.
4. Each later request brings the id and the server loads the record.

| Store | Good For | Watch Out |
|---|---|---|
| Process memory | One server in development | Lost on restart and unseen by other servers |
| Redis | Most production apps | Needs its own uptime and a TTL per key |
| Database table | Small apps that already have a database | One extra read per request |
| Signed cookie | Tiny data and no store | Cannot be revoked early |

Even `express-session` warns that its default memory store leaks and is not meant for production.

---

## 6. Session Fixation and Rotating the Id

In session fixation the attacker chooses your session id before you log in. If the server keeps that id the attacker is logged in as you.

![The attacker plants id S2 in the victim's browser before login. Without rotation S2 then opens the victim's cart. With rotation the victim gets S4 and S2 is deleted](../images/cookies-and-sessions/fixation.png)

*One fresh id at login closes the attack.*

Old frameworks took ids from the URL. A weak subdomain can also plant a cookie for the parent domain.

- Issue a new id at login and delete the old record. Copy any guest cart across.
- Rotate again when rights change such as entering admin pages.
- Accept only ids your own store created. In Express call `req.session.regenerate` at login.

---

## 7. Logout and Expiry

A session ends at logout or after a timeout. Both must happen on the server.

Logout is a POST or DELETE such as DELETE /sessions/current. The server deletes the record and clears the cookie.

```plaintext
HTTP/1.1 204 No Content
Set-Cookie: __Host-sid=; Path=/; Max-Age=0; Secure; HttpOnly; SameSite=Lax
```

> **Golden Rule**
> 
> Logout deletes the session record first. A cleared cookie alone leaves every copied id working.

| Timeout | What It Means | Typical Value |
|---|---|---|
| Idle | Ends after a quiet period and each request pushes it further | 15 to 30 minutes for banking and hours for shopping |
| Absolute | Ends a fixed time after login however busy | 8 to 12 hours for work apps |

A Redis TTL gives the idle timeout and a login time in the record enforces the absolute one. Logging out every device needs a list of session ids per user.

---

## 8. Sticky Sessions or a Shared Store

One server can keep sessions in memory. Add a second and a request may land where the session is not.

![Sticky sessions keep the session in one server's memory so restarts log users out. A shared store keeps it in Redis or a database so restarts go unnoticed and load stays even](../images/cookies-and-sessions/sticky-vs-shared.png)

*Sticky sessions hide the problem while a shared store removes it.*

- **Sticky sessions** pin a visitor through a load balancer cookie or an IP hash. Indian mobile carriers put many users behind one IP so IP hashing piles them onto one server.
- **A shared store** lets any server read any session. Redis in the same data centre answers in under a millisecond.

Stickiness can still help WebSockets but the session belongs in a shared store.

---

## 9. When APIs Prefer Tokens

Cookies are a browser feature and so are their protections.

A native app has no SameSite rules and no page script for HttpOnly to hide from. So mobile APIs usually send a token in the Authorization header that the app keeps in the Keystore or Keychain.

| Point | Session Cookie | Bearer Token |
|---|---|---|
| Attached by | The browser on every matching request | The app on each call |
| Works across domains | No | Yes |
| CSRF risk | Yes | No |
| Revoking | Delete the store record | Easy if opaque and harder for JWT |

Many APIs use cookies for the website and tokens for the app. Module 7 covers session based authentication and JWT.

---

## 10. A Real Story: The Carts That Vanished at Nine

Khambhat in Anand district of Gujarat is known for its kites. Before Uttarayan in January families there work late cutting paper and bamboo.

A startup there ran a wholesale ordering site for kite shops across Gujarat. Owners ordered after closing time and a typical order of 55 lines took about an hour. Founder Bhavik Chunara ran it on one Node.js server with sessions and carts in memory.

For the January rush developer Tejal Kharva added two servers behind a load balancer. She turned on sticky sessions with a 60 minute stickiness cookie copied from a tutorial.

On the first Sunday of January about 2,600 owners logged in between 8 and 9 PM. Around nine the stickiness cookies of owners still ordering began to end and the load balancer picked again. Two in three landed on a server that had never seen their session. They got the login page and then an empty cart.

![A shop logs in at 8 PM on server A where its cart lives. At 9 PM the stickiness cookie ends and server B or C gets the next request. It has no such session so the owner sees a login page and an empty cart](../images/cookies-and-sessions/bug.png)

*The session cookie was fine. The load balancer cookie ended first.*

By 10:30 PM about 740 carts had vanished. The night closed at ₹31 lakh against ₹58 lakh the Sunday before. Tejal saw session not found errors start exactly 60 minutes after the login peak.

> 💡 **Step by Step**
> 
> - Sessions moved to a shared Redis store.
> - Carts moved to a database table keyed by shop.
> - Stickiness went off and round robin came back.
> - The cookie became `__Host-sid` with every safe attribute and a fresh id at each login.
> - Redis keys got a two hour idle TTL and a 12 hour absolute limit.
> - A load test logged in 3,000 fake shops and restarted a server midway.

The next Sunday 2,900 shops ordered with no lost carts. Bhavik now asks one question about anything kept in a session. What happens when the next request lands on another server?

---

## 11. See Cookies and Sessions Work in Node.js

This demo runs a kite order API with a session store and a fake clock. It models which requests carry which cookie. Then it tries fixation and logout and expiry and three servers.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";
import { randomBytes } from "node:crypto";

let minute = 0;
const IDLE = 120;
const ABSOLUTE = 720;
const labels = new Map();
const mask = (text) => text.replace(/[A-Za-z0-9_-]{22}/g, (id) => {
  if (!labels.has(id)) labels.set(id, `S${labels.size + 1}`);
  return labels.get(id);
});
const row = (left, right) => console.log(`  ${left.padEnd(30)}${right}`);

const makeStore = () => {
  const map = new Map();
  const open = (data) => {
    const id = randomBytes(16).toString("base64url");
    map.set(id, { ...data, born: minute, seen: minute });
    return id;
  };
  const find = (id) => {
    const s = map.get(id);
    if (s && minute - s.seen < IDLE && minute - s.born < ABSOLUTE) return Object.assign(s, { seen: minute });
    map.delete(id);
    return null;
  };
  return { open, find, drop: (id) => map.delete(id) };
};

const sidOf = (req) => (req.headers.cookie ?? "").split("; ").find((c) => c.startsWith("__Host-sid="))?.slice(11);
const sidCookie = (id) => `__Host-sid=${id}; Path=/; Max-Age=${ABSOLUTE * 60}; Secure; HttpOnly; SameSite=Lax`;
const cleared = "__Host-sid=; Path=/; Max-Age=0; Secure; HttpOnly; SameSite=Lax";

const running = [];
const start = async (name, store, rotate = true) => {
  const server = http.createServer(async (req, res) => {
    let body = "";
    for await (const chunk of req) body += chunk;
    const input = body ? JSON.parse(body) : {};
    const url = new URL(req.url, "http://local");
    const id = sidOf(req);
    const send = (status, data, cookie) => {
      res.writeHead(status, { "Content-Type": "application/json", ...(cookie ? { "Set-Cookie": cookie } : {}) });
      res.end(JSON.stringify({ server: name, ...data }));
    };
    if (url.pathname === "/browse") {
      if (id && store.find(id)) return send(200, {});
      return send(200, {}, sidCookie(store.open({ shop: null, cart: [] })));
    }
    if (url.pathname === "/login") {
      const old = id ? store.find(id) : null;
      if (old && !rotate) {
        old.shop = input.shop;
        return send(200, { shop: input.shop });
      }
      if (id) store.drop(id);
      return send(200, { shop: input.shop }, sidCookie(store.open({ shop: input.shop, cart: old?.cart ?? [] })));
    }
    const session = id ? store.find(id) : null;
    if (!session?.shop) return send(401, { error: "login needed" });
    if (url.pathname === "/logout") {
      if (url.searchParams.get("only") !== "cookie") store.drop(id);
      return send(200, {}, cleared);
    }
    if (req.method === "POST") session.cart.push(input.line);
    send(200, { shop: session.shop, lines: session.cart.length });
  });
  await new Promise((r) => server.listen(0, "127.0.0.1", r));
  running.push(server);
  return `http://127.0.0.1:${server.address().port}`;
};

const call = async (base, path, { sid, method = "GET", body } = {}) => {
  const headers = {};
  if (sid) headers.Cookie = `__Host-sid=${sid}`;
  if (body) headers["Content-Type"] = "application/json";
  const res = await fetch(base + path, { method, headers, body: body && JSON.stringify(body) });
  const setCookie = res.headers.get("set-cookie");
  return { status: res.status, data: await res.json(), setCookie, sid: setCookie?.match(/^__Host-sid=([^;]+)/)?.[1] };
};
const login = (base, shop, sid) => call(base, "/login", { method: "POST", body: { shop }, sid });

console.log("1. HTTP alone forgets");
const main = await start("A", makeStore());
for (const n of [1, 2]) {
  const r = await call(main, "/cart");
  row(`GET /cart try ${n}`, `${r.status} ${r.data.error}`);
}

console.log("\n2. Set-Cookie and Cookie");
let r = await login(main, "K-104");
const sid = r.sid;
row("POST /login", `${r.status} Set-Cookie: ${mask(r.setCookie)}`);
row("session id length", `${sid.length} characters from 16 random bytes`);
await call(main, "/cart", { sid, method: "POST", body: { line: "Plain kites x 500" } });
r = await call(main, "/cart", { sid });
row(`Cookie: __Host-sid=${mask(sid)}`, `${r.status} shop ${r.data.shop} with ${r.data.lines} line`);

console.log("\n3. Which requests carry each cookie");
const siteOf = (host) => host.split(".").slice(-2).join(".");
const jar = [
  { name: "__Host-sid", host: "kiteorders.in", path: "/", secure: true, sameSite: "Lax" },
  { name: "theme", domain: "kiteorders.in", path: "/", secure: false, sameSite: "Lax" },
  { name: "admin_sid", host: "kiteorders.in", path: "/admin", secure: true, sameSite: "Strict" },
  { name: "ad_id", host: "adsnet.example", path: "/", secure: true, sameSite: "None" },
];
const sends = (c, req) => {
  const u = new URL(req.url);
  const hostOk = c.domain ? u.hostname === c.domain || u.hostname.endsWith(`.${c.domain}`) : u.hostname === c.host;
  const pathOk = c.path === "/" || u.pathname === c.path || u.pathname.startsWith(`${c.path}/`);
  const secureOk = !c.secure || u.protocol === "https:";
  const cross = siteOf(req.from) !== siteOf(u.hostname);
  const sameSiteOk = !cross || c.sameSite === "None" || (c.sameSite === "Lax" && req.kind === "link");
  return hostOk && pathOk && secureOk && sameSiteOk;
};
const requests = [
  { what: "cart page link", url: "https://kiteorders.in/cart", from: "kiteorders.in", kind: "link" },
  { what: "fetch to api subdomain", url: "https://api.kiteorders.in/v1/cart", from: "kiteorders.in", kind: "fetch" },
  { what: "cart page over http", url: "http://kiteorders.in/cart", from: "kiteorders.in", kind: "link" },
  { what: "admin page link", url: "https://kiteorders.in/admin/orders", from: "kiteorders.in", kind: "link" },
  { what: "admin link from chat.example", url: "https://kiteorders.in/admin/orders", from: "chat.example", kind: "link" },
  { what: "form POST from evil.example", url: "https://kiteorders.in/cart", from: "evil.example", kind: "post" },
  { what: "ad pixel on kiteorders.in", url: "https://adsnet.example/pixel", from: "kiteorders.in", kind: "fetch" },
];
row("request", jar.map((c) => c.name.padEnd(12)).join("").trimEnd());
for (const req of requests) row(req.what, jar.map((c) => (sends(c, req) ? "yes" : "no").padEnd(12)).join("").trimEnd());

console.log("\n4. Session fixation");
const weak = await start("W", makeStore(), false);
for (const [label, base] of [["id kept at login", weak], ["id rotated at login", main]]) {
  const planted = (await call(base, "/browse")).sid;
  const after = (await login(base, "K-221", planted)).sid ?? planted;
  const attacker = await call(base, "/cart", { sid: planted });
  row(label, `planted ${mask(planted)} victim now ${mask(after)} attacker gets ${attacker.status}${attacker.data.shop ? ` as ${attacker.data.shop}` : ""}`);
}

console.log("\n5. Logout");
for (const [label, path] of [["clear cookie only", "/logout?only=cookie"], ["delete from store too", "/logout"]]) {
  const copy = (await login(main, "K-305")).sid;
  const out = await call(main, path, { sid: copy, method: "POST" });
  const again = await call(main, "/cart", { sid: copy });
  row(label, `${out.setCookie.split(";").slice(0, 3).join(";")} then copied id gets ${again.status}`);
}

console.log("\n6. Expiry with a fake clock");
const idle = (await login(main, "K-412")).sid;
for (const gap of [119, 119, 120]) {
  minute += gap;
  row(`quiet for ${gap} minutes`, String((await call(main, "/cart", { sid: idle })).status));
}
const busyStart = minute;
const busy = (await login(main, "K-418")).sid;
let status = 200;
while (status === 200) {
  minute += 20;
  status = (await call(main, "/cart", { sid: busy })).status;
}
row("active every 20 minutes", `${status} at minute ${minute - busyStart} after login`);

console.log("\n7. Three servers behind a load balancer");
minute = 2000;
const cluster = async (shared) => {
  const common = makeStore();
  const list = [];
  for (const name of ["A", "B", "C"]) list.push(await start(name, shared ? common : makeStore()));
  return list;
};
const balancer = (list, sticky) => {
  let next = 0;
  let pin = null;
  return (fn) => {
    if (!sticky) return fn(list[next++ % list.length]);
    if (!pin || minute >= pin.until) pin = { base: list[next++ % list.length], until: minute + 60 };
    return fn(pin.base);
  };
};
for (const [label, shared, sticky] of [["memory and round robin", false, false], ["memory and 60 min sticky", false, true], ["shared store and round robin", true, false]]) {
  const t0 = minute;
  const lb = balancer(await cluster(shared), sticky);
  const s = (await lb((base) => login(base, "K-509"))).sid;
  const seen = [];
  for (let i = 0; i < 4; i++) {
    minute += 20;
    const res = await lb((base) => call(base, "/cart", { sid: s }));
    seen.push(`${minute - t0}m ${res.data.server} ${res.status}`);
  }
  row(label, seen.join("  "));
  minute += 100;
}

for (const server of running) server.close();
```

Save the file as cookies_sessions.mjs and run `node cookies_sessions.mjs` in a terminal. Real ids are 22 random characters so the output shows labels like S1 instead.

```plaintext
1. HTTP alone forgets
  GET /cart try 1               401 login needed
  GET /cart try 2               401 login needed

2. Set-Cookie and Cookie
  POST /login                   200 Set-Cookie: __Host-sid=S1; Path=/; Max-Age=43200; Secure; HttpOnly; SameSite=Lax
  session id length             22 characters from 16 random bytes
  Cookie: __Host-sid=S1         200 shop K-104 with 1 line

3. Which requests carry each cookie
  request                       __Host-sid  theme       admin_sid   ad_id
  cart page link                yes         yes         no          no
  fetch to api subdomain        no          yes         no          no
  cart page over http           no          yes         no          no
  admin page link               yes         yes         yes         no
  admin link from chat.example  yes         yes         no          no
  form POST from evil.example   no          no          no          no
  ad pixel on kiteorders.in     no          no          no          yes

4. Session fixation
  id kept at login              planted S2 victim now S2 attacker gets 200 as K-221
  id rotated at login           planted S3 victim now S4 attacker gets 401

5. Logout
  clear cookie only             __Host-sid=; Path=/; Max-Age=0 then copied id gets 200
  delete from store too         __Host-sid=; Path=/; Max-Age=0 then copied id gets 401

6. Expiry with a fake clock
  quiet for 119 minutes         200
  quiet for 119 minutes         200
  quiet for 120 minutes         401
  active every 20 minutes       401 at minute 720 after login

7. Three servers behind a load balancer
  memory and round robin        20m B 401  40m C 401  60m A 200  80m B 401
  memory and 60 min sticky      20m A 200  40m A 200  60m B 401  80m B 401
  shared store and round robin  20m B 200  40m C 200  60m A 200  80m B 200
```

Here is what each part of the code does.

1. **makeStore.** Keeps sessions in a Map under random ids and ends them after 120 idle minutes or 720 in total.
2. **start.** Runs a server that reads the Cookie header and sends Set-Cookie. With rotate off it keeps the old id at login.
3. **sends.** Models the browser rules for host and Path and Secure and SameSite.
4. **balancer.** Routes calls round robin or pins a visitor for 60 minutes.

Notice that only the rotated login shuts the attacker out and clearing just the cookie leaves the copied id working. The sticky row fails at minute 60 like the story while the shared store answers everywhere.

Try these changes yourself.

1. Raise the sticky lifetime to 240 minutes and then imagine server A restarting.
2. Add a route that logs a shop out on every device.
3. Make the theme cookie Strict and see which rows change.

---

## 12. Common Mistakes

These cause most lost logins and stolen sessions.

- Keeping sessions in memory and then adding servers.
- Patching that with sticky sessions while carts live only in the session.
- Keeping the same session id after login.
- Leaving Secure or HttpOnly or SameSite off the session cookie.
- Making session ids with `Math.random` or a counter.
- Storing roles or prices in a cookie the user can edit.

---

## 13. Interview Questions

These check that you know where state really lives.

| Question | Short Answer |
|---|---|
| How do cookies work if HTTP is stateless? | The server sends Set-Cookie and the browser returns it in a Cookie header on each request. |
| What do HttpOnly and Secure do? | HttpOnly hides the cookie from scripts. Secure sends it only over HTTPS. |
| Explain SameSite Strict and Lax and None. | Strict is same site only. Lax also allows top level GET navigation. None always sends and needs Secure. |
| How is a session different from a cookie? | The session lives on the server. The cookie holds only its id. |
| How do you stop session fixation? | Issue a new id at login and delete the old one. |
| Sticky sessions or a shared store? | A shared store like Redis. Sticky sessions lose users when a server dies. |
| Why do mobile APIs prefer tokens? | Apps lack browser cookie rules. A bearer token works across domains and is never attached automatically. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Cookies give HTTP memory through Set-Cookie and Cookie.
- Domain and Path pick where a cookie goes and Expires and Max-Age pick when it ends.
- Session cookies need Secure and HttpOnly and SameSite.
- A session keeps data on the server and the cookie holds a random id.
- Rotate the id at login and delete the record at logout.
- Use a shared session store once you run many servers.
- Mobile apps usually send bearer tokens.

This completes Module 2. The next lesson **REST Architecture Principles** starts Module 3 with the constraints behind REST and why being stateless is one of them.
