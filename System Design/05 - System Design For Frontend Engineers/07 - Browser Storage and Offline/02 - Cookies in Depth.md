# Cookies in Depth

*System Design For Frontend Engineers › Browser Storage and Offline*

Source: https://algorithmxlr8.io/frontend-system-design/cookies-in-depth

A cookie is one short line of text. Yet that line carries logins between pages and rides along on nearly every request a site makes. Every other store does what your code tells it. With cookies the browser decides. **Cookies** are small named strings that a server asks the browser to keep and the browser hands back on matching requests. Most cookie bugs come from not knowing what matching means.

![A server sends Set-Cookie and the browser keeps it in the jar. The next request picks matching cookies and the server reads them](../images/cookies-in-depth/overview.png)

*One loop runs behind every cookie.*

This lesson follows a cookie from its first header to the last request that carries it. It covers scope and lifetime and identity and then JavaScript access and cross site rules and cost. A desert camp booking site in Jaisalmer shows how two cookies with one name broke logout and a small cookie jar in Node proves each rule.

---

## 1. Understanding Cookies

These terms come up in every section below.

- **Set-Cookie:** A response header that asks the browser to store one cookie.
- **Cookie header:** A request header that carries the matching cookies back to the server.
- **Cookie jar:** The browser's store of every cookie from every site.
- **Attribute:** A setting after the value such as Domain or Path.
- **Host only cookie:** A cookie with no Domain attribute. Only the exact host that created it gets it back.
- **Session cookie:** A cookie with no expiry. It lasts until the browser session ends.

> 💡 **Think of It Like This**
> 
> Think about a family staying with a patient at a large government hospital. The reception desk gives them attendant passes. Each pass names a block and a ward and a last valid date.
> 
> The family keeps every pass in one wallet. At each door the guard reads the passes and asks nothing more. A pass for the ICU in Block C stays in the wallet at the Block A canteen. A pass with an old date goes in the bin.
> 
> Two passes can carry one patient name for two wards. To cancel one the desk must name the same patient and block and ward.
> 
> **The desk handing over a pass is Set-Cookie. The wallet is the cookie jar and showing a pass is the Cookie header. Block and ward and date are Domain and Path and Expires.**

---

## 2. How a Cookie Travels

The whole system rests on two headers. The server writes with one and the browser answers with the other.

```plaintext
GET /camps HTTP/1.1
Host: book.example.in

HTTP/1.1 200 OK
Set-Cookie: cart=c42; Path=/; Max-Age=3600; Secure
Set-Cookie: lang=hi; Domain=example.in; Path=/; Max-Age=2592000

GET /camps/sam HTTP/1.1
Host: book.example.in
Cookie: cart=c42; lang=hi
```

Three details in that exchange catch people out.

- **One cookie per Set-Cookie:** Two cookies need two headers.
- **One Cookie header per request:** All matching cookies share it split by semicolons.
- **Attributes never come back:** The server sees only names and values.

Your code does nothing between these steps. Before every request the browser runs each cookie through the same checks.

![A cookie joins a request only when Domain and Path match and it has not expired and Secure and SameSite allow it](../images/cookies-in-depth/match.png)

*Four checks decide if a cookie joins a request.*

---

## 3. Scope With Domain and Path

Scope decides which requests a cookie joins. Two attributes control it.

| Setting | Who Gets the Cookie | Watch Out For |
|---|---|---|
| No Domain | Only the exact host that created it | Subdomains never see it |
| `Domain=example.in` | `example.in` and every subdomain | Hosts you forgot about get it too |
| `Path=/camps` | `/camps` and everything below it | `/campsite` does not match |
| No Path | The folder of the URL that created it | A cookie from `/auth/login` works only under `/auth` |

A host may name only itself or a parent as the Domain. So `book.example.in` can choose `example.in` and never `other.in`. Browsers also refuse public suffixes such as `co.in` because a cookie there would reach thousands of unrelated sites.

Write `Path=/` in nearly every cookie. Path is a tidy filter and never a security wall.

![Without Domain a cookie reaches only book.example.in. With Domain=example.in it also reaches account.example.in. Path=/camps limits it to URLs under /camps](../images/cookies-in-depth/scope-grid.png)

