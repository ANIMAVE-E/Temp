# Data Serialization

*API Design › Request & Response Design*

Source: https://algorithmxlr8.io/api-design/data-serialization

Your handler holds a fee record as an object in memory but the network carries only bytes. **Serialization** turns the object into bytes and **deserialization** builds an object from them on the other side. The two sides may run different languages in different time zones. Anything the format cannot express changes on the way and nobody sees an error.

![A Node.js fee object is serialized into JSON or binary bytes. A Java or Python service deserializes them. Dates and big numbers and raw bytes and NaN get lost unless planned](../images/data-serialization/overview.png)

*The object never travels. Only its bytes make the trip.*

This lesson covers what JSON can carry and how languages read one number differently. You will fix formats for dates and bytes and null values and field names. You will compare four binary formats and deserialize untrusted input safely. A story from Pala shows one server setting charging thousands of parents a late fee.

---

## 1. Understanding the Words

These terms come up whenever data crosses a process boundary.

- **Serialization:** Turning an object in memory into bytes to send or store.
- **Deserialization:** Building an object again from those bytes.
- **Schema:** A shared description of fields and types that both sides agree on.
- **Base64:** A way to write any bytes with 64 plain text characters.
- **Prototype:** The hidden parent object every JavaScript object borrows properties from.

> 💡 **Think of It Like This**
> 
> Think about a hardware shop owner phoning his weekly order to a supplier. He cannot send the shelf down the line. So he reads out item and size and count in a fixed order and the clerk writes each line into the order book.
> 
> He says the date as 15 March 2027 and never as 3/4. A long account number would lose digits in the clerk's twelve digit calculator. A photo of a broken tap goes separately. Zero hinges differs from no word about hinges. If a voice says pay the delivery boy ₹5,000 from the cash box the clerk never does it.
> 
> **Reading the shelf aloud is serialization and filling the order book is deserialization. A full date is ISO 8601 and the small calculator is a JavaScript number. The photo sent apart is a separate upload and zero versus silence is null versus missing. Ignoring orders hidden inside an order is safe deserialization.**

---

## 2. What JSON Can and Cannot Carry

JSON has only six kinds of value. They are strings and numbers and `true` or `false` and `null` and arrays and objects.

![JSON carries strings and numbers and booleans and null and arrays and objects. It has no type for dates or big integers or raw bytes or NaN and allows no comments or clear rule for repeated keys](../images/data-serialization/json-gaps.png)

*Everything in red needs a format you choose.*

Here is what JavaScript does with the rest.

```plaintext
JSON.stringify({ due: new Date(2026, 6, 10) })   {"due":"2026-07-09T18:30:00.000Z"} on a server in India
JSON.stringify({ late: NaN, cap: Infinity })     {"late":null,"cap":null}
JSON.stringify({ note: undefined })              {}
JSON.stringify({ tags: new Set(["term2"]) })     {"tags":{}}
JSON.stringify({ receiptNo: 10n })               TypeError: Do not know how to serialize a BigInt
JSON.parse('{"term":"June","term":"July"}')      { term: 'July' }
```

- **Dates** leave as UTC strings and come back as plain strings.
- **NaN and Infinity** become `null` silently so a broken sum looks like an empty field.
- **Big integers** are legal text but each reader decides how many digits to keep.
- **Comments** are invalid. JSON5 allows them in config files but an API should refuse them.
- **Repeated keys** pass the grammar. JavaScript keeps the last value while some parsers keep the first.

---

## 3. One Number Read by Four Languages

JSON writes a number as decimal text. Each language then picks its own type to hold it and they do not agree.

| Language | A JSON Number Becomes | Watch Out |
|---|---|---|
| JavaScript | A 64 bit float | Integers past 2^53 lose digits |
| Python | An int of any size or a float | json.dumps refuses Decimal |
| Java with Jackson | The field type such as long or BigDecimal | Past the long range it fails |
| Go | float64 inside an interface | Use json.Number or int64 fields |

