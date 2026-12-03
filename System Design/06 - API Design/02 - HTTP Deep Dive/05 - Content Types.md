# Content Types

*API Design › HTTP Deep Dive*

Source: https://algorithmxlr8.io/api-design/content-types

Every body on the wire is just bytes. The same bytes could be JSON or a CSV file or a photo of a fabric swatch. The **Content-Type** header tells the reader which one it is and how to decode it. When it is wrong a server reads an order as empty. Excel turns Marathi names into junk. A browser may even run an uploaded file as a web page.

![Requests carry Content-Type and Accept and may get 415. Responses carry Content-Type and Vary or a 406. Uploads are judged by their bytes and nosniff stops guessing](../images/content-types/overview.png)

*Two headers name the format in each direction and two status codes say when they fail.*

This lesson covers how a media type is written and the types APIs use most. It covers charset and uploads and negotiation with 406 and 415 and then vendor types and safe uploads. A story from Ichalkaranji shows one missing header that emptied 212 orders before you run the demo.

---

## 1. Understanding the Words

These terms come up whenever two programs agree on a format.

- **Media type:** A name like `application/json` for one kind of data. Its older name is MIME type.
- **Content-Type:** The header that names the media type of the body in this message.
- **Accept:** The request header listing the media types a client can read in the reply.
- **Content negotiation:** The server choosing one format from the list a client sent.
- **Magic bytes:** The first few bytes of a file that reveal its real format.
- **Content sniffing:** A browser guessing a type from the bytes instead of trusting the header.

> 💡 **Think of It Like This**
> 
> Think about booking a box at a railway parcel office. Its label says what is inside such as mangoes or books. The label is written in a script the staff can read. A board at the counter says no liquids and the clerk turns those boxes away.
> 
> At pickup you ask for the receipt in Marathi or English. The office has only Hindi slips and says it cannot help. A careful clerk still scans a box marked books instead of believing the label. Porters handle every box as labelled and never guess from its shape.
> 
> **The label is Content-Type and its script is the charset. The no liquids board is a 415. Asking for Marathi or English is Accept and having neither is a 406. The scanner is the magic byte check on uploads. Porters who never guess are what nosniff asks of a browser.**

---

## 2. Reading a Media Type

A media type is a type and a subtype joined by a slash. Parameters can follow after semicolons.

![The vendor type for job work orders split into its type and tree and subtype and suffix and charset parameter](../images/content-types/anatomy.png)

*Five parts and only the first two are always present.*

| Part | Example | What It Tells You |
|---|---|---|
| Type | application | The broad family such as text or image |
| Tree | vnd.jobwork | Who named it. The vnd tree belongs to vendors |
| Subtype | order.v2 | The exact format inside that family |
| Suffix | +json | The syntax underneath for generic tools |
| Parameter | charset=utf-8 | Extra detail such as the encoding or a boundary |

- Type and subtype ignore capitals but are usually written in lowercase.
- Route on the part before the first semicolon. `application/json; charset=utf-8` is still JSON.
- The type describes the bytes and not the file name. A name ending in .pdf proves nothing.

---

## 3. The Types Your API Will Meet

A handful of types cover nearly every API you will build.

| Media Type | Used For | Watch Out |
|---|---|---|
| application/json | Most request and response bodies | Always UTF-8 |
| application/x-www-form-urlencoded | HTML forms and OAuth token calls | Every value is a string |
| multipart/form-data | File uploads with extra fields | Needs a boundary |
| text/plain | Simple text such as a health check | Send a charset |
| text/csv | Exports opened in Excel | Send a charset and often a BOM |
| application/octet-stream | Binary data of no known kind | Browsers save it to disk |
| application/pdf | Invoices and reports | Name it with Content-Disposition |
| application/problem+json | Error bodies from RFC 9457 | Fixed fields like title and status |
| application/x-ndjson | One JSON object per line | Widely used but not registered |

OAuth 2.0 token endpoints expect the form type and the Elasticsearch bulk API asks for NDJSON. For downloads a second header guides the browser.

