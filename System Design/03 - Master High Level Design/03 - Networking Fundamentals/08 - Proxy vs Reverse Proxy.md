# Proxy vs Reverse Proxy

*Master High Level Design › Networking Fundamentals*

Source: https://algorithmxlr8.io/hld/proxy-vs-reverse-proxy

You type a domain into your browser. It needs to send a request somewhere, but where exactly, and on whose behalf? The answer reveals two completely different machines that both happen to share the word proxy, and almost nothing else.

A proxy and a reverse proxy are not variations of the same idea. They solve opposite problems, sit on opposite sides of a connection, and protect opposite parties. This topic covers what each one actually does, the real tools behind them, where the two get genuinely confused, and how to reason about either one cleanly in a system design interview.

---

## 1. The One-Line Difference

![The single question that instantly tells you which kind of proxy you are looking at](../images/proxy-vs-reverse-proxy/1785273895948-304833964.png)

A forward proxy hides the client from the server it is talking to. A reverse proxy hides the servers from the client making the request. Same word, opposite sides, opposite jobs, and almost everything else about tools, configuration, and use cases follows directly from that one distinction.

Every remaining section in this topic is, in a real sense, just an elaboration of this one sentence, once the direction of hiding is settled, the rest is simply which specific problem that direction happens to be useful for solving.

---

## 2. What Is a Forward Proxy

![The client is explicitly configured to use the proxy, and the destination server only ever sees the proxy, never the real client](../images/proxy-vs-reverse-proxy/1785273898169-433791544.png)

A forward proxy sits between a client and the internet, and the client knows about it, it is explicitly configured to send its traffic there. When the client wants to reach any destination, the request goes to the proxy first, the proxy forwards it onward, and the destination server's response comes back through the same path. The destination server never sees the original client at all, only the proxy.

This is the exact configuration a corporate network or a VPN client sets up deliberately, the client's own network settings are changed to point every outbound request at the proxy first, rather than reaching the destination directly.

---

## 3. What Forward Proxies Actually Do

