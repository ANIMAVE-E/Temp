# Ambassador Pattern

*Master High Level Design › Microservices Patterns*

Source: https://algorithmxlr8.io/hld/ambassador-pattern

A life insurance company in Warangal runs a policy system written fourteen years ago on Java 6. It calls a bank payment gateway and a KYC provider and an SMS vendor. One morning the bank sent a notice. In 90 days every partner must connect with TLS 1.3 and a client certificate or be cut off.

Java 6 cannot speak TLS 1.3. Moving the old system to a modern Java version meant touching 800,000 lines of code and a year of testing. Nobody on the team wanted to change code that handled policy money and that few people still understood. Meanwhile the same system had other gaps. Calls to the KYC provider had no timeouts so a slow provider could hang the app and nobody could see how often those calls failed.

The team placed a small Envoy proxy on the same host as the app. The app now sends plain HTTP to a port on localhost and believes it is talking to the bank. The proxy adds modern TLS and the client certificate and applies timeouts and retries and reports metrics. The project took three weeks and not one line of the old system changed.

![The old policy app on Java 6 sends plain HTTP over localhost to an ambassador on the same host that adds TLS and retries and timeouts and calls the bank gateway with TLS 1.3 and a client certificate as well as a KYC provider and an SMS vendor](../images/ambassador-pattern/overview.png)

*The ambassador handles every outbound call for the app*

This topic explains the **ambassador pattern**. You will learn what an ambassador does and how a call flows through it and which jobs belong in it. You will also learn how it differs from a sidecar and a service mesh and an API gateway. Finally you will see how to keep retries safe and what happens when the ambassador itself fails.

---

## 1. What Is the Ambassador Pattern?

An ambassador is a helper process that runs next to an application and handles its outbound network calls. The application talks to the ambassador as if it were the remote service. The ambassador then deals with the real outside world on its behalf.

The name fits well. A country sends an ambassador abroad to represent it and to deal with local rules and language. The country does not need to learn every local custom. In the same way the application does not need to know about TLS versions or retry rules or where a service lives.

> 💡 **Think of a Visa Agent**
> 
> Applying for a foreign visa means knowing current forms and fees and slot timings and embassy rules. A busy trader does not want to learn all of that. So the trader gives the papers to a visa agent in the same town.
> 
> The agent knows the rules and follows up and tries again if a slot is lost. If the embassy changes a form the trader never hears about it. The trader only deals with the agent.
> 
> **The ambassador is that local agent. The app hands over a simple request and the ambassador handles all the outside complexity.**

---

## 2. Why It Exists

Every service that calls another service needs the same plumbing. These jobs have nothing to do with business logic yet they are hard to get right.

- **Connection security:** TLS versions and certificates and rotation.
- **Resilience:** timeouts and retries and circuit breaking.
- **Service discovery:** finding healthy instances and spreading load across them.
- **Observability:** metrics and logs and trace headers for each call.
- **Protocol changes:** turning one protocol or format into another.

The usual answer is a client library. That works well when all services use one language. It breaks down in a few cases.

| Situation | Why a Library Struggles |
|---|---|
| Old systems | Nobody can safely change or rebuild the code |
| Many languages | Each language needs its own library with the same behaviour |
| Third party software | You do not have the source code |
| Frequent policy changes | Every app must be rebuilt and redeployed to pick up a new rule |

An ambassador moves this logic out of the process and into a separate one. Any language can use it because the app only speaks simple HTTP or TCP to localhost.

---

## 3. How a Call Flows

The ambassador sits on the same machine so the first hop never touches the real network. A call moves through a few steps.

![The app asks the ambassador on localhost to check customer 5521 and the ambassador calls the KYC provider over TLS and gets a 503 then waits 200 ms with jitter and tries again and gets 200 OK which it passes back so the app never saw the failure](../images/ambassador-pattern/retry.png)

*The ambassador retries so the app stays simple*

1. The app sends a request to a local address such as localhost port 9001.
2. The ambassador matches the request to a route and finds healthy targets.
3. It opens or reuses a secure connection and adds any headers or certificates.
4. It applies a timeout and sends the request.
5. On a safe failure it retries with a delay.
6. It records metrics and returns the final answer to the app.

Because the call stays on localhost the extra hop usually costs about a millisecond or less. In return the app code shrinks to one simple call.

---

## 4. Jobs an Ambassador Can Do

Brendan Burns describes three classic uses in his book on distributed system patterns. Modern proxies add several more.

