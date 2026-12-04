# Fetch API

*JavaScript › Browser APIs*

Source: https://algorithmxlr8.io/languages/javascript/module-17-browser-apis/js-fetch-api

Every promise and async await example throughout this course has used a made up delay function standing in for real asynchronous work.

fetch is the real browser API most of that theory was building toward since it's the standard way JavaScript sends a network request and works with whatever comes back.

![fetch sends a request and returns a promise for the response](../images/js-fetch-api/1789453543310-326169080.png)

*This is the standard modern way to make a network request*

---

## 1. What fetch Actually Does

fetch takes a URL and returns a promise that resolves with a response object once the server's headers have actually arrived.

> 💡 **What Is Fetch?**
> 
> fetch is a browser and Node API for sending network requests. It returns a promise that resolves with a response object once the server's headers arrive and reading the actual body content is always a separate second step performed on that response.

```javascript
// fetch("https://api.example.com/users").then((response) => console.log(response.status));
console.log("fetch returns a promise resolving with a response once headers arrive");
```

---

## 2. Reading The Body Is A Separate Step

The promise fetch returns resolves once headers arrive but the actual body still needs to be read separately through a method like json or text which itself returns another promise.

![Reading the response body is always a separate second step](../images/js-fetch-api/1789453544119-747660660.png)

*json and text are the most common ways to read that body*

```javascript
// fetch("https://api.example.com/users")
//     .then((response) => response.json())
//     .then((data) => console.log(data));
console.log("reading the body with json or text is a separate step after fetch itself resolves");
```

---

## 3. fetch Doesn't Reject On A Bad Status Code

A response with a 404 or 500 status still resolves the fetch promise normally since only an actual network failure like a lost connection causes it to reject which means response.ok needs to be checked manually.

![fetch only rejects on a genuine network failure](../images/js-fetch-api/1789453544770-849506284.png)

*A bad status code still resolves and must be checked manually*

```javascript
function checkResponse(status, ok) {
    if (!ok) {
        console.log("request failed with status:", status);
        return;
    }
    console.log("request succeeded with status:", status);
}
checkResponse(404, false);
checkResponse(200, true);
```

> **Always Check response.ok Manually**
> 
> Since a 404 or 500 still resolves normally forgetting to check response.ok is a very common bug where genuine failures get treated as successes further down a promise chain.

---

## 4. Using fetch With Async Await

fetch's promise based design pairs naturally with async await from earlier in this course letting a network request read almost exactly like an ordinary synchronous statement.

![async await reads through a fetch call cleanly](../images/js-fetch-api/1789453545402-109531459.png)

*This mirrors every async await pattern covered earlier in the course*

```javascript
async function loadUsers() {
    try {
        // const response = await fetch("https://api.example.com/users");
        // if (!response.ok) throw new Error("request failed with status " + response.status);
        // const data = await response.json();
        console.log("async await reads a fetch call almost like an ordinary statement");
    } catch (err) {
        console.log("caught:", err.message);
    }
}
loadUsers();
```

---

## 5. Sending Data With A POST Request

fetch's second argument accepts an options object controlling the method headers and body which is how a POST request sending JSON data is actually constructed.

```javascript
// fetch("https://api.example.com/users", {
//     method: "POST",
//     headers: { "Content-Type": "application/json" },
//     body: JSON.stringify({ name: "Maya" }),
// });
console.log("the options object controls the method headers and body of a request");
```

> 💡 **An Analogy For Fetch**
> 
> fetch is like sending a letter and getting back an envelope confirming it arrived before you've actually opened it and read the contents inside. Reading the response body is always its own separate step after that envelope arrives.

---

## 6. Reading Response Headers

The response's headers property exposes every header the server sent back and get is the standard way to read one specific header by name.

```javascript
// const contentType = response.headers.get("content-type");
console.log("response.headers.get reads a specific header by name from the response");
```

---

## 7. Cancelling A Fetch With AbortController

AbortController provides a signal that can be passed into fetch's options and calling abort on that controller cancels the in progress request before it ever finishes.

```javascript
// const controller = new AbortController();
// fetch(url, { signal: controller.signal });
// controller.abort(); // cancels the request before it finishes
console.log("AbortController provides a way to cancel an in progress fetch request");
```

---

## 8. A Quick Reference Table

| Piece | Purpose |
|---|---|
| fetch(url) | sends a GET request and returns a promise for the response |
| response.ok | reports whether the status code indicates success |
| response.json() or response.text() | reads the response body as a separate step |
| The options object | controls the method headers and body of the request |

---

## 9. Common Mistakes

- Forgetting fetch only rejects on a genuine network failure not a bad status code
- Not checking response.ok before treating a request as successful
- Forgetting reading the body is always a separate step after fetch itself resolves
- Omitting Content-Type when sending JSON data in a POST request's body

---

## 10. Key Takeaways

- fetch sends a network request and returns a promise for the response
- Reading the actual body content is always a separate step after that
- fetch only rejects on a genuine network failure not a bad status code
- response.ok must be checked manually to detect an unsuccessful request
- async await pairs naturally with fetch for clean readable network code