```plaintext
HTTP/1.1 200 OK
Content-Type: application/pdf
Content-Disposition: attachment; filename="invoice-O17.pdf"
X-Content-Type-Options: nosniff
```

The value attachment saves the file and inline opens it in a tab.

---

## 4. Forms and File Uploads

Form data travels in two shapes. Pick one by asking whether a file is involved.

- **Form urlencoded**: Key and value pairs joined by an ampersand with symbols percent encoded. Small and simple but no good for raw files.
- **Multipart form data**: Parts split by a boundary string. Each part has its own headers and can hold a whole file as raw bytes.

Here is a multipart upload of one swatch photo with a note.

```plaintext
POST /swatches HTTP/1.1
Content-Type: multipart/form-data; boundary=----b7Kq2

------b7Kq2
Content-Disposition: form-data; name="note"

Blue checks for school shirts
------b7Kq2
Content-Disposition: form-data; name="swatch"; filename="swatch.png"
Content-Type: image/png

<raw PNG bytes>
------b7Kq2--
```

- The Content-Type inside a part is only what the client claims. Section 8 explains why that matters.
- With fetch pass a FormData object and never write Content-Type by hand. Fetch adds the boundary and a hand written header loses it.
- Uploads still need a size cap per route as the previous lesson showed.

---

## 5. Charset and Text

Text is bytes plus a rule for turning them into letters. That rule is the charset.

UTF-8 can write Devanagari and Tamil and the ₹ sign. Older encodings such as Windows 1252 cover only Western European letters. Read UTF-8 with the wrong charset and the text breaks.

```plaintext
sent as UTF-8     ₹42.00 रामदास
read as cp1252    â‚¹42.00 à¤°à¤¾à¤®à¤¦à¤¾à¤¸
```

| Body Type | Charset Rule |
|---|---|
| JSON | Always UTF-8 by RFC 8259. A charset parameter changes nothing |
| text/plain and text/csv | Add charset=utf-8 because old defaults were ASCII or Latin 1 |
| Form and multipart | Text values are UTF-8 and files stay raw bytes |

Excel on Windows reads a CSV in the local code page unless it starts with the bytes EF BB BF. That marker is the UTF-8 byte order mark or BOM. Add it to CSV exports and keep it out of JSON.

> **Golden Rule**
> 
> Send UTF-8 everywhere and say so in the Content-Type of every text response.

---

## 6. Content Negotiation

One resource can be sent in more than one format. The client says what it can read and the server picks.

```plaintext
GET /orders/O17 HTTP/1.1
Accept: text/csv;q=0.5, application/json

HTTP/1.1 200 OK
Content-Type: application/json
Vary: Accept
```

- Each entry can carry a q value from 0 to 1. A missing q means 1 so JSON wins here.
- `*/*` means anything and fetch sends it when you set nothing. A q of 0 means never.
- Vary: Accept tells caches to keep a separate copy for each format.

![A request whose Content-Type the route cannot read gets 415. One whose Accept matches nothing on offer gets 406. Otherwise the server answers 200 with that type and Vary Accept](../images/content-types/negotiate.png)

*The body type is checked first and the reply format second.*

| Status | Means | Caused By |
|---|---|---|
| 415 Unsupported Media Type | The server cannot read the request body | Content-Type or the bytes themselves |
| 406 Not Acceptable | No format the client accepts is available | The Accept header |

RFC 9110 lets a server ignore Accept and send its default instead of 406. Many public APIs fall back to JSON and either choice is fine once documented. List the supported types in the error body.

---

## 7. Vendor Types and Suffixes

Sometimes plain JSON is not specific enough. A vendor type names your exact format.

GitHub asks clients for `Accept: application/vnd.github+json` and older clients sent `vnd.github.v3+json`. Module 5 compares versions in media types with versions in the URL.

- Start private types with vnd and your company name. RFC 6838 discourages the old `x-` prefix.
- End with +json so JSON tools still know the syntax.
- Tell your parser. Express reads only `application/json` until you pass `application/*+json` too.