| Job | What It Does | Example |
|---|---|---|
| Sharding client | Hides many shards behind one address | The app sees one Redis and the proxy picks the shard |
| Service brokering | Finds the right backend for each environment | Local test database in dev and a managed one in production |
| Traffic splitting | Sends a copy or a share of calls elsewhere | 10% of calls go to a new version |
| TLS offload | Adds encryption and client certificates | The Warangal bank connection |
| Resilience | Applies timeouts and retries and circuit breakers | Stop calling a failing provider |
| Protocol bridge | Translates between protocols | HTTP from the app to gRPC outside |
| Secret handling | Adds tokens so the app never holds them | API keys for a vendor |

Google's Cloud SQL Auth Proxy is a well known example. The app connects to localhost as if the database were local. The proxy handles identity and encrypted connections to the managed database.

---

## 5. Ambassador Compared With Similar Ideas

Interviewers often ask how these ideas differ. They overlap because all of them move network logic out of application code.

![A client library lives inside each app with one copy per language and needs app redeploys while an ambassador runs next to each app for any language and upgrades alone and an API gateway is shared at the front for inbound traffic and run by one team](../images/ambassador-pattern/places.png)

*Three places where network logic can live*

| Option | Where It Runs | Traffic It Handles | Main Difference |
|---|---|---|---|
| Ambassador | Beside one app | Outbound calls | Acts for the client |
| Sidecar | Beside one app | Any helper job | The general pattern that ambassador is a form of |
| Adapter | Next to one app | Inbound or monitoring output | Makes the app look standard to the outside |
| Service mesh | A sidecar beside every service | Inbound and outbound | Many proxies under one control plane |
| API gateway | Shared at the edge | Inbound from clients | One entry point for the whole system |
| Client library | Inside the app | Outbound calls | Fastest but tied to one language |

Think of it this way. A **sidecar** is the shape and an **ambassador** is one job for that shape. A service mesh is what you get when every service has such a proxy and one control plane manages them all. The **Sidecar Pattern** and **Service Mesh** and **API Gateway Pattern** topics cover those in detail.

---

## 6. Deploying an Ambassador

There are three common ways to run it.

| Deployment | How It Works | Good For |
|---|---|---|
| Container in the same pod | Shares network with the app in Kubernetes | Containers and modern platforms |
| Process on the same host | Runs as a system service beside the app | Virtual machines and old systems |
| One per node | Many apps on a machine share one proxy | Saving memory on crowded nodes |

One ambassador per app gives clean isolation because a bad config affects only that app. The trade off is that a fleet of 500 apps also runs 500 proxies. Each one usually needs about 50 MB of memory and a small share of a CPU core. A shared proxy saves that cost but one failure then hits every app on the node.

### 6.1 When the Ambassador Fails

The ambassador is now on the path of every outbound call. If it crashes the app loses its link to the world. Plan for that.

- **Run it close:** with the same lifecycle as the app so they start and stop together.
- **Start order:** the app should wait until the ambassador is ready.
- **Health checks:** restart a stuck ambassador automatically.
- **Safe reloads:** proxies such as Envoy can load new config without dropping connections.
- **Roll out config slowly:** a bad route pushed everywhere is an outage. Start with one host.

---

## 7. Keeping Retries Safe

Moving retries out of the app makes them easy to switch on. That also makes them easy to misuse.

### 7.1 Only Retry What Is Safe to Repeat

The proxy cannot see your business logic. A GET to check KYC status is safe to repeat. A POST to pay a premium is not safe unless the request carries an idempotency key that the bank honours. Configure retries for each route and leave them off for anything that moves money unless that key exists. The **Idempotency** topic explains the method.

### 7.2 Avoid Retry Storms

When a provider slows down every client retries and the extra traffic makes the slowdown worse. Three settings prevent such a storm.

| Setting | What It Does | Typical Value |
|---|---|---|
| Retry limit | Caps tries for one request | 1 or 2 retries |
| Retry budget | Limits retries as a share of all traffic | About 10 percent |
| Backoff with jitter | Spreads retries over time | 100 ms and up with randomness |
| Circuit breaker | Stops calls to a failing target for a while | Open after repeated failures |

### 7.3 Timeouts Must Line Up

The app needs a timeout longer than the ambassador's full retry plan. If the app gives up after 2 seconds but the ambassador tries three times at 1 second each then the app fails while the ambassador is still working. Set the total budget at the app and let each ambassador try fit inside it.

---

## 8. A Worked Example

Here is the Warangal system in numbers.

