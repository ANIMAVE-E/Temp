# gRPC

*API Design › API Architecture*

Source: https://algorithmxlr8.io/api-design/grpc

REST sends JSON text to resource URLs. **gRPC** starts from the other end. You first write the API as a `.proto` file that lists every method and every numbered field. Tools generate client and server code from it in many languages. Messages travel as compact Protocol Buffers bytes over HTTP/2. Google released gRPC as open source in 2015.

![One arrivals.proto file generates a Python client stub and a Go server stub that exchange Protobuf bytes on an HTTP/2 stream](../images/grpc/overview.png)

*One contract file and generated code on both sides.*

This lesson takes the designer's side. It covers the contract and the bytes and four kinds of call. Then come deadlines and status codes and metadata and safe schema changes and browsers. A bus board startup in Vijayapura shows the damage one reused number can cause.

---

## 1. Understanding the Words

These terms come up in every gRPC design review.

- **gRPC:** An RPC framework on HTTP/2 where clients call remote methods through generated code called stubs.
- **Protocol Buffers:** The schema language and binary format gRPC uses. Also called Protobuf.
- **.proto file:** The contract of services and messages.
- **Field number:** The number a field carries on the wire in place of its name.
- **Wire type:** Three bits in each tag that say how to read the value after it.
- **Metadata:** Key and value pairs sent with a call as HTTP/2 headers and trailers.

> 💡 **Think of It Like This**
> 
> Think about the internal phones of a big district hospital. The same printed list hangs beside every phone. Pharmacy is 214 and the blood bank is 230. Callers dial the number and never say the name.
> 
> A nurse asks the pharmacy one question and hears one answer. The lab reads her results as each test finishes. She reads twenty meal orders to the kitchen and hears one reply. Two doctors on a call talk freely. She needs her answer before the 3 PM surgery and the pharmacy tells its store room the same.
> 
> When the blood bank moved its number 230 was struck off for good. A new room got 252.
> 
> **The printed list is the .proto file and the numbers are field numbers. Dialling instead of naming is Protobuf on the wire. The four kinds of phone call match the gRPC call shapes. The surgery time is a deadline passed down and the struck off 230 is a reserved number.**

---

## 2. Contract First With a .proto File

A gRPC API starts as a file that teams review before anyone writes code.

```plaintext
syntax = "proto3";

package transit.v1;

service ArrivalService {
  rpc GetArrival (GetArrivalRequest) returns (Arrival);
}

message GetArrivalRequest {
  string stop_id = 1;
  string bus_number = 2;
}

message Arrival {
  string stop_id = 1;
  string route = 2;
  string bus_number = 3;
  int32 eta_seconds = 4;
  int32 delay_minutes = 5;
}
```

The `protoc` compiler turns this file into a client stub and a server base class in Go or Java or Python and more. The server team fills in one method.

| Field Numbers | What to Know |
|---|---|
| 1 to 15 | One byte tag so use them for common fields |
| 16 to 2047 | Two byte tag |
| 19000 to 19999 | Kept for Protobuf itself |
| 536,870,911 | The largest allowed |

Names never travel in binary so a rename breaks no binary reader but JSON callers still see it.

In proto3 a zero or empty value is not sent so readers cannot tell zero seats from an unset field. Mark it `optional` when that matters.

> **Golden Rule**
> 
> A field number is a promise for the life of the API. Delete the field if you must but never give its number to a different field.

---

## 3. What the Bytes Look Like

Protobuf writes each field as a tag and then a value. The tag is one varint holding `(field_number << 3) | wire_type`.

| Wire Type | Used For |
|---|---|
| 0 VARINT | int32 and int64 and sint32 and bool and enum |
| 2 LEN | string and bytes and nested messages |

Types 1 and 5 carry fixed 8 and 4 byte values for double and float fields. A varint keeps 7 bits of the number in each byte and the top bit says another byte follows. Groups go out lowest first.

![150 is 1001 0110 in binary. It splits into 7 bit groups and the low group goes first with its top bit set so the wire carries 96 then 01](../images/grpc/varint.png)

*Seven bits per byte and the top bit means keep reading.*

In the demo one bus arrival takes 34 bytes as Protobuf and 105 as JSON. Field 4 holding 420 becomes just `20 a4 03`. A negative `int32` always costs 10 bytes so use `sint32` for values often below zero.

