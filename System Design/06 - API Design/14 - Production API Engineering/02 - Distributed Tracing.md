# Distributed Tracing

*API Design › Production API Engineering*

Source: https://algorithmxlr8.io/api-design/distributed-tracing

Logs tell you what one service saw. When a checkout touches four services you also need to see the whole path and where the time went.

![The gateway starts a root span and passes traceparent to orders. Orders passes it to payments and stock and a collector joins every span into one trace](../images/distributed-tracing/glance.png)

*One header ties every hop into a single trace.*

This lesson covers traces and spans and the W3C traceparent header. It also covers OpenTelemetry and reading a waterfall and sampling and linking traces to logs. The HTTP Headers and Service to Service Communication lessons pointed here for traceparent.

---

## 1. Understanding the Words

Three terms carry this topic.

- **Trace:** The full journey of one request across every service it touches.
- **Span:** One unit of work inside a trace. It has a name and a start time and a duration and a parent span id and attributes.
- **Context propagation:** Passing the trace id and the current span id to the next service in a header.

> 💡 **Think of It Like This**
> 
> A clay idol workshop gives every order one paper tag. The frame maker and the clay worker and the painter each write a line on it with their start time and hours spent. When a buyer asks why an idol came late the owner reads the tag and sees that painting took four days.
> 
> **The tag number is the trace id. Each line on the tag is a span. Handing the tag to the next worker is propagation. Reading the longest line is finding the slow span.**

---

## 2. The traceparent Header

W3C Trace Context defines one header that every service reads and forwards.

```plaintext
traceparent: 00-7d3f1a9c2b4e6f8051a2b3c4d5e6f708-b2b2b2b2b2b2b2b2-01
```

![The traceparent value has four parts: version 00 and a 32 hex trace id and a 16 hex parent span id and flags where 01 means sampled](../images/distributed-tracing/header.png)

*Four fields separated by a hyphen character.*

Each service reads the header and starts a child span with the caller as parent. Then it sends a new header with the same trace id and its own span id. **OpenTelemetry** is the standard SDK and collector that does this for you and exports spans to Jaeger or Zipkin or Grafana Tempo.

---

## 3. Reading the Waterfall

Tracing tools draw spans as bars on a timeline. Children sit under their parent.

![Gateway takes 360 ms and orders 340 ms. Payments starts at 30 ms and takes 310 ms while stock takes only 45 ms](../images/distributed-tracing/waterfall.png)

*The longest leaf bar is where to look first.*

Parents look long because they include their children. Find the longest span with no children. Here payments eats most of the request.

- **Head sampling**
- **Tail sampling**

> **Golden Rule**
> 
> Put the trace id in every log line. One click in the trace then opens the logs for that request.

---

## 4. A Real Story: The Slow Checkout

A tiles store in Silvassa sells to builders online.

> 💡 **Step by Step**
> 
> - Founder Nandini Pawara saw orders above ₹50,000 take 4 seconds.
> - Developer Pritesh Bhoye opened one trace and found a 3.6 second credit check span.
> - He cached the credit limit for ten minutes and checkout fell to 600 ms.

---

## 5. Tracing in Code

The demo passes a traceparent string from gateway to orders and then to payments and stock. It records spans with fixed numbers and prints a waterfall.

The code needs Node.js 18 or newer and uses no packages.

