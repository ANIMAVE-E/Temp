# Cookies

*JavaScript › Browser APIs*

Source: https://algorithmxlr8.io/languages/javascript/module-17-browser-apis/js-cookies

localStorage and sessionStorage in the last two topics both stay purely on the browser side and never travel across a network on their own.

Cookies work quite differently since they're small pieces of data automatically sent along with every matching request to a server which makes them central to things like login sessions.

![A cookie is automatically sent with every matching request](../images/js-cookies/1789453753886-724414222.png)

*This automatic transmission is what makes cookies genuinely different*

---

## 1. What A Cookie Actually Is

A cookie is a small piece of data stored by the browser and tied to a specific domain that gets automatically included in every request sent to that same domain afterward.

> 💡 **What Is A Cookie?**
> 
> A cookie is a small piece of data the browser stores and automatically attaches to every request sent to the domain that set it. Unlike localStorage or sessionStorage a cookie travels across the network with each matching request rather than staying purely client side.

---

## 2. Cookies Versus Web Storage

The defining difference from localStorage and sessionStorage is that a cookie is automatically sent to the server with every matching request while web storage never leaves the browser on its own at all.

![Cookies travel automatically while web storage stays purely client side](../images/js-cookies/1789453754699-702407328.png)

*This is the single most important distinction between the two*

| Aspect | Cookies | localStorage / sessionStorage |
|---|---|---|
| Sent to the server automatically | yes with every matching request | no it stays purely client side |
| Typical size limit | around four kilobytes | several megabytes |
| Can carry an expiration | yes through expires or max-age | no it persists until explicitly cleared |

---

## 3. Reading And Writing document.cookie

document.cookie exposes every cookie as one combined string with individual key value pairs separated by semicolons and assigning to it adds or updates a single cookie rather than replacing everything.

![document.cookie is one combined string of every cookie](../images/js-cookies/1789453755329-977592819.png)

*Semicolons separate the individual key value pairs within it*

```javascript
// document.cookie = "theme=dark";
// console.log(document.cookie); // "theme=dark; sessionId=abc123" for example
console.log("document.cookie exposes every cookie combined into one semicolon separated string");
```

> **Assigning Adds Rather Than Replaces**
> 
> Setting document.cookie to a new value doesn't wipe out every other cookie since the browser merges it in as an addition or update to that one specific cookie by name.

---

## 4. Common Cookie Attributes

Beyond a plain key and value a cookie can carry several attributes controlling when it expires which paths it applies to and whether it's ever exposed to client side JavaScript at all.

![Several attributes control a cookie's behavior beyond its plain value](../images/js-cookies/1789453755912-71319861.png)

*Each one shapes exactly how and when that cookie actually applies*

```javascript
// document.cookie = "theme=dark; max-age=3600; path=/; secure";
console.log("attributes like max-age path and secure control a cookie's exact behavior");
```

---

## 5. httpOnly Cookies Are Invisible To JavaScript

A cookie marked httpOnly can only ever be set by the server and is completely inaccessible to client side JavaScript which is exactly why sensitive session tokens are usually stored this way.

```javascript
console.log("an httpOnly cookie set by the server never appears in document.cookie at all");
```

> 💡 **An Analogy For Cookies**
> 
> A cookie is like a stamped ID card automatically shown at every door leading back to the same building rather than something left behind purely for your own reference. It travels with you specifically because the building itself needs to keep recognizing you.

---

## 6. Deleting A Cookie

There's no dedicated delete method since a cookie is effectively removed by setting it again with an expiration date already in the past.

```javascript
// document.cookie = "theme=; expires=Thu, 01 Jan 1970 00:00:00 UTC; path=/";
console.log("setting a cookie's expiration to a past date is how it gets effectively deleted");
```

---

## 7. Parsing document.cookie Into A Usable Object

Since document.cookie is just one combined string splitting it on semicolons and then on the equals sign inside each piece is the standard way to turn it into a more usable key value object.

```javascript
function parseCookies(cookieString) {
    let result = {};
    cookieString.split("; ").forEach((pair) => {
        let [key, value] = pair.split("=");
        if (key) result[key] = value;
    });
    return result;
}
console.log(parseCookies("theme=dark; sessionId=abc123"));
```

---

## 8. A Quick Reference Table

| Attribute | Controls |
|---|---|
| expires or max-age | when the cookie automatically expires |
| path | which URL paths the cookie actually applies to |
| secure | whether the cookie is only sent over HTTPS |
| httpOnly | whether client side JavaScript can access it at all |

---

## 9. Common Mistakes

- Assuming assigning to document.cookie wipes out every other existing cookie
- Forgetting an httpOnly cookie can never be read through document.cookie
- Storing large amounts of data in a cookie despite its far smaller size limit
- Not setting an expiration and being surprised a cookie disappears when the browser closes

---

## 10. Key Takeaways

- A cookie is automatically sent to the server with every matching request
- document.cookie exposes every cookie combined into one semicolon separated string
- Attributes like expires path secure and httpOnly control a cookie's exact behavior
- An httpOnly cookie is completely inaccessible to client side JavaScript
- Deleting a cookie means setting it again with an expiration date in the past