These bytes ride on HTTP/2. Every call is a POST to a path made of the package and service and method.

```plaintext
HEADERS frame on stream 1
  :method: POST
  :path: /transit.v1.ArrivalService/GetArrival
  content-type: application/grpc
  te: trailers
  grpc-timeout: 300m

DATA frame on stream 1
  00 | 00 00 00 12 | <18 bytes of GetArrivalRequest>

HEADERS frame on stream 1
  :status: 200
  content-type: application/grpc

DATA frame on stream 1
  00 | 00 00 00 22 | <34 bytes of Arrival>

HEADERS frame on stream 1 that ends the stream
  grpc-status: 0
```

- Every HTTP/2 frame has a 9 byte header with its length and type and flags and stream id.
- Each call gets its own stream on one shared TCP connection.
- A message has a 5 byte prefix with a compressed flag and a length.
- HTTP 200 only means the server answered. The real result is `grpc-status` in the trailers.

---

## 4. Four Kinds of Calls

The `stream` keyword on the request or the reply picks one of four call types.

```plaintext
service ArrivalService {
  rpc GetArrival (GetArrivalRequest) returns (Arrival);
  rpc WatchStop (WatchStopRequest) returns (stream Arrival);
  rpc UploadPings (stream GpsPing) returns (UploadSummary);
  rpc TrackBus (stream TrackRequest) returns (stream BusPosition);
}
```

![Unary is one request and one reply. Server streaming sends many replies and client streaming sends many requests. Bidirectional lets both sides send at any time](../images/grpc/call-types.png)

*Two stream keywords give four shapes of call.*

A stream is one long call under one deadline so a board watching a stop for hours needs a plan to reconnect. Put the last event id in each streamed message so a client can resume. Many libraries refuse messages over 4 MB so send big files as chunks.

---

## 5. Deadlines Down the Chain

Most gRPC clients set no deadline unless asked so a call can wait forever.

The client sets a deadline and the library sends the time left in `grpc-timeout`. The value is up to 8 digits and a unit such as `300m` for milliseconds. H and M and S mean hours and minutes and seconds while u and n mean micro and nanoseconds.

A handler that calls another service should pass that deadline on. In Go you hand the request context to the outgoing call. Java gRPC carries it in its Context automatically.

![A 300 ms deadline loses 40 ms at the board api and 30 ms at arrivals. The gps store gets 230 ms but needs 250 so the app sees DEADLINE_EXCEEDED at 300 ms](../images/grpc/deadline.png)

*Each hop spends a little and passes on the rest.*

When time runs out the client gets `DEADLINE_EXCEEDED` and the server sees the call cancelled so it can stop work nobody will read.

> **Golden Rule**
> 
> Give every gRPC call a deadline and pass the incoming deadline to every call a handler makes.

---

## 6. Status Codes and Metadata

Every call ends with one of 17 status codes in the `grpc-status` trailer. Pick the one that tells the caller what to do next.

| Code | Meaning | Rough HTTP |
|---|---|---|
| 0 OK | Success | 200 |
| 3 INVALID_ARGUMENT | Bad input whatever the state | 400 |
| 4 DEADLINE_EXCEEDED | Time ran out | 504 |
| 5 NOT_FOUND | No such item | 404 |
| 7 PERMISSION_DENIED | Known caller who is not allowed | 403 |
| 8 RESOURCE_EXHAUSTED | Quota or rate limit hit | 429 |
| 13 INTERNAL | A bug inside the server | 500 |
| 14 UNAVAILABLE | Down for now | 503 |
| 16 UNAUTHENTICATED | No valid credentials | 401 |

The HTTP column follows Google's API design guide. UNAVAILABLE usually clears with a retry and backoff. Retry DEADLINE_EXCEEDED only on idempotent methods and never retry INVALID_ARGUMENT. Richer detail goes in a `google.rpc.Status` inside the `grpc-status-details-bin` trailer.

Metadata is the gRPC word for headers. Clients send it before the first message and servers send it at the start and in the trailers.

```plaintext
authorization: Bearer <access token>
x-request-id: req-4417
x-board-firmware: 1.4.2
x-signature-bin: <base64 of the raw signature bytes>
```

