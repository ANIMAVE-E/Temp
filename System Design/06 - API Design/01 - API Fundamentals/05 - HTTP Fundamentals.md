# HTTP Fundamentals

*API Design › API Fundamentals*

Source: https://algorithmxlr8.io/api-design/http-fundamentals

Almost every API you will build or call in this course travels over **HTTP**. It stands for HyperText Transfer Protocol. It started as a way to fetch web pages and grew into the common language of the internet. When your app asks a server for data it sends an HTTP request. The server sends back an HTTP response. Once you can read these two messages by eye most API bugs become much easier to find.

![A request has a start line such as GET menu today HTTP 1.1 and headers like Host and Accept and a blank line and a body that is often empty for GET. A response has a status line such as HTTP 1.1 200 OK and headers like Content Type and Content Length and a blank line and a body with the menu as JSON](../images/http-fundamentals/overview.png)

*Both messages share the same four part shape.*

This lesson covers the shape of an HTTP message and the parts of a URL. It gives a first look at the verbs and result codes. You will learn why HTTP is stateless and where it sits under your code. A real story from a menu board startup in Margao shows how one rupee sign broke every screen. Then you will speak raw HTTP over a plain TCP socket.

---

## 1. Understanding the Words

These terms appear in every HTTP conversation.

- **HTTP:** A text based protocol where a client sends a request and a server sends a response.
- **Message:** One request or one response.
- **Start line:** The first line of a message. For a request it holds the method and the path and the version.
- **Header:** A name and value pair such as `Content-Type: application/json` that describes the message.
- **Body:** The data after the headers such as a JSON object.
- **URL:** The full address of a resource including the scheme and host and path.
- **TCP:** The transport that carries HTTP bytes reliably and in order between two machines.
- **Stateless:** The server treats every request on its own and remembers nothing between them.

> 💡 **Think of It Like This**
> 
> Think about sending a parcel through a courier company. At the counter you fill a consignment note. The top line says what service you want and where the parcel goes. Below that are labelled boxes for weight and contents and the phone number. Then comes the parcel itself.
> 
> The courier never opens the parcel to decide where it goes. Everything it needs sits on the note. Each parcel also stands alone. The courier does not remember that you sent one yesterday.
> 
> **The top line of the note is the start line. The labelled boxes are headers. The parcel is the body. A fresh note for every parcel is what stateless means.**

---

## 2. The Parts of a URL

Every request starts with a URL. Each part of it has one job.

![The URL https api.menuboard.in port 443 path menu today with the query lang equals en. It splits into scheme and host and port and path and query](../images/http-fundamentals/url.png)

*Five parts and each one answers a different question.*

| Part | Example | What It Does |
|---|---|---|
| Scheme | https | Says which protocol to use and whether it is encrypted |
| Host | api.menuboard.in | Names the server. DNS turns it into an IP address |
| Port | 443 | Picks the door on that server. HTTPS uses 443 and HTTP uses 80 by default |
| Path | /menu/today | Names the resource on that server |
| Query | ?lang=en | Adds options such as filters and page numbers |

The browser hides the port when it is the default one. A fragment like `#dinner` can also appear at the end but it never reaches the server.

---

## 3. What an HTTP Message Looks Like

Under all the tools an HTTP/1.1 message is plain text. Here is a request a menu board might send.

```plaintext
GET /menu/today?lang=en HTTP/1.1
Host: api.menuboard.in
Accept: application/json
User-Agent: menuboard/2.4
```

And here is the reply from the server.

```plaintext
HTTP/1.1 200 OK
Content-Type: application/json; charset=utf-8
Content-Length: 38
Cache-Control: max-age=60

{"item":"Fish Thali","price":"₹180"}
```

A few rules hold every message together.

- Each line before the body ends with a carriage return and a line feed.
- One empty line separates the headers from the body.
- Header names are not case sensitive so Host and host mean the same thing.
- The Host header is required in HTTP/1.1 because one server can host many sites.
- Content-Length counts **bytes** and not characters.

> **Golden Rule**
> 
> HTTP measures bodies in bytes. Any character outside plain English such as ₹ or a Hindi letter needs two to four bytes in UTF-8.

---

## 4. Methods and Status Codes at a Glance

The method says what the client wants and the status code says how it went. Module 2 covers both in depth. These short tables are enough for now.

| Method | Usual Meaning |
|---|---|
| GET | Read a resource |
| POST | Send data to make something or start a process |
| PUT | Replace a resource with the one sent |
| PATCH | Change part of a resource |
| DELETE | Remove a resource |