So one 19 digit receipt number is exact in Python and Java but wrong in a browser. That is why earlier lessons sent 64 bit ids and exact amounts as strings. The receiver turns the string into `BigInt` or `Decimal` on purpose.

---

## 4. Dates and Times on the Wire

JSON has no date type. ISO 8601 strings are the safe choice because they sort as text and every language parses them.

| Kind of Value | Send It As | Example |
|---|---|---|
| An instant such as a payment | ISO 8601 with Z or an offset | 2026-07-10T09:15:00+05:30 |
| A calendar date such as a due date | A plain date | 2026-07-10 |
| A wall time such as school opening | A time plus a named zone | 08:30 in Asia/Kolkata |
| A length of time | Seconds or an ISO 8601 duration | 900 or PT15M |

`2026-07-10T09:15:00+05:30` and `2026-07-10T03:45:00Z` are the same moment. Drop the offset and a server in Frankfurt and a phone in Pala read two different moments. A calendar date is not a moment at all. Due on 10 July means that day whatever the server clock says.

> **Golden Rule**
> 
> An instant always travels with Z or an offset. A calendar date travels as a plain date and never as midnight in some zone.

---

## 5. Binary Data: Base64 or a Separate Upload

JSON strings hold text and not raw bytes. Base64 bridges the gap by writing every 3 bytes as 4 characters from 64 safe symbols.

That adds a third. A photo of 1.5 MB turns into 2 MB of text that the server holds in memory to parse.

![A photo inside JSON travels as base64 text that is parsed and logged as one long string. Sent on its own the raw bytes go to storage once and the JSON carries a short file id](../images/data-serialization/binary-paths.png)

*Small blobs ride inline. Real files take their own path.*

- Inline base64 suits small values such as a signature or a tiny thumbnail.
- Use base64url inside URLs and tokens because it avoids plus and slash.
- Send real files as multipart or to object storage through a signed URL and put only the file id in JSON.

---

## 6. Null and Missing on the Wire

A field can be missing or `null` or hold a value. An earlier lesson showed why a PATCH must keep these apart. Serializers quietly turn one into another.

| Serializer Setting | The Trap |
|---|---|
| JSON.stringify in JavaScript | A field set to undefined vanishes instead of clearing |
| Jackson with NON_NULL | Cleared and unknown fields look the same |
| Go with omitempty | A count of 0 or a false flag is dropped |
| Pydantic with exclude_none | A field cleared on purpose goes missing |

Decide per field whether `null` is allowed and document it. Then test the real bytes instead of trusting serializer settings.

---

## 7. Naming Styles and Converting at the Edge

Your Python code may use snake_case while the JSON uses camelCase. That is fine when the change happens in one place.

```js
const toCamel = (key) => key.replace(/_([a-z])/g, (_, c) => c.toUpperCase());
const camelKeys = (row) => Object.fromEntries(Object.entries(row).map(([k, v]) => [toCamel(k), v]));

camelKeys({ due_date: "2026-07-10", late_fee_paise: 10000 });
```

- Configure it once in the serializer. Jackson has `PropertyNamingStrategies.SNAKE_CASE` and Pydantic has an alias generator.
- Convert requests on the way in and responses on the way out so handlers never rename fields.
- Watch acronyms. A simple converter turns userID into user_i_d so name it userId from the start.

---

## 8. Binary Formats at a Glance

JSON repeats every field name in every record and writes numbers as text. Binary formats skip one or both. Here is one fee record encoded against this Protobuf schema.

```plaintext
message FeeRecord {
  int32 id = 1;
  string term = 2;
  bool paid = 3;
}
```

| Format | Needs a Schema | Sample Size | Where You Meet It |
|---|---|---|---|
| JSON | No | 36 bytes | Public APIs |
| MessagePack | No | 22 bytes | Caches and SignalR |
| CBOR | No | 22 bytes | IoT and WebAuthn passkeys |
| Protocol Buffers | Yes for names and types | 11 bytes | gRPC and internal services |
| Avro | Yes for every read | 8 bytes | Kafka with a schema registry |

MessagePack and CBOR keep field names so they need no schema. Protobuf swaps each name for a field number. Avro writes only values in schema order so its reader needs the writer's exact schema.

