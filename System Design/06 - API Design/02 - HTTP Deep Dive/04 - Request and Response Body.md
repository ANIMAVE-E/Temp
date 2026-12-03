# Request and Response Body

*API Design › HTTP Deep Dive*

Source: https://algorithmxlr8.io/api-design/request-and-response-body

Headers describe a message and the **body** is the message itself. It holds the order a customer places and the list an app shows. Most bytes on the wire are body bytes and so are many costly bugs. A body can arrive cut short or grow too big for the server. It can even carry a price that JavaScript quietly rounds.

![Six questions about a body. POST and PUT and PATCH carry one. It ends at Content-Length or a zero chunk and holds a JSON object with steady fields. Its size is capped. Replies with 204 or 304 or to HEAD have none and huge ones are streamed](../images/request-and-response-body/overview.png)

*Six questions every API designer answers about the body.*

This lesson covers which methods carry a body and how a reader finds its end. It then covers JSON shape and safe money and size limits and 204 and streaming. A story from Ambur shows a packing list that outgrew a hidden limit before you run a server that does all of it.

---

## 1. Understanding the Words

These terms come up whenever you design or debug a body.

- **Body:** The bytes after the blank line that ends the headers.
- **Chunked transfer:** Sending a body in pieces when its total size is not known yet.
- **413 Content Too Large:** The status for a body bigger than the server accepts.
- **Streaming:** Handling a body piece by piece instead of holding all of it in memory.
- **NDJSON:** Newline delimited JSON with one complete object on each line.

> 💡 **Think of It Like This**
> 
> Think about a house going up in your lane. A truck of bricks comes with a challan that says 4,000 bricks. The supervisor counts them down and knows exactly when the load is complete.
> 
> Sand for the slab comes by tractor because nobody knows the total yet. Each trip slip notes its own load and the last driver says this is the final trip. The masons start mixing as soon as the first load lands.
> 
> The watchman turns back any truck too long for the narrow gate before it unloads. Sometimes the plasterer only phones to say the walls are done.
> 
> **The material is the body and the challan is the headers. The brick count is Content-Length and the tractor trips are chunked transfer. Mixing the first load early is streaming. The watchman is the size limit that answers 413. The phone call with nothing to deliver is a 204.**

---

## 2. Which Methods Carry a Body

Almost any message may carry a body. Whether it means anything depends on the method.

| Method | Request Body | Response Body |
|---|---|---|
| GET | Never | The resource |
| HEAD | Never | None. Headers only |
| POST | Data to create or act on | Usually the result |
| PUT and PATCH | The full item or the changed fields | The item or nothing |
| DELETE | Avoid it | Often none with 204 |

GET and DELETE bodies are a bad idea even though no rule bans them outright.

- RFC 9110 gives them no defined meaning and lets servers reject them.
- The fetch API throws a TypeError for a GET or HEAD with a body.
- Caches key a GET by URL only so two searches with different bodies share one cached answer.
- Some proxies drop the body or close the connection.

Put filters in the query string. A search too complex for a URL can use `POST /cartons/search` instead. Every body should also carry a Content-Type header and the next lesson covers those.

---

## 3. Where a Body Ends

TCP is one long stream of bytes. On a reused connection the reader must know exactly when one body stops.

![Content-Length suits a size known up front and the reader stops after that many bytes. Chunked transfer suits an unknown size. Each chunk carries its size in hex and an empty last chunk closes the body](../images/request-and-response-body/ends.png)

*HTTP/1.1 offers two ways to mark the end.*

Here is a chunked reply with two cartons.

```plaintext
HTTP/1.1 200 OK
Content-Type: application/x-ndjson
Transfer-Encoding: chunked

35
{"carton":"C1","style":"Oxford","size":6,"pairs":12}

34
{"carton":"C2","style":"Derby","size":7,"pairs":12}

0
```

- Content-Length counts bytes and not characters.
- A chunk size is hexadecimal so 35 means 53 bytes.
- The final chunk of size 0 says the body is complete.
- Node.js picks chunked by itself when you call `res.write` and give no length.
- HTTP/2 and HTTP/3 drop chunked encoding and flag the last DATA frame instead.

