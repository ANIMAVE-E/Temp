# HTTP

*JavaScript › Node.js*

Source: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-http

Browser APIs earlier in this course used fetch to send outgoing requests from inside a script running in a browser or a Node client.

Node's built in http module handles the opposite side of that exchange by letting a script actually build a server that accepts incoming requests and sends responses back.

![Node's http module builds a server that responds to incoming requests](../images/js-http/1789584149337-577811940.png)

*This is the receiving side of the exact same request response exchange fetch performs*

---

## 1. Creating A Basic Server

http.createServer accepts a function that runs for every incoming request and listen tells that server to start accepting connections on a given port.

![createServer builds the request handler while listen starts accepting connections](../images/js-http/1789584151049-288999349.png)

*Both steps together are what actually brings a server online*

```javascript
let http = require("http");
let server = http.createServer((req, res) => {
    res.end("hello from the server");
});
console.log(typeof server.listen);
```

---

## 2. The Request And Response Objects

Every handler receives a request object describing what came in and a response object used to build exactly what gets sent back out.

![req describes the incoming request while res builds the outgoing response](../images/js-http/1789584152184-969825641.png)

*These two objects are the foundation of every single Node http handler*

```javascript
let http = require("http");
let server = http.createServer((req, res) => {
    console.log(req.method, req.url);
    res.writeHead(200, { "Content-Type": "text/plain" });
    res.end("received");
});
console.log(typeof server);
```

---

## 3. Starting A Server And Making A Request

Listening on port zero lets the operating system pick any free port automatically which is handy for a quick self contained demonstration like this one.

```javascript
let http = require("http");
let server = http.createServer((req, res) => {
    res.end("hello world");
});
server.listen(0, () => {
    let port = server.address().port;
    http.get("http://localhost:" + port, (res) => {
        let data = "";
        res.on("data", (chunk) => data += chunk);
        res.on("end", () => {
            console.log(data);
            server.close();
        });
    });
});
```

> 💡 **What Does http.createServer Do?**
> 
> http.createServer builds a server that runs a handler function for every incoming request. That handler receives a request object describing what came in and a response object used to send something back out.

---

## 4. Setting Response Headers And Status

writeHead sets both the numeric status code and any response headers together in a single call right before the actual response body gets written out.

```javascript
let http = require("http");
let server = http.createServer((req, res) => {
    res.writeHead(404, { "Content-Type": "text/plain" });
    res.end("not found");
});
server.listen(0, () => {
    let port = server.address().port;
    http.get("http://localhost:" + port, (res) => {
        console.log(res.statusCode);
        res.on("data", () => {});
        res.on("end", () => server.close());
    });
});
```

---

## 5. Routing Based On The Request URL

A handler function can branch on req.url and req.method to send back a different response depending on exactly what the incoming request actually asked for.

```javascript
let http = require("http");
let server = http.createServer((req, res) => {
    if (req.url === "/about") {
        res.end("about page");
    } else {
        res.end("home page");
    }
});
server.listen(0, () => {
    let port = server.address().port;
    http.get("http://localhost:" + port + "/about", (res) => {
        let data = "";
        res.on("data", (chunk) => data += chunk);
        res.on("end", () => {
            console.log(data);
            server.close();
        });
    });
});
```

---

## 6. http Module Versus fetch

fetch sends outgoing requests from a client while the http module's createServer builds the actual server accepting incoming requests on the other end.

![fetch handles outgoing client requests while createServer builds an incoming request server](../images/js-http/1789584152964-703126076.png)

*A full application commonly relies on both halves of this exchange together*

| Tool | Role |
|---|---|
| fetch | sends an outgoing request as a client |
| http.createServer | builds a server accepting incoming requests |

> **Real Servers Usually Use A Framework**
> 
> Frameworks like Express build directly on top of Node's http module adding routing and middleware conveniences most real applications end up needing anyway.

---

## 7. An Analogy For The http Module

A Node http server behaves like a receptionist stationed at a desk who reads every visitor's request and sends back exactly the right response for it.

> 💡 **An Analogy For The http Module**
> 
> A Node http server is like a receptionist stationed at a desk. Every visitor's request gets read carefully and the receptionist sends back exactly the right response before the next visitor is handled.

---

## 8. Handling POST Data On The Server

A server reads an incoming request body by collecting its data events into chunks and joining them together once the request's end event fires.

```javascript
let http = require("http");
let server = http.createServer((req, res) => {
    let body = "";
    req.on("data", (chunk) => body += chunk);
    req.on("end", () => {
        res.end("received: " + body);
    });
});
server.listen(0, () => {
    let port = server.address().port;
    let request = http.request(
        { hostname: "localhost", port: port, method: "POST" },
        (res) => {
            let data = "";
            res.on("data", (chunk) => data += chunk);
            res.on("end", () => {
                console.log(data);
                server.close();
            });
        }
    );
    request.end("hello server");
});
```

---

## 9. Common Mistakes

- Forgetting to call listen after createServer leaving the server never actually running
- Never calling res.end which leaves a request hanging without a response
- Confusing the client side fetch with the server side createServer
- Writing headers after the response body has already been sent

---

## 10. Key Takeaways

- http.createServer builds a server running a handler for every incoming request
- req describes the incoming request while res builds the outgoing response
- listen starts a server accepting connections on a given port
- writeHead sets the status code and headers before the response body is sent
- fetch and createServer cover the two opposite sides of the same request response exchange

