# Session Handling in SPAs

*System Design For Frontend Engineers › Frontend Security*

Source: https://algorithmxlr8.io/frontend-system-design/session-handling-in-spas

**Storing Tokens on the Client** decided where a token lives. A session is more than a stored token. It has a start and a middle and an end and each stage can break inside a single page app.

![Session lifecycle from login through page load and refresh to timeout or logout](../images/session-handling-in-spas/overview.png)

*A session is a lifecycle and not a single stored value.*

This lesson walks through that lifecycle. It covers bootstrapping and refresh with rotation and timeouts and logout and step up checks. A Node script then replays a full timeline on a fake clock.

---

## 1. Understanding the Terms

Learn these words first.

- **Session:** The period during which the server trusts that requests come from one logged in user.
- **Bootstrapping:** The first check on page load that asks the server who the user is.
- **Single flight refresh:** One refresh call shared by every request that needs a new token.
- **Refresh token rotation:** Each refresh returns a new refresh token and retires the old one.
- **Idle timeout:** The session ends after a period with no user activity.
- **Absolute timeout:** The session ends after a fixed time no matter how active the user is.
- **Step up authentication:** Asking for a fresh password or OTP before a sensitive action.

> 💡 **Think of It Like This**
> 
> Picture a gym in your colony. The front desk gives you a wristband that works for one hour and you swap your membership slip for a new band when it runs out.
> 
> Each swap gives you a new slip with a new number. If an old slip number ever comes back the desk freezes the whole membership because someone copied it.
> 
> **If you sit idle on a bench too long the trainer taps your shoulder first and then sends you out.** The band is the access token and the slip is the refresh token.

---

## 2. Login and Bootstrapping on Page Load

A reload wipes memory so the app must rebuild the session from a cookie.

On load the app shows a neutral shell and calls a `/api/me` endpoint with credentials. The HttpOnly cookie rides along. The router picks the dashboard or the login page only after the answer. Rendering login first causes a flash and breaks deep links.

```js
export async function bootSession(render) {
  render({ status: "loading" });
  const res = await fetch("/api/me", { credentials: "include" });
  if (res.status === 401) return render({ status: "guest" });
  const user = await res.json();
  render({ status: "signed-in", user });
}
```

Right after login the server must issue a brand new session id. Keeping the id from before login allows **session fixation** where an attacker plants a known id and waits. Regenerate the id again whenever privileges change such as entering an admin area.

---

## 3. Access Token Expiry and Refresh

Short access tokens expire often so refresh must be quiet and correct.

There are two styles. **Proactive refresh** runs a timer that refreshes about a minute before expiry. **Reactive refresh** waits for a 401 and then refreshes. Good clients do both because timers drift and laptops sleep.

```js
function scheduleRefresh(expiresAt, refreshOnce) {
  const lead = 60 * 1000;
  const wait = Math.max(0, expiresAt - Date.now() - lead);
  return setTimeout(refreshOnce, wait);
}
```

A dashboard may fire five calls at once and all five get 401. If each one refreshes then rotation makes four fail. Keep one shared promise that every caller awaits. **Shared Authentication and Session** shared that promise across micro frontends and here it lives inside one app.

![Three failed calls share one refresh and each retries once with the new token](../images/session-handling-in-spas/singleflight.png)

*One refresh serves every waiting call.*

Retry each failed request only once. A second 401 after a fresh token means the session is gone so send the user to login.

---

## 4. Rotation and Reuse Detection

Rotation turns a stolen refresh token into an alarm.

![Refresh token rotation steps with the server response for each and reuse revoking the family](../images/session-handling-in-spas/rotation.png)

*An old token coming back means two parties hold the same family.*

All refresh tokens from one login form a family and each works once. If a used token returns the server cannot tell who is real so it revokes the family. The user logs in again and the thief is locked out.

> **Golden Rule**
> 
> Golden Rule: A refresh token that works twice is a refresh token that can be stolen forever.

---

## 5. Idle Timeout and Absolute Timeout

Two timers protect a session left open on a shared computer.

![Idle timeout and warning modal and absolute timeout and the visibility API](../images/session-handling-in-spas/timeouts.png)

*Idle time resets on activity and absolute time never resets.*

Warn the user before an idle logout. The modal needs `role="alertdialog"` with focus on the stay button and a countdown announced through a live region. The server must enforce both timeouts because client timers can be paused. Use `document.visibilityState` to pause polling in hidden tabs and to check the session again when the tab returns.

---

## 6. Logout Done Right

Logout must end the session on the server and wipe it on the client.

```js
const channel = new BroadcastChannel("session");

export async function logout(queryClient) {
  await fetch("/auth/logout", { method: "POST", credentials: "include" }).catch(() => {});
  accessToken = null;
  queryClient.clear();
  sessionStorage.clear();
  channel.postMessage({ type: "logout" });
  location.replace("/login");
}
```

Revoke on the server first. Then clear the memory token and the query cache and drafts with personal data. Broadcast to other tabs and use `location.replace` so the back button cannot reveal old screens.

