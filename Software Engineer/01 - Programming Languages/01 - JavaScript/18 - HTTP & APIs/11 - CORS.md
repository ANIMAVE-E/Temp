# CORS

*JavaScript › HTTP & APIs*

Source: https://algorithmxlr8.io/languages/javascript/module-18-http-apis/js-cors

fetch throughout this module has quietly assumed a request always reaches whatever server it targets without any restriction at all.

CORS is the browser mechanism that actually governs whether a page on one origin is allowed to request data from a server on a completely different origin.

![CORS decides whether a cross origin browser request is allowed](../images/js-cors/1789455172976-346597995.png)

*This mechanism only applies to requests made from inside a browser*

---

## 1. What Counts As A Different Origin

An origin is the combination of protocol host and port and two URLs are considered cross origin the moment any single one of those three pieces differs between them.

> 💡 **What Is CORS?**
> 
> CORS stands for Cross Origin Resource Sharing and it's the mechanism browsers use to control whether a page on one origin can access a response from a server on a different origin. The server must explicitly opt in through specific response headers or the browser blocks the response.

![Same origin requires matching protocol host and port](../images/js-cors/1789455173922-275951341.png)

*Any single difference between them makes it cross origin*

```javascript
function isSameOrigin(a, b) {
    return a.protocol === b.protocol && a.hostname === b.hostname && a.port === b.port;
}
let siteA = new URL("https://example.com:443/page");
let siteB = new URL("https://api.example.com:443/data");
console.log(isSameOrigin(siteA, siteB)); // false since the hostname differs
```

---

## 2. Who Actually Enforces CORS

CORS is enforced entirely by the browser itself rather than the network or the server refusing the request outright since the request often still reaches the server and the browser simply blocks the page from reading its response.

![The browser enforces CORS rather than the network itself](../images/js-cors/1789455174813-851440880.png)

*A request can reach the server while its response still gets blocked*

> **The Request Often Still Happens**
> 
> A blocked CORS response doesn't necessarily mean the server never received the request since the server can genuinely process it while the browser still refuses to let the page's own JavaScript read the response back.

---

## 3. The Access-Control-Allow-Origin Header

A server opts into allowing a cross origin request by including the Access-Control-Allow-Origin header in its response naming which origin or origins are permitted to read it.

```javascript
// Access-Control-Allow-Origin: https://myapp.com
// allows only that specific origin to read the response
// Access-Control-Allow-Origin: *
// allows any origin at all to read the response
console.log("Access-Control-Allow-Origin names which origin is permitted to read the response");
```

---

## 4. Preflight Requests

A more complex request such as one using PUT DELETE or a custom header triggers the browser to first send an automatic OPTIONS request checking whether the actual request will actually be allowed.

![A preflight OPTIONS request checks permission before the real one](../images/js-cors/1789455175551-371441573.png)

*The actual request only proceeds once the server approves that preflight*

```javascript
function needsPreflight(method, hasCustomHeaders) {
    let simpleMethods = ["GET", "POST", "HEAD"];
    return !simpleMethods.includes(method) || hasCustomHeaders;
}
console.log(needsPreflight("GET", false));
console.log(needsPreflight("PUT", false));
```

---

## 5. Common CORS Errors Seen In A Browser Console

A blocked cross origin request produces a distinctive console error naming CORS directly which is a strong hint the fix belongs on the server's own response headers rather than in the client's own code.

```javascript
console.log("a CORS error message in the console points to a fix needed on the server side");
```

> 💡 **An Analogy For CORS**
> 
> CORS is like a guest list checked at the door of a building rather than a lock on the building's own front gate. The request can technically arrive but whether the visitor's information actually gets handed back depends entirely on whether they're on that approved list.

---

## 6. Simple Requests Versus Requests Needing A Preflight

A simple request using GET POST or HEAD with only a handful of standard headers skips the preflight entirely while anything outside those narrow rules triggers one automatically.

| Request Shape | Preflight Needed |
|---|---|
| GET with standard headers | no |
| POST with a plain form body | no |
| PUT or DELETE | yes |
| A request with a custom header | yes |

---

## 7. Credentials And Cross Origin Requests

Sending cookies along with a cross origin request requires both the client to opt in explicitly and the server to respond with a specific header confirming that credentialed access is actually allowed.

```javascript
// fetch(url, { credentials: "include" }); tells the browser to send cookies cross origin
// the server must respond with Access-Control-Allow-Credentials: true to permit it
console.log("credentialed cross origin requests need explicit opt in from both sides");
```

---

## 8. A Quick Reference Table

| Concept | Meaning |
|---|---|
| Origin | the combination of protocol host and port |
| Enforced by | the browser itself rather than the network |
| Access-Control-Allow-Origin | the header a server uses to permit a specific origin |
| Preflight | an automatic OPTIONS check before certain complex requests |

---

## 9. Common Mistakes

- Assuming a CORS error means the server never received the request at all
- Trying to fix a CORS error purely from the client side instead of the server's headers
- Forgetting a preflight request happens automatically for certain method and header combinations
- Using a wildcard Access-Control-Allow-Origin when a specific origin would be safer

---

## 10. Key Takeaways

- CORS controls whether a page on one origin can read a response from another
- An origin is the combination of protocol host and port
- The browser itself enforces CORS rather than the network or the server refusing outright
- Access-Control-Allow-Origin is how a server opts into allowing a specific origin
- A preflight OPTIONS request checks permission before certain complex requests proceed

