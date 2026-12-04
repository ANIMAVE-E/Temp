# CORS

*JavaScript › Security*

Source: https://algorithmxlr8.io/languages/javascript/module-26-security/js-cors-m26

XSS and CSRF both showed real damage an attacker can cause once a browser trusts something it genuinely shouldn't.

CORS exists specifically to prevent a related danger since the browser's own same origin policy would otherwise let a malicious site freely read data back from a request sent to a victim's bank or email account.

![The same origin policy blocks one site from freely reading another site's response](../images/js-cors-m26/1789586552797-72288512.png)

*CORS exists as the browser's controlled way to relax that default restriction*

---

## 1. The Same Origin Policy As The Real Foundation

A browser considers two URLs the same origin only when their protocol domain and port all match exactly and by default it blocks a script from reading a response returned by a different origin.

![An origin's identity combines its protocol domain and port together](../images/js-cors-m26/1789586553803-2557956.png)

*All three must match exactly for a browser to treat two URLs as the same origin*

```javascript
function isSameOrigin(a, b) {
    return a.protocol === b.protocol && a.hostname === b.hostname && a.port === b.port;
}
let siteA = new URL("https://bank.com:443/api");
let siteB = new URL("https://bank.com:443/other");
console.log(isSameOrigin(siteA, siteB) === true);
```

---

## 2. Why This Restriction Exists

Without the same origin policy a malicious page could quietly send a request to a victim's already logged in bank account and read the balance straight out of that response without the victim ever knowing.

```javascript
function couldReadResponse(sameOrigin) {
    return sameOrigin ? "allowed by default" : "blocked by the same origin policy";
}
console.log(couldReadResponse(false) === "blocked by the same origin policy");
```

> 💡 **What Is CORS?**
> 
> CORS is the browser's controlled way of relaxing the default same origin policy letting a server explicitly opt certain other origins into reading its responses. Without it a malicious site could otherwise freely read data from a victim's authenticated session.

---

## 3. The Access-Control-Allow-Origin Header

A server explicitly opts a specific origin into reading its response by including an Access-Control-Allow-Origin header naming exactly which origin is permitted.

![Access-Control-Allow-Origin is the server's explicit opt in for cross origin reading](../images/js-cors-m26/1789586555521-373791677.png)

*Without this header the browser blocks the response from being read at all*

```javascript
let responseHeaders = { "Access-Control-Allow-Origin": "https://trusted-app.com" };
console.log(responseHeaders["Access-Control-Allow-Origin"] === "https://trusted-app.com");
```

---

## 4. Preflight Requests

A more involved cross origin request triggers the browser to send an automatic OPTIONS preflight first checking permission before the real request actually gets sent at all.

![A preflight OPTIONS request checks permission before the real request is sent](../images/js-cors-m26/1789586554606-525043437.png)

*This happens automatically for requests using certain methods or custom headers*

```javascript
function needsPreflight(method) {
    let simple = ["GET", "POST", "HEAD"];
    return !simple.includes(method);
}
console.log(needsPreflight("PUT") === true);
console.log(needsPreflight("GET") === false);
```

---

## 5. CORS Protects Reading Not Sending

A browser generally still sends a cross origin request even without CORS permission but it blocks the requesting script from ever actually reading that response's content back which is exactly why CSRF remains a separate concern needing its own defense.

| Concern | What Gets Blocked |
|---|---|
| CORS | reading a cross origin response's content |
| CSRF defenses | the server actually acting on a forged request |

> **A Wildcard Origin Has Real Risks**
> 
> Setting Access-Control-Allow-Origin to a wildcard star allows every single origin to read a response which is rarely appropriate for anything returning sensitive authenticated data.

---

## 6. An Analogy For CORS

CORS behaves like a guest list checked at a private event's door where a host explicitly names exactly who else is welcome to actually come inside and see what's happening.

> 💡 **An Analogy For CORS**
> 
> CORS is like a guest list checked at a private event's door. A host explicitly names exactly who else is welcome to come inside rather than leaving the door open for absolutely anyone to walk through.

---

## 7. Allowing Credentials Cross Origin

Sending cookies along with a cross origin request requires both a client side flag and a matching Access-Control-Allow-Credentials header from the server since the default behavior omits credentials entirely.

```javascript
let responseHeaders = {
    "Access-Control-Allow-Origin": "https://trusted-app.com",
    "Access-Control-Allow-Credentials": "true"
};
console.log(responseHeaders["Access-Control-Allow-Credentials"] === "true");
```

---

## 8. Configuring CORS On A Node Server

A Node http server sets the same CORS headers manually on its response object which is exactly what a framework or a dedicated cors package automates behind a simpler configuration.

```javascript
let http = require("http");
let server = http.createServer((req, res) => {
    res.setHeader("Access-Control-Allow-Origin", "https://trusted-app.com");
    res.end("ok");
});
server.listen(0, () => {
    let port = server.address().port;
    http.get("http://localhost:" + port, (res) => {
        console.log(res.headers["access-control-allow-origin"] === "https://trusted-app.com");
        res.on("data", () => {});
        res.on("end", () => server.close());
    });
});
```

---

## 9. Common Mistakes

- Assuming CORS itself prevents a malicious request from ever being sent at all
- Setting a wildcard Access-Control-Allow-Origin on an endpoint returning sensitive data
- Forgetting certain requests trigger an automatic preflight check first
- Confusing CORS's read protection with CSRF's separate write protection concern

---

## 10. Key Takeaways

- The same origin policy blocks a script from reading a cross origin response by default
- CORS is the server's controlled way to explicitly opt other origins in
- Access-Control-Allow-Origin names exactly which origin is permitted
- A preflight OPTIONS request checks permission before certain real requests are sent
- CORS protects reading a response rather than preventing the request from being sent