- **Text Formats**: Readable in logs and curl. Every language parses JSON with no build step. Larger and slower to parse.
- **Binary Formats**: Smaller and usually faster to parse. Need tools to read and a schema shared between teams.

Gzip narrows the gap so measure real payloads first. gRPC sends Protobuf over HTTP/2 and Module 11 covers it.

---

## 9. Safe Deserialization

Deserializing lets bytes from a stranger build objects inside your process. Each danger below has a simple defence.

| Danger | How It Happens | Defence |
|---|---|---|
| Code runs while objects are rebuilt | Java ObjectInputStream or Python pickle recreate classes named in the bytes | Accept only data formats and never let input pick a class |
| Prototype pollution | A merge copies a __proto__ key onto Object.prototype | Refuse __proto__ and constructor and prototype |
| Deep nesting | 800 bytes of brackets overflow recursive code | Scan depth before parsing |
| Repeated keys | A gateway reads the first role and the service the last | Reject duplicates in access fields |

In 2015 a gadget chain in Apache Commons Collections gave remote code execution on WebLogic and JBoss and Jenkins. Jackson default typing opened similar holes by reading class names from JSON.

For prototype pollution note that `JSON.parse` stores `__proto__` as an ordinary key. The damage comes when a deep merge copies this body.

```json
{ "__proto__": { "isAdmin": true } }
```

A naive merge reads `target["__proto__"]` and gets `Object.prototype`. It writes `isAdmin` there and every object in the process now has it. Lodash fixed exactly this in its merge functions in 2018 and 2019.

![Too large gets 413. Nested too deep gets 400. A proto or constructor key gets 400. The rest goes on to validation as plain data](../images/data-serialization/safe-parse.png)

*Cheap checks run before your code touches the data.*

- Refuse the three keys in a `JSON.parse` reviver or skip them in every merge.
- Use `Object.create(null)` or a Map for objects keyed by user input.
- Start Node.js with `--disable-proto=delete`.

> **Golden Rule**
> 
> Deserialize untrusted bytes into plain data only. Never let the payload choose a class or reach a prototype.

---

## 10. A Real Story: The Late Fee Charged a Day Early

Pala in Kottayam district is known across Kerala for its entrance coaching centres and old church run schools.

A startup there collected fees for 64 schools. Parents paid in an app or at a partner bank. Founder Tessy Varkey had been a school bursar for 14 years. Developer Bibin Chacko built the API in Node.js on MySQL.

Every night the bank's Java system pulled the fee schedule. It kept the date part of each `dueDate` and added a ₹100 late fee to later payments. For two terms nothing went wrong.

In June Bibin moved to a new server set to India time so logs matched the wall clock. The MySQL driver turns a DATE column into a JavaScript Date at local midnight. So 10 July now left as `2026-07-09T18:30:00.000Z` instead of `2026-07-10T00:00:00.000Z`.

The parent app converted it back and still showed 10 July. The bank saw 9 July. On 10 July 2,840 parents paid on the last day and each was charged the late fee.

![A DATE column holds 10 July. The new server runs on India time. JSON sends 9 July at 18:30 UTC. The bank keeps the date part so 2,840 parents pay a 100 rupee late fee](../images/data-serialization/story.png)

*Nobody changed a due date. A server setting did.*

That was ₹2,84,000 of wrong fees in one morning.

> 💡 **Step by Step**
> 
> - The bank paused late fees that afternoon and reversed all 2,840 charges.
> - Bibin set the driver to return DATE columns as plain strings.
> - Due dates became plain dates and payment times became ISO 8601 with +05:30.
> - A contract test failed the build if a date field carried a time.
> - Tests now ran with TZ set to UTC and to Asia/Kolkata.

The October term closed cleanly and the bank's code never changed.

---

## 11. Watch JSON Lose Data in Node.js

This demo walks through each gap and ends with a route that blocks prototype pollution.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

process.env.TZ = "Asia/Kolkata";