| Status Class | Meaning | Common Example |
|---|---|---|
| 1xx | Information while the request continues | 100 Continue |
| 2xx | Success | 200 OK and 201 Created |
| 3xx | Look somewhere else | 301 Moved Permanently |
| 4xx | The client made a mistake | 400 Bad Request and 404 Not Found |
| 5xx | The server failed | 500 Internal Server Error and 503 Service Unavailable |

---

## 5. HTTP Is Stateless

A server does not remember earlier requests on its own. Each request must carry everything needed to answer it.

That is why an app sends its login token in a header on every call. It is also why a shopping cart lives in a database or in the client and not in some variable tied to a connection. Being stateless lets any server in a group answer any request. That makes scaling much easier.

Cookies and sessions add memory on top of HTTP. They get their own lesson in Module 2.

---

## 6. Where HTTP Sits and How It Grew

HTTP only shapes the message. Other layers below it carry the bytes.

![HTTP is the message text at the top. TLS adds encryption for HTTPS. TCP carries reliable bytes in order. IP moves packets between machines](../images/http-fundamentals/layers.png)

*Your API code only writes the top layer.*

HTTP has also changed over the years while keeping the same verbs and headers and result codes.

![HTTP 1.1 sends plain text messages with one request at a time per connection. HTTP 2 uses binary frames and many streams on one connection. HTTP 3 uses binary frames over QUIC which runs on UDP and survives bad networks](../images/http-fundamentals/versions.png)

*Same meaning on top. Faster delivery underneath.*

Your API design stays the same across all three. A GET for a menu means the same thing whether it travels over HTTP/1.1 or HTTP/3. The newer versions mainly change how fast and how efficiently the bytes move.

---

## 7. A Real Story: The Rupee Sign That Blanked the Menus

Margao in South Goa has hundreds of restaurants and beach shacks that change their menus every day.

A small startup there sold digital menu boards to these restaurants. Each board was a cheap screen that asked a server for the day's menu every minute. Founder Sonia D'Souza wanted boards that could run on any shaky network. So developer Akash Naik wrote a tiny HTTP server by hand to keep it light.

For months the menus showed prices like Rs 180 and everything worked. Before the Carnival rush Sonia asked for the proper rupee sign. Akash changed the text to ₹180. That evening forty boards across Margao went blank.

The server built the Content-Length header with the length of the JSON string. That counted characters. The rupee sign is one character but three bytes in UTF-8. So every header said the body was two bytes shorter than it really was. The boards trusted the header and cut the JSON short. The broken JSON failed to parse and the screen showed nothing.

![The menu price has a rupee sign. The length is counted in characters. The header says two bytes too few. The board cuts the JSON short and the screen shows a blank menu](../images/http-fundamentals/bug.png)

*One character took three bytes and the count was off by two.*

Akash fixed it that night and then made sure it could not happen again.

> 💡 **Step by Step**
> 
> - He counted the body in bytes with Buffer.byteLength instead of string length.
> - He added charset=utf-8 to the Content-Type header so boards decoded the text correctly.
> - He wrote a test menu full of rupee signs and Konkani words and ran it on every release.
> - He logged the raw response headers of one board in each restaurant for a week.
> - Later he replaced the hand written server with the standard HTTP module of Node.js.

The boards came back the same night and stayed stable through Carnival.

---

## 8. Speak Raw HTTP in Node.js

This demo builds a tiny HTTP server on a plain TCP socket. It sends requests as raw text and prints exactly what comes back. Then it shows the Content-Length bug from the story.

The code needs Node.js 18 or newer and uses no packages.

```js
import net from "node:net";

const menu = { item: "Fish Thali", price: "₹180" };

const respond = (status, payload) => [
  `HTTP/1.1 ${status}`,
  "Content-Type: application/json; charset=utf-8",
  `Content-Length: ${Buffer.byteLength(payload)}`,
  "Connection: close",
  "",
  payload,
].join("\r\n");

const server = net.createServer((socket) => {
  socket.once("data", (buf) => {
    const [head] = buf.toString().split("\r\n\r\n");
    const [requestLine, ...headerLines] = head.split("\r\n");
    const [method, target] = requestLine.split(" ");
    const host = headerLines.find((l) => l.toLowerCase().startsWith("host:"))?.slice(5).trim();
    console.log(`server read: method=${method} target=${target} host=${host}`);
    const found = method === "GET" && target === "/menu/today";
    socket.end(found ? respond("200 OK", JSON.stringify(menu)) : respond("404 Not Found", JSON.stringify({ error: "Not found" })));
  });
});

const sendRaw = (port, text) => new Promise((resolve) => {
  const socket = net.connect(port, "127.0.0.1", () => socket.write(text));
  let out = "";
  socket.on("data", (d) => (out += d));
  socket.on("end", () => resolve(out));
});

const show = (title, text) => {
  console.log(`== ${title} ==`);
  console.log(text.replaceAll("\r\n", "\n").trimEnd());
  console.log("");
};

server.listen(0, "127.0.0.1", async () => {
  const { port } = server.address();
  for (const path of ["/menu/today", "/menu/tomorrow"]) {
    const request = [`GET ${path} HTTP/1.1`, "Host: boards.example", "Accept: application/json", "", ""].join("\r\n");
    show("raw request", request);
    show("raw response", await sendRaw(port, request));
  }
  server.close();

  const payload = JSON.stringify(menu);
  console.log("== the Content-Length bug ==");
  console.log(`characters: ${payload.length}  bytes: ${Buffer.byteLength(payload)}`);
  const kept = Buffer.from(payload).subarray(0, payload.length).toString();
  console.log(`a client that trusts a character count keeps: ${kept}`);
  try {
    JSON.parse(kept);
    console.log("JSON.parse worked");
  } catch {
    console.log("JSON.parse failed");
  }
});
```

