# What Is an API

*API Design › API Fundamentals*

Source: https://algorithmxlr8.io/api-design/what-is-an-api

Open any app on your phone and tap a button. Within a second the screen shows your bank balance or the status of a food order or the weather in your city. The app on your phone does not keep any of that data. It asks another program for it and gets an answer back in a format both sides agreed on. That agreed way of asking and answering is an **API**. The letters stand for Application Programming Interface. Every modern product is built from programs that talk to each other through APIs.

![A mobile app and a website and a partner system all call the API. The API hands the work to server code and the server code reads the database](../images/what-is-an-api/overview.png)

*Many clients use one agreed way in. Only the server touches the database.*

This lesson explains what an API is and what problem it solves. You will follow one request from an app to a server and back and see why an API is a contract and why apps should never reach into a database on their own. A real story from a tile maker in Morbi shows what breaks when there is no API. At the end you will build a tiny working API in Node.js and call it.

---

## 1. Understanding APIs

These words show up in every lesson of this course. Learn them once here and the rest reads easily.

- **API:** A set of rules that lets one program ask another program for data or for an action. It says what you can ask and how to ask and what you get back.
- **Client:** The program that asks. A mobile app or a website or even another server can be a client.
- **Server:** The program that answers. It holds the data and does the real work.
- **Endpoint:** One address on the API that does one job. `GET /api/tiles/301` is an endpoint that returns tile number 301.
- **Request:** The message the client sends. It names the endpoint and carries any input.
- **Response:** The message the server sends back. It carries a status code and usually a body of data.
- **Status code:** A three digit number that tells the result at a glance. 200 means success and 404 means not found.
- **JSON:** A plain text format for data that almost every language can read. Most web APIs send and receive JSON.
- **Contract:** The full agreement about endpoints and inputs and outputs and errors. Both sides build against it.

> 💡 **Think of It Like This**
> 
> Think about getting a passport at a Passport Seva Kendra. You fill a fixed online form with your details. At the centre you take a token and walk up to a counter. You never enter the back room where files are stored and records are checked.
> 
> The officer at the counter checks your papers before anything moves inside. When a document is missing you are sent back with a clear reason. The back office can change its software or shift its files to a new building. The form you fill stays exactly as it was.
> 
> **The form is the request format. The counter is the endpoint. The officer checking papers is validation. The clear reason for rejection is an error response. The back room is the server and its database.**

---

## 2. How One API Call Works

Every API call is a short conversation with one question and one answer. Here is what happens when a tile dealer opens a product page in an ordering app.

![The app builds a request. The request travels over HTTPS and the API checks it. The server reads the database. A JSON response with a status code comes back and the app shows the result](../images/what-is-an-api/lifecycle.png)

*One question goes out and one answer comes back.*

1. The app builds a request with a method and an address. Here that is GET with the address /api/tiles/301.
2. The request travels over the internet to the server. HTTPS keeps it private on the way.
3. The API checks the request. It confirms that the address exists and the input makes sense and the caller is allowed in.
4. The server code does the real work. Here it reads one tile from the database.
5. The API turns the result into JSON and adds a status code.
6. The app reads the response and shows the tile on the screen.

Here is that request and its response written out as plain text.

```plaintext
GET /api/tiles/301 HTTP/1.1
Host: api.example.com
Accept: application/json

HTTP/1.1 200 OK
Content-Type: application/json

{
  "id": 301,
  "name": "Glossy Vitrified 600x600",
  "price": 46,
  "inStock": true
}
```

The top part is the request and the bottom part is the response. The client never learns which database holds the tile or how the table is laid out. It sees only the shape both sides agreed on.

---

## 3. An API Is a Contract

The biggest idea in this whole course is simple. An API is a promise between the team that builds the server and the teams that call it.

The server team promises to accept certain requests and to send back certain responses. Client teams write their code against that promise. While the promise holds each side can change everything else on its own schedule.

![The server team keeps the promise. The contract fixes the endpoint and the input and the output shape. It also fixes the status codes and the access rules and the limits. The website and the app build against it](../images/what-is-an-api/contract.png)

*Six things every API contract pins down.*

Each part of the contract answers one question a client developer will ask.

