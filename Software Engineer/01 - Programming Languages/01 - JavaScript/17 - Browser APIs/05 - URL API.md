# URL API

*JavaScript › Browser APIs*

Source: https://algorithmxlr8.io/languages/javascript/module-17-browser-apis/js-url-api

fetch earlier in this module always took a plain URL string without ever breaking that string down into its individual meaningful pieces.

The URL API does exactly that parsing since it turns a raw URL string into a structured object with each meaningful piece exposed as its own separate property.

![new URL parses a raw string into a structured object](../images/js-url-api/1789453839948-948092375.png)

*Every meaningful piece becomes its own separate property*

---

## 1. Parsing A URL String

The URL constructor takes a URL string and returns an object breaking that string down into individually accessible pieces rather than leaving it as one flat string to parse manually.

> 💡 **What Is The URL API?**
> 
> The URL API parses a URL string into a structured object exposing pieces like protocol hostname pathname and query parameters as individual properties. It avoids the error prone manual string splitting that would otherwise be needed to extract those same pieces by hand.

```javascript
let url = new URL("https://api.example.com/users?active=true#top");
console.log(url.href);
```

---

## 2. The Structured Pieces Of A URL

protocol hostname pathname search and hash each expose one specific meaningful piece of the original URL string without needing any manual parsing at all.

![Every meaningful part of a URL becomes its own property](../images/js-url-api/1789453840779-853457776.png)

*This removes the need for any manual string parsing*

```javascript
let url = new URL("https://api.example.com/users?active=true#top");
console.log(url.protocol);
console.log(url.hostname);
console.log(url.pathname);
console.log(url.search);
console.log(url.hash);
```

---

## 3. Reading Query Parameters With URLSearchParams

A parsed URL's searchParams property is a URLSearchParams object letting individual query string parameters be read directly by name rather than manually splitting the raw search string apart.

![searchParams reads query string parameters directly](../images/js-url-api/1789453841393-607724512.png)

*This avoids manually parsing the raw search string by hand*

```javascript
let url = new URL("https://api.example.com/search?query=javascript&page=2");
console.log(url.searchParams.get("query"));
console.log(url.searchParams.get("page"));
console.log(url.searchParams.has("missing"));
```

---

## 4. Modifying Query Parameters

set appends or updates a parameter while delete removes one entirely and both changes are reflected immediately in the URL object's own search and href properties.

```javascript
let url = new URL("https://api.example.com/search?query=javascript");
url.searchParams.set("page", "3");
url.searchParams.delete("query");
console.log(url.href);
```

---

## 5. Building A URL From A Base And A Relative Path

Passing a second argument to the URL constructor resolves a relative path against that base URL producing one complete combined URL without any manual string concatenation.

![A base URL and a relative path combine into one complete URL](../images/js-url-api/1789453841979-211552914.png)

*This avoids manually concatenating strings with the right slashes*

```javascript
let resolved = new URL("/users/42", "https://api.example.com");
console.log(resolved.href);
```

> 💡 **An Analogy For The URL API**
> 
> The URL API is like a mail sorting machine that separates an address into its street city and zip code automatically instead of a person manually parsing a handwritten envelope. Every piece becomes cleanly accessible on its own.

---

## 6. Handling An Invalid URL String

Passing a genuinely malformed URL string to the constructor throws a TypeError which means code parsing an untrusted or user provided URL should generally wrap that parsing in a try catch block.

```javascript
try {
    new URL("not a real url at all");
} catch (err) {
    console.log(err.name);
}
```

---

## 7. Iterating Over Every Query Parameter

URLSearchParams supports direct iteration which lets every parameter be inspected together rather than checking each expected name individually one at a time.

```javascript
let url = new URL("https://api.example.com/search?query=javascript&page=2&sort=recent");
for (let [key, value] of url.searchParams) {
    console.log(key, "=", value);
}
```

---

## 8. A Quick Reference Table

| Property Or Method | Represents |
|---|---|
| protocol | the scheme portion such as https |
| hostname | the domain the URL points to |
| pathname | the path portion after the domain |
| searchParams | a URLSearchParams object for reading and writing query parameters |

---

## 9. Common Mistakes

- Manually splitting a URL string with indexOf instead of using the URL constructor
- Forgetting searchParams.get returns null rather than an empty string for a missing parameter
- Passing a malformed URL string without wrapping the parsing in a try catch
- Confusing search which includes the leading question mark with searchParams which doesn't

---

## 10. Key Takeaways

- The URL constructor parses a URL string into a structured object
- protocol hostname pathname search and hash each expose one specific piece
- searchParams reads and writes individual query string parameters directly
- A base URL combined with a relative path resolves into one complete URL
- A malformed URL string throws a TypeError that should generally be caught