![A forward proxy exists to control, hide, or optimize outbound traffic on the client's own side of the connection](../images/proxy-vs-reverse-proxy/1785273900013-747088268.png)

Every outbound request flowing through one choke point makes content filtering possible, entire categories of sites can be blocked outright, exactly what schools and corporations rely on heavily. Since the destination only sees the proxy's own IP, not the real client's, this is also the foundation of anonymity tools and VPNs, a VPN connection routes your traffic through a forward proxy, making every website believe you are wherever that proxy physically sits.

If hundreds of employees all load the same news homepage each morning, the proxy can fetch it once and serve the cached copy to everyone else, zero additional internet requests for the other users. A proxy located in a specific country also makes requests appear to originate from there, letting a service decide what content to show based on the proxy's location rather than the client's real one. And because every request passes through it, a forward proxy naturally produces a complete log of everything every user did, exactly what compliance requirements in finance and healthcare often mandate.

> **Real Tools**
> 
> Squid, Nginx configured in forward mode, corporate VPN gateways, and Tor, which is essentially a multi-hop forward proxy, are all real, common implementations of this exact pattern.

---

## 4. What Is a Reverse Proxy

![The client has no idea the reverse proxy exists at all, it believes it is talking directly to the website](../images/proxy-vs-reverse-proxy/1785273901638-167644141.png)

A reverse proxy sits between the internet and your own servers. Clients have no idea it exists, they believe they are talking directly to the application. The reverse proxy receives every incoming request, and your actual backend servers live on a private network, entirely unreachable from the public internet on their own, the reverse proxy is the only public-facing component, your infrastructure's actual front door.

This is precisely the opposite orientation from a forward proxy, there the client explicitly opted in and the server was the one kept in the dark, here the server side deliberately hides its own internal structure while the client remains entirely unaware anything sits in between at all.

---

## 5. What Reverse Proxies Actually Do

A reverse proxy distributes incoming requests across a pool of backend servers so no single one drowns under the full load.

![Different algorithms spread load differently, and the right one depends on what the backends actually need](../images/proxy-vs-reverse-proxy/1785273903334-763085644.png)

Round robin distributes requests evenly in sequence. Least connections routes each new request to whichever backend currently has the fewest active connections. IP hash sends the same client consistently to the same backend, useful when a backend still holds some session state locally.

![A crashed backend is detected within seconds, and traffic simply stops flowing to it, invisibly to every user](../images/proxy-vs-reverse-proxy/1785396027097-922600773.png)

If a backend goes down, the proxy's own health checker notices within seconds and stops routing to it entirely, users never see a failed request at all, traffic simply flows to the remaining healthy servers instead.

![The reverse proxy holds the certificate and handles encryption, so backend servers only ever need to speak plain HTTP internally](../images/proxy-vs-reverse-proxy/1785273906596-703681855.png)

Backends can run plain HTTP internally while the reverse proxy alone holds the TLS certificate, performs the HTTPS handshake with the client, decrypts the traffic, and forwards plain HTTP inward. This means exactly one certificate to manage and renew, simpler backend configuration, and the CPU cost of TLS encryption offloaded from every application server onto one dedicated, optimized component.

![A cached response is served directly from the proxy, without the request ever reaching the backend or its database at all](../images/proxy-vs-reverse-proxy/1785273908354-978155973.png)

The proxy can cache backend responses and serve them directly for identical subsequent requests. A product page taking eighty milliseconds to generate from a database can be cached so that, for the next minute, every request for it is served in under a millisecond directly from the proxy's own memory, the database never queried again for that page at all.

![The reverse proxy is the first thing attack traffic hits, and it can absorb and filter most of it before the real origin ever sees a single request](../images/proxy-vs-reverse-proxy/1785273909902-833894802.png)

The reverse proxy is the very first thing malicious traffic reaches, letting it identify and drop harmful patterns, IP blocklists, per-client rate limits, before any of it ever reaches the actual application at all.

![One public domain can quietly front several completely independent backend services, routed purely by URL path](../images/proxy-vs-reverse-proxy/1785273911724-26146074.png)

A reverse proxy can inspect the URL path of an incoming request and route it to entirely different backend services, one domain in front of many independent services, each deployable and scalable completely on its own, with clients never noticing the difference.

> **Real Tools**
> 
> Nginx, HAProxy, Cloudflare, AWS Application Load Balancer, Traefik, and Caddy are all genuine, widely used reverse proxy implementations.

---

## 6. Forward vs Reverse at a Glance

| Property | Forward Proxy | Reverse Proxy |
|---|---|---|
| Sits between | Client and the internet | The internet and backend servers |
| Client awareness | Client is explicitly configured to use it | Client has no idea it exists at all |
| What it hides | The client, from the destination server | The backend servers, from the client |
| Typical flow | Client to proxy to server | Client to proxy to backend servers |
| Common use cases | Content filtering, anonymity, VPNs, compliance logging | Load balancing, TLS termination, caching, DDoS protection |

---

## 7. Real-World Examples

> 🧪 **A Corporate Forward Proxy**
> 
> A company requires all internet traffic to route through a head office proxy first. An employee's browser is configured to send every request there. Opening a blocked site returns a policy notice instantly, the request never leaves the building. Opening an allowed site gets logged, checked against cache, and forwarded, the destination sees only the proxy's IP, never the employee's laptop directly.

> 🧪 **A Reverse Proxy in Front of Three Backends**
> 
> A team runs the same application on three separate servers, with nginx sitting in front on port 443 holding the TLS certificate. Every user believes they are talking directly to the site, nginx terminates HTTPS, forwards plain HTTP to whichever backend currently has the fewest active connections, and if one backend crashes, the health check detects it within seconds and quietly routes everyone else's traffic to the two that remain healthy.

> 🧪 **Reverse Proxying at Massive Scale**
> 
> A domain's DNS points directly at a global edge network with hundreds of points of presence worldwide. Every request is scrubbed for DDoS traffic, rate limited, checked for bot behavior, cached, and TLS-terminated before a single request ever reaches the real origin server, which itself might be one modest instance, made to look like a fortress purely by what sits in front of it.

---

## 8. Where It Gets Subtle

![A load balancer is only one of several things a full reverse proxy typically does](../images/proxy-vs-reverse-proxy/1785273913296-860288031.png)

A load balancer is one of the things a reverse proxy can do, but a reverse proxy usually does considerably more. A pure load balancer only distributes traffic, a reverse proxy also commonly handles TLS termination, caching, path-based routing, authentication, and security, which is exactly why tools like Nginx and HAProxy that do both get the two terms used almost interchangeably in casual conversation.

![Nothing prevents the exact same organization from running both kinds of proxy at once, for entirely different purposes](../images/proxy-vs-reverse-proxy/1785273914953-834812767.png)

A single organization can genuinely run both at once. A corporate proxy filtering outbound employee traffic is a forward proxy, while that same company's own internal tools might sit behind a completely separate reverse proxy. The direction of what is being hidden is what matters, not which specific software happens to be installed, the exact same tool, Nginx, can be configured as either one depending purely on its configuration.

---

## 9. X-Forwarded-For: Recovering the Real Client IP

![Without an explicit header, a backend behind a reverse proxy only ever sees the proxy's own IP, never the real client's](../images/proxy-vs-reverse-proxy/1785273916516-286983639.png)

When a reverse proxy forwards a request to a backend, the backend sees the proxy's own IP as the apparent source, not the real client's. To fix this, the proxy adds an X-Forwarded-For header carrying the genuine client IP, and the backend reads that header whenever it actually needs to know who made the request.

> Without this header, every single line in your backend's own logs would show the reverse proxy's IP, and only the reverse proxy's IP, for every request from every user, making it impossible to distinguish one real client from another after the fact.

The example below simulates exactly the two load balancing algorithms covered earlier, choosing a backend through round robin across six requests, then choosing backends through least connections given three backends with different starting connection counts, showing precisely which backend each new request actually lands on.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        List<String> backends = Arrays.asList("B1", "B2", "B3");

        System.out.println("Round robin assignments:");
        for (int i = 0; i < 6; i++) {
            System.out.println("  Request " + (i + 1) + " -> " + roundRobin(backends, i));
        }

        Map<String, Integer> activeConnections = new LinkedHashMap<>();
        activeConnections.put("B1", 0);
        activeConnections.put("B2", 2);
        activeConnections.put("B3", 1);

        System.out.println("Least connections assignments:");
        for (int i = 0; i < 3; i++) {
            String chosen = leastConnections(backends, activeConnections);
            activeConnections.put(chosen, activeConnections.get(chosen) + 1);
            System.out.println("  Request " + (i + 1) + " -> " + chosen + " (now at " + activeConnections.get(chosen) + " active connections)");
        }
    }

    // Round robin simply cycles through backends in a fixed sequence.
    static String roundRobin(List<String> backends, int requestIndex) {
        return backends.get(requestIndex % backends.size());
    }

    // Least connections always picks the backend with the fewest active
    // connections right now, ties broken by earliest position in the list.
    static String leastConnections(List<String> backends, Map<String, Integer> activeConnections) {
        String best = null;
        int bestCount = Integer.MAX_VALUE;
        for (String backend : backends) {
            int count = activeConnections.get(backend);
            if (count < bestCount) {
                bestCount = count;
                best = backend;
            }
        }
        return best;
    }
}
```

**python**

```python
def round_robin(backends, request_index):
    # Round robin simply cycles through backends in a fixed sequence.
    return backends[request_index % len(backends)]


