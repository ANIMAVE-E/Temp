# Shared Authentication and Session

*System Design For Frontend Engineers › Micro Frontends*

Source: https://algorithmxlr8.io/frontend-system-design/shared-authentication-and-session

The **Shared Design System Across Teams** lesson made many apps look like one product. Users also expect one login across every page. When every app is built and shipped by a different team how do you share one login safely?

![The shell runs the only sign in and a shared auth service handles one refresh and one logout while the server checks every call](../images/shared-authentication-and-session/overview.png)

*One owner for sign in and one service that every app uses.*

This lesson covers the shared auth service and where the session lives. Then refresh and logout across apps and tabs. Then cookie scope and roles and 401 handling.

---

## 1. Understanding the Terms

These words come up whenever many apps share one login.

- **Session:** The proof that this browser belongs to a signed in user.
- **Access token:** A short lived credential sent with API calls.
- **Refresh:** Getting a new access token before or after the old one expires.
- **BFF:** A backend for frontend that holds tokens on the server and gives the browser only a cookie.
- **Claims:** Facts inside a token such as user id and roles.

> 💡 **Think of It Like This**
> 
> Think of a college fest in Warangal with ten event halls.
> 
> The main gate checks your pass once and ties a wristband on you. Each hall only looks at the band. If you leave the fest the gate cuts the band and every hall knows at once.
> 
> **The gate is the shell and the wristband is the session. The halls are team apps that trust the band but still check it.**

---

## 2. Why Apps Must Not Log In Alone

Five login flows mean five ways to get it wrong.

With a login per app the user may sign in twice on one page. Each team stores and refreshes tokens its own way. A security fix must ship in five releases.

The shell owns sign in instead. It was already doing the auth bootstrap in **App Shell for Micro Frontends**. It now also exposes a small auth service to every app through the shared services object.

```typescript
export interface AuthService {
  getUser(): User | null;
  getAccessToken(): Promise<string | null>;
  onChange(listener: (user: User | null) => void): () => void;
  logout(): void;
}
```

Apps call only these four methods and never read cookies or storage keys. The shell can change how the session works without any app release.

---

## 3. Where the Session Lives

The storage choice decides how far one bug can spread.

![A session in an HttpOnly cookie or BFF stays hidden from scripts while a token in localStorage leaks through any XSS bug](../images/shared-authentication-and-session/storage.png)

*More teams means more scripts that could read a stored token.*

A token in localStorage is readable by every script on the page. With eight teams and their widgets the XSS blast radius grows with every app. One bad dependency in the reviews app can steal the login for checkout.

The safer default is an HttpOnly Secure cookie with SameSite set to Lax or Strict. Scripts cannot read it. A BFF goes further and keeps real tokens on the server while the browser holds only a session cookie. The **Frontend Security** module later covers token storage and CSRF in depth.

> **Golden Rule**
> 
> Golden Rule: No team app should ever be able to read the raw session.

---

## 4. One Refresh for Every App

Token expiry hits all apps at the same moment.

When the token expires three apps may each start their own refresh. The server may rotate the refresh token on the first call and reject the other two. Users then get logged out at random.

![Three apps ask for a token after expiry and the first starts the refresh while the others get the same promise until one new token arrives](../images/shared-authentication-and-session/refresh.png)

*The first caller starts the refresh and the rest wait on it.*

So the auth service keeps one in flight promise. Every later caller gets that same promise until it settles.

---

## 5. Logout and Cookie Scope

Logout must reach every app and every open tab.

Inside one tab the service calls its `onChange` listeners and every app shows the login screen. For other tabs the shell posts a logout message on a BroadcastChannel like the one from **Communication Between Micro Frontends**. Each tab clears its own state.

![Apps under one parent domain share a cookie while different sites face blocked third party cookies and need a redirect login](../images/shared-authentication-and-session/scope.png)

*Subdomains can share a cookie but separate sites cannot.*

Apps on subdomains like orders.shop.in and catalog.shop.in can share a cookie set on shop.in. Separate sites cannot because browsers block third party cookies. **Iframe Based Integration** showed the same wall. They need redirect based single sign on.

---

## 6. Roles and 401 Handling

The browser can hide buttons but only the server can say no.