```js
const ROOT_TRACE = "7d3f1a9c2b4e6f8051a2b3c4d5e6f708";
const SPAN_IDS = ["a1a1a1a1a1a1a1a1", "b2b2b2b2b2b2b2b2", "c3c3c3c3c3c3c3c3", "d4d4d4d4d4d4d4d4"];
const spans = [];

const parse = (header) => {
  const [version, traceId, parentId, flags] = header.split("-");
  return { version, traceId, parentId, flags };
};

const startSpan = (name, incoming, start, duration, attrs) => {
  const parent = incoming ? parse(incoming) : null;
  const span = {
    name,
    traceId: parent ? parent.traceId : ROOT_TRACE,
    spanId: SPAN_IDS[spans.length],
    parentId: parent ? parent.parentId : null,
    start,
    duration,
    attrs,
  };
  spans.push(span);
  return `00-${span.traceId}-${span.spanId}-01`;
};

const payments = (tp) => startSpan("payments.charge", tp, 30, 310, { "payment.amount": 2400 });
const stock = (tp) => startSpan("stock.reserve", tp, 30, 45, { "db.table": "stock" });

const orders = (tp) => {
  console.log("orders got   ", tp);
  const out = startSpan("orders.create", tp, 10, 340, { "order.items": 3 });
  console.log("orders sends ", out);
  payments(out);
  stock(out);
};

const gateway = () => {
  const out = startSpan("gateway POST /orders", null, 0, 360, { "http.status": 201 });
  console.log("gateway sends", out);
  orders(out);
};

gateway();

console.log("\nparsed traceparent:", parse(`00-${ROOT_TRACE}-${SPAN_IDS[1]}-01`));

const depth = (s) => (s.parentId ? 1 + depth(spans.find((p) => p.spanId === s.parentId)) : 0);
console.log("\nwaterfall (one mark = 10 ms)");
for (const s of spans) {
  const label = ("  ".repeat(depth(s)) + s.name).padEnd(24);
  const bar = " ".repeat(s.start / 10) + "#".repeat(s.duration / 10);
  console.log(`${label}|${bar.padEnd(37)}| ${s.duration} ms`);
}

const leaves = spans.filter((s) => !spans.some((c) => c.parentId === s.spanId));
const slow = leaves.reduce((a, b) => (b.duration > a.duration ? b : a));
const total = spans[0].duration;
console.log(`\nslowest leaf: ${slow.name} ${slow.duration} ms of ${total} ms (${Math.round((slow.duration / total) * 100)}%)`);
console.log(JSON.stringify({ level: "warn", msg: "slow charge", traceId: slow.traceId, spanId: slow.spanId, ...slow.attrs }));
```

Save the file as distributed_tracing.mjs and run `node distributed_tracing.mjs` in a terminal.

```plaintext
gateway sends 00-7d3f1a9c2b4e6f8051a2b3c4d5e6f708-a1a1a1a1a1a1a1a1-01
orders got    00-7d3f1a9c2b4e6f8051a2b3c4d5e6f708-a1a1a1a1a1a1a1a1-01
orders sends  00-7d3f1a9c2b4e6f8051a2b3c4d5e6f708-b2b2b2b2b2b2b2b2-01

parsed traceparent: {
  version: '00',
  traceId: '7d3f1a9c2b4e6f8051a2b3c4d5e6f708',
  parentId: 'b2b2b2b2b2b2b2b2',
  flags: '01'
}

waterfall (one mark = 10 ms)
gateway POST /orders    |#################################### | 360 ms
  orders.create         | ##################################  | 340 ms
    payments.charge     |   ###############################   | 310 ms
    stock.reserve       |   ####                              | 45 ms

slowest leaf: payments.charge 310 ms of 360 ms (86%)
{"level":"warn","msg":"slow charge","traceId":"7d3f1a9c2b4e6f8051a2b3c4d5e6f708","spanId":"c3c3c3c3c3c3c3c3","payment.amount":2400}
```

Here is what each part does.

1. **parse** splits the header into version and trace id and parent id and flags.
2. **startSpan** keeps the caller trace id and records the caller as parent. It returns a new header with its own span id.
3. Each service function passes that header to the next one like an outgoing HTTP call would.
4. The waterfall indents children and draws one mark per 10 ms.
5. The last line is a log with the trace id and span id so logs and traces join.

Notice the trace id never changes while the parent id moves forward at each hop.

Try these changes yourself.

1. Make stock take 400 ms and watch the slowest leaf change.
2. Set the flags to 00 and skip recording spans that are not sampled.
3. Add a fifth span for a notification call under orders.

---

## 6. Interview Questions

These come up in backend rounds.

| Question | Short Answer |
|---|---|
| What is the difference between a trace and a span? | A trace is one request end to end. A span is one step inside it with a parent. |
| How does context move between services? | Each call carries traceparent with the trace id and the caller span id. |
| Head or tail sampling for catching rare errors? | Tail sampling because it sees the outcome before choosing to keep the trace. |

---

## 7. Quick Revision

Here is the lesson in five lines.

- A trace is one request and a span is one timed step with a parent.
- traceparent carries version and trace id and parent id and flags.
- OpenTelemetry creates and exports spans to Jaeger or Zipkin or Tempo.
- In the waterfall find the longest span with no children.
- Sample at the head or the tail and log the trace id everywhere.

The next lesson **Health Checks** shows how a service tells the platform it is alive and ready.