- Keys are lowercase ASCII and the `grpc-` prefix is kept for gRPC itself.
- A key ending in `-bin` carries binary data as base64.
- Auth and request ids and tracing go here. Business fields go in the message where the schema checks them.

---

## 7. Changing a Schema Without Breaking Readers

Old and new code run side by side during every deploy. A reader skips field numbers it does not know. Since version 3.5 proto3 also keeps those unknown bytes and writes them out again when it forwards a message.

- **Safe Changes**: Add a field with a fresh number. Add a method or service. Rename a field no JSON client uses.
- **Breaking Changes**: Reuse a number. Change a field type. Remove a field without reserving it. Rename the package or service or method because the path changes.

When you delete a field reserve its number and name in the same edit.

```plaintext
message Arrival {
  reserved 5;
  reserved "delay_minutes";
  string stop_id = 1;
  string route = 2;
  string bus_number = 3;
  int32 eta_seconds = 4;
  int32 platform = 6;
  int32 seats_free = 7;
}
```

The compiler now refuses any field that takes 5 or the old name. `buf breaking` compares a pull request with the main branch and fails the build on a reused number or a changed type.

---

## 8. Browsers and Public Clients

A browser cannot make a raw gRPC call. Scripts cannot control HTTP/2 frames and fetch cannot read trailers.

- **gRPC Web:** A variant that moves trailers into the body. A proxy such as Envoy turns it into real gRPC. Only unary and server streaming calls work.
- **JSON transcoding:** A gateway such as grpc-gateway maps REST URLs and JSON onto methods using annotations in the .proto file.

```plaintext
import "google/api/annotations.proto";

service ArrivalService {
  rpc GetArrival (GetArrivalRequest) returns (Arrival) {
    option (google.api.http) = {
      get: "/v1/stops/{stop_id}/buses/{bus_number}"
    };
  }
}
```

Now `GET /v1/stops/VJP04/buses/KA28F4417` returns JSON with lowerCamelCase names such as `etaSeconds`.

![A browser page uses gRPC Web through an Envoy proxy. A partner app uses a JSON gateway that maps REST to gRPC. Internal Go and Java services use plain gRPC on HTTP/2](../images/grpc/browser.png)

*One service behind three doors.*

---

## 9. When gRPC Fits and When REST Wins

gRPC trades readable bytes and browser reach for speed and strict contracts.

- **gRPC Fits**: Calls between your own services that share .proto files. Streams in either direction. Teams in several languages who need the same typed client.
- **REST Fits Better**: Public APIs for developers who expect curl and JSON. Browser calls with no proxy. Reads that CDNs should cache.

Debugging needs grpcurl and server reflection because the bytes are unreadable. Long lived connections need a load balancer that spreads calls and not just connections.

---

## 10. A Real Story: The Seat Count That Became a Delay

Vijayapura in north Karnataka is famous for Gol Gumbaz and its whispering gallery.

A startup there runs live arrival boards at 46 bus stands across Vijayapura and Bagalkot districts. Founder Savitri Yaligar once ran a bus depot. Developer Irfan Jamadar built Go and Python and Java services that talk over gRPC. One of them streams arrivals to 180 boards through `WatchStop`.

In 2025 the team dropped `delay_minutes` because new boards worked out delay themselves. Nobody reserved number 5. Twelve old boards at small stands still ran firmware built from the first .proto file and showed every bus as on time.

In March 2026 conductor ticket machines began reporting free seats. A developer added `seats_free` and picked 5 because it looked unused. Both fields were `int32` so nothing failed to parse. That Saturday the old boards showed the Bagalkot express as 38 minutes late when it had 38 free seats. About 400 passengers left for private jeeps and no alert fired because every call returned OK.

![seats_free took number 5 after delay_minutes was removed so 12 old boards read 38 free seats as 38 minutes late](../images/grpc/story.png)

*Same number and same wire type so old boards trusted the bytes.*

Irfan found the cause that evening by decoding raw bytes from one old board.

> 💡 **Step by Step**
> 
> - He moved `seats_free` to number 7 and shipped the fix within the hour.
> - He reserved 5 and the name `delay_minutes` in the Arrival message.
> - A `buf breaking` check in CI started guarding every change.
> - Boards began sending their firmware version in metadata and the twelve old ones got new firmware.