*Domain widens the hosts and Path narrows the URLs.*

---

## 4. Lifetime and Identity

A cookie ends in one of three ways. It expires or its session ends or the server removes it.

| Setting | Meaning | Good to Know |
|---|---|---|
| `Expires=Wed, 11 Nov 2026 06:00:00 GMT` | A fixed date | Compared with the device clock which can be wrong |
| `Max-Age=3600` | Seconds from arrival | Zero or less removes the cookie at once |
| Both | Max-Age wins | Expires is ignored |
| Neither | A session cookie | Browsers that restore tabs can keep it alive for days |

Browsers also trim lifetimes. Chrome caps cookies at 400 days and Safari caps ones written from JavaScript at 7 days.

Now comes the rule behind most cookie bugs. A cookie is identified by its **name plus domain plus path**. A line with all three the same replaces the old cookie. Change any one of them and the browser keeps both.

```plaintext
Set-Cookie: view=grid; Path=/
Set-Cookie: view=map; Path=/camps

GET /camps/sam HTTP/1.1
Cookie: view=map; view=grid
```

Longer paths go first and then older cookies. The server gets two values with no scope beside them and most parsers keep just one.

There is no delete header. To remove a cookie you send it again with the same name and Domain and Path plus a past date or `Max-Age=0`. If the scope differs the browser finds no match and the real cookie lives on.

```plaintext
Set-Cookie: sid=; Domain=example.in; Path=/; Max-Age=0
```

One cookie gets about 4 KB. The spec promises at least 50 per domain and real browsers allow around 150 or more. Past that they drop older cookies with no error.

> **Golden Rule**
> 
> A cookie is its name and domain and path. Anything that changes or removes it must repeat all three exactly.

---

## 5. Reading and Writing From JavaScript

`document.cookie` looks like a string and behaves like nothing else in the language. It reads all and writes one.

```js
document.cookie = "theme=dark; Path=/; Max-Age=31536000";
document.cookie = "city=" + encodeURIComponent("Sam; Jaisalmer") + "; Path=/";

console.log(document.cookie);

function readCookie(name) {
  const pair = document.cookie.split("; ").find((item) => item.startsWith(name + "="));
  return pair ? decodeURIComponent(pair.slice(name.length + 1)) : null;
}
```

That log prints `theme=dark; city=Sam%3B%20Jaisalmer`. Here is why this API feels awkward.

- **Reading:** One string of every name and value this page can see. Attributes and HttpOnly cookies never appear.
- **Writing:** It looks like an overwrite yet it changes only one cookie.
- **Encoding:** A semicolon ends the value so encoding is your job.

The **Cookie Store API** fixes most of this with promises and real objects.

```js
await cookieStore.set({ name: "theme", value: "dark", path: "/", expires: Date.now() + 86400000 });

const theme = await cookieStore.get("theme");
console.log(theme?.value);

await cookieStore.delete({ name: "theme", path: "/" });

cookieStore.addEventListener("change", (event) => {
  console.log(event.changed, event.deleted);
});
```

It also works in service workers. It needs HTTPS and still hides HttpOnly cookies. Older phones may lack it so check for `cookieStore` in `window` first.

---

## 6. Cookies Across Sites

Cookie rules think in sites and not origins. A site is the scheme plus the registrable domain. So `book.example.in` and `api.example.in` are two origins and one site.

- **First Party Cookie**: Belongs to the site in the address bar. A login on your own domain is the usual example.
- **Third Party Cookie**: Belongs to another site loaded inside the page such as a chat widget. This is the kind browsers limit.

Even between your own subdomains `fetch` leaves cookies off because its default mode is `same-origin`. Both sides must opt in.

```js
const res = await fetch("https://api.example.in/trips", { credentials: "include" });
```

The server must answer with these two headers.

```plaintext
Access-Control-Allow-Origin: https://book.example.in
Access-Control-Allow-Credentials: true
```

The origin must be exact because a star is refused with credentials. The option also lets a cross origin response store cookies. Without it any Set-Cookie on that response is ignored.