---

## 7. Route Guards and Step Up Checks

Client route guards are only a user experience feature.

Hiding the admin route only stops honest users. Anyone can call the API directly so the server must authorise every request. For sensitive actions like changing a payout bank account ask for a fresh OTP and accept the action only if the server saw a recent login.

---

## 8. A Real Story: The Rice Ledger Sessions

A small company in Gondia in Maharashtra builds a billing app for rice mill owners and paddy traders.

Frontend lead Pranjali Kalbande owned the login flow. Developer Nikhilesh Lanjewar maintained the API client. Akshada Meshram ran the security reviews.

> 💡 **Step by Step**
> 
> - Akshada found refresh tokens never rotated so a copied token kept working for weeks.
> - The team turned on rotation with reuse detection and traders were logged out the next morning.
> - Nikhilesh saw six parallel refresh calls where five sent a retired token and tripped reuse detection.
> - He added one shared refresh promise with a single retry and the random logouts stopped.
> - Pranjali made logout revoke on the server and clear the cache and broadcast to all tabs.

![Three session findings at the Gondia rice billing app with what was found and what changed](../images/session-handling-in-spas/story.png)

*Each fix closed one stage of the session lifecycle.*

---

## 9. Simulating a Session Timeline in Node

This Node.js 18 script uses a fake clock with no real waits. It shows single flight refresh and reuse detection and an idle timer.

```js
const MIN = 60;
let now = 0;
const timers = [];
const lines = [];

const stamp = (t) => String(Math.floor(t / MIN)).padStart(2, "0") + ":" + String(t % MIN).padStart(2, "0");
const log = (who, msg) => lines.push("[" + stamp(now) + "] " + who.padEnd(7) + msg);

function setFakeTimeout(fn, delay) {
  const timer = { at: now + delay, fn, live: true };
  timers.push(timer);
  return timer;
}

async function advanceTo(t) {
  for (;;) {
    const due = timers.filter((x) => x.live && x.at <= t).sort((a, b) => a.at - b.at)[0];
    if (!due) break;
    due.live = false;
    now = due.at;
    await due.fn();
  }
  now = t;
}

const server = {
  access: new Map(),
  refresh: new Map(),
  revokedFamilies: new Set(),
  counter: 0,
  families: 0,
  refreshCalls: 0,
  issue(family) {
    this.counter += 1;
    const access = "fake-access-" + this.counter;
    const refresh = "fake-refresh-" + this.counter;
    this.access.set(access, now + 5 * MIN);
    this.refresh.set(refresh, { family, used: false });
    return { access, refresh, expiresAt: now + 5 * MIN };
  },
  login(user) {
    this.families += 1;
    const family = "family-" + user + "-" + this.families;
    log("server", "login ok for " + user + " in " + family);
    return this.issue(family);
  },
  call(path, token) {
    const exp = this.access.get(token);
    if (!exp || exp <= now) return { status: 401, path };
    return { status: 200, path };
  },
  rotate(oldToken, who) {
    this.refreshCalls += 1;
    const row = this.refresh.get(oldToken);
    if (!row || this.revokedFamilies.has(row.family)) {
      log("server", who + " sent " + oldToken + " and got 401 family revoked");
      return null;
    }
    if (row.used) {
      this.revokedFamilies.add(row.family);
      log("server", "REUSE of " + oldToken + " by " + who + " so revoke " + row.family);
      return null;
    }
    row.used = true;
    const fresh = this.issue(row.family);
    log("server", "rotated " + oldToken + " to " + fresh.refresh);
    return fresh;
  },
};

const client = {
  tokens: null,
  inFlight: null,
  async refreshOnce() {
    if (!this.inFlight) {
      log("client", "starting the only refresh");
      this.inFlight = Promise.resolve().then(() => {
        const fresh = server.rotate(this.tokens.refresh, "client");
        if (!fresh) throw new Error("session ended");
        this.tokens = fresh;
        return fresh.access;
      }).finally(() => { this.inFlight = null; });
    } else {
      log("client", "refresh already running so wait in queue");
    }
    return this.inFlight;
  },
  async request(path) {
    const first = server.call(path, this.tokens.access);
    if (first.status !== 401) return first;
    log("client", path + " got 401 with " + this.tokens.access);
    const token = await this.refreshOnce();
    const retry = server.call(path, token);
    log("client", path + " retried once with " + token + " and got " + retry.status);
    return retry;
  },
};

const idle = {
  warnTimer: null,
  logoutTimer: null,
  arm() {
    if (this.warnTimer) this.warnTimer.live = false;
    if (this.logoutTimer) this.logoutTimer.live = false;
    this.warnTimer = setFakeTimeout(() => log("idle", "warning modal opens: signing out in 2 minutes"), 13 * MIN);
    this.logoutTimer = setFakeTimeout(() => logout("idle timeout"), 15 * MIN);
  },
  activity(what) {
    log("user", what + " so the idle timer restarts");
    this.arm();
  },
};

function logout(reason) {
  log("client", "logout because of " + reason);
  log("client", "POST /auth/logout revokes " + client.tokens.refresh);
  client.tokens = null;
  log("client", "cleared memory token and query cache and draft form");
  log("client", "broadcast logout to other tabs and redirect to /login");
}

lines.push("Part 1: three requests after the access token expired");
client.tokens = server.login("pranjali");
const stolen = client.tokens.refresh;
log("note", "an old browser extension quietly copies " + stolen);
await advanceTo(5 * MIN + 30);
const results = await Promise.all(["/bills", "/stock", "/profile"].map((p) => client.request(p)));
log("client", "results " + results.map((r) => r.path + " " + r.status).join(" and "));
log("note", "refresh calls so far " + server.refreshCalls);

lines.push("");
lines.push("Part 2: the stolen old refresh token comes back");
await advanceTo(7 * MIN);
server.rotate(stolen, "attacker");
await advanceTo(10 * MIN + 30);
const after = await client.request("/bills").catch((e) => ({ path: "/bills", status: e.message }));
log("client", "/bills result " + after.status + " so show the login page");

lines.push("");
lines.push("Part 3: idle timeout after a fresh login");
await advanceTo(11 * MIN);
client.tokens = server.login("pranjali");
idle.arm();
await advanceTo(24 * MIN + 30);
idle.activity("clicked Stay signed in");
await advanceTo(45 * MIN);
log("note", "refresh endpoint hits " + server.refreshCalls + " and only one came from the attacker");

console.log(lines.join("\n"));
```