| Part of the Contract | What It Fixes | Example |
|---|---|---|
| Endpoint | Where to send the request | /api/tiles/301 |
| Method | What kind of action it is | GET to read and POST to place an order |
| Input | What the client must send | A tile id in the path |
| Output | The shape of the response body | id and name and price and inStock |
| Status codes | How success and failure are reported | 200 for found and 404 for not found |
| Access rules | Who is allowed to call it | Only dealers who are logged in |
| Limits | How much one client may ask for | 100 requests a minute per dealer |

> **Golden Rule**
> 
> Change anything behind the API whenever you like. Change the contract only with great care because every client depends on it.

---

## 4. Why Apps Should Not Talk to the Database Directly

Beginners often ask a fair question. If the data sits in a database then why not let the app read the database itself?

- **Direct Database Access**: The app holds the database password and writes its own queries. Every app version is tied to exact table and column names. Anyone who unpacks the app can find the password.
- **Access Through an API**: The app knows only a few endpoints and the JSON that comes back. The database stays hidden behind the server. The server checks each request before it touches any data.

Putting an API in the middle gives the product team six things at once.

| Benefit | What It Means |
|---|---|
| Hiding | Clients do not know how or where the data is stored |
| Security | Passwords and internal tables never leave the server |
| Validation | Bad input is stopped before it reaches the data |
| Reuse | The website and the app and partners all call the same endpoints |
| Freedom to change | The team can rename columns or switch databases without breaking clients |
| Control | The server can log every call and limit how often each client calls |

That list is why almost every product puts an API between its users and its data.

---

## 5. APIs Are Everywhere

The word API is wider than web servers. Any program that offers a fixed way for other code to use it has an API.

- A checkout page that opens your UPI app is calling a payment provider's API.
- A delivery app that shows a live map is calling a maps API.
- A Login with Google button uses the sign in API that Google offers.
- When your Node.js code reads a file it calls the file system API of the operating system.
- When you call `JSON.parse` you use an API that the JavaScript language gives you.

Each one offers a fixed way in and the caller uses only that way. This course focuses on web APIs because backend interviews test them.

---

## 6. A Real Story: The Price List That Broke Overnight

Morbi in Gujarat makes a large share of the ceramic tiles sold in India. Hundreds of factories there sell to dealers all over the country.

A mid sized tile maker in Morbi built an Android app so that dealers could check rates and place orders. Founder Foram Desai wanted it live before the wedding season rush. To save time the first developer let the app connect straight to the company database. The database password sat inside the app. The app read a column called `price` from the tiles table.

A year later developer Nirav Bhatt rebuilt the website. Rates were now quoted per square foot so he renamed the column to `rate_per_sqft`. The website worked perfectly the same evening.

The next morning 2400 dealers opened the app. Every copy still asked the database for a column called price. The database answered with an error and every product page went blank. Orders stopped for two days while the team rushed out a new app version and phoned dealers to install it. Some dealers never did.

![Nirav renames price to rate_per_sqft. The website is fixed the same evening. 2400 app copies still ask for price. The database returns an error and product pages go blank. Orders stop for two days](../images/what-is-an-api/break.png)

*One column rename broke every installed copy of the app.*

A second problem was hiding inside the first. A dealer's nephew had unpacked the app file and found the database password. Anyone with that file could read the prices and discounts of every dealer.

Nirav did not patch the old app again. He put an API between the app and the database.

> 💡 **Step by Step**
> 
> - He wrote a small server with endpoints such as GET /api/tiles/301 and POST /api/orders.
> - Only the server held the database password. The password was removed from the app.
> - The server read the column rate_per_sqft and sent it to clients as a JSON field named price.
> - Every request now needed a dealer login token. The server checked it before reading any data.
> - The team listed every endpoint and field in one shared document. The website and the app both built against it.

Here is the key move. A database column and a JSON field no longer have to match.

![The database column rate_per_sqft goes into the API. The API maps it to the field price. The JSON body says price 46 and both old and new app versions read it](../images/what-is-an-api/mapping.png)

*The API translates internal names into stable public ones.*

Six months later the team moved rates into a separate pricing table. The API kept sending the same JSON and no dealer had to install anything. The bug had never been in the database or in the app. It came from having no contract between them.

---

## 7. Build a Tiny API in Node.js