If a proxy and a server disagree on the end the leftover bytes become the next request. Attackers use that gap to hide a request from the proxy. This is called request smuggling.

> **Golden Rule**
> 
> Send Content-Length or Transfer-Encoding and never both. Reject any request that carries both.

---

## 4. Shaping a JSON Body

Most API bodies are JSON. Module 4 covers request and response objects in depth so here are only the basics.

- Put an object at the top level and never a bare array. An object can gain a total or a cursor later without breaking clients.
- Pick one naming style such as camelCase. Mixing `cartonId` and `carton_id` makes clients guess.
- Keep one type per field and send an empty list as `[]` rather than `null`.

```json
{
  "shipment": "S41",
  "cartons": [
    { "carton": "C1", "style": "Oxford", "size": 6, "pairs": 12 }
  ],
  "nextCursor": null
}
```

The trickiest question is a field set to `null` versus a field that is absent. In a PATCH they mean different things.

![A PATCH body arrives. An absent field keeps what is stored. A field present with null clears it. A field with a value replaces it](../images/request-and-response-body/null-missing.png)

*Absent means leave it alone and null means clear it.*

JSON Merge Patch in RFC 7396 defines exactly these rules. A field that must never be empty such as a GST number should answer 422 to `null`. In responses pick one habit and keep it. Sending every field with `null` for no value gives clients the steadiest shape.

---

## 5. Numbers and Money in JSON

JSON writes numbers as decimal text. JavaScript parses each one into a 64 bit float that keeps whole numbers exact only up to `Number.MAX_SAFE_INTEGER` and cannot hold most decimal fractions.

```plaintext
JSON.parse('{"id":9007199254740993}').id   gives  9007199254740992
412.35 * 3                                 gives  1237.0500000000002
```

| Kind of Number | Send It As | Example |
|---|---|---|
| 64 bit ids | A string | "id":"9007199254740993" |
| Money | Integer paise plus a currency | "amount":123705 |
| Money needing decimals | A decimal string plus a currency | "amount":"1237.05" |

Razorpay and Stripe both take amounts in the smallest currency unit so ₹1,237.05 travels as 123705. Twitter added `id_str` next to every numeric id in 2010 after JavaScript clients rounded tweet ids.

> **Golden Rule**
> 
> Never send money as a floating point number. Send integer paise or a decimal string and name the currency.

---

## 6. Size Limits and 413

Reading a body costs memory and parsed JSON takes several times the space of its text. A few big bodies at once can crash a server. So every layer on the path sets a cap.

| Layer | Default Limit |
|---|---|
| Node.js http module | None. Your code decides |
| Express JSON parser | 100 KB |
| Nginx | 1 MB |
| AWS API Gateway | 10 MB |

The smallest limit on the path wins. Check size as early as you can.

1. Answer 413 at once when Content-Length is over the limit.
2. Count the bytes of a chunked body as they arrive and stop at the limit.
3. Return the 413 as JSON that states the limit.
4. Set limits per route because a login and a photo upload need very different caps.

```plaintext
HTTP/1.1 413 Content Too Large
Content-Type: application/json
Content-Length: 46
Connection: close

{"error":"Body too large","limitBytes":102400}
```

A client can send `Expect: 100-continue` and wait for the go ahead before uploading megabytes. RFC 9110 renamed 413 from Payload Too Large to Content Too Large but Node.js still prints the old name.

---

## 7. Empty Bodies and 204

Some replies have nothing to say beyond the status.

- **204 No Content** must not carry a body or a Content-Length.
- **304 Not Modified** and replies to **HEAD** never carry one either.

The usual client bug is calling `res.json()` on every reply. A 204 has nothing to parse so it throws a SyntaxError. Check the status first.

```js
const readJson = async (res) => {
  if (res.status === 204) return null;
  const text = await res.text();
  return text ? JSON.parse(text) : null;
};
```

Use 204 for a DELETE or an action with nothing to report. After PUT or PATCH many APIs return 200 with the updated item so the client skips a GET.

---

## 8. Streaming Large Bodies