Each app reads roles from claims through `getUser`. The orders app shows a refund button only for users with a refund role. The API must still check that role on every call.

A 401 response should go to one place. The shared fetch wrapper tries one refresh and repeats the call once. If it fails again it calls `logout` and every app updates together.

For local work the shell package ships a mock auth service with a fake user and fixed roles. Teams test signed out and expired states without the shell or a login server.

---

## 7. A Real Story: The Toy Store With Three Logins

Kondapalli near Vijayawada is known for its light wooden toys painted by hand. A small brand there sells them online.

Founder Srinivasulu Gudapati split the site into catalogue and orders and profile apps. Developer Sravya Pothineni found that each app had its own login form and stored a token in localStorage.

> 💡 **Step by Step**
> 
> - Lead Nageswara Nallamothu moved sign in into the shell and removed the three forms.
> - Sravya moved the session into an HttpOnly cookie set on the parent domain.
> - The logs showed five refresh calls at every expiry and random logouts.
> - Nageswara added one shared refresh promise inside the auth service.
> - Buyers who logged out still saw their orders in a second tab.
> - Sravya added a logout message on a BroadcastChannel for every tab.

![The Kondapalli store moved to one shell sign in and one shared refresh and a logout broadcast](../images/shared-authentication-and-session/story.png)

*One owner and one refresh and one logout signal fixed the login.*

Complaints about surprise logouts stopped within a week.

---

## 8. A Shared Auth Service in Node

This script runs one auth service for three apps and a second tab with a fake clock. Node.js 18 is enough.

```js
const clock = { now: 0 };
const log = [];
const say = (line) => log.push(`[t=${String(clock.now).padStart(4, "0")}s] ${line}`);

function createChannel() {
  const tabs = [];
  return {
    join(tab, handler) {
      tabs.push({ tab, handler });
    },
    post(from, message) {
      for (const t of tabs) if (t.tab !== from) t.handler(message);
    },
  };
}

function createFakeServer() {
  let refreshCalls = 0;
  let version = 1;
  return {
    get refreshCalls() {
      return refreshCalls;
    },
    async refresh() {
      refreshCalls += 1;
      version += 1;
      await Promise.resolve();
      return { token: `FAKE_ACCESS_TOKEN_v${version}`, expiresAt: clock.now + 300 };
    },
  };
}

function createAuthService(tab, server, channel) {
  let session = {
    user: { id: "u42", name: "Test User", roles: ["orders:read", "orders:refund"] },
    token: "FAKE_ACCESS_TOKEN_v1",
    expiresAt: 300,
  };
  let inFlight = null;
  const listeners = [];

  const notify = () => listeners.forEach((fn) => fn(session ? session.user : null));

  function clearLocal(reason) {
    session = null;
    inFlight = null;
    say(`${tab} session cleared (${reason})`);
    notify();
  }

  channel.join(tab, (message) => {
    if (message.type === "logout") clearLocal("broadcast from another tab");
  });

  return {
    getUser: () => (session ? session.user : null),
    onChange(fn) {
      listeners.push(fn);
    },
    async getAccessToken(app) {
      if (!session) return null;
      if (clock.now < session.expiresAt) return session.token;
      if (!inFlight) {
        say(`${tab} ${app} sees an expired token and starts the refresh`);
        inFlight = server.refresh().then((fresh) => {
          session.token = fresh.token;
          session.expiresAt = fresh.expiresAt;
          inFlight = null;
          say(`${tab} refresh done and new token valid until t=${fresh.expiresAt}s`);
          return fresh.token;
        });
      } else {
        say(`${tab} ${app} joins the refresh already in flight`);
      }
      return inFlight;
    },
    logout() {
      clearLocal("user clicked logout");
      channel.post(tab, { type: "logout" });
    },
  };
}

function mountApp(name, auth) {
  const app = { name, user: auth.getUser() };
  auth.onChange((user) => {
    app.user = user;
    say(`${name} app now shows ${user ? user.name : "the login screen"}`);
  });
  return app;
}

const server = createFakeServer();
const channel = createChannel();
const tabA = createAuthService("tab A", server, channel);
const tabB = createAuthService("tab B", server, channel);

const apps = ["orders", "catalog", "profile"].map((name) => mountApp(name, tabA));
const secondTab = mountApp("tab B orders", tabB);

console.log("Step 1: three apps ask for a token while it is still valid");
clock.now = 100;
const early = await Promise.all(apps.map((a) => tabA.getAccessToken(a.name)));
say(`tokens: ${early.join(" ")}`);
say(`refresh calls so far: ${server.refreshCalls}`);
log.splice(0).forEach((l) => console.log(l));

console.log("\nStep 2: the fake clock passes expiry and all three ask at once");
clock.now = 301;
const late = await Promise.all(apps.map((a) => tabA.getAccessToken(a.name)));
apps.forEach((a, i) => say(`${a.name} got ${late[i]}`));
say(`refresh calls so far: ${server.refreshCalls}`);
log.splice(0).forEach((l) => console.log(l));

console.log("\nStep 3: the user logs out in tab A");
clock.now = 420;
tabA.logout();
log.splice(0).forEach((l) => console.log(l));

console.log("\nStep 4: every app checks its state");
for (const a of [...apps, secondTab]) {
  console.log(`${a.name.padEnd(13)} user=${a.user ? a.user.name : "none"}`);
}
const after = await tabA.getAccessToken("orders");
console.log(`token after logout: ${after}`);
console.log(`total refresh calls: ${server.refreshCalls}`);
```