This demo builds the tile API from the story as a real HTTP server. It then calls its own endpoints the way the dealer app would.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const tilesTable = new Map([
  [301, { id: 301, tile_name: "Glossy Vitrified 600x600", rate_per_sqft: 46, boxes_left: 120 }],
  [302, { id: 302, tile_name: "Matt Wooden Plank", rate_per_sqft: 58, boxes_left: 0 }],
]);

const send = (res, status, body) => {
  res.writeHead(status, { "Content-Type": "application/json" });
  res.end(JSON.stringify(body));
};

const server = http.createServer((req, res) => {
  const match = req.url.match(/^\/api\/tiles\/(\d+)$/);
  if (req.method !== "GET" || !match) return send(res, 404, { error: "Route not found" });
  const row = tilesTable.get(Number(match[1]));
  if (!row) return send(res, 404, { error: "Tile not found" });
  send(res, 200, { id: row.id, name: row.tile_name, price: row.rate_per_sqft, inStock: row.boxes_left > 0 });
});

server.listen(0, async () => {
  const base = `http://localhost:${server.address().port}`;
  for (const path of ["/api/tiles/301", "/api/tiles/302", "/api/tiles/999", "/api/orders"]) {
    const res = await fetch(base + path);
    console.log(`GET ${path}`);
    console.log(`${res.status} ${JSON.stringify(await res.json())}`);
    console.log("");
  }
  server.close();
});
```

Save the file as tile_api.mjs and run `node tile_api.mjs` in a terminal.

```plaintext
GET /api/tiles/301
200 {"id":301,"name":"Glossy Vitrified 600x600","price":46,"inStock":true}

GET /api/tiles/302
200 {"id":302,"name":"Matt Wooden Plank","price":58,"inStock":false}

GET /api/tiles/999
404 {"error":"Tile not found"}

GET /api/orders
404 {"error":"Route not found"}
```

Here is what each part of the code does.

1. **tilesTable.** Stands in for the database table. Its column names are internal and clients never see them.
2. **send.** Writes a status code and a JSON body. Every response leaves in the same shape.
3. **createServer.** This is the API itself. It matches the address and finds the row and maps internal columns to public fields.
4. **The 404 branches.** An unknown tile or an unknown route gets a clear error instead of a crash.
5. **The client loop.** Calls four endpoints with fetch and prints each status and body.

Look at the first result. The table stores rate_per_sqft but the client receives price. That small mapping is the API doing its job.

Try these changes yourself to see the contract at work.

1. Rename rate_per_sqft in the table and in the mapping line only. The output does not change at all.
2. Add an endpoint at /api/tiles that returns only the tiles that are in stock.
3. Let any id reach the handler and send status 400 with a clear message when the id is not a number.

---

## 8. Common Mistakes

These mistakes show up in real projects and in interviews alike.

- Letting a mobile app or a browser connect straight to the database.
- Sending database rows exactly as stored so the column names become part of the contract.
- Renaming or removing a response field without warning the teams that use it.
- Returning status 200 with an error message hidden inside the body.
- Keeping the contract only in one developer's head instead of a shared document.
- Thinking an API must be a web server. A library or an operating system offers one too.

> **Golden Rule**
> 
> Shape every response for the client and not as a copy of the table. The table will change and the response should not.

---

## 9. Interview Questions

These questions check that the basics of this lesson have settled in.

| Question | Short Answer |
|---|---|
| What is an API? | A set of rules that lets one program ask another for data or an action in an agreed format. |
| What are the client and the server? | The client sends the request. The server does the work and sends the response. |
| What is an endpoint? | One address on the API that does one job such as GET /api/tiles/301. |
| Why is an API called a contract? | Both sides build against the same promise about requests and responses and errors. |
| Why should an app not read the database directly? | It leaks the password and ties every app version to table names. It also skips validation and access checks. |
| What does a status code tell the client? | The result at a glance. 200 means success and 404 means not found. |
| Can you change the database behind a live API? | Yes as long as the API keeps sending the same response shape. |
| Is every API a web API? | No. Libraries and operating systems and languages expose APIs too. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- An API is an agreed way for one program to ask another for data or an action.
- The client sends a request to an endpoint and the server answers with a status code and a body.
- Most web APIs speak HTTP and send JSON.
- An API is a contract. Clients depend on its shape and not on what sits behind it.
- Apps should never talk to the database directly.
- A good API hides storage and checks every request and can change inside without breaking clients.

The next lesson **Types of APIs** sorts APIs by who is allowed to use them and how they talk.