A month of orders or a full catalogue export is too big to hold in memory at once. Streaming handles it piece by piece.

![A database cursor reads 500 rows and the server writes them as JSON lines. The chunk travels to the client and the loop repeats until a zero size chunk ends the body](../images/request-and-response-body/stream.png)

*Only one batch sits in memory at any moment.*

NDJSON suits this because every line parses alone. A normal JSON array is useless until its closing bracket arrives.

```js
import { once } from "node:events";

const exportCartons = async (req, res) => {
  res.writeHead(200, { "Content-Type": "application/x-ndjson" });
  for await (const batch of db.cartons.inBatches(500)) {
    const lines = batch.map((c) => JSON.stringify(c)).join("\n") + "\n";
    if (!res.write(lines)) await once(res, "drain");
  }
  res.end();
};
```

When the client reads slowly `res.write` returns false and the loop waits for drain. That is backpressure. Uploads work the same way in reverse with `for await` over the request. Lists a person scrolls through suit pagination better and Module 6 covers it.

---

## 9. A Real Story: The Packing List That Missed the Ship

Ambur in Tirupattur district of Tamil Nadu is one of the biggest leather footwear hubs in India. Its shoe units fill containers for Europe every week.

A startup there ran a portal between small shoe units and the export houses that ship their goods. Each unit's billing software posted a packing list as one JSON body with a barcode for every pair in every carton. Founder Rizwan Basha promised export houses they would see each carton the moment it was packed. Developer Kalaivani Tamilselvan built the API on Express with the default JSON parser.

A typical shipment of 40 cartons made a body of about 50 KB. In November one unit packed its first full 40 foot container. Its 820 cartons made a 980 KB body against the Express default of 100 KB. The server answered 413 with an HTML page. Billing software expecting JSON logged a parse error that nobody read. The container missed its vessel cut off at Chennai port by six hours.

![An 820 carton list crossed the Express limit and got 413 as HTML. The client logged it quietly and the container missed the cut off](../images/request-and-response-body/bug.png)

*One default limit and one quiet log line cost a sailing.*

Kalaivani raised the limit to 50 MB for the whole app that night. Two weeks later a buggy client posted its whole season of 28,000 cartons as one 34 MB body every ten minutes. Three arrived together and the parsed objects pushed the 512 MB server out of memory. Every other unit failed with it.

> 💡 **Step by Step**
> 
> - Normal routes went back to 100 KB and the 413 became JSON with the limit.
> - The packing list route took NDJSON with one carton per line.
> - The server streamed that body and saved cartons in batches of 500.
> - It counted bytes while reading and stopped at 20 MB even for chunked bodies.
> - The billing software alerted on any 4xx and showed the limit to the unit.

![Before the fix the 820 carton list got 413 and a 34 MB mistake crashed the server. After it lists stream in batches and oversized bodies stop at 20 MB with a JSON 413](../images/request-and-response-body/before-after.png)

*Small caps for normal calls and a stream for the big route.*

The next winter lists of up to 1,100 cartons went through without a failure. Rizwan now asks one question about every new endpoint. How big can this body get?

---

## 10. Send and Read Bodies in Node.js

This demo runs a small packing list API for the shoe units. Its 2,048 byte limit stands in for a real 100 KB so the output stays short.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";
import net from "node:net";
import { setImmediate as tick } from "node:timers/promises";

const JSON_LIMIT = 2048;
const BATCH = 4;
const units = { U7: { name: "Star Footwear", gstin: "33ABCDE1234F1Z5", phone: "9840012345", note: "Ship via Chennai" } };
const cartons = Array.from({ length: 6 }, (_, i) => ({ carton: `C${i + 1}`, style: i % 2 ? "Derby" : "Oxford", size: 6 + i, pairs: 12 }));

const send = (res, status, body) => {
  res.sendDate = false;
  if (body === undefined) return res.writeHead(status).end();
  const text = JSON.stringify(body);
  res.writeHead(status, { "Content-Type": "application/json", "Content-Length": Buffer.byteLength(text) }).end(text);
};