Save it as auth.mjs and run `node auth.mjs` to see this output.

```plaintext
Step 1: three apps ask for a token while it is still valid
[t=0100s] tokens: FAKE_ACCESS_TOKEN_v1 FAKE_ACCESS_TOKEN_v1 FAKE_ACCESS_TOKEN_v1
[t=0100s] refresh calls so far: 0

Step 2: the fake clock passes expiry and all three ask at once
[t=0301s] tab A orders sees an expired token and starts the refresh
[t=0301s] tab A catalog joins the refresh already in flight
[t=0301s] tab A profile joins the refresh already in flight
[t=0301s] tab A refresh done and new token valid until t=601s
[t=0301s] orders got FAKE_ACCESS_TOKEN_v2
[t=0301s] catalog got FAKE_ACCESS_TOKEN_v2
[t=0301s] profile got FAKE_ACCESS_TOKEN_v2
[t=0301s] refresh calls so far: 1

Step 3: the user logs out in tab A
[t=0420s] tab A session cleared (user clicked logout)
[t=0420s] orders app now shows the login screen
[t=0420s] catalog app now shows the login screen
[t=0420s] profile app now shows the login screen
[t=0420s] tab B session cleared (broadcast from another tab)
[t=0420s] tab B orders app now shows the login screen

Step 4: every app checks its state
orders        user=none
catalog       user=none
profile       user=none
tab B orders  user=none
token after logout: null
total refresh calls: 1
```

The server sees only one refresh. One logout clears all three apps and the second tab.

---

## 9. Common Mistakes

These show up in most first attempts.

- **A login form in each app.** Users sign in twice and fixes ship five times.
- **Tokens in localStorage.** Any script from any team can read them.
- **Parallel refresh calls.** Rotated tokens fail and users get logged out.
- **Logout only in the current tab.** Other tabs keep showing private data.
- **Trusting roles in the browser.** The server must check every call.

---

## 10. Interview Questions

These come up when interviewers ask about login across team apps.

| Question | Short Answer |
|---|---|
| Who owns sign in? | The shell owns it and exposes an auth service to every app. |
| Where should the session live? | An HttpOnly Secure SameSite cookie or a BFF that keeps tokens server side. |
| How do you avoid parallel refresh calls? | Keep one in flight refresh promise that every caller shares. |
| How does logout reach other tabs? | Post a logout message on a BroadcastChannel. |
| Can apps on different sites share a cookie? | No and they need a redirect based login. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- The shell runs the only sign in.
- Apps use getUser and getAccessToken and onChange and logout only.
- Keep the session in an HttpOnly cookie or behind a BFF.
- Tokens in localStorage widen the XSS risk with every team.
- Share one refresh promise across all apps.
- Broadcast logout to every tab.
- Roles in the browser are hints and the server decides.
- Mock the auth service for local development.

The next lesson **Independent Deployments and Versioning** looks at how each team ships its app without breaking the others.