A login on `account.example.in` makes a host only cookie and `book.example.in` never sees it. `Domain=example.in` shares it and every other subdomain receives it too. So widen scope only when two hosts truly need one cookie.

Third party cookies are a shaky base. Safari blocks them by default and Firefox isolates them per top level site. Chrome still allows them by default but blocks them in Incognito and users can switch them off. So design as if they are missing and keep your API on a subdomain of your own site.

**Partitioned cookies** are the safe middle path and the feature is also called CHIPS. A widget marks its cookie `Partitioned` and the browser keeps a separate copy under each top level site.

```plaintext
Set-Cookie: chat=a1; Secure; Path=/; SameSite=None; Partitioned
```

![A chat widget on sites A and B gets a separate jar under each](../images/cookies-in-depth/partition.png)

*One widget and two separate jars.*

The chat remembers a visitor on one site and cannot join that visit to another. Browser support arrived at different times so test each one.

---

## 7. What Cookies Cost

Every byte of a cookie is paid again on each matching request.

- **Upload cost:** Cookies ride on images and scripts and fonts as well as API calls. Upload is usually the slowest direction on a mobile link.
- **Cookie free assets:** Files on `static.example.in` still get every parent Domain cookie. Only a separate domain such as `examplestatic.in` stays clean. It costs one more connection so it suits pages with many assets.
- **Header limits:** Servers cap request headers and answer 431 or a plain 400 beyond that. The page never loads so your JavaScript cannot repair it. Keep a byte budget for cookies.

Cookies also have one power no other store has. They arrive with the first request for the HTML so a server renderer can read them before any script runs.

![A cookie theme reaches the server so it sends dark HTML. A localStorage theme stays hidden so the server sends light HTML and the page flashes](../images/cookies-in-depth/theme.png)

*Only the cookie reaches the server in time.*

```js
app.get("/", (req, res) => {
  const dark = /(^|; )theme=dark(;|$)/.test(req.headers.cookie ?? "");
  res.send(renderPage({ theme: dark ? "dark" : "light" }));
});
```

A small blocking script in the head can hide the flash for localStorage too. The server HTML still comes out wrong though. The cost of the cookie is that HTML now differs per user so a CDN must key its cache on that cookie.

---

## 8. Security Attributes at a Glance

Three attributes guard a cookie. Here is one line each and later lessons teach them fully.

- **HttpOnly:** Hides the cookie from JavaScript.
- **Secure:** Sends the cookie over HTTPS only.
- **SameSite:** Decides whether the cookie joins requests that start on other sites.

**CSRF and SameSite Cookies** and **Secure Cookie Flags** go deep on these.

---

## 9. A Real Story: The Logout That Changed Nothing

Jaisalmer fills with winter travellers who want a night in a desert camp. A camp booking company there works with about 300 travel agents. Many share one computer at a hotel lobby desk.

Founder Bhanwar Gehlot wanted one login for the whole product. Frontend developer Harshita Tanwar moved login from `book.example.in` to a new host at `account.example.in`.

The first release failed at once. Agents logged in and reached the booking site as guests because the `sid` cookie was host only. Harshita added `Domain=example.in` and logins worked.

Two weeks later agent Pushpa Chouhan logged out at the end of her shift. The next agent at that desk opened the site and saw her bookings and her guests' phone numbers.

The logout route on the booking site still sent the old line with no Domain. It matched the old host only `sid` left over in the jar. The newer cookie was a different cookie and it stayed.

![The logout line matched the old host only sid and removed it. It missed the sid with Domain=example.in so the login stayed](../images/cookies-in-depth/two-sid.png)

*One name and two cookies. Logout reached only one of them.*

That also explained why some agents kept bouncing to the login page. Their requests carried both cookies with the stale one first and the server read only that one.

> 💡 **Step by Step**
> 
> - The Application panel on a shared machine showed two sid rows with different Domain values.
> - Logout now sent one removal line for each scope the cookie had ever used.
> - The session cookie got a fresh name so old and new could never clash.
> - The server ended the session on its side so any leftover cookie became worthless.
> - A blog on a rented host moved off `example.in` because the wide Domain was sending it every session.
> - A browser test now logs out and checks the jar.