Save it as session.mjs and run `node session.mjs` to see this output.

```plaintext
Part 1: three requests after the access token expired
[00:00] server login ok for pranjali in family-pranjali-1
[00:00] note   an old browser extension quietly copies fake-refresh-1
[05:30] client /bills got 401 with fake-access-1
[05:30] client starting the only refresh
[05:30] client /stock got 401 with fake-access-1
[05:30] client refresh already running so wait in queue
[05:30] client /profile got 401 with fake-access-1
[05:30] client refresh already running so wait in queue
[05:30] server rotated fake-refresh-1 to fake-refresh-2
[05:30] client /bills retried once with fake-access-2 and got 200
[05:30] client /stock retried once with fake-access-2 and got 200
[05:30] client /profile retried once with fake-access-2 and got 200
[05:30] client results /bills 200 and /stock 200 and /profile 200
[05:30] note   refresh calls so far 1

Part 2: the stolen old refresh token comes back
[07:00] server REUSE of fake-refresh-1 by attacker so revoke family-pranjali-1
[10:30] client /bills got 401 with fake-access-2
[10:30] client starting the only refresh
[10:30] server client sent fake-refresh-2 and got 401 family revoked
[10:30] client /bills result session ended so show the login page

Part 3: idle timeout after a fresh login
[11:00] server login ok for pranjali in family-pranjali-2
[24:00] idle   warning modal opens: signing out in 2 minutes
[24:30] user   clicked Stay signed in so the idle timer restarts
[37:30] idle   warning modal opens: signing out in 2 minutes
[39:30] client logout because of idle timeout
[39:30] client POST /auth/logout revokes fake-refresh-3
[39:30] client cleared memory token and query cache and draft form
[39:30] client broadcast logout to other tabs and redirect to /login
[45:00] note   refresh endpoint hits 3 and only one came from the attacker
```

Three calls caused one refresh and each retried once. The copied token revoked the family for both parties. The second idle warning got no answer so logout ran.

---

## 10. Common Mistakes

These appear in most session reviews.

- **Showing the login page before the who am I check.** Users see a flash and lose deep links.
- **One refresh per failed request.** Rotation turns parallel refreshes into logouts.
- **Timeouts only on the client.** Anyone can pause a JavaScript timer.
- **Logout that only clears state.** The refresh token still works on the server.

---

## 11. Interview Questions

Expect these in a frontend security round.

| Question | Short Answer |
|---|---|
| How does an SPA know who is logged in after reload? | It shows a shell and calls a who am I endpoint with the cookie. |
| Proactive or reactive refresh? | Both. Refresh before expiry and still handle a 401 as a backup. |
| How do you avoid many refresh calls at once? | Share one in flight promise and retry each request once. |
| Why revoke the family on reuse? | The server cannot tell the thief from the user so it ends both. |
| What is session fixation? | Reusing a pre login id. Issue a new id after login. |
| Are client route guards security? | No. They help users and the server authorises every call. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- Bootstrap with a loading shell and a who am I call.
- Issue a new session id after login and on privilege change.
- Use one shared refresh and retry each request once.
- Rotate refresh tokens and revoke the family on reuse.
- Enforce idle and absolute timeouts on the server and warn before idle logout.
- Logout revokes on the server and clears caches and tells other tabs.

Many SPAs get their first tokens through a redirect based login. The next lesson is **PKCE Auth Flow in SPAs**.