Errors use a suffix type as well. RFC 9457 defines `application/problem+json` and Module 4 covers error bodies in depth.

```json
{
  "type": "https://api.example.in/problems/unsupported-type",
  "title": "Unsupported Media Type",
  "status": 415,
  "detail": "Send application/json or a form body",
  "instance": "/orders"
}
```

---

## 8. Never Trust the Declared Type

Content types are also a security boundary. Two rules matter most.

Browsers sometimes guess a type when the header is missing or vague. A file you meant as plain text can then run as a page on your domain. Sending `X-Content-Type-Options: nosniff` on every response makes the browser obey the declared type. It also blocks scripts and stylesheets sent with the wrong type.

The second rule is about uploads. The type inside a multipart part comes from the client. A browser guesses it from the file name and an attacker writes anything.

![An upload claiming image/jpeg is judged by its first bytes. Anything not PNG or JPEG or PDF gets 415. A match is stored under a random key and served with nosniff from a files domain](../images/content-types/upload.png)

*The bytes decide what a file is and the label decides nothing.*

1. Ignore the declared type and the file name.
2. Match the first bytes against an allow list. PNG starts with 89 50 4E 47 and PDF with %PDF.
3. Store the detected type under a random key.
4. Treat SVG and HTML as active content because both can carry script.
5. Serve uploads from a separate domain with nosniff. GitHub serves user files from githubusercontent.com.

> **Golden Rule**
> 
> The type on an upload is a claim and not a fact. Check the bytes and store what you found.

---

## 9. A Real Story: The Orders That Arrived Empty

Ichalkaranji in Kolhapur district is often called the Manchester of Maharashtra. Its powerlooms weave grey cloth day and night.

A startup there ran a job work platform. Fabric traders posted orders and loom owners picked them up in an app. Founder Amol Kumbhojkar wanted big traders to post straight from their own software. Developer Rasika Magdum built the API on Express with its JSON parser.

In March the largest trader switched on a plugin for his ERP. It called fetch with a JSON string body and no headers. Fetch labels a string body `text/plain;charset=UTF-8` so the JSON parser skipped it. The handler got an empty object and saved an order with no quality and no metres. It still answered 201.

Over three days the plugin posted 212 orders for about 3.1 lakh metres. Loom owners saw blank cards and ignored them. On the fourth day the trader called asking for his cloth. He had lost his slot at a processing house and paid a ₹1.2 lakh penalty.

![A JSON string labelled text/plain was skipped by the parser and saved as empty orders with 201 until 212 blank orders piled up](../images/content-types/bug.png)

*One missing header and every order looked accepted.*

That week his accountant also opened the statement CSV in Excel. Every Marathi loom owner name showed up as junk like `à¤°à¤¾à¤®à¤¦à¤¾à¤¸`.

> 💡 **Step by Step**
> 
> - Every write route checked Content-Type first and answered 415 as problem JSON.
> - The parser took `application/json` and the vendor order type ending in +json.
> - A missing quality or metres value now got 422 with the field name.
> - The statement CSV got `text/csv; charset=utf-8` and a BOM.
> - Partner guide samples set Content-Type and a contract test expected 415 for text/plain.

![Before the fix mislabelled bodies became blank orders and Excel showed junk names. After it the API answers 415 or 422 and the CSV reads correctly](../images/content-types/before-after.png)

*Same plugin and same traders with honest type checks.*

The plugin got 415 on its next call and the trader's vendor fixed it within an hour. Amol now asks one question in every partner review. What does your client put in Content-Type?

---

## 10. Negotiate and Check Types in Node.js

This demo runs a small order API for the platform. It parses bodies by type and negotiates the reply and checks uploads by their bytes.

The code needs Node.js 20 or newer because it parses uploads with the built in formData reader. It uses no packages.