const readLimited = async (req, limit) => {
  if (Number(req.headers["content-length"]) > limit) return { tooBig: "Content-Length header" };
  let size = 0;
  const parts = [];
  for await (const chunk of req) {
    size += chunk.length;
    if (size <= limit) parts.push(chunk);
  }
  return size > limit ? { tooBig: "counted while reading" } : { text: Buffer.concat(parts).toString() };
};

const server = http.createServer(async (req, res) => {
  const route = `${req.method} ${req.url}`;
  if (route === "POST /packing-lists") {
    const body = await readLimited(req, JSON_LIMIT);
    if (body.tooBig) return send(res, 413, { error: "Body too large", limitBytes: JSON_LIMIT, checkedBy: body.tooBig });
    const data = JSON.parse(body.text);
    if (typeof data !== "object" || data === null || Array.isArray(data)) return send(res, 400, { error: "Body must be a JSON object" });
    return send(res, 201, { shipment: data.shipment, cartons: data.cartons.length });
  }
  if (route === "PATCH /units/U7") {
    const changes = JSON.parse((await readLimited(req, JSON_LIMIT)).text);
    if (changes.gstin === null) return send(res, 422, { error: "gstin cannot be cleared" });
    Object.assign(units.U7, changes);
    return send(res, 200, units.U7);
  }
  if (route === "GET /cartons/C1") return send(res, 200, cartons[0]);
  if (route === "GET /cartons/export") {
    res.sendDate = false;
    res.writeHead(200, { "Content-Type": "application/x-ndjson" });
    for (let i = 0; i < cartons.length; i += 2) {
      await tick();
      res.write(cartons.slice(i, i + 2).map((c) => `${JSON.stringify(c)}\n`).join(""));
    }
    return res.end();
  }
  if (route === "DELETE /cartons/C1") {
    cartons.shift();
    return send(res, 204);
  }
  if (route === "POST /cartons/import") {
    req.setEncoding("utf8");
    let rest = "";
    let batch = [];
    const batches = [];
    const save = () => {
      if (batch.length) batches.push(batch.length);
      batch = [];
    };
    for await (const piece of req) {
      const lines = (rest + piece).split("\n");
      rest = lines.pop();
      for (const line of lines.filter(Boolean)) {
        batch.push(JSON.parse(line));
        if (batch.length === BATCH) save();
      }
    }
    if (rest) batch.push(JSON.parse(rest));
    save();
    return send(res, 201, { saved: batches.reduce((a, b) => a + b, 0), batches, mostHeldAtOnce: Math.max(...batches) });
  }
  send(res, 404, { error: "Not found" });
});

await new Promise((r) => server.listen(0, "127.0.0.1", r));
const { port } = server.address();
const base = `http://127.0.0.1:${port}`;
const row = (left, right) => console.log(`  ${left.padEnd(30)}${right}`);
const asStream = (text, size) => new ReadableStream({
  start(controller) {
    for (let i = 0; i < text.length; i += size) controller.enqueue(new TextEncoder().encode(text.slice(i, i + size)));
    controller.close();
  },
});
const raw = (path) => new Promise((resolve) => {
  const socket = net.connect(port, "127.0.0.1", () => socket.write(`GET ${path} HTTP/1.1\r\nHost: api.example.in\r\nConnection: close\r\n\r\n`));
  const parts = [];
  socket.on("data", (d) => parts.push(d));
  socket.on("end", () => resolve(Buffer.concat(parts).toString().replaceAll("\r", "").trimEnd()));
});

console.log("A body on GET");
try {
  await fetch(`${base}/cartons/C1`, { method: "GET", body: "{}" });
} catch (err) {
  row("fetch GET with a body", `${err.name} and nothing was sent`);
}

console.log("\nWhere the body ends: Content-Length");
console.log((await raw("/cartons/C1")).replace(/^/gm, "  | "));

console.log("\nWhere the body ends: chunked");
console.log((await raw("/cartons/export")).replace(/^/gm, "  | "));

console.log("\nNull versus missing in PATCH");
const patch = async (body) => {
  const res = await fetch(`${base}/units/U7`, { method: "PATCH", headers: { "Content-Type": "application/json" }, body });
  row(body, `${res.status} ${await res.text()}`);
};
await patch('{"phone":"9840099999"}');
await patch('{"note":null}');
await patch('{"gstin":null}');