def least_connections(backends, active_connections):
    # Least connections always picks the backend with the fewest active
    # connections right now, ties broken by earliest position in the list.
    best = None
    best_count = float("inf")
    for backend in backends:
        count = active_connections[backend]
        if count < best_count:
            best_count = count
            best = backend
    return best


def main():
    backends = ["B1", "B2", "B3"]

    print("Round robin assignments:")
    for i in range(6):
        print(f"  Request {i + 1} -> {round_robin(backends, i)}")

    active_connections = {"B1": 0, "B2": 2, "B3": 1}

    print("Least connections assignments:")
    for i in range(3):
        chosen = least_connections(backends, active_connections)
        active_connections[chosen] += 1
        print(f"  Request {i + 1} -> {chosen} (now at {active_connections[chosen]} active connections)")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <map>
#include <string>
#include <climits>
using namespace std;

// Round robin simply cycles through backends in a fixed sequence.
string roundRobin(const vector<string>& backends, int requestIndex) {
    return backends[requestIndex % backends.size()];
}

// Least connections always picks the backend with the fewest active
// connections right now, ties broken by earliest position in the list.
string leastConnections(const vector<string>& backends, map<string, int>& activeConnections) {
    string best = "";
    int bestCount = INT_MAX;
    for (const auto& backend : backends) {
        int count = activeConnections[backend];
        if (count < bestCount) {
            bestCount = count;
            best = backend;
        }
    }
    return best;
}