```js
import http from "node:http";

const VENDOR = "application/vnd.jobwork.order.v2+json";
const order = { id: "O17", quality: "Cotton cambric 60s", metres: 4000, ratePaise: 4200, weaver: "रामदास" };
const OFFERS = ["application/json", VENDOR, "text/csv"];
const WRITE_TYPES = ["application/json", VENDOR, "application/x-www-form-urlencoded"];
const SIGNATURES = [
  ["image/png", "png", [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]],
  ["image/jpeg", "jpg", [0xff, 0xd8, 0xff]],
  ["application/pdf", "pdf", [0x25, 0x50, 0x44, 0x46, 0x2d]],
];
let fileCount = 0;

const mediaType = (header = "") => header.split(";")[0].trim().toLowerCase();

const parseAccept = (header) => header.split(",").map((part) => {
  const [type, ...params] = part.split(";").map((x) => x.trim());
  const q = params.find((x) => x.startsWith("q="));
  return { type: type.toLowerCase(), q: q ? Number(q.slice(2)) : 1 };
}).filter((x) => x.q > 0).sort((a, b) => b.q - a.q);

const negotiate = (header = "*/*") => {
  for (const { type } of parseAccept(header)) {
    if (type === "*/*") return OFFERS[0];
    const hit = OFFERS.find((offer) => offer === type || (type.endsWith("/*") && offer.startsWith(type.slice(0, -1))));
    if (hit) return hit;
  }
  return null;
};

const send = (res, status, type, body) => {
  res.writeHead(status, { "Content-Type": type, "X-Content-Type-Options": "nosniff", Vary: "Accept" });
  res.end(typeof body === "string" ? body : JSON.stringify(body));
};

const problem = (res, status, title, detail) => send(res, status, "application/problem+json", { type: "about:blank", title, status, detail });

const readBody = async (req) => {
  const parts = [];
  for await (const chunk of req) parts.push(chunk);
  return Buffer.concat(parts);
};

const toCsv = (o) => `﻿id,quality,metres,rate,weaver\r\n${o.id},${o.quality},${o.metres},₹${(o.ratePaise / 100).toFixed(2)},${o.weaver}\r\n`;

const server = http.createServer(async (req, res) => {
  const type = mediaType(req.headers["content-type"]);
  if (req.method === "GET" && req.url === "/orders/O17") {
    const pick = negotiate(req.headers.accept);
    if (!pick) return problem(res, 406, "Not Acceptable", `Available: ${OFFERS.join(", ")}`);
    if (pick === "text/csv") return send(res, 200, "text/csv; charset=utf-8", toCsv(order));
    if (pick === VENDOR) return send(res, 200, VENDOR, { data: order, schema: 2 });
    return send(res, 200, "application/json", order);
  }
  if (req.method === "POST" && req.url === "/orders") {
    const body = (await readBody(req)).toString("utf8");
    if (!WRITE_TYPES.includes(type)) return problem(res, 415, "Unsupported Media Type", `Send ${WRITE_TYPES.join(" or ")}`);
    const data = type.endsWith("json") ? JSON.parse(body) : Object.fromEntries(new URLSearchParams(body));
    return send(res, 201, "application/json", { id: "O18", metres: data.metres });
  }
  if (req.method === "POST" && req.url === "/swatches") {
    if (type !== "multipart/form-data") return problem(res, 415, "Unsupported Media Type", "Send multipart/form-data");
    const form = await new Request("http://local/", { method: "POST", headers: { "content-type": req.headers["content-type"] }, body: await readBody(req) }).formData();
    const file = form.get("swatch");
    const bytes = new Uint8Array(await file.arrayBuffer());
    const found = SIGNATURES.find(([, , sig]) => sig.every((b, i) => bytes[i] === b));
    if (!found) return problem(res, 415, "Unsupported Media Type", "Only PNG or JPEG or PDF files");
    fileCount += 1;
    return send(res, 201, "application/json", { stored: found[0], key: `f${fileCount}.${found[1]}` });
  }
  problem(res, 404, "Not Found", req.url);
});

server.listen(0, async () => {
  const base = `http://localhost:${server.address().port}`;
  const nosniff = [];
  const call = async (path, init = {}) => {
    const res = await fetch(base + path, init);
    nosniff.push(res.headers.get("x-content-type-options") === "nosniff");
    const raw = Buffer.from(await res.arrayBuffer());
    const text = raw.toString("utf8");
    return { status: res.status, type: res.headers.get("content-type"), raw, json: res.headers.get("content-type").includes("json") ? JSON.parse(text) : null };
  };
  const pad = (s, n) => s.padEnd(n);
  const json = JSON.stringify({ quality: "Cotton cambric 60s", metres: 4000 });

  console.log("What fetch puts in Content-Type by itself");
  const form = new FormData();
  form.append("note", "hello");
  for (const [label, body] of [["string body", json], ["URLSearchParams body", new URLSearchParams({ metres: "4000" })], ["FormData body", form]]) {
    const sent = new Request(base, { method: "POST", body }).headers.get("content-type").replace(/boundary=.*/, "boundary=...");
    console.log(`  ${pad(label, 22)}${sent}`);
  }

  console.log("\nCreating an order");
  const creates = [
    ["no header set", { body: json }],
    ["application/json", { body: json, headers: { "Content-Type": "application/json" } }],
    ["form urlencoded", { body: new URLSearchParams({ quality: "Cotton cambric 60s", metres: "4000" }) }],
    ["vendor v2 json", { body: json, headers: { "Content-Type": VENDOR } }],
  ];
  for (const [label, init] of creates) {
    const r = await call("/orders", { method: "POST", ...init });
    const said = r.status === 201 ? `metres ${JSON.stringify(r.json.metres)} as a ${typeof r.json.metres}` : `${r.type}  ${r.json.title}`;
    console.log(`  ${pad(label, 22)}${r.status} ${said}`);
  }

  console.log("\nReading order O17 with Accept");
  for (const accept of ["*/*", "text/csv", "text/csv;q=0.5, application/json", VENDOR, "application/xml"]) {
    const r = await call("/orders/O17", { headers: { Accept: accept } });
    console.log(`  ${pad(accept, 40)}${r.status} ${r.status === 200 ? r.type : r.json.detail}`);
  }

  console.log("\nSame CSV bytes read with two charsets");
  const csv = await call("/orders/O17", { headers: { Accept: "text/csv" } });
  const row = csv.raw.subarray(csv.raw.indexOf(0x0a) + 1, csv.raw.length - 2);
  console.log(`  first three bytes  ${[...csv.raw.subarray(0, 3)].map((b) => b.toString(16)).join(" ")} is the UTF-8 BOM`);
  console.log(`  read as utf-8      ${new TextDecoder("utf-8").decode(row)}`);
  console.log(`  read as cp1252     ${new TextDecoder("windows-1252").decode(row)}`);

  console.log("\nUploads checked by their first bytes");
  const uploads = [
    ["swatch.png", "image/png", Buffer.concat([Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]), Buffer.from("IHDR swatch")])],
    ["swatch.jpg", "image/jpeg", Buffer.from("<html><script>steal()</script></html>")],
    ["spec.bin", "application/octet-stream", Buffer.from("%PDF-1.7 spec sheet")],
  ];
  for (const [name, declared, bytes] of uploads) {
    const fd = new FormData();
    fd.append("swatch", new Blob([bytes], { type: declared }), name);
    const r = await call("/swatches", { method: "POST", body: fd });
    const said = r.status === 201 ? `stored as ${r.json.stored} key ${r.json.key}` : r.json.detail;
    console.log(`  ${pad(`${name} said ${declared}`, 40)}${r.status} ${said}`);
  }

  console.log(`\nnosniff header on ${nosniff.filter(Boolean).length} of ${nosniff.length} responses`);
  server.close();
});
```

Save the file as content_types.mjs and run `node content_types.mjs` in a terminal.

```plaintext
What fetch puts in Content-Type by itself
  string body           text/plain;charset=UTF-8
  URLSearchParams body  application/x-www-form-urlencoded;charset=UTF-8
  FormData body         multipart/form-data; boundary=...