Save the file as raw_http.mjs and run `node raw_http.mjs` in a terminal.

```plaintext
== raw request ==
GET /menu/today HTTP/1.1
Host: boards.example
Accept: application/json

server read: method=GET target=/menu/today host=boards.example
== raw response ==
HTTP/1.1 200 OK
Content-Type: application/json; charset=utf-8
Content-Length: 38
Connection: close

{"item":"Fish Thali","price":"₹180"}

== raw request ==
GET /menu/tomorrow HTTP/1.1
Host: boards.example
Accept: application/json

server read: method=GET target=/menu/tomorrow host=boards.example
== raw response ==
HTTP/1.1 404 Not Found
Content-Type: application/json; charset=utf-8
Content-Length: 21
Connection: close

{"error":"Not found"}

== the Content-Length bug ==
characters: 36  bytes: 38
a client that trusts a character count keeps: {"item":"Fish Thali","price":"₹180
JSON.parse failed
```

Here is what each part of the code does.

1. **respond.** Builds a response as text with a status line and headers and a blank line and the body.
2. **The net server.** Reads raw bytes and splits out the request line and the Host header by hand.
3. **sendRaw.** Opens a TCP connection and writes the request text with no HTTP library at all.
4. **The loop.** Asks for today's menu and then for a path that does not exist.
5. **The last block.** Compares characters with bytes and shows what a client keeps when the count is wrong.

Notice that the body has 36 characters but 38 bytes. The correct header says 38. A client that trusted 36 would keep a broken string and fail to parse it.

Try these changes yourself.

1. Remove the Host line from the request and make the server answer 400 when it is missing.
2. Add a Konkani or Hindi word to the menu and count its bytes.
3. Point a browser at the server and print the request text the browser sends.

---

## 9. Common Mistakes

These mistakes come from treating HTTP as magic instead of text.

- Counting Content-Length in characters instead of bytes.
- Leaving out the charset so clients guess the text encoding.
- Keeping user data in server memory between requests and expecting it to survive.
- Reading only the body and ignoring the status code.
- Putting secrets in the query string where logs and browser history can see them.
- Assuming HTTP/2 changes how you design endpoints.

---

## 10. Interview Questions

These questions check the HTTP basics every backend engineer should know.

| Question | Short Answer |
|---|---|
| What are the parts of an HTTP request? | A start line with method and path and version. Then headers and a blank line and an optional body. |
| What are the parts of a URL? | Scheme and host and port and path and query. A fragment can follow but is never sent. |
| What does stateless mean in HTTP? | Each request stands alone. The server keeps no memory of earlier requests by default. |
| Why is the Host header required in HTTP/1.1? | One server and IP address can serve many sites. Host says which one. |
| Does Content-Length count characters or bytes? | Bytes. Characters like ₹ take more than one byte in UTF-8. |
| What runs under HTTP? | TLS for HTTPS and then TCP and IP. HTTP/3 uses QUIC over UDP instead of TCP. |
| What changed in HTTP/2? | Binary frames and many requests at once over one connection. Methods and status codes stayed the same. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- HTTP is a request and response protocol built on plain text messages.
- Every message has a start line and headers and a blank line and an optional body.
- A URL has a scheme and host and port and path and query.
- The method says what to do and the status code says how it went.
- HTTP is stateless so each request carries what it needs.
- Content-Length counts bytes and HTTP runs on TLS and TCP and IP.

The next lesson **Request and Response Lifecycle** follows one request from the moment you tap a button to the moment the answer appears.