Two schema changes later the boards are still correct.

---

## 11. Protobuf Bytes and Deadlines by Hand in Node.js

This demo hand rolls a Protobuf encoder and decoder. It compares sizes and replays the reused number from the story. Then it frames one call and walks a deadline through two hops with fixed fake costs.

The code needs Node.js 18 or newer and uses no packages.

```js
const hex = (bytes) => [...bytes].map((b) => b.toString(16).padStart(2, "0")).join(" ");
const kb = (n) => String(n).replace(/\B(?=(\d{3})+(?!\d))/g, ",");

const encodeVarint = (value) => {
  let n = BigInt.asUintN(64, BigInt(value));
  const out = [];
  do {
    let byte = Number(n & 0x7fn);
    n >>= 7n;
    if (n > 0n) byte |= 0x80;
    out.push(byte);
  } while (n > 0n);
  return out;
};

const decodeVarint = (bytes, pos) => {
  let value = 0n;
  let shift = 0n;
  for (;;) {
    const byte = bytes[pos++];
    value |= BigInt(byte & 0x7f) << shift;
    if ((byte & 0x80) === 0) return { value, pos };
    shift += 7n;
  }
};

const zigzag = (n) => (n << 1) ^ (n >> 31);
const WIRE = { int32: 0, string: 2 };
const DEFAULTS = { int32: 0, string: "" };

const encodeField = (num, type, value) => {
  const tag = encodeVarint((num << 3) | WIRE[type]);
  if (type === "int32") return [...tag, ...encodeVarint(value)];
  const text = Buffer.from(value, "utf8");
  return [...tag, ...encodeVarint(text.length), ...text];
};

const encode = (schema, msg) => {
  const out = [];
  for (const [num, name, type] of schema.fields) {
    const value = msg[name];
    if (value === undefined || value === DEFAULTS[type]) continue;
    out.push(...encodeField(num, type, value));
  }
  for (const field of msg.unknown ?? []) out.push(...field.raw);
  return Uint8Array.from(out);
};

const decode = (schema, bytes) => {
  const msg = Object.fromEntries(schema.fields.map(([, name, type]) => [name, DEFAULTS[type]]));
  const unknown = [];
  let pos = 0;
  while (pos < bytes.length) {
    const start = pos;
    const tag = decodeVarint(bytes, pos);
    pos = tag.pos;
    const num = Number(tag.value >> 3n);
    const wire = Number(tag.value & 7n);
    let value;
    if (wire === 0) {
      const v = decodeVarint(bytes, pos);
      pos = v.pos;
      value = Number(BigInt.asIntN(32, v.value));
    } else if (wire === 2) {
      const len = decodeVarint(bytes, pos);
      const end = len.pos + Number(len.value);
      value = Buffer.from(bytes.subarray(len.pos, end)).toString("utf8");
      pos = end;
    } else throw new Error(`wire type ${wire} is not handled here`);
    const field = schema.fields.find(([n]) => n === num);
    if (field) msg[field[1]] = value;
    else unknown.push({ num, wire, raw: bytes.subarray(start, pos) });
  }
  return { msg, unknown };
};

const base = [
  [1, "stop_id", "string"],
  [2, "route", "string"],
  [3, "bus_number", "string"],
  [4, "eta_seconds", "int32"],
];
const v1 = { fields: [...base, [5, "delay_minutes", "int32"]], reserved: [] };
const v2 = { fields: [...base, [6, "platform", "int32"], [7, "seats_free", "int32"]], reserved: [5] };
const v2NoReserve = { fields: v2.fields, reserved: [] };
const v2Reused = { fields: [...base, [5, "seats_free", "int32"], [6, "platform", "int32"]], reserved: [] };

const arrival = { stop_id: "VJP04", route: "VJP-BGK", bus_number: "KA28F4417", eta_seconds: 420, platform: 6, seats_free: 38 };
const camel = (msg) => Object.fromEntries(Object.entries(msg).map(([k, v]) => [k.replace(/_([a-z])/g, (_, c) => c.toUpperCase()), v]));

console.log("Part 1: varints and tags");
for (const n of [1, 150, 300]) console.log(`  ${String(n).padEnd(20)} ${hex(encodeVarint(n))}`);
const minusOne = encodeVarint(-1);
console.log(`  ${"-1 as int32".padEnd(20)} ${hex(minusOne)} (${minusOne.length} bytes)`);
console.log(`  ${"-1 as sint32".padEnd(20)} ${hex(encodeVarint(zigzag(-1)))}`);
for (const [num, wire] of [[1, 2], [15, 0], [16, 0]]) console.log(`  ${`tag field ${num} wire ${wire}`.padEnd(20)} ${hex(encodeVarint((num << 3) | wire))}`);

console.log("\nPart 2: one arrival as JSON and as Protobuf");
const json = Buffer.from(JSON.stringify(camel(arrival)), "utf8");
const proto = encode(v2, arrival);
console.log(`  JSON     ${json.length} bytes ${json.toString("utf8")}`);
console.log(`  Protobuf ${proto.length} bytes ${hex(proto)}`);
for (const [num, name, type] of v2.fields) console.log(`    field ${num} ${name.padEnd(12)} wire ${WIRE[type]}  ${hex(encodeField(num, type, arrival[name]))}`);
const board = Array.from({ length: 40 }, (_, i) => ({ ...arrival, bus_number: `KA28F${4417 + i * 37}`, eta_seconds: 120 + i * 90, platform: 1 + (i % 8), seats_free: (i * 7) % 52 }));
const boardJson = Buffer.byteLength(JSON.stringify({ arrivals: board.map(camel) }));
const boardProto = board.reduce((sum, a) => {
  const inner = encode(v2, a).length;
  return sum + 1 + encodeVarint(inner).length + inner;
}, 0);
console.log(`  A board of 40 arrivals: JSON ${kb(boardJson)} bytes and Protobuf ${kb(boardProto)} bytes`);

console.log("\nPart 3: a v1 reader gets a v2 message");
const old = decode(v1, proto);
console.log(`  known    ${JSON.stringify(old.msg)}`);
for (const u of old.unknown) console.log(`  skipped  field ${u.num} wire ${u.wire} bytes ${hex(u.raw)}`);
const relayed = encode(v1, { ...old.msg, unknown: old.unknown });
const fresh = decode(v2, relayed).msg;
console.log(`  the v1 relay forwards ${relayed.length} bytes and a v2 reader sees platform ${fresh.platform} and seats_free ${fresh.seats_free}`);

console.log("\nPart 4: field number 5 reused for seats_free");
const reusedBytes = encode(v2Reused, arrival);
console.log(`  new writer sends seats_free 38 as ${hex(encodeField(5, "int32", 38))}`);
const boardRead = decode(v1, reusedBytes).msg;
console.log(`  old board reads delay_minutes ${boardRead.delay_minutes}`);
console.log(`  old board shows "${boardRead.bus_number} to ${boardRead.route} late by ${boardRead.delay_minutes} min"`);

const check = (before, after) => {
  const found = [];
  for (const [num, name, type] of before.fields) {
    const same = after.fields.find(([n]) => n === num);
    if (same && (same[1] !== name || same[2] !== type)) found.push(`number ${num} was ${name} and is now ${same[1]}`);
    if (!same && !after.reserved.includes(num)) found.push(`number ${num} ${name} removed but not reserved`);
  }
  for (const [num, name] of after.fields) if (after.reserved.includes(num)) found.push(`number ${num} is reserved and cannot hold ${name}`);
  return found.length ? `refused: ${found.join(" and ")}` : "ok";
};
const attempt = { fields: [...v2.fields, [5, "seats_free_v2", "int32"]], reserved: [5] };
console.log(`  check v1 to v2 without reserved  ${check(v1, v2NoReserve)}`);
console.log(`  check v1 to the reused schema    ${check(v1, v2Reused)}`);
console.log(`  check v1 to v2 with reserved 5   ${check(v1, v2)}`);
console.log(`  check v2 to a later attempt      ${check(v2, attempt)}`);

console.log("\nPart 5: one unary call on HTTP/2");
const headers = [
  [":method", "POST"],
  [":scheme", "http"],
  [":authority", "arrivals.internal"],
  [":path", "/transit.v1.ArrivalService/GetArrival"],
  ["content-type", "application/grpc"],
  ["te", "trailers"],
  ["grpc-timeout", "300m"],
  ["x-request-id", "req-4417"],
];
for (const [k, v] of headers) console.log(`  ${k.padEnd(14)} ${v}`);
const prefix = [0, ...[24, 16, 8, 0].map((s) => (proto.length >>> s) & 0xff)];
console.log(`  reply DATA     ${hex(prefix)} then ${proto.length} bytes of Protobuf`);
console.log(`  reply trailers grpc-status 0`);

console.log("\nPart 6: a deadline passed down two hops");
const STATUS = { 0: "OK", 4: "DEADLINE_EXCEEDED" };
const HTTP = { 0: 200, 4: 504 };
const hops = [["board-api", 40], ["arrivals", 30]];
const run = (label, deadline, storeCost) => {
  console.log(`  ${label}`);
  let left = deadline;
  let spent = 0;
  let status = 0;
  let storeCalled = false;
  for (const [name, cost] of hops) {
    if (left < cost) {
      console.log(`    ${name} has ${left} ms left and needs ${cost} ms so it fails at once`);
      status = 4;
      break;
    }
    left -= cost;
    spent += cost;
    console.log(`    ${name} spends ${cost} ms and sends grpc-timeout ${left}m`);
  }
  if (status === 0) {
    storeCalled = true;
    if (storeCost <= left) {
      spent += storeCost;
      console.log(`    gps-store answers in ${storeCost} ms`);
    } else {
      spent += left;
      status = 4;
      console.log(`    gps-store needs ${storeCost} ms and is cancelled after ${left} ms`);
    }
  }
  const tail = storeCalled ? "" : " and gps-store was never called";
  console.log(`    grpc-status ${status} ${STATUS[status]} after ${spent} ms and the JSON gateway sends HTTP ${HTTP[status]}${tail}`);
};
run("run A: 300 ms deadline and the store needs 120 ms", 300, 120);
run("run B: 300 ms deadline and the store needs 250 ms", 300, 250);
run("run C: 60 ms deadline", 60, 120);
```