const line = (label, value) => console.log(`${label.padEnd(32)}${value}`);
const hex = (bytes) => Buffer.from(bytes).toString("hex").match(/../g).join(" ");

console.log("== 1. Values JSON has no type for ==");
const fee = { dueDate: new Date(2026, 6, 10), lateFee: NaN, cap: Infinity, note: undefined, tags: new Set(["term2"]) };
line("JSON.stringify gives", JSON.stringify(fee));
try {
  JSON.stringify({ receiptNo: 4000000000000000123n });
} catch (err) {
  line("a BigInt field", `${err.name}: ${err.message}`);
}

console.log("\n== 2. One due date and two server time zones ==");
for (const zone of ["UTC", "Asia/Kolkata"]) {
  process.env.TZ = zone;
  const sent = JSON.stringify({ dueDate: new Date(2026, 6, 10) });
  line(`server in ${zone}`, `${sent}  first 10 chars ${JSON.parse(sent).dueDate.slice(0, 10)}`);
}
line("calendar date as plain text", JSON.stringify({ dueDate: "2026-07-10" }));
line("instant with an offset", JSON.stringify({ paidAt: "2026-07-10T09:15:00+05:30" }));
line("same instant in UTC", new Date("2026-07-10T09:15:00+05:30").toISOString());

console.log("\n== 3. Big numbers ==");
const parsed = JSON.parse('{"receiptNo":4000000000000000123,"huge":1e999}');
line("receiptNo sent", "4000000000000000123");
line("receiptNo read back", parsed.receiptNo);
line("1e999 read back", parsed.huge);
line("sent as a string to BigInt", BigInt(JSON.parse('{"receiptNo":"4000000000000000123"}').receiptNo));

console.log("\n== 4. Binary inside JSON ==");
const head = Buffer.from([0xff, 0xd8, 0xff, 0xe0, 0x00, 0x10]);
line("6 bytes as base64", `${head.toString("base64")}  (8 characters)`);
const photo = Buffer.alloc(1500000, 0x5a);
const body = JSON.stringify({ studentId: "stu_2207", photo: photo.toString("base64") });
line("photo bytes", photo.length);
line("JSON body bytes", Buffer.byteLength(body));
line("growth", `${((Buffer.byteLength(body) / photo.length - 1) * 100).toFixed(1)} percent`);

console.log("\n== 5. One record in four formats ==");
const record = { id: 150, term: "July", paid: true };
const varint = (n) => {
  const out = [];
  while (n > 127) {
    out.push((n & 127) | 128);
    n >>>= 7;
  }
  return [...out, n];
};
const msgpack = (v) => {
  if (typeof v === "boolean") return [v ? 0xc3 : 0xc2];
  if (typeof v === "number") return v < 128 ? [v] : [0xcc, v];
  if (typeof v === "string") return [0xa0 | Buffer.byteLength(v), ...Buffer.from(v)];
  const keys = Object.keys(v);
  return [0x80 | keys.length, ...keys.flatMap((k) => [...msgpack(k), ...msgpack(v[k])])];
};
const protobuf = (r) => [0x08, ...varint(r.id), 0x12, ...varint(Buffer.byteLength(r.term)), ...Buffer.from(r.term), 0x18, r.paid ? 1 : 0];
const avro = (r) => [...varint(r.id * 2), ...varint(Buffer.byteLength(r.term) * 2), ...Buffer.from(r.term), r.paid ? 1 : 0];
const json = [...Buffer.from(JSON.stringify(record))];
for (const [name, bytes] of [["JSON", json], ["MessagePack", msgpack(record)], ["Protobuf", protobuf(record)], ["Avro", avro(record)]]) {
  line(`${name} ${bytes.length} bytes`, name === "JSON" ? JSON.stringify(record) : hex(bytes));
}