> 💡 **Dry Run**
> 
> - **Traffic:** about 400,000 outbound calls a day across the bank and KYC and SMS providers.
> - **Short failures:** about 2 percent of calls fail for a moment. That is 8,000 failures a day that reached users or staff.
> - **One retry:** 2 percent of 2 percent is 0.04 percent. Failures fall from 8,000 to about 160 a day.
> - **Extra traffic:** retries add about 2 percent more calls and that stays well under the 10 percent budget.
> - **Money calls:** payment POST calls retry only because the bank supports an idempotency key. Other POST calls do not retry.
> - **Hanging calls:** the KYC route gets a 3 second timeout. A slow provider now costs one failed check and not a stuck thread.
> - **Added latency:** about 1 ms per call on localhost while bank calls take about 120 ms.
> - **Resources:** two app servers each run one proxy at about 50 MB of memory.
> - **Delivery:** three weeks instead of a year and the bank deadline is met.

| Measure | Old Direct Calls | With an Ambassador |
|---|---|---|
| TLS version to the bank | TLS 1.0 only | TLS 1.3 with a client certificate |
| Failed calls per day | About 8,000 | About 160 |
| Slow provider | Stuck threads | 3 second timeout |
| Visibility | Almost none | Metrics for every route |
| Application code changed | Not applicable | Zero lines |

---

## 9. Real World Examples

Many well known tools work as ambassadors.

| Tool | How It Acts as an Ambassador |
|---|---|
| Envoy | A general proxy used for outbound routing and TLS and retries |
| Cloud SQL Auth Proxy | Local proxy that secures connections to a managed database |
| Twemproxy | Hides many Redis or Memcached shards behind one address |
| mcrouter | Facebook's Memcached router that handles sharding and failover |
| Dapr | A sidecar that gives apps simple local APIs for calling services and state |

---

## 10. Strengths and Limits

The pattern is simple but it is not free.

| Strengths | Limits |
|---|---|
| Works with any language | Adds a small latency per call |
| Old apps gain modern features unchanged | One more process to run and monitor |
| Network logic upgrades on its own | A new failure point on every call |
| One consistent policy across services | Proxy config can grow complex |
| Secrets stay out of app code | Cannot see business meaning of a request |

Use an ambassador for old systems and for mixed language fleets and for shared connection rules. For one language at very low latency a good library may serve you better. If you need this across every service then look at a service mesh instead of managing proxies one at a time.

---

## 11. Common Mistakes

These mistakes turn a helpful proxy into a new source of outages.

- **Retrying everything:** a repeated payment charges a customer twice.
- **Timeouts that do not line up:** the app gives up while retries are still running.
- **No retry budget:** a small slowdown grows into a retry storm.
- **Business logic in the proxy:** rules become hidden in config that developers never read.
- **No monitoring of the ambassador:** a stuck proxy looks like a network problem.
- **Sending plain traffic off the host:** localhost is safe but a remote address is not.
- **Pushing config to all hosts at once:** one bad route stops every outbound call.

---

## 12. Questions Interviewers Ask

The ambassador pattern comes up in discussions of microservices and old system upgrades. These answers cover the usual follow ups.

- **What is the ambassador pattern?** A helper process beside an app that handles its outbound network calls.
- **How is it different from a sidecar?** A sidecar is the general shape and an ambassador is a sidecar focused on outbound calls.
- **How is it different from an API gateway?** A gateway is shared and handles inbound traffic while an ambassador sits beside one client.
- **Why not use a library?** Libraries tie you to a language and need app redeploys while old apps may not be changeable at all.
- **What are the risks of retries in a proxy?** Repeating unsafe calls and creating retry storms.
- **What happens if the ambassador crashes?** The app loses outbound access so it needs health checks and restarts and the same lifecycle as the app.
- **When do you move to a service mesh?** When most services need the same proxy and central control matters.

> **Golden Rule**
> 
> Let the app ask a simple local question and let the ambassador deal with the messy outside world. Retry only what is safe to repeat and watch the ambassador as closely as the app.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Idea | A local proxy handles outbound calls for an app |
| App view | Talks to localhost as if it were the remote service |
| Best for | Old systems and many languages |
| Classic uses | Sharding and service brokering and traffic splitting |
| Extra jobs | TLS and retries and timeouts and metrics |
| Sidecar | The shape while ambassador is the job |
| API gateway | Shared and inbound |
| Service mesh | A proxy beside every service with a control plane |
| Retry rule | Only safe calls with a limit and a budget |
| Timeouts | App budget must cover all retries |
| Risk | A new failure point on every call |
