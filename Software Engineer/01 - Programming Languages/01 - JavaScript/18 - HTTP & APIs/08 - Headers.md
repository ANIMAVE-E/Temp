# Headers

*JavaScript › HTTP & APIs*

Source: https://algorithmxlr8.io/languages/javascript/module-18-http-apis/js-headers

Every method covered so far in this module mentioned headers in passing without ever explaining exactly what they carry or why they matter.

Headers are key value pairs of metadata attached to a request or response separate from its actual body and this topic looks at the most common ones and how to work with them.

![Headers carry metadata separate from a request or response body](../images/js-headers/1789454936800-203263301.png)

*This metadata shapes how both sides interpret the actual content*

---

## 1. What Headers Actually Are

A header is a name and value pair sent alongside a request or response describing something about that message rather than being part of its actual content.

> 💡 **What Are HTTP Headers?**
> 
> HTTP headers are name and value pairs carrying metadata about a request or response separate from its actual body. They describe things like the body's format whether the response can be cached or credentials needed to access a protected resource.

---

## 2. Common Request Headers

A request commonly carries headers describing the body's format what response formats are acceptable and any credentials needed to access a protected resource.

![Several headers appear constantly on real requests](../images/js-headers/1789454937765-208397316.png)

*Each one describes a different aspect of that request*

| Header | Purpose |
|---|---|
| Content-Type | describes the format of the request body |
| Authorization | carries credentials needed to access a protected resource |
| Accept | tells the server which response formats the client can handle |

---

## 3. Common Response Headers

A response typically carries headers describing the body's own format how it should be cached and occasionally a cookie the server wants the browser to store.

![Several headers appear constantly on real responses too](../images/js-headers/1789454938414-679872833.png)

*Each one shapes how the browser interprets or handles that response*

| Header | Purpose |
|---|---|
| Content-Type | describes the format of the response body |
| Cache-Control | controls whether and how long the response can be cached |
| Set-Cookie | asks the browser to store a cookie from this response |

---

## 4. Setting Headers With fetch

fetch's options object accepts a headers property where each key becomes a header name and each value becomes that header's actual content.

![The headers option sets request headers while response.headers reads them back](../images/js-headers/1789454939064-991679835.png)

*Both sides of the exchange expose headers this same way*

```javascript
// fetch(url, {
//     headers: {
//         "Content-Type": "application/json",
//         "Authorization": "Bearer some-token-here",
//     },
// });
console.log("the headers option sets request headers as simple key value pairs");
```

---

## 5. Reading Response Headers

response.headers.get reads one specific header by name from the response and returns null if that particular header wasn't actually sent at all.

```javascript
// let contentType = response.headers.get("content-type");
console.log("response.headers.get reads a specific header from the response by name");
```

> **Header Names Are Case Insensitive**
> 
> HTTP header names are matched case insensitively which means Content-Type and content-type refer to the exact same header regardless of which casing either side actually uses.

---

## 6. The Authorization Header

Authorization is the standard header for carrying authentication credentials and the next Module 18 topic on authentication covers exactly how it's typically used with a bearer token.

```javascript
function buildAuthHeader(token) {
    return "Bearer " + token;
}
console.log(buildAuthHeader("abc123"));
```

> 💡 **An Analogy For Headers**
> 
> Headers are like the information printed on a shipping label rather than the actual contents inside the package. The label describes what kind of handling the package needs without anyone having to open it up first.

---

## 7. Custom Headers

Beyond the well known standard headers an API can define its own custom header often prefixed with X to carry information specific to that particular service.

```javascript
// fetch(url, { headers: { "X-Request-Id": "abc-123-def" } });
console.log("a custom header carries information specific to a particular API or service");
```

---

## 8. A Quick Reference Table

| Header | Typical Side |
|---|---|
| Content-Type | both requests and responses |
| Authorization | requests carrying credentials |
| Accept | requests describing acceptable response formats |
| Cache-Control | responses controlling caching behavior |

---

## 9. Common Mistakes

- Forgetting to set Content-Type when sending a JSON body
- Assuming header names are case sensitive when they actually aren't
- Not checking response.headers.get for null when a header might be missing
- Confusing Authorization with a cookie as if they were interchangeable

---

## 10. Key Takeaways

- Headers carry metadata about a request or response separate from its body
- Content-Type Authorization and Accept are common request headers
- Content-Type Cache-Control and Set-Cookie are common response headers
- fetch's headers option sets request headers as simple key value pairs
- response.headers.get reads a specific response header back by name