console.log("\n== 6. A naive merge meets __proto__ ==");
const merge = (target, source) => {
  for (const key in source) {
    if (typeof source[key] === "object" && source[key] !== null) {
      if (typeof target[key] !== "object" || target[key] === null) target[key] = {};
      merge(target[key], source[key]);
    } else target[key] = source[key];
  }
  return target;
};
const attack = '{"__proto__":{"isAdmin":true}}';
const evil = JSON.parse(attack);
line("own keys after JSON.parse", JSON.stringify(Object.keys(evil)));
line("({}).isAdmin after parse", String({}.isAdmin));
merge({ language: "en" }, evil);
line("({}).isAdmin after merge", String({}.isAdmin));
delete Object.prototype.isAdmin;

console.log("\n== 7. The guarded settings route ==");
const LIMIT = 1024;
const MAX_DEPTH = 8;
const BLOCKED = new Set(["__proto__", "constructor", "prototype"]);
const settings = { language: "en", reminders: { sms: true, email: false } };

const tooDeep = (text) => {
  let level = 0;
  let inString = false;
  for (let i = 0; i < text.length; i++) {
    const c = text[i];
    if (inString) {
      if (c === "\\") i++;
      else if (c === '"') inString = false;
    } else if (c === '"') inString = true;
    else if (c === "{" || c === "[") {
      if (++level > MAX_DEPTH) return true;
    } else if (c === "}" || c === "]") level--;
  }
  return false;
};

const guardedParse = (text) =>
  JSON.parse(text, (key, value) => {
    if (BLOCKED.has(key)) throw new Error(`Key ${key} is not allowed`);
    return value;
  });

const server = http.createServer(async (req, res) => {
  const reply = (status, payload) => {
    res.writeHead(status, { "Content-Type": "application/json" });
    res.end(JSON.stringify(payload));
  };
  if (Number(req.headers["content-length"]) > LIMIT) return reply(413, { error: "Body too large", limitBytes: LIMIT });
  let text = "";
  for await (const chunk of req) text += chunk;
  if (tooDeep(text)) return reply(400, { error: `Nested deeper than ${MAX_DEPTH} levels` });
  try {
    reply(200, merge(settings, guardedParse(text)));
  } catch (err) {
    reply(400, { error: err instanceof SyntaxError ? "Body is not valid JSON" : err.message });
  }
});

await new Promise((resolve) => server.listen(0, resolve));
const base = `http://localhost:${server.address().port}`;

const tries = [
  ["normal change", JSON.stringify({ reminders: { email: true } })],
  ["__proto__ key", attack],
  ["constructor key", '{"constructor":{"prototype":{"isAdmin":true}}}'],
  ["400 nested arrays", "[".repeat(400) + "]".repeat(400)],
  ["2 KB note", JSON.stringify({ note: "x".repeat(2048) })],
  ["broken JSON", '{"language":"ml",}'],
];
for (const [label, payload] of tries) {
  const res = await fetch(`${base}/settings`, { method: "PATCH", headers: { "Content-Type": "application/json" }, body: payload });
  line(`${label} (${Buffer.byteLength(payload)} B)`, `${res.status}  ${await res.text()}`);
}
line("({}).isAdmin at the end", String({}.isAdmin));
server.close();
```

Save the file as serialization.mjs and run `node serialization.mjs` in a terminal.

```plaintext
== 1. Values JSON has no type for ==
JSON.stringify gives            {"dueDate":"2026-07-09T18:30:00.000Z","lateFee":null,"cap":null,"tags":{}}
a BigInt field                  TypeError: Do not know how to serialize a BigInt

== 2. One due date and two server time zones ==
server in UTC                   {"dueDate":"2026-07-10T00:00:00.000Z"}  first 10 chars 2026-07-10
server in Asia/Kolkata          {"dueDate":"2026-07-09T18:30:00.000Z"}  first 10 chars 2026-07-09
calendar date as plain text     {"dueDate":"2026-07-10"}
instant with an offset          {"paidAt":"2026-07-10T09:15:00+05:30"}
same instant in UTC             2026-07-10T03:45:00.000Z

== 3. Big numbers ==
receiptNo sent                  4000000000000000123
receiptNo read back             4000000000000000000
1e999 read back                 Infinity
sent as a string to BigInt      4000000000000000123