Save the file as grpc_bytes.mjs and run `node grpc_bytes.mjs` in a terminal.

```plaintext
Part 1: varints and tags
  1                    01
  150                  96 01
  300                  ac 02
  -1 as int32          ff ff ff ff ff ff ff ff ff 01 (10 bytes)
  -1 as sint32         01
  tag field 1 wire 2   0a
  tag field 15 wire 0  78
  tag field 16 wire 0  80 01

Part 2: one arrival as JSON and as Protobuf
  JSON     105 bytes {"stopId":"VJP04","route":"VJP-BGK","busNumber":"KA28F4417","etaSeconds":420,"platform":6,"seatsFree":38}
  Protobuf 34 bytes 0a 05 56 4a 50 30 34 12 07 56 4a 50 2d 42 47 4b 1a 09 4b 41 32 38 46 34 34 31 37 20 a4 03 30 06 38 26
    field 1 stop_id      wire 2  0a 05 56 4a 50 30 34
    field 2 route        wire 2  12 07 56 4a 50 2d 42 47 4b
    field 3 bus_number   wire 2  1a 09 4b 41 32 38 46 34 34 31 37
    field 4 eta_seconds  wire 0  20 a4 03
    field 6 platform     wire 0  30 06
    field 7 seats_free   wire 0  38 26
  A board of 40 arrivals: JSON 4,275 bytes and Protobuf 1,437 bytes

Part 3: a v1 reader gets a v2 message
  known    {"stop_id":"VJP04","route":"VJP-BGK","bus_number":"KA28F4417","eta_seconds":420,"delay_minutes":0}
  skipped  field 6 wire 0 bytes 30 06
  skipped  field 7 wire 0 bytes 38 26
  the v1 relay forwards 34 bytes and a v2 reader sees platform 6 and seats_free 38

Part 4: field number 5 reused for seats_free
  new writer sends seats_free 38 as 28 26
  old board reads delay_minutes 38
  old board shows "KA28F4417 to VJP-BGK late by 38 min"
  check v1 to v2 without reserved  refused: number 5 delay_minutes removed but not reserved
  check v1 to the reused schema    refused: number 5 was delay_minutes and is now seats_free
  check v1 to v2 with reserved 5   ok
  check v2 to a later attempt      refused: number 5 is reserved and cannot hold seats_free_v2

Part 5: one unary call on HTTP/2
  :method        POST
  :scheme        http
  :authority     arrivals.internal
  :path          /transit.v1.ArrivalService/GetArrival
  content-type   application/grpc
  te             trailers
  grpc-timeout   300m
  x-request-id   req-4417
  reply DATA     00 00 00 00 22 then 34 bytes of Protobuf
  reply trailers grpc-status 0

Part 6: a deadline passed down two hops
  run A: 300 ms deadline and the store needs 120 ms
    board-api spends 40 ms and sends grpc-timeout 260m
    arrivals spends 30 ms and sends grpc-timeout 230m
    gps-store answers in 120 ms
    grpc-status 0 OK after 190 ms and the JSON gateway sends HTTP 200
  run B: 300 ms deadline and the store needs 250 ms
    board-api spends 40 ms and sends grpc-timeout 260m
    arrivals spends 30 ms and sends grpc-timeout 230m
    gps-store needs 250 ms and is cancelled after 230 ms
    grpc-status 4 DEADLINE_EXCEEDED after 300 ms and the JSON gateway sends HTTP 504
  run C: 60 ms deadline
    board-api spends 40 ms and sends grpc-timeout 20m
    arrivals has 20 ms left and needs 30 ms so it fails at once
    grpc-status 4 DEADLINE_EXCEEDED after 40 ms and the JSON gateway sends HTTP 504 and gps-store was never called
```