console.log("\nNumbers and money");
const wire = '{"id":9007199254740993,"idText":"9007199254740993"}';
const parsed = JSON.parse(wire);
row("id sent as a number", `${parsed.id} after JSON.parse`);
row("id sent as a string", parsed.idText);
const floatTotal = 412.35 * 3;
row("3 pairs at 412.35 as floats", `${floatTotal} equals 1237.05: ${floatTotal === 1237.05}`);
const paise = 41235 * 3;
row("3 pairs at 41235 paise", `${paise} paise is ₹${(paise / 100).toFixed(2)}`);

console.log("\nSize limit of 2048 bytes");
const big = JSON.stringify({ shipment: "S9", cartons: Array.from({ length: 100 }, (_, i) => ({ carton: `C${i + 1}`, pairs: 12 })) });
let res = await fetch(`${base}/packing-lists`, { method: "POST", headers: { "Content-Type": "application/json" }, body: big });
row(`${Buffer.byteLength(big)} bytes with a length`, `${res.status} ${await res.text()}`);
res = await fetch(`${base}/packing-lists`, { method: "POST", headers: { "Content-Type": "application/json" }, body: asStream(big, 500), duplex: "half" });
row(`${Buffer.byteLength(big)} bytes in chunks`, `${res.status} ${await res.text()}`);
res = await fetch(`${base}/packing-lists`, { method: "POST", headers: { "Content-Type": "application/json" }, body: '[{"carton":"C1"}]' });
row("a bare array", `${res.status} ${await res.text()}`);
res = await fetch(`${base}/packing-lists`, { method: "POST", headers: { "Content-Type": "application/json" }, body: '{"shipment":"S4","cartons":[{"carton":"C1"},{"carton":"C2"}]}' });
row("a small object", `${res.status} ${await res.text()}`);

console.log("\nAn empty body with 204");
res = await fetch(`${base}/cartons/C1`, { method: "DELETE" });
row("DELETE /cartons/C1", `${res.status} Content-Length ${res.headers.get("content-length")} body ${(await res.clone().text()).length} bytes`);
try {
  await res.clone().json();
} catch (err) {
  row("res.json() on a 204", err.name);
}
const readJson = async (r) => (r.status === 204 ? null : r.json());
row("a reader that checks 204", String(await readJson(res)));

console.log("\nStreaming an upload of 10 cartons");
const ndjson = Array.from({ length: 10 }, (_, i) => JSON.stringify({ carton: `D${i + 1}`, pairs: 12 })).join("\n");
res = await fetch(`${base}/cartons/import`, { method: "POST", headers: { "Content-Type": "application/x-ndjson" }, body: asStream(ndjson, 45), duplex: "half" });
row(`${Buffer.byteLength(ndjson)} bytes in 45 byte pieces`, `${res.status} ${await res.text()}`);

server.close();
```

Save the file as body.mjs and run `node body.mjs` in a terminal.

```plaintext
A body on GET
  fetch GET with a body         TypeError and nothing was sent

Where the body ends: Content-Length
  | HTTP/1.1 200 OK
  | Content-Type: application/json
  | Content-Length: 52
  | Connection: close
  | 
  | {"carton":"C1","style":"Oxford","size":6,"pairs":12}

Where the body ends: chunked
  | HTTP/1.1 200 OK
  | Content-Type: application/x-ndjson
  | Connection: close
  | Transfer-Encoding: chunked
  | 
  | 69
  | {"carton":"C1","style":"Oxford","size":6,"pairs":12}
  | {"carton":"C2","style":"Derby","size":7,"pairs":12}
  | 
  | 69
  | {"carton":"C3","style":"Oxford","size":8,"pairs":12}
  | {"carton":"C4","style":"Derby","size":9,"pairs":12}
  | 
  | 6b
  | {"carton":"C5","style":"Oxford","size":10,"pairs":12}
  | {"carton":"C6","style":"Derby","size":11,"pairs":12}
  | 
  | 0