== 4. Binary inside JSON ==
6 bytes as base64               /9j/4AAQ  (8 characters)
photo bytes                     1500000
JSON body bytes                 2000035
growth                          33.3 percent

== 5. One record in four formats ==
JSON 36 bytes                   {"id":150,"term":"July","paid":true}
MessagePack 22 bytes            83 a2 69 64 cc 96 a4 74 65 72 6d a4 4a 75 6c 79 a4 70 61 69 64 c3
Protobuf 11 bytes               08 96 01 12 04 4a 75 6c 79 18 01
Avro 8 bytes                    ac 02 08 4a 75 6c 79 01

== 6. A naive merge meets __proto__ ==
own keys after JSON.parse       ["__proto__"]
({}).isAdmin after parse        undefined
({}).isAdmin after merge        true

== 7. The guarded settings route ==
normal change (28 B)            200  {"language":"en","reminders":{"sms":true,"email":true}}
__proto__ key (30 B)            400  {"error":"Key __proto__ is not allowed"}
constructor key (46 B)          400  {"error":"Key prototype is not allowed"}
400 nested arrays (800 B)       400  {"error":"Nested deeper than 8 levels"}
2 KB note (2059 B)              413  {"error":"Body too large","limitBytes":1024}
broken JSON (18 B)              400  {"error":"Body is not valid JSON"}
({}).isAdmin at the end         undefined
```

Here is what each part of the code does.

1. **Part 1.** Serializes values JSON lacks. Each comes out changed or missing while a BigInt raises a TypeError.
2. **Part 2.** Builds one due date under two zones by setting `process.env.TZ`.
3. **Part 3.** Parses a 19 digit number and 1e999. Quoted digits survive.
4. **Part 4.** Wraps 1,500,000 bytes in base64.
5. **Part 5.** Encodes one record by hand in four formats.
6. **Part 6.** Feeds a `__proto__` key to a naive deep merge.
7. **Part 7.** Runs a settings route with a size limit and a depth scan and a reviver that refuses dangerous keys.

Notice that `JSON.parse` alone pollutes nothing. The reviver works from the inside out so the constructor attack is caught at its prototype key. The 800 byte array passes the size limit but fails the depth scan.

Try these changes yourself.

1. Send `dueDate` as a plain date string in part 2 and check that both zones agree.
2. Add a CBOR encoder to part 5 and confirm it also gives 22 bytes.
3. Make the merge skip blocked keys and drop the reviver.

---

## 12. Common Mistakes

These mistakes change data on the wire without any error.

- Sending calendar dates as midnight timestamps.
- Sending instants with no offset.
- Putting 64 bit ids or exact decimals in JSON numbers.
- Embedding large files as base64 in JSON bodies.
- Letting serializer defaults decide between null and missing.
- Deserializing pickle or Java serialized objects from the network.
- Deep merging request bodies without blocking `__proto__`.

---

## 13. Interview Questions

These questions test whether you know what happens between an object and its bytes.

| Question | Short Answer |
|---|---|
| What can JSON not represent? | Dates and raw bytes and NaN and comments. JavaScript also loses integers past 2^53. |
| How should an API send dates? | Instants as ISO 8601 with an offset. Calendar dates as a plain date like 2026-07-10. |
| Why is base64 a third larger? | Every 3 bytes become 4 characters. |
| When would you pick Protobuf over JSON? | Busy internal traffic where both sides share a schema. |
| What is prototype pollution? | A merge writes a __proto__ key onto Object.prototype so every object gains that property. |
| Why is Java native deserialization risky? | Rebuilding classes named in the bytes can run attacker code through gadget chains. |
| How do null and missing differ on the wire? | Missing has no key. Null sends the key with no value. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Serialization turns objects into bytes and deserialization builds them back.
- JSON has no dates or bytes or NaN so big ids and exact decimals travel as strings.
- Instants carry an offset and calendar dates carry no time.
- Base64 adds a third so real files take a separate upload.
- Binary formats are smaller but need tools and often a schema.
- Never deserialize into code and block prototype keys and deep nesting.

The next lesson **Request Validation** checks that deserialized data has the right shape and values before your code trusts it.