int main() {
    vector<string> backends = {"B1", "B2", "B3"};

    cout << "Round robin assignments:" << endl;
    for (int i = 0; i < 6; i++) {
        cout << "  Request " << (i + 1) << " -> " << roundRobin(backends, i) << endl;
    }

    map<string, int> activeConnections = {{"B1", 0}, {"B2", 2}, {"B3", 1}};

    cout << "Least connections assignments:" << endl;
    for (int i = 0; i < 3; i++) {
        string chosen = leastConnections(backends, activeConnections);
        activeConnections[chosen]++;
        cout << "  Request " << (i + 1) << " -> " << chosen << " (now at " << activeConnections[chosen] << " active connections)" << endl;
    }

    return 0;
}
```

---

## 10. Transparent Proxies

![A transparent proxy intercepts traffic without the client ever being configured to use it at all](../images/proxy-vs-reverse-proxy/1785396027284-334852360.png)

Every forward proxy covered so far required the client to be explicitly configured to use it. A transparent proxy skips that requirement entirely, the network itself silently redirects traffic through the proxy, and the client never even knows a proxy is involved. Internet service providers and corporate networks sometimes deploy these specifically so that outbound filtering or logging works even for devices no one bothered to configure individually.

---

## 11. Open Proxies: A Real Security Risk

![A proxy that accepts requests from absolutely anyone becomes a tool an attacker can freely route traffic through](../images/proxy-vs-reverse-proxy/1785396027098-53987991.png)

A misconfigured proxy, forward or reverse, that accepts connections from anyone on the internet rather than only its intended users is called an open proxy. Attackers actively scan for these specifically to route malicious traffic through them, hiding their own origin behind someone else's infrastructure entirely. Restricting exactly who is allowed to use a proxy is not an optional hardening step, it is a basic requirement for operating one safely at all.

---

## 12. Sidecar Proxies in Modern Microservices

![In a service mesh, every individual service gets its own dedicated proxy instance rather than sharing one central one](../images/proxy-vs-reverse-proxy/1785273922004-78549275.png)

Modern microservice architectures often push the reverse proxy pattern down to the level of a single service. A sidecar proxy, tools like Envoy are common here, runs alongside every individual service instance, handling that one service's own TLS, retries, and traffic routing, rather than every service sharing one large, central reverse proxy. This is the foundation of what is commonly called a service mesh, applying the exact same reverse proxy ideas covered throughout this topic, just at a much finer, per-service grain.

---

## 13. How This Fits Into a System Design Interview

As soon as a design draws clients hitting servers directly, adding a reverse proxy in between is worth mentioning explicitly, framed as the single entry point handling TLS termination, load balancing across the backend fleet, and a natural place to add DDoS protection later. If the design involves several independent services, auth, payments, search, the reverse proxy is exactly how they get exposed under one public domain without clients ever needing to know which internal port each one actually runs on.

Mentioning that backends run plain HTTP internally while the proxy alone holds the certificate shows a clear understanding of where cryptographic work should actually live. For load balancing choice, round robin or least connections usually fits stateless APIs well, while IP hash or, better still, making sessions themselves stateless through something like signed tokens, avoids relying on sticky sessions at all. A forward proxy is worth raising specifically when the design involves internal employees accessing tools, compliance requirements around outbound logging, or controlling exactly what external services an internal system is allowed to reach.

---

## 14. The One-Line Test

![One question resolves any ambiguity about which kind of proxy you are actually looking at](../images/proxy-vs-reverse-proxy/1785273923653-862974288.png)

Faced with an unfamiliar proxy, ask exactly one question: who is being hidden? If the client is hidden from the server, it is a forward proxy. If the servers are hidden from the client, it is a reverse proxy. Everything else, the specific tools, the exact use cases, the configuration details, follows directly from that single answer.

---

## 15. A Common Mistake: Forgetting X-Forwarded-For

![Every single backend log entry silently shows the same proxy IP for every distinct user, unless the header is explicitly read](../images/proxy-vs-reverse-proxy/1785396027096-322762786.png)

A recurring, easy to miss mistake is deploying a reverse proxy and never configuring the backend to actually read the X-Forwarded-For header. Every log entry then shows the exact same proxy IP for every single request, from every different user, making it impossible to distinguish genuine traffic patterns, investigate abuse, or apply any per-client rate limiting at the application layer at all.

---

## Worked Example

A growing company starts with a single Node.js server directly exposed to the internet. As traffic grows, they add nginx in front, holding the TLS certificate and load balancing across three application servers using least connections. Six months later, they split their monolith into separate auth, payments, and search services, and extend that same nginx configuration to route by URL path, one domain, three independent backends, with no client ever noticing the internal restructuring.

Separately, that same company's internal engineering tools sit behind their own forward proxy, every employee's outbound traffic to external services is logged for a compliance requirement tied to handling financial data, entirely independent of the customer-facing reverse proxy described above.

Years later, as the same company adopts a full microservices architecture with dozens of independently deployed services, they migrate from one shared reverse proxy toward a sidecar proxy running alongside every individual service instance, the same underlying idea, just applied at a much finer grain to match the new architecture's own shape.

---

## Common Mistakes

- Confusing a reverse proxy with a load balancer entirely, when a load balancer is only one of the several things a full reverse proxy typically does
- Forgetting to configure the backend to read the X-Forwarded-For header, losing the real client IP in every log entry
- Assuming a single tool can only ever be one kind of proxy, when the same software, configured differently, can serve as either
- Skipping a reverse proxy entirely in an early design and exposing raw application servers directly to the internet, losing TLS termination, caching, and a natural place to add security later
- Running an open proxy, one that accepts requests from anyone rather than only its intended users, turning your own infrastructure into a tool an attacker can hide behind

---

## Practice

Sketch a small company's network: employees behind a forward proxy for compliance logging, and that same company's customer-facing product behind a reverse proxy handling TLS and load balancing across three backends. Label clearly, on each side of each proxy, exactly who is hidden from whom.

Then design a path-based routing scheme for a single domain fronting four independent services, auth, payments, search, and notifications, deciding the exact URL path prefix each one should own.

Finally, walk through the exact request path a payment request follows from the client through the reverse proxy to a backend, and identify precisely which header the backend needs to check to recover the real client IP for its own fraud detection logic.

---

## Key Takeaway

A forward proxy hides the client from the server, sitting on the client's own side of a connection, used for content filtering, anonymity, and compliance logging. A reverse proxy hides the servers from the client, sitting in front of your own infrastructure, used for load balancing, TLS termination, caching, and DDoS protection. The one question that resolves any confusion between them is simply who is being hidden, and everything else about tools, configuration, and use cases follows directly from that single answer.
