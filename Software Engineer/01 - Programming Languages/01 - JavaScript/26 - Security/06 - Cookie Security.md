# Cookie Security

*JavaScript › Security*

Source: https://algorithmxlr8.io/languages/javascript/module-26-security/js-cookie-security

XSS showed how an attacker's script can run inside a trusted page while CSRF showed how a browser automatically attaches cookies to requests regardless of where they actually came from.

Cookie security ties both of those threats directly to the cookie itself since a handful of attributes control exactly how safely a sensitive cookie like a session identifier actually behaves.

![A cookie's attributes control exactly how safely it's handled by a browser](../images/js-cookie-security/1789586848403-168848729.png)

*This directly connects to both the XSS and CSRF threats covered earlier*

---

## 1. What A Cookie Attribute Actually Controls

Each attribute attached to a cookie tells the browser something specific about when and how that cookie should actually be sent or accessed.

```javascript
let cookieHeader = "session=abc123; HttpOnly; Secure; SameSite=Strict";
console.log(cookieHeader.includes("HttpOnly"));
console.log(cookieHeader.includes("Secure"));
```

---

## 2. The HttpOnly Attribute

Marking a cookie HttpOnly makes it completely invisible to any JavaScript running on the page which means even a successful XSS payload can no longer read that cookie's value directly.

![An HttpOnly cookie becomes completely invisible to JavaScript on the page](../images/js-cookie-security/1789586849593-794814995.png)

*This blocks an XSS payload from stealing it directly through document.cookie*

```javascript
function canJavaScriptRead(httpOnly) {
    return httpOnly ? false : true;
}
console.log(canJavaScriptRead(true) === false);
```

---

## 3. The Secure Attribute

Marking a cookie Secure ensures the browser only ever sends it over an encrypted HTTPS connection which prevents that cookie from ever leaking across an unencrypted network.

![A Secure cookie is only ever sent over an encrypted HTTPS connection](../images/js-cookie-security/1789586850399-531785179.png)

*This prevents the cookie from ever leaking across an unencrypted connection*

```javascript
function willSendOverPlainHttp(secureFlag) {
    return secureFlag ? false : true;
}
console.log(willSendOverPlainHttp(true) === false);
```

> 💡 **What Makes A Cookie Secure?**
> 
> A cookie's security depends on attributes like HttpOnly which hides it from JavaScript and Secure which restricts it to encrypted connections and SameSite which limits it to same site requests. Each attribute closes off a specific real threat.

---

## 4. The SameSite Attribute

SameSite offers three levels where Strict blocks nearly every cross site request Lax allows some safe top level navigation and None allows every cross site request when explicitly paired with Secure.

![SameSite offers Strict Lax and None as three distinct protection levels](../images/js-cookie-security/1789586851176-697224729.png)

*Strict is the most restrictive while None removes this protection almost entirely*

| Level | Cross Site Behavior |
|---|---|
| Strict | blocks nearly every cross site request |
| Lax | allows some safe top level navigation |

---

## 5. Setting Cookie Attributes On A Node Server

A Node http server sets a cookie's security attributes directly in the Set-Cookie header string which is exactly what a framework's cookie helper automates behind a simpler configuration.

```javascript
let http = require("http");
let server = http.createServer((req, res) => {
    res.setHeader("Set-Cookie", "session=abc123; HttpOnly; Secure; SameSite=Strict");
    res.end("ok");
});
server.listen(0, () => {
    let port = server.address().port;
    http.get("http://localhost:" + port, (res) => {
        let cookie = res.headers["set-cookie"][0];
        console.log(cookie.includes("HttpOnly"));
        res.on("data", () => {});
        res.on("end", () => server.close());
    });
});
```

---

## 6. Setting A Cookie Expiration

A short reasonable expiration limits exactly how long a stolen or leaked session cookie would remain usable if it ever actually fell into an attacker's hands.

```javascript
let cookieHeader = "session=abc123; Max-Age=3600";
console.log(cookieHeader.includes("Max-Age=3600"));
```

> **Session Cookies Deserve The Strictest Settings**
> 
> A cookie holding an authentication session should almost always combine HttpOnly Secure and a strict SameSite setting together rather than relying on just one of these protections alone.

---

## 7. Scoping A Cookie With Domain And Path

The Domain and Path attributes narrow exactly which requests actually receive a cookie so a cookie meant for one specific section of a site doesn't unnecessarily attach everywhere else too.

```javascript
let cookieHeader = "session=abc123; Domain=app.example.com; Path=/account";
console.log(cookieHeader.includes("Path=/account"));
```

---

## 8. An Analogy For Cookie Security

A well secured cookie behaves like a sealed envelope hand delivered only through a locked verified route rather than a postcard anyone along the way could freely read or copy.

> 💡 **An Analogy For Cookie Security**
> 
> A well secured cookie is like a sealed envelope hand delivered only through a locked verified route. An unprotected cookie behaves more like a postcard that anyone along the way could freely read or copy.

---

## 9. Common Mistakes

- Storing a sensitive session identifier in a cookie without the HttpOnly attribute
- Forgetting the Secure attribute leaving a cookie exposed over plain HTTP
- Setting SameSite to None without also requiring the Secure attribute alongside it
- Giving a session cookie an expiration far longer than actually needed

---

## 10. Key Takeaways

- Cookie attributes control exactly when and how a cookie gets sent or accessed
- HttpOnly hides a cookie from JavaScript blocking direct XSS theft
- Secure restricts a cookie to encrypted HTTPS connections only
- SameSite limits how much a cookie attaches to cross site requests
- A session cookie should combine HttpOnly Secure and a strict SameSite together