Both problems stopped the day this shipped. The whole bug lived in one missing attribute.

---

## 10. Build a Tiny Cookie Jar

This demo parses real Set-Cookie lines into a jar with a fake clock. Then it answers which cookies go with each URL and replays Harshita's bug. You need Node.js 18 or newer and no packages.

```js
const START = Date.UTC(2026, 10, 6, 6, 0, 0);
const MAX_BYTES = 4096;
const PUBLIC_SUFFIXES = new Set(["in", "co.in", "com"]);

const isSubdomain = (host, domain) => host === domain || host.endsWith(`.${domain}`);

const pathMatches = (requestPath, cookiePath) => {
  if (requestPath === cookiePath) return true;
  return requestPath.startsWith(cookiePath.endsWith("/") ? cookiePath : `${cookiePath}/`);
};

const defaultPath = (pathname) => {
  const end = pathname.lastIndexOf("/");
  return end <= 0 ? "/" : pathname.slice(0, end);
};

function parseSetCookie(line, url) {
  const { hostname, pathname } = new URL(url);
  const [pair, ...parts] = line.split(";").map((part) => part.trim());
  const attrs = new Map(parts.map((part) => {
    const [key, ...rest] = part.split("=");
    return [key.toLowerCase(), rest.join("=")];
  }));
  const split = pair.indexOf("=");
  const domain = attrs.get("domain")?.replace(/^\./, "").toLowerCase();
  return {
    name: pair.slice(0, split),
    value: pair.slice(split + 1),
    domain: domain ?? hostname,
    hostOnly: !domain,
    path: attrs.get("path") ?? defaultPath(pathname),
    maxAge: attrs.has("max-age") ? Number(attrs.get("max-age")) : null,
    expiresAt: attrs.has("expires") ? Date.parse(attrs.get("expires")) : null,
    secure: attrs.has("secure"),
  };
}

function createJar() {
  const cookies = new Map();
  let now = START;
  let created = 0;
  const keyOf = (cookie) => `${cookie.name}|${cookie.domain}|${cookie.path}`;

  const purge = () => {
    for (const [key, cookie] of cookies) {
      if (cookie.expires !== null && cookie.expires <= now) cookies.delete(key);
    }
  };

  return {
    tick(seconds) {
      now += seconds * 1000;
      purge();
    },
    closeBrowser() {
      for (const [key, cookie] of cookies) if (cookie.expires === null) cookies.delete(key);
    },
    receive(url, line) {
      const cookie = parseSetCookie(line, url);
      const host = new URL(url).hostname;
      if (cookie.name.length + cookie.value.length > MAX_BYTES) return "dropped, too big";
      if (PUBLIC_SUFFIXES.has(cookie.domain)) return "refused, public suffix";
      if (!isSubdomain(host, cookie.domain)) return "refused, wrong domain";
      const expires = cookie.maxAge !== null ? now + cookie.maxAge * 1000 : cookie.expiresAt;
      const key = keyOf(cookie);
      const old = cookies.get(key);
      if (expires !== null && expires <= now) return cookies.delete(key) ? "deleted" : "no match, nothing deleted";
      cookies.set(key, { ...cookie, expires, created: old?.created ?? created++ });
      return old ? "replaced" : "stored";
    },
    headerFor(url) {
      purge();
      const { protocol, hostname, pathname } = new URL(url);
      const picked = [...cookies.values()]
        .filter((c) => (c.hostOnly ? hostname === c.domain : isSubdomain(hostname, c.domain)))
        .filter((c) => pathMatches(pathname, c.path))
        .filter((c) => !c.secure || protocol === "https:")
        .sort((a, b) => b.path.length - a.path.length || a.created - b.created);
      return picked.map((c) => `${c.name}=${c.value}`).join("; ") || "(no cookies)";
    },
  };
}

const BOOK = "https://book.example.in/";
const ACCOUNT = "https://account.example.in/";

const heading = (text) => console.log(`\n${text}`);
const short = (line) => (line.length > 70 ? `${line.slice(0, 24)}...` : line);
const send = (jar, url, line) => console.log(`  ${jar.receive(url, line).padEnd(26)} ${short(line)}`);
const ask = (jar, urls) => urls.forEach((url) => console.log(`  ${url.padEnd(42)} ${jar.headerFor(url)}`));

heading("Part 1: scope picks the cookies for each request");
const scope = createJar();
send(scope, BOOK, "lang=hi; Domain=example.in; Path=/; Max-Age=2592000");
send(scope, `${BOOK}camps/sam`, "filter=tent; Path=/camps");
send(scope, BOOK, "cart=c42; Path=/; Secure");
ask(scope, [
  BOOK,
  `${BOOK}camps/sam`,
  `${BOOK}campsite`,
  "http://book.example.in/",
  ACCOUNT,
  "https://static.example.in/logo.png",
  "https://cdn.examplestatic.in/logo.png",
]);

heading("Part 2: same name on two paths");
const paths = createJar();
send(paths, BOOK, "view=grid; Path=/");
send(paths, BOOK, "view=map; Path=/camps");
send(paths, BOOK, "view=list; Path=/");
ask(paths, [BOOK, `${BOOK}camps/sam`]);

heading("Part 3: time and the fake clock");
const time = createJar();
send(time, BOOK, "promo=winter; Max-Age=600; Expires=Fri, 31 Dec 2032 00:00:00 GMT");
send(time, BOOK, "lang=hi; Path=/; Expires=Fri, 13 Nov 2026 06:00:00 GMT");
send(time, BOOK, "draft=d7; Path=/");
ask(time, [BOOK]);
console.log("  clock moves 11 minutes");
time.tick(660);
ask(time, [BOOK]);
console.log("  browser closes and opens again");
time.closeBrowser();
ask(time, [BOOK]);
console.log("  clock moves 8 days");
time.tick(8 * 24 * 3600);
ask(time, [BOOK]);

heading("Part 4: the logout bug from the story");
const login = createJar();
send(login, BOOK, "sid=old11; Path=/; Max-Age=86400");
send(login, ACCOUNT, "sid=new77; Domain=example.in; Path=/; Max-Age=86400");
ask(login, [BOOK, ACCOUNT]);
console.log("  logout with the old line");
send(login, `${BOOK}logout`, "sid=; Path=/; Max-Age=0");
ask(login, [BOOK, ACCOUNT]);
console.log("  second logout with the old line");
send(login, `${BOOK}logout`, "sid=; Path=/; Max-Age=0");
ask(login, [BOOK]);
console.log("  logout with the matching scope");
send(login, `${BOOK}logout`, "sid=; Domain=example.in; Path=/; Max-Age=0");
ask(login, [BOOK, ACCOUNT]);

heading("Part 5: lines the browser refuses");
const refuse = createJar();
send(refuse, BOOK, "a=1; Domain=co.in; Path=/");
send(refuse, BOOK, "b=2; Domain=other.in; Path=/");
send(refuse, BOOK, `c=${"x".repeat(5000)}; Path=/`);
ask(refuse, [BOOK]);
```

