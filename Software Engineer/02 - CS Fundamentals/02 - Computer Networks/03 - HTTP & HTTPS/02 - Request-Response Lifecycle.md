# Request Response Lifecycle

*Computer Networks › HTTP & HTTPS*

Source: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/request-response-lifecycle

*The http-basics topic introduced the request and response as a simple pair, ask then answer. This topic zooms in on everything that genuinely happens around that exchange, the full, real sequence of events from the moment you type a URL to the moment a page actually appears on your screen.*

This topic deliberately ties together material from across this entire course, DNS, TCP, and now HTTP, showing exactly how they all fit together in the correct order for one single, ordinary page load.

![request-response-lifecycle](../images/request-response-lifecycle/1785437678784-293268566.png)

---

## 1. Step One: DNS Lookup

Before anything else can happen at all, the browser needs to know the actual IP address of the server it should connect to. This is exactly the DNS resolution process covered in complete depth in the DNS module, translating the human readable domain name you typed into an actual, usable IP address.

![Step One: DNS Lookup](../images/request-response-lifecycle/1785437678784-730641313.png)

---

## 2. Step Two: TCP Handshake

With the IP address now known, the browser establishes an actual TCP connection to the server, using the three way handshake covered in full in the TCP Deep Dive module. Only once this connection is genuinely established does any real communication become possible.

![Step Two: TCP Handshake](../images/request-response-lifecycle/1785437678786-127680637.png)

---

## 3. Step Three: An Optional TLS Handshake for HTTPS

If the connection is HTTPS, not plain HTTP, an additional TLS handshake happens at this point, before any actual HTTP request is sent, establishing an encrypted channel first. This is covered in complete depth in its own dedicated topic later in this module. For plain HTTP, this step simply does not happen at all, and the flow skips straight to sending the request.

![Step Three: An Optional TLS Handshake for HTTPS](../images/request-response-lifecycle/1785437678787-586125023.png)

> **Two handshakes, not one, for HTTPS**
> 
> It is easy to forget that HTTPS genuinely involves two separate handshakes stacked on top of each other, the TCP handshake first, establishing basic connectivity, then the TLS handshake, establishing encryption, before the actual HTTP conversation even begins.

---

## 4. Step Four: The Actual HTTP Request

Only now, with a working, and possibly encrypted, connection genuinely in place, does the browser actually send the HTTP request itself, exactly the method, path, headers, and optional body structure covered in the http-basics topic.

![Step Four: The Actual HTTP Request](../images/request-response-lifecycle/1785437678787-266695016.png)

---

## 5. Step Five: Server Processing

The server receives the request and figures out exactly what is actually being asked for, perhaps fetching data from a database, running some application logic, or simply reading a static file straight off disk, and builds an appropriate response to send back.

![Step Five: Server Processing](../images/request-response-lifecycle/1785437678788-183007000.png)

> **This is where real application logic lives**
> 
> Everything specific to a particular website or app, checking a database, running business logic, generating personalized content, all happens during this one step. Every earlier step is generic infrastructure any website relies on identically.

---

## 6. Step Six: The HTTP Response

The server sends its response back across the exact same connection, a status code, headers, and typically a body, exactly the structure covered in the http-basics topic, this time flowing in the opposite direction.

![Step Six: The HTTP Response](../images/request-response-lifecycle/1785437678788-391015179.png)

---

## 7. Step Seven: Rendering

Once the response actually arrives, the browser parses its content, HTML, images, scripts, whatever was actually returned, and renders it on screen, finally turning this entire multi step process into the webpage you actually see and interact with.

![Step Seven: Rendering](../images/request-response-lifecycle/1785437679021-722525471.png)

| Step | Repeated for every single resource on a page |
|---|---|
| DNS lookup | Only once per unique domain, then cached, DNS caching topic |
| TCP and TLS handshake | Often reused across multiple requests to the same server |
| HTTP request and response | Once per individual resource, images, scripts, and the page itself each need their own |

---

## 8. The Full Timeline, End to End

Putting every step together in order makes the complete journey concrete: DNS lookup, TCP handshake, an optional TLS handshake for HTTPS, the actual HTTP request, server processing, the HTTP response, and finally rendering. All of this typically happens in well under a second for a well optimized site.

![The Full Timeline, End to End](../images/request-response-lifecycle/1785437679021-805541405.png)

| Stage | What happens | Covered in full at |
|---|---|---|
| DNS lookup | Domain name resolved to an IP address | The DNS module |
| TCP handshake | A reliable connection is established | The TCP Deep Dive module |
| TLS handshake, if HTTPS | An encrypted channel is established | The ssl-tls-handshake topic |
| HTTP request and response | The actual exchange happens | This HTTP and HTTPS module |

---

## 9. Common Mistakes and Key Takeaways

- Assuming the HTTP request is the very first thing that happens, when a DNS lookup and a TCP handshake, and possibly a TLS handshake, all genuinely happen first.
- Forgetting that HTTPS involves two separate handshakes stacked together, TCP then TLS, before the actual HTTP conversation even starts.
- Loading a page is a multi step pipeline: DNS, then TCP, then optionally TLS, then the actual HTTP exchange, then rendering.
- Each stage in this pipeline is covered in its own full depth elsewhere in this course, DNS module, TCP Deep Dive module, and this module own topics.
- This entire sequence typically completes in well under a second for a properly optimized website.

