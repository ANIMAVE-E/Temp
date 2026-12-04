# gRPC Basics

*Computer Networks › Modern Web Communication*

Source: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/grpc-basics

*Every HTTP topic covered so far in this course has been built around paths, methods, and status codes, the standard REST style pattern. gRPC takes a genuinely different approach: instead of thinking in terms of paths and HTTP methods, a client calls a method directly, almost exactly like calling an ordinary function in regular application code.*

This topic introduces gRPC at a foundational level, what makes it genuinely different, and specifically why many real, high volume backend systems choose it for internal service to service communication.

![grpc-basics](../images/grpc-basics/1785437873403-447671642.png)

---

## 1. A Genuinely Different Mental Model

A typical REST API, exactly the pattern covered throughout the http-methods topic, is built around paths and HTTP methods, GET /items, POST /items, and so on. gRPC instead defines actual named methods directly, and calling one over the network feels remarkably close to calling an ordinary function in regular application code, not constructing a URL and picking an HTTP verb at all.

![A Genuinely Different Mental Model](../images/grpc-basics/1785437873405-354670457.png)

---

## 2. Protocol Buffers: A Compact, Efficient Format

Where a typical REST API commonly exchanges data as JSON, readable text but genuinely larger and slower to parse, gRPC instead uses Protocol Buffers, a compact, efficient binary format specifically designed to encode and decode data quickly, with meaningfully smaller messages traveling over the network for the exact same actual data.

![Protocol Buffers: A Compact, Efficient Format](../images/grpc-basics/1785437873405-948845846.png)

---

## 3. Built Directly on HTTP 2

gRPC is built directly on top of HTTP 2, specifically inheriting its multiplexing capability covered in the http-versions topic, letting many separate gRPC calls efficiently share one single underlying connection at once, without one call blocking the others.

![Built Directly on HTTP 2](../images/grpc-basics/1785437873406-624237802.png)

> **A direct, concrete payoff from an earlier topic**
> 
> This is a genuinely concrete, real world example of why HTTP 2 multiplexing, covered as a somewhat abstract improvement in the http-versions topic, actually matters in a real, production system built on top of it.

---

## 4. A Strict, Contract First Design

Before any actual code is written, gRPC requires a strict schema defining every single method and the exact shape of every message up front. Client and server code is then automatically generated directly from that shared schema, guaranteeing both sides always agree on the exact contract, with far less room for the kind of subtle mismatches that can creep into a loosely defined REST API over time.

![A Strict, Contract First Design](../images/grpc-basics/1785437873406-974654744.png)

| Property | A typical REST API | gRPC |
|---|---|---|
| Data format | Commonly JSON, readable text | Protocol Buffers, compact binary |
| Contract enforcement | Often loosely documented | Strictly defined and code generated up front |

---

## 5. Genuine Streaming Support

Beyond a simple request and response, gRPC genuinely supports several real streaming modes. A server can stream many separate responses back over time for one single request. A client can stream many requests over time. Both sides can even stream simultaneously at once, genuinely useful patterns a typical REST request and response exchange does not naturally support at all.

![Genuine Streaming Support](../images/grpc-basics/1785437873407-746516925.png)

| Streaming mode | What it enables |
|---|---|
| Simple request, simple response | The familiar single call and single reply |
| Server streaming | One request, many responses returned over time |
| Client streaming | Many requests sent over time, one final response |
| Bidirectional streaming | Both sides sending and receiving simultaneously |

---

## 6. Why This Combination Genuinely Performs Well

The compact binary encoding means meaningfully less data actually travels over the network. The HTTP 2 foundation means connections are reused efficiently across many calls. Together, this combination genuinely produces lower latency, a real, practical advantage specifically for high volume, internal service to service calls where performance at scale actually matters.

![Why This Combination Genuinely Performs Well](../images/grpc-basics/1785437873407-774629176.png)

> **This matters most at real, meaningful scale**
> 
> For a handful of occasional calls, the performance difference is genuinely negligible. It is specifically at high call volume, many internal services talking constantly, that this combination of advantages actually shows up as a meaningful, measurable difference.

---

## 7. When gRPC Is Actually the Right Choice

For internal service to service calls, especially at high volume with genuine low latency needs, gRPC is a genuinely strong, well suited fit. For public facing APIs that need to be broadly, easily accessible, readable in a browser, callable with simple, ubiquitous tools, a REST API is often the more practical choice, forward pointer to the dedicated rest-vs-grpc topic next in this module for the full comparison.

![When gRPC Is Actually the Right Choice](../images/grpc-basics/1785437873408-486294868.png)

---

## 8. Common Mistakes and Key Takeaways

- Assuming gRPC is simply a faster REST API with no other real differences, when its contract first design and streaming support are genuinely different, not just a performance tweak.
- Assuming gRPC is always the objectively better choice, when a typical REST API broad accessibility and simplicity is often the more practical fit for public facing needs.
- gRPC lets a client call remote methods directly, feeling like an ordinary local function call.
- It uses Protocol Buffers, a compact binary format, rather than typical JSON text.
- It is built directly on HTTP 2, inheriting genuine multiplexing benefits.
- It genuinely supports streaming in either direction, or both at once, beyond a simple request and response.