Save it as cookie_jar.mjs and run `node cookie_jar.mjs` in a terminal.

```plaintext

Part 1: scope picks the cookies for each request
  stored                     lang=hi; Domain=example.in; Path=/; Max-Age=2592000
  stored                     filter=tent; Path=/camps
  stored                     cart=c42; Path=/; Secure
  https://book.example.in/                   lang=hi; cart=c42
  https://book.example.in/camps/sam          filter=tent; lang=hi; cart=c42
  https://book.example.in/campsite           lang=hi; cart=c42
  http://book.example.in/                    lang=hi
  https://account.example.in/                lang=hi
  https://static.example.in/logo.png         lang=hi
  https://cdn.examplestatic.in/logo.png      (no cookies)

Part 2: same name on two paths
  stored                     view=grid; Path=/
  stored                     view=map; Path=/camps
  replaced                   view=list; Path=/
  https://book.example.in/                   view=list
  https://book.example.in/camps/sam          view=map; view=list

Part 3: time and the fake clock
  stored                     promo=winter; Max-Age=600; Expires=Fri, 31 Dec 2032 00:00:00 GMT
  stored                     lang=hi; Path=/; Expires=Fri, 13 Nov 2026 06:00:00 GMT
  stored                     draft=d7; Path=/
  https://book.example.in/                   promo=winter; lang=hi; draft=d7
  clock moves 11 minutes
  https://book.example.in/                   lang=hi; draft=d7
  browser closes and opens again
  https://book.example.in/                   lang=hi
  clock moves 8 days
  https://book.example.in/                   (no cookies)

Part 4: the logout bug from the story
  stored                     sid=old11; Path=/; Max-Age=86400
  stored                     sid=new77; Domain=example.in; Path=/; Max-Age=86400
  https://book.example.in/                   sid=old11; sid=new77
  https://account.example.in/                sid=new77
  logout with the old line
  deleted                    sid=; Path=/; Max-Age=0
  https://book.example.in/                   sid=new77
  https://account.example.in/                sid=new77
  second logout with the old line
  no match, nothing deleted  sid=; Path=/; Max-Age=0
  https://book.example.in/                   sid=new77
  logout with the matching scope
  deleted                    sid=; Domain=example.in; Path=/; Max-Age=0
  https://book.example.in/                   (no cookies)
  https://account.example.in/                (no cookies)

Part 5: lines the browser refuses
  refused, public suffix     a=1; Domain=co.in; Path=/
  refused, wrong domain      b=2; Domain=other.in; Path=/
  dropped, too big           c=xxxxxxxxxxxxxxxxxxxxxx...
  https://book.example.in/                   (no cookies)
```