Null versus missing in PATCH
  {"phone":"9840099999"}        200 {"name":"Star Footwear","gstin":"33ABCDE1234F1Z5","phone":"9840099999","note":"Ship via Chennai"}
  {"note":null}                 200 {"name":"Star Footwear","gstin":"33ABCDE1234F1Z5","phone":"9840099999","note":null}
  {"gstin":null}                422 {"error":"gstin cannot be cleared"}

Numbers and money
  id sent as a number           9007199254740992 after JSON.parse
  id sent as a string           9007199254740993
  3 pairs at 412.35 as floats   1237.0500000000002 equals 1237.05: false
  3 pairs at 41235 paise        123705 paise is ₹1237.05

Size limit of 2048 bytes
  2821 bytes with a length      413 {"error":"Body too large","limitBytes":2048,"checkedBy":"Content-Length header"}
  2821 bytes in chunks          413 {"error":"Body too large","limitBytes":2048,"checkedBy":"counted while reading"}
  a bare array                  400 {"error":"Body must be a JSON object"}
  a small object                201 {"shipment":"S4","cartons":2}

An empty body with 204
  DELETE /cartons/C1            204 Content-Length null body 0 bytes
  res.json() on a 204           SyntaxError
  a reader that checks 204      null

Streaming an upload of 10 cartons
  270 bytes in 45 byte pieces   201 {"saved":10,"batches":[4,4,2],"mostHeldAtOnce":4}
```

Here is what each part of the code does.

1. **send.** Writes JSON with a byte based Content-Length or only a status for 204.
2. **readLimited.** Rejects on Content-Length first and otherwise counts bytes as they arrive.
3. **The export route.** Writes one batch at a time with no length so Node.js picks chunked.
4. **The PATCH route.** Merges only the fields present and refuses a null GST number.
5. **The import route.** Rejoins NDJSON lines cut across pieces and saves four cartons at a time.
6. **raw.** Uses a plain socket so you see the bytes that end each body.

Fetch refused the GET body outright. In the chunked block 69 means 105 bytes and the lone 0 closes the body. The id came back one smaller and only the paise total matched. A plain `res.json()` threw on the empty 204. Lines were split across 45 byte pieces yet all ten cartons were saved with at most four held at once.

Try these changes yourself.

1. Set JSON_LIMIT to 4096 and watch both large uploads succeed.
2. Send an empty string as the note and decide if it should clear the field too.
3. Write all six cartons in one call and compare the chunk sizes.

---

## 11. Common Mistakes

These mistakes show up in code reviews again and again.

- Sending a body with GET or DELETE.
- Returning a bare array at the top level.
- Treating a missing field and a null field alike in a PATCH.
- Sending money or 64 bit ids as JSON numbers.
- Raising the body limit for the whole app when one route needs more.
- Calling `res.json()` on a 204 or an HTML error page.
- Building a huge response in memory instead of streaming it.

---

## 12. Interview Questions

These questions check whether you understand bodies beyond the happy path.

| Question | Short Answer |
|---|---|
| Can a GET request have a body? | It has no defined meaning and fetch refuses it. Use query strings or POST. |
| How does a reader find the end of a body? | Content-Length in bytes or chunked pieces that finish with a chunk of size 0. |
| Why never send Content-Length and Transfer-Encoding together? | Two machines may disagree on the end and that enables request smuggling. |
| How do null and a missing field differ in a PATCH? | Null clears the value. A missing field keeps it. |
| How should an API send money? | Integer paise or a decimal string plus a currency code. |
| What does 413 mean? | The body is too large for Nginx or the gateway or the app. |
| When would you stream a body? | For big exports and uploads that would use too much memory if buffered. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- POST and PUT and PATCH carry bodies while GET and DELETE should not.
- A body ends after Content-Length bytes or at an empty final chunk.
- Use a top level object with one naming style and one type per field.
- In a PATCH an absent field keeps its value and null clears it.
- Send money as paise or decimal strings and big ids as strings.
- Cap bodies per route and reply 413 as JSON.
- A 204 has no body and streaming keeps memory flat.

The next lesson **Content Types** looks at the header that says how to decode every one of these bodies.
