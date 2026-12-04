# GET

*JavaScript › HTTP & APIs*

Source: https://algorithmxlr8.io/languages/javascript/module-18-http-apis/js-get

REST APIs in the previous topic mapped several HTTP methods onto predictable actions without going deep into any single one of them.

GET is the most fundamental of those methods since it's specifically for retrieving data and this topic looks at exactly what makes GET behave the way it does.

![GET retrieves data without changing anything server side](../images/js-get/1789454486423-607737596.png)

*This single defining trait shapes every other rule about how GET behaves*

---

## 1. What GET Is Meant For

GET requests data from a specified resource and is meant purely for retrieval which means it should never cause any change to data on the server.

> 💡 **What Is A GET Request?**
> 
> A GET request retrieves data from a server without causing any change to it. It's the default HTTP method used by fetch when no method is explicitly specified and is meant purely for reading rather than creating updating or deleting anything.

```javascript
// fetch("https://api.example.com/users") defaults to a GET request
console.log("GET is fetch's default method used automatically when none is specified");
```

---

## 2. GET Requests Never Carry A Body

A GET request never includes a request body since anything it needs to identify or filter the requested data belongs in the URL itself or its query parameters instead.

![A GET request has no request body at all](../images/js-get/1789454487270-361605944.png)

*Any needed data goes through the URL or query parameters instead*

```javascript
// GET /users?role=admin&page=2 carries everything needed directly in the URL
console.log("GET carries filtering and identifying data through the URL rather than a body");
```

---

## 3. GET Is Idempotent

Sending the exact same GET request any number of times produces the exact same result every single time since it never changes anything on the server to begin with.

![Repeating a GET request produces the same result every time](../images/js-get/1789454487904-554467355.png)

*This property is called idempotence and matters a lot for reliability*

```javascript
function simulateGet(id) {
    return { id, name: "Maya" }; // always returns the same result for the same id
}
console.log(simulateGet(42));
console.log(simulateGet(42)); // identical result on repeat calls
```

---

## 4. GET Responses Are Commonly Cached

Because a GET request is expected never to change anything browsers and intermediate servers commonly cache its response which can noticeably speed up repeated requests for the same resource.

![GET responses are commonly cached by browsers](../images/js-get/1789454488672-498313747.png)

*This is safe precisely because repeating GET shouldn't change anything*

> **Caching Assumes GET Stays Side Effect Free**
> 
> Using GET for something that actually changes server data breaks the caching and idempotence assumptions every browser and intermediate server relies on which can cause genuinely confusing bugs.

---

## 5. Sending A GET Request With fetch

Since GET is fetch's default method a request usually needs nothing more than the URL itself with no options object required at all.

```javascript
async function loadUsers() {
    try {
        // const response = await fetch("https://api.example.com/users");
        // const data = await response.json();
        console.log("a GET request through fetch usually just needs the URL alone");
    } catch (err) {
        console.log("caught:", err.message);
    }
}
loadUsers();
```

> 💡 **An Analogy For GET**
> 
> A GET request is like looking something up in a reference book rather than writing anything new into it. Looking up the same page again and again always shows the exact same information since nothing about the book itself ever changed.

---

## 6. GET Alongside Other Methods In A Single Endpoint

A single URL like /users/42 commonly responds to several different methods where GET reads that user while PUT PATCH and DELETE each handle a different action against that exact same resource.

```javascript
function describeMethod(method) {
    if (method === "GET") return "reads the resource";
    if (method === "DELETE") return "removes the resource";
    return "some other action";
}
console.log(describeMethod("GET"));
console.log(describeMethod("DELETE"));
```

---

## 7. Handling A Failed GET Request

A GET request that targets a resource which doesn't actually exist typically returns a 404 status which fetch resolves normally meaning response.ok still needs to be checked manually as covered back in the fetch topic.

```javascript
function checkGetResult(status, ok) {
    if (!ok) {
        console.log("GET failed with status:", status);
        return;
    }
    console.log("GET succeeded with status:", status);
}
checkGetResult(404, false);
checkGetResult(200, true);
```

---

## 8. A Quick Reference Table

| Trait | Detail |
|---|---|
| Purpose | retrieving data without changing anything server side |
| Request body | never included since data goes through the URL instead |
| Idempotent | yes repeating it produces the exact same result |
| Caching | commonly cached by browsers and intermediate servers |

---

## 9. Common Mistakes

- Using GET for a request that actually changes data on the server
- Trying to attach a request body to a GET request
- Forgetting GET responses are commonly cached and can return stale data
- Putting sensitive data directly in a GET URL where it can end up logged or cached

---

## 10. Key Takeaways

- GET retrieves data and should never change anything server side
- It never carries a request body since data goes through the URL instead
- GET is idempotent since repeating it produces the exact same result
- GET responses are commonly cached by browsers and intermediate servers
- fetch defaults to GET when no method is explicitly specified