Here is what each part of the code does.

1. **parseSetCookie.** Splits one header line into a name and value and attributes.
2. **receive.** Refuses bad domains and oversized cookies. Then it works out the expiry and stores by name and domain and path.
3. **headerFor.** Filters by domain and path and Secure and sorts longer paths first.
4. **tick and closeBrowser.** Move the fake clock and clear session cookies.

Part 1 shows `/campsite` missing the `/camps` cookie and plain HTTP losing the Secure one. The static subdomain still receives `lang` while the separate domain gets nothing. In Part 2 `view=list` replaces grid and `view=map` survives beside it. In Part 3 Max-Age beats a far Expires date and the session cookie dies with the browser. Part 4 replays the story and Part 5 shows lines a browser refuses with no error.

Try adding `Path=/camps` to the last logout line and watch the match fail.

---

## 11. Common Mistakes

Each of these looks harmless until it reaches production.

- Leaving out Path and ending up with a cookie that works in one folder only.
- Removing a cookie without repeating its Domain and Path.
- Using a parent Domain on a cookie that one host needs.
- Writing raw JSON or semicolons into a value with no encoding.
- Using a star in Allow-Origin along with credentials.
- Calling a subdomain cookie free while parent Domain cookies still reach it.

---

## 12. Interview Questions

These questions check whether the rules have settled in.

| Question | Short Answer |
|---|---|
| What does the server see in the Cookie header? | Only names and values. Domain and Path and expiry never come back. |
| What identifies a cookie? | Its name and domain and path. Change one and you have a second cookie. |
| Why did my cookie removal fail? | The Domain or Path did not match. Repeat the exact scope with Max-Age=0. |
| Expires or Max-Age? | Max-Age wins when both exist and it avoids wrong device clocks. |
| What does credentials include need from the server? | An exact Allow-Origin and Allow-Credentials set to true. |
| What is a partitioned cookie? | A third party cookie kept per top level site so it cannot track across sites. |
| Why does a cookie theme avoid a flash? | The server reads it on the first request and sends the right HTML. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- Set-Cookie stores one cookie and the Cookie header returns names and values only.
- Domain widens the hosts and Path narrows the URLs.
- Max-Age beats Expires and no expiry means a session cookie.
- Identity is name and domain and path so removal must match all three.
- `document.cookie` reads all and writes one. The Cookie Store API is async.
- Cross origin cookies need `credentials` and exact server headers.
- Cookies cost bytes on each request yet reach the server before the first HTML.

The next lesson **localStorage and sessionStorage Limits** turns to the stores that stay on the device.