Creating an order
  no header set         415 application/problem+json  Unsupported Media Type
  application/json      201 metres 4000 as a number
  form urlencoded       201 metres "4000" as a string
  vendor v2 json        201 metres 4000 as a number

Reading order O17 with Accept
  */*                                     200 application/json
  text/csv                                200 text/csv; charset=utf-8
  text/csv;q=0.5, application/json        200 application/json
  application/vnd.jobwork.order.v2+json   200 application/vnd.jobwork.order.v2+json
  application/xml                         406 Available: application/json, application/vnd.jobwork.order.v2+json, text/csv

Same CSV bytes read with two charsets
  first three bytes  ef bb bf is the UTF-8 BOM
  read as utf-8      O17,Cotton cambric 60s,4000,₹42.00,रामदास
  read as cp1252     O17,Cotton cambric 60s,4000,â‚¹42.00,à¤°à¤¾à¤®à¤¦à¤¾à¤¸

Uploads checked by their first bytes
  swatch.png said image/png               201 stored as image/png key f1.png
  swatch.jpg said image/jpeg              415 Only PNG or JPEG or PDF files
  spec.bin said application/octet-stream  201 stored as application/pdf key f2.pdf

nosniff header on 13 of 13 responses
```

Here is what each part of the code does.

1. **mediaType.** Keeps the part before the semicolon in lowercase so parameters never break routing.
2. **negotiate.** Sorts Accept entries by q and returns the first matching offer or null for a 406.
3. **send and problem.** Add nosniff and Vary to every reply and write errors as problem JSON.
4. **The order routes.** GET serves JSON or the vendor type or CSV with a BOM. POST reads three types and answers 415 to the rest.
5. **The swatch route.** Parses multipart with the built in Request object and compares the first bytes with SIGNATURES.
6. **The client.** Builds a Request object only to show the Content-Type fetch adds by itself.

Notice that the string body got 415 instead of becoming a blank order. Form data turned metres into a string. The fake JPEG was refused while spec.bin was stored as a PDF.

Try these changes yourself.

1. Add `application/xml` to OFFERS and write a small XML branch.
2. Remove the BOM from toCsv and open the CSV in Excel or LibreOffice.
3. Upload a real SVG file and decide whether the route should allow it.

---

## 11. Common Mistakes

These mistakes turn up in partner integrations again and again.

- Sending JSON with fetch and no Content-Type header.
- Writing the multipart Content-Type by hand and losing the boundary.
- Comparing the whole header so a charset parameter breaks the check.
- Answering 400 or 500 when 415 or 406 says exactly what went wrong.
- Trusting the declared type or extension of an upload.

---

## 12. Interview Questions

These questions check whether you can reason about formats on both sides of a call.

| Question | Short Answer |
|---|---|
| How do Content-Type and Accept differ? | Content-Type describes the body being sent. Accept lists what the client can read in the reply. |
| When do you return 415 and when 406? | 415 when the request body cannot be read. 406 when no acceptable reply format exists. |
| Which type suits a file upload? | multipart/form-data because it carries raw bytes in parts split by a boundary. |
| What does Vary: Accept do? | It tells caches the reply depends on Accept so each format is cached on its own. |
| What does nosniff do? | It stops browsers guessing a type and blocks scripts or styles sent with the wrong type. |
| How do you validate the type of an upload? | Ignore the claimed type and name. Match magic bytes against an allow list and store the detected type. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- A media type is a type and subtype with optional parameters such as charset.
- Send charset=utf-8 on text types and a BOM on CSV meant for Excel.
- Accept with q values drives negotiation and Vary: Accept keeps caches correct.
- Unreadable bodies get 415 and impossible reply formats get 406.
- Vendor types end in +json and errors can use application/problem+json.
- Send nosniff everywhere and judge uploads by their bytes.

The next lesson **HTTP vs HTTPS** shows how TLS keeps all these headers and bodies away from anyone watching the network.