Here is what each part of the code does.

1. **encodeVarint and decodeVarint.** Seven bits per byte with BigInt for negative numbers.
2. **encode and decode.** The decoder fills proto3 defaults and keeps unknown fields as raw bytes.
3. **The schemas.** v1 has `delay_minutes` at 5. v2 reserves 5 and adds 6 and 7. The reused schema puts `seats_free` at 5.
4. **check.** A tiny breaking change checker like `buf breaking`.
5. **run.** Each hop subtracts its fixed cost and refuses work it cannot finish.

Notice that a board of 40 arrivals takes 1,437 bytes instead of 4,275. The v1 relay skipped fields 6 and 7 yet forwarded all 34 bytes. Field 5 holding 38 is the same two bytes whatever the schema calls it. In run C the store was never called.

Try these changes yourself.

1. Add an `int32 crowd_level = 8` field to v2 and confirm the v1 reader skips it.
2. Encode an `eta_seconds` of minus 30 and compare its size with the zigzag form.
3. Add a third hop that costs 50 ms and find the smallest deadline that still returns OK.

---

## 12. Common Mistakes

These mistakes break gRPC APIs quietly.

- Giving a deleted field's number to a new field.
- Changing a field type and keeping its number.
- Calls with no deadline or handlers that drop the incoming one.
- Returning INTERNAL for every failure so callers cannot decide whether to retry.
- Business data in metadata where the schema cannot check it.
- Internal gRPC methods exposed to browsers with no gateway.

---

## 13. Interview Questions

These questions test whether you can design with gRPC and not only call it.

| Question | Short Answer |
|---|---|
| What is gRPC? | An RPC framework with a .proto contract and Protobuf messages over HTTP/2. |
| Why is Protobuf smaller than JSON? | Numbers replace field names and integers travel as varints. |
| Why must a field number never be reused? | Old readers decode the new value as the old field with no error. |
| What are the four call types? | Unary and server streaming and client streaming and bidirectional. |
| How does a deadline cross services? | grpc-timeout carries the time left and each server passes it to its own calls. |
| Where does the gRPC status travel? | In the grpc-status trailer. HTTP 200 only means the server answered. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- gRPC starts from a .proto file and generates typed stubs in many languages.
- Protobuf sends field numbers and varints so messages are far smaller than JSON.
- Calls are unary or server streaming or client streaming or bidirectional on their own HTTP/2 streams.
- Deadlines travel in grpc-timeout and every hop passes on only the time left.
- Each call ends with one of 17 status codes in the trailers.
- Add fields freely and reserve every number and name you drop.
- Browsers need gRPC Web or a JSON gateway.

The next lesson **Microservices APIs** looks at where to draw API boundaries between services that talk this way.
