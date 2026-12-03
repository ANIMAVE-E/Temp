# Design WhatsApp

*High Level Design Interview Practice › Real-Time Communication*

Difficulty: **Hard** · Asked: **High** · Companies: Meta, Microsoft, Google · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-whatsapp

## 1. Problem Statement

Think about what actually happens the moment you type a message to a friend and hit send. The app does not dial a phone number and wait for someone to pick up. It does not poll a server every few seconds asking "anything new for me?" Instead, somewhere in the background, your phone has been holding a connection open to a server, quietly, for as long as the app has been running, and the instant you tap send, that message travels down a persistent pipe that was already there, waiting.

That is the problem this document is about: design a real-time messaging platform like **WhatsApp**, one that lets over a billion people exchange text, photos, videos, and voice notes instantly, in one-on-one chats and in groups of up to a few hundred people, whether the recipient's phone is sitting right there unlocked or asleep in someone's pocket on the other side of the world.The naive version of this problem sounds almost like the URL shortener problem restated: accept a piece of data, store it, hand it to someone else later. But messaging breaks that comparison almost immediately, because a redirect service only ever has to answer "where does this short code point," a question with exactly one right answer that never changes. A messaging platform has to answer a much harder, constantly shifting question: "where is this specific human being, right now, at this exact millisecond, so I can hand them a message the instant it exists?" That single question, answered correctly at the scale of a billion concurrent users, is what makes this one of the hardest and most rewarding systems to design in an interview.

Six ideas make this system genuinely distinctive, and each one gets real depth in this document rather than a passing mention: a connection registry that maps every online user to the one specific server holding their live socket, delivery guarantees built around at-least-once semantics plus client-side deduplication, strict per-chat message ordering, the fan-out cost of a single message reaching two hundred people in a group at once, durable offline delivery backed by a push notification handoff, and end-to-end encryption deep enough to explain why the server routing your messages can never actually read them.

---

## 2. Functional Requirements

Before touching a single diagram, it helps to write down, in plain language, everything this system has to actually let a user do. Some of these are obvious the moment you open the app, others only reveal themselves once you start asking what "sending a message" really implies underneath.

### 2.1 The must-haves

- **Send a one-on-one message:** Alice writes something and Bob, whoever and wherever he is, eventually receives it, in the order Alice sent it relative to her other messages in that same chat.
- **Send a group message:** the same guarantee, except now it has to reach every member of a group, which might be two people or two hundred.
- **Deliver messages while offline:** if the recipient is not connected right now, the message must still be waiting for them the moment they reconnect, it cannot simply be dropped.
- **Show delivery state:** the sender needs to know whether a message merely reached the server, actually reached the recipient's device, or was opened and read, the familiar single tick, double tick, and blue tick progression.
- **Send media:** photos, videos, and voice notes need to travel through the system without treating a ten megabyte video the same way as a forty byte text message.
- **Presence:** a chat should be able to show whether the other person is online right now or when they were last seen.

### 2.2 Features that make it a real product

- **Group management:** creating a group, adding and removing members, promoting an admin.
- **Multi-device:** the same account logged into a phone and a linked desktop client at once, both receiving the same messages.
- **Message history sync:** a device that was offline for hours, or a brand new device just logging in, needs a way to catch up on a chat's recent history.
- **Typing indicators and read receipts:** small, low-stakes real-time signals layered on top of the same connection infrastructure that carries actual messages.

Notice something about that second list: every single item on it rides on top of the infrastructure the first list demands. Multi-device sync is a variation on "where is this user's connection," not a separate problem. That is a useful thing to say out loud in an interview, because it shows the must-haves are not a checklist, they are the foundation everything else is built from.

---

## 3. Non-Functional Requirements

Functional requirements describe the verbs. Non-functional requirements describe how well those verbs have to be performed under real load, with real failures, at real scale, and for a messaging platform, these constraints are unusually strict because the product's entire value proposition is trust: people need to believe, without thinking about it, that a message they send will arrive.

### 3.1 Scalability

This system has to comfortably support hundreds of millions of daily active users, tens of millions of concurrent WebSocket connections at any given moment, and tens of billions of messages moving through it every single day. Scale is not a footnote here, it is the entire reason a naive single-server chat application design collapses the moment it meets reality.

### 3.2 Availability

A messaging app that is down is not a minor inconvenience, it is a product people stop trusting within days. Family group chats, work coordination, emergency contact, all of it runs through this system, so the target here sits at the very top end of what is achievable, on the order of four nines, roughly the same bar the URL shortener redirect path held itself to, for the exact same reason: the failure is instantly visible to a confused user.

### 3.3 Reliability

Once a message has been accepted by the server, it must not be lost, ever, even if the recipient does not come online again for a week. Losing a message here is not a performance hiccup, it is the digital equivalent of a letter vanishing in the mail, and it is exactly the kind of failure that erodes trust in a product permanently.

### 3.4 Performance

A message between two people who are both online right now should arrive in well under a second, ideally closer to a couple hundred milliseconds. That number matters because humans notice the difference between "instant" and "a beat behind" in a conversation, the same way you notice a half second of lag on a phone call.

### 3.5 Fault Tolerance

Individual components will fail constantly at this scale, a gateway box will crash with thousands of live sockets on it, a database shard will get slow, a region will have a bad network day. The system has to keep functioning through all of that, degrading gracefully rather than taking the whole product down because one piece had a bad afternoon.

### 3.6 Consistency

Consistency needs are not uniform across this system, and being honest about that is more valuable than pretending everything needs to be strongly consistent. A message must never be silently lost once accepted, that demands strong durability guarantees on the write path. Whether a friend's presence indicator says "online" a second later than reality is completely fine, that is a place eventual consistency is not just acceptable, it is the right engineering choice.

### 3.7 Security

People discuss deeply private things over this system, medical concerns, financial details, relationship problems, business secrets. A messaging platform that cannot credibly promise privacy is a messaging platform nobody serious will use, which is exactly why end to end encryption gets its own deep section later rather than a single sentence here.

### 3.8 Putting numbers on it

Vague adjectives do not survive an interview whiteboard. Here are the concrete targets the rest of this document is designed against.

| Requirement | Target |
|---|---|
| Message delivery latency, both users online | Under 300ms p99 |
| Availability | 99.99%, about 52 minutes of downtime a year |
| Message durability | Zero tolerance for losing an accepted message |
| Average message send throughput | ~230,000/sec |
| Peak delivery event throughput, including group fanout | ~7.4 million/sec |
| Concurrent WebSocket connections at peak | ~75 million |

---

## 4. Clarifying Questions

Jumping straight into boxes and arrows on a problem this familiar is a tempting trap. Asking a handful of sharp questions first signals something an interviewer actually cares about: that you know real requirements are never handed to you complete, and you know exactly which unknowns would change this design the most.

1. "Is this one-on-one messaging only, or do we need group chats too?" Group chats introduce fan-out, a problem that barely exists in the 1:1 case.
2. "Do we need to support media, photos, video, and voice notes, or just text?" Media changes the storage and bandwidth story completely, and argues for a separate upload path.
3. "Does this need to be end-to-end encrypted?" That single answer reshapes what the server is even allowed to do, search, moderation, and backups all depend on it.
4. "How many concurrent users are we targeting, and roughly what is the message volume?" This decides whether the connection gateway tier is a handful of boxes or fifteen hundred of them.
5. "Do we need multi-device support, the same account active on a phone and a desktop client simultaneously?" That changes the connection registry from a simple map into a one-to-many structure.
6. "What happens to a message if the recipient never comes back online, does it expire?" This decides the retention policy for the offline queue.

### 4.1 Why this matters more than it looks like

Every one of those questions changes something structural in the design that follows, not just a cosmetic detail. An interviewer who watches a candidate ask these before drawing anything is watching that candidate behave the way a senior engineer behaves on a real team, where the first version of a spec is never the last word.

---

## 5. Assumptions & Constraints

With no interviewer in the room to answer the questions from Section 4, this document has to commit to a concrete, defensible set of numbers and rules, stated openly, so every later calculation has a fixed and honest starting point.

- **Scale:** 500 million daily active users.
- **Messages per user per day:** 40 on average, across both 1:1 and group chats.
- **Group size:** capped at 256 members, with an average active group size of about 50.
- **Message mix:** roughly 80% of sends are 1:1, 20% are to a group.
- **Message retention on the server:** ciphertext is retained for delivery purposes for up to 30 days if the recipient stays offline that whole time, and is deleted from the server once every device has confirmed delivery, matching how privacy-focused messengers actually operate.
- **Media:** supported, uploaded separately, referenced from the message rather than embedded in it.
- **Encryption:** end to end encrypted by default for both 1:1 and group chats.
- **Multi-device:** supported, a single account can have several simultaneously connected devices.

None of these numbers are sacred. They were chosen to be plausible at the scale a real global messaging product operates at, large enough that "one server" is obviously wrong, grounded enough that the arithmetic in Section 6 produces numbers worth reasoning about rather than either trivially small or absurdly huge.

### 5.1 Why a per-message clientMessageId matters this early

One assumption is worth calling out before it quietly shapes everything downstream: every message a client sends carries a **clientMessageId**, a random identifier generated on the device itself, before the message ever touches the network. It is the single most important design decision in this entire document, because it is what turns "deliver at least once" from a scary phrase into something that behaves, from a user's point of view, exactly like "deliver exactly once." Sections 9, 13, and the code implementation all lean on it directly.

**java**

```java
// Generated client-side, once, before the message is ever sent.
// A UUID is effectively guaranteed unique without any server round trip.
String clientMessageId = java.util.UUID.randomUUID().toString();
```

**python**

```python
import uuid

# Generated client-side, once, before the message is ever sent.
client_message_id = str(uuid.uuid4())
```

**cpp**

```cpp
#include <boost/uuid/uuid.hpp>
#include <boost/uuid/uuid_generators.hpp>
#include <boost/uuid/uuid_io.hpp>

// Generated client-side, once, before the message is ever sent.
boost::uuids::uuid clientMessageId = boost::uuids::random_generator()();
```

---

## 6. Capacity Estimation

This is the section where vague confidence gets replaced with arithmetic, and where the numbers we land on genuinely steer decisions made in every section that follows.

### 6.1 Daily active users and how many messages that means

Start with the assumption from Section 5: 500 million daily active users, each sending about 40 messages a day. Multiply those together and you get **20 billion messages sent per day**, comfortably in the billions-per-day range this kind of platform actually operates at. Convert that into a rate: `20,000,000,000 / 86,400` seconds in a day lands at roughly **231,000 messages sent per second** on average. Real traffic is bursty, so a sane peak estimate multiplies that by three to five, putting peak send throughput somewhere around **700,000 to 1,000,000 messages per second**.

### 6.2 The group chat fanout multiplier

![Twenty percent of messages go to groups, but that slice accounts for the overwhelming majority of actual delivery events once fanout is counted](../images/design-whatsapp/1785229043856-991866460.png)

Here is the number that actually surprises people the first time they compute it. Of the 20 billion messages sent per day, 80% are 1:1, which is 16 billion messages, each needing exactly one delivery. The other 20%, 4 billion messages, go to groups with an average size of 50 members, and each of those needs to be delivered to roughly 49 other people. That is `4,000,000,000 * 49`, which comes out to **196 billion delivery events** from group messages alone. Add the 16 billion 1:1 deliveries and the system is handling roughly **212 billion delivery events a day**, an average of about **2.45 million deliveries per second**, with peak load landing north of **7 million deliveries per second**. Group chats are one fifth of the messages sent and something like 92% of the actual delivery work. That single fact is the entire justification for why Section 8 gives fan-out its own dedicated component rather than folding it into the message service as an afterthought.

### 6.3 Concurrent WebSocket connections and gateway fleet size

![Roughly seventy five million phones hold an open connection at any given peak moment, spread across about fifteen hundred gateway servers](../images/design-whatsapp/1785229045855-982944707.png)

Not all 500 million daily users are connected at the same instant, people's phones sleep, apps get backgrounded, connections drop. A reasonable estimate is that around 15% of daily active users are concurrently connected at any given peak moment, which works out to **75 million simultaneous open WebSocket connections**. A single, well-tuned gateway server built on something like Netty or a similar event-driven runtime can comfortably hold somewhere around 50,000 concurrent idle-ish connections without the kernel or the JVM buckling. Divide 75 million by 50,000 and the fleet needs to be roughly **1,500 gateway servers** at peak, purely to hold sockets open, before a single message has even been routed.

### 6.4 Storage over time

Because messages are deleted from the server once every device confirms delivery, the message store is not growing forever, it is bounded by a rolling window of undelivered and recently delivered content, roughly 30 days of worst case buildup. Assume an average message record, ciphertext plus metadata, weighs in around 1 kilobyte. Thirty days of the full 20 billion messages a day comes to `20,000,000,000 * 30`, which is **600 billion message rows** in the absolute worst case where nothing ever gets cleaned up early, at roughly 1 kilobyte each that is around **600 terabytes**. In practice the real working set is much smaller than that ceiling, because the overwhelming majority of messages are delivered and purged within seconds of being sent, not thirty days later, but sizing for the worst case is what keeps this design honest under load.

### 6.5 Bandwidth

Ingress from message sends: 231,000 messages per second average, each around 1.5 kilobytes including protocol overhead, comes to roughly **345 megabytes per second**, about 2.8 gigabits per second, a genuinely modest number. Egress from delivery fanout tells a very different story: 2.45 million deliveries per second at a similar payload size lands around **3.7 gigabytes per second**, close to 30 gigabits per second on average. That tenfold gap between ingress and egress bandwidth is the fanout multiplier from Section 6.2 showing up again, this time as a network capacity number instead of a request count.

### 6.6 Memory for the connection registry

The connection registry, the structure mapping a userId to the specific gateway and socket holding their live connection, has to hold an entry for every one of those 75 million concurrent connections. Each entry is tiny, maybe 100 bytes: a userId, a gatewayId, a socket identifier, a last heartbeat timestamp. Seventy five million times 100 bytes is about **7.5 gigabytes**, trivially small, comfortably fitting in memory across a small sharded Redis cluster with enormous headroom to spare.

### 6.7 A gut check: what if we are wrong by 10x

Any estimate worth presenting has to survive being wrong. If real peak delivery load came in ten times higher than this section projects, somewhere past 70 million deliveries a second, does the design still hold together? Yes, because every layer in this system, the gateway tier, the fan-out worker pool, the message store shards, was built to scale horizontally from the start. Ten times the load means roughly ten times the machines at each of those layers, not a redesign. The one place that genuinely needs forethought rather than just more hardware is the connection registry, since it has to stay fast and available even as the number of entries it tracks grows by an order of magnitude, which is exactly why Section 18 spends real time on how that store itself gets sharded and replicated.

---

## 7. High-Level Architecture

![Every moving part in one picture: gateways hold live connections, the message service persists and routes, presence tracks who is where, and offline delivery falls back to a durable queue plus a push notification handoff](../images/design-whatsapp/1785229050156-197690273.png)

Here is the idea that shapes everything else in this document, and it is worth sitting with before looking at a single box: sending a message and receiving one are not symmetric operations happening on the same machine, the way an HTTP request and response are. Alice's phone talks to whichever gateway server happened to accept her connection when she opened the app. Bob's phone, if he is even online right now, is talking to a completely different, arbitrarily chosen gateway server somewhere else in the fleet. A message from Alice to Bob has to physically hop across that gap, from one server that has never heard of Bob to the one server, out of fifteen hundred, that happens to be holding his socket.

### 7.1 Reading the full picture left to right

Alice sends a message over her already-open WebSocket connection to Gateway A. Gateway A does not try to figure out where Bob is itself, it simply forwards the authenticated frame to the **message service**, which is the real brain of the write path. The message service persists the message first, durably, before anything else happens, because losing an accepted message is never acceptable. It then asks the **presence service** a single, sharp question: which gateway, if any, currently holds Bob's connection? If the answer is Gateway B, the message service routes the message there and Gateway B pushes it down Bob's live socket. If the answer is nobody, offline, the message gets written into Bob's **offline message queue** and a **push notification** goes out through APNs or FCM to wake his app in the background. Media, meanwhile, never travels this path at all, it goes straight from Alice's phone to blob storage, with only a small reference and thumbnail riding along the real-time message path.

### 7.2 Microservices Architecture

![Each responsibility lives in its own service behind a shared API gateway, and each service owns its own datastore rather than sharing one giant database](../images/design-whatsapp/1785229053427-164385067.png)

Zooming into "the backend" as a single box hides a real decision: this is not one monolithic application, it is a set of narrowly scoped services, each independently deployable, sitting behind a shared **API gateway** that handles authentication and routing once instead of every service reimplementing it. The **connection gateway service** and **message service** you have already met. The **user and auth service** owns accounts, phone verification, and the public identity keys that end-to-end encryption depends on. The **chat and group service** owns group membership and metadata, deliberately separate from message content itself. The **media service** owns uploads and blob storage entirely on its own. Each service owning its own datastore, rather than five services fighting over one shared schema, is what lets the team running the connection gateway ship a fix at three in the morning without ever touching, or even understanding, the group membership schema.

### 7.3 Zooming into the connection gateway tier

![A single message hop: it lands on the sender gateway, a message router asks the connection registry who owns the recipient, then hops to that specific gateway to be pushed over the live socket](../images/design-whatsapp/1785229055414-344472319.png)

This is the piece that makes the whole system tick, and it deserves to be looked at closely rather than glossed over as "networking details." A frame arriving at Gateway A does not know anything about where Bob is, and it should not have to, that lookup is a single job belonging to one component: the **connection registry**. The message router asks it exactly one question, gets back exactly one answer, a gateway id and a socket id, or nothing at all if Bob is offline, and routes accordingly. Notice that persistence happens before the registry lookup in this diagram, not after: the message is durably safe on disk before the system even attempts to figure out how to deliver it, which is precisely the ordering that makes the at-least-once delivery guarantee in Section 13 possible in the first place.

### 7.4 Why a gateway cannot just be a load-balanced REST server

It is worth being explicit about why this tier looks so different from a typical stateless API fleet. A REST server holds no state between one request and the next, any instance can answer any request, and a load balancer is free to send consecutive requests from the same client to entirely different machines without anyone noticing. A connection gateway is the opposite: the moment a client's WebSocket handshake completes on Gateway A, that specific TCP connection lives on Gateway A and nowhere else, for as long as the app stays connected, sometimes for hours. That single fact, that state now lives pinned to one specific machine instead of floating freely across the fleet, is the root cause behind the sticky-session load balancing story in Section 16 and the careful, connection-draining deploy story in Section 27. Nearly every unusual constraint in this design traces back to this one architectural fact.

---

## 8. Core Components

Let's walk through each piece individually and be honest about why it earns its own place in the architecture rather than being a function tucked inside something bigger.

### 8.1 Connection Gateway Service

**What it does:** terminates the client's persistent WebSocket connection, authenticates the handshake once, and acts as the thin, low-latency edge that frames flow through in both directions.

**Why it is separate:** it is the only component in the entire system that has to hold long-lived state, millions of open sockets, in memory. Isolating that concern means the rest of the system can stay stateless and horizontally scale the ordinary way, while only this one tier has to reason about connection lifecycle, heartbeats, and graceful draining.

![A single connection registry entry: a userId maps to exactly which gateway and which socket currently holds that user’s live connection](../images/design-whatsapp/1785229057402-252319836.png)

### 8.2 Presence Service

**What it does:** owns the connection registry itself, the map from userId to the gateway and socket currently holding that user's connection, plus a coarser online, offline, or last-seen status derived from it.

![Every routing decision starts with the same question asked of the presence service: is this user online right now, and if so, where](../images/design-whatsapp/1785229059301-613953653.png)

**Why it is separate:** nearly every other component in this system asks it the same question, "where is this user," dozens or hundreds of times a second per message. Centralizing that lookup, backed by a fast, sharded, replicated in-memory store, means the answer is always fresh and the logic for handling a stale or missing entry lives in exactly one place instead of being duplicated everywhere a routing decision gets made.

### 8.3 Message Service

**What it does:** the orchestrator of the write path. It validates an incoming frame, deduplicates by clientMessageId, assigns a per-chat sequence number, persists the message durably, and decides whether to route it live or hand it off to the offline path.

**Why it is separate:** this is the one place the correctness guarantees of the whole system live, at-least-once delivery, deduplication, and ordering. Keeping that logic in a single well-tested service rather than scattered across gateways is what makes it possible to reason about correctness at all.

### 8.4 Fan-out Workers

![A 1:1 message costs one write and one delivery, a 200 person group message still costs one write but two hundred separate deliveries](../images/design-whatsapp/1785229061177-633679807.png)

**What it does:** takes a single group message and turns it into N individual delivery attempts, one per group member, looking up presence for each and routing accordingly, entirely off of the sender's critical path.

**Why it is separate:** as Section 6.2 showed, fan-out work outweighs 1:1 delivery work by nearly an order of magnitude. Running it as its own horizontally scaled worker pool, consuming from a queue rather than executing inline inside the message service's request handling, means Alice's client gets its SENT acknowledgment back in milliseconds regardless of whether her message is going to one person or two hundred.

### 8.5 Offline Message Queue

**What it does:** a durable, per-user queue holding messages for a recipient who is not currently connected, drained the moment that user's device reconnects.

**Why it is separate:** without it, a message to an offline user would simply have nowhere to go. This component is what turns "the recipient wasn't home" from a delivery failure into a delivery delay, which is the entire difference between a messaging platform people trust and one they do not.

### 8.6 Push Notification Service

**What it does:** a thin integration layer over Apple's APNs and Google's FCM, responsible for waking a backgrounded or closed app so it reconnects and pulls its pending messages.

**Why it is separate:** both push providers have their own quirks, rate limits, retry semantics, and payload size limits, and neither one is under this platform's control. Isolating that integration means a hiccup at Apple's or Google's end degrades one narrow capability instead of threatening message persistence or delivery to already-connected users.

### 8.7 Media Service

![Raw media bytes go straight to blob storage over a separate path, only a tiny reference and thumbnail travel through the real-time message pipe](../images/design-whatsapp/1785229063105-775058147.png)

**What it does:** issues pre-signed upload URLs, stores the raw bytes for photos, videos, and voice notes in blob storage, and generates thumbnails, entirely outside the real-time message path.

**Why it is separate:** a ten megabyte video has no business flowing through the same low-latency pipe carrying forty byte text messages between two people mid-conversation. Splitting media out means the real-time path stays fast and predictable no matter how large the media traffic gets.

### 8.8 Chat & Group Service

**What it does:** owns chat and group metadata, membership lists, roles, and the create, add, and remove operations for groups.

**Why it is separate:** group membership changes are rare compared to message volume, and they need strong consistency, you cannot have two conflicting views of who is in a group. Isolating this from the high-throughput message path lets it be built and reasoned about with a much simpler consistency model.

### 8.9 User & Auth Service

**What it does:** owns accounts, phone number verification, device registration, and the identity and pre-key material that the end-to-end encryption scheme in Section 21 depends on.

**Why it is separate:** authentication has to remain correct and available even when the messaging path itself is under heavy load, and keeping it as its own service means a login storm and a message-sending storm never compete for the same resources.

---

## 9. API Design

Two very different protocols coexist in this system, and conflating them is a common mistake. Anything that is not latency-critical, account setup, fetching chat history, uploading media, is a normal REST API. Anything that is the actual live exchange of messages rides over the persistent WebSocket connection instead, using a small, purpose-built binary or JSON frame protocol, because opening a fresh HTTP connection for every single message would be absurdly wasteful at this scale.

### 9.1 REST APIs for everything that is not real-time

- **POST /v1/auth/verify:** exchanges a phone number and OTP code for a signed, device-bound auth token.
- **POST /v1/devices/register:** registers a device's push token, platform, and public identity key bundle used for encryption.
- **GET /v1/chats/{chatId}/messages?before={timestamp}&limit=50:** paginated history sync, used when a client opens a chat or reconnects after being away.
- **POST /v1/chats:** creates a new 1:1 or group chat.
- **PATCH /v1/chats/{chatId}/participants:** adds or removes members from a group.
- **POST /v1/media/upload:** returns a pre-signed upload URL for the media service, described in Section 8.7.

A concrete example makes the shape clearer. A request to fetch recent history in a chat looks like a completely ordinary paginated REST call, because there is nothing latency-sensitive about scrolling up through history that already happened.

**java**

```java
// GET /v1/chats/{chatId}/messages?before=1719400000000&limit=50
// Response body:
// {
//   "chatId": "chat_alice_bob",
//   "messages": [
//     { "messageId": "m_9231", "senderId": "alice_1", "ciphertext": "...", "sentAt": 1719399991000, "state": "READ" }
//   ],
//   "hasMore": true
// }
```

**python**

```python
# GET /v1/chats/{chatId}/messages?before=1719400000000&limit=50
# Response body:
# {
#   "chatId": "chat_alice_bob",
#   "messages": [
#     { "messageId": "m_9231", "senderId": "alice_1", "ciphertext": "...", "sentAt": 1719399991000, "state": "READ" }
#   ],
#   "hasMore": true
# }
```

### 9.2 The WebSocket message protocol

![A client authenticates once at connect time, the gateway validates the token and registers the connection, everything after that rides the same open socket](../images/design-whatsapp/1785229064951-465581784.png)

Once a client opens its WebSocket connection and authenticates, a small set of frame types cover the entire real-time surface of the product. From client to server: `SEND_MESSAGE` carrying a clientMessageId, a chatId, and ciphertext, `ACK_DELIVERED` and `ACK_READ` carrying a messageId, and a lightweight `PING` used purely to keep the connection alive and let the server detect a dead socket quickly. From server to client: `MESSAGE_DELIVER` pushing a new message down, `RECEIPT_UPDATE` reflecting a state change on a message the client sent earlier, `PRESENCE_UPDATE` for a contact coming online or going offline, and `PONG` answering the heartbeat.

### 9.3 Idempotency and the clientMessageId

Every REST API that creates something, and the `SEND_MESSAGE` frame itself, is designed around the same principle: the client generates a unique id before the operation happens, and the server treats a repeated request carrying the same id as a no-op that simply returns the original result rather than performing the action twice. This is not an optional nicety bolted on for robustness, it is the entire mechanism that makes at-least-once delivery safe, and Section 13 walks through exactly what happens when a network hiccup forces a client to retry a send.

---

## 10. Database Design

![Users have devices and join chats through a participants table, chats contain messages, and each message carries its own per-recipient delivery status](../images/design-whatsapp/1785229066676-215286437.png)

### 10.1 Entities

The **users** table holds account-level identity, including the long-term identity public key used to bootstrap encrypted sessions. **Devices** is a one-to-many table off of users, because a single account can be logged in on a phone and a linked desktop client simultaneously, each device carrying its own push token and platform. **Chats** represents either a 1:1 conversation or a group, and **chat_participants** is the join table connecting users to chats, carrying a role for group admin permissions. **Messages** is the largest and highest-throughput table by far, holding the ciphertext, the sender, the chatId it belongs to, the clientMessageId used for dedup, and a per-chat sequence number used for ordering. **Message_status** tracks delivery state per recipient per message, since a group message needs an independent sent, delivered, and read state for every single member. **Media_objects** holds only references and thumbnails, never raw bytes, matching the split described in Section 8.7.

### 10.2 Indexing

The single most important index in the entire schema is on `(chatId, sequenceNum)` in the messages table, because the single most common query in the whole system is "give me the last 50 messages in this chat, in order," and that index turns it into a fast, sequential range scan instead of a scatter across the table. A secondary index on `clientMessageId` per sender supports the dedup check from Section 9.3 in constant time. Message_status is indexed on `(recipientId, state)` so a reconnecting device can efficiently ask "what is still undelivered to me" without scanning irrelevant rows belonging to other users.

---

## 11. Data Modeling Decisions

### 11.1 SQL versus NoSQL, entity by entity

Not every entity in this system wants the same kind of database, and pretending otherwise usually produces a worse design than picking honestly per entity. The **messages** table is by far the highest write volume, append-mostly, and almost always queried by a single chatId, which is exactly the access pattern a wide-column store like Cassandra or ScyllaDB was built for, so that is what it runs on. **Users**, **devices**, and **chat metadata** are comparatively low volume, need relational integrity, joins, and transactions when a group's membership changes, so a conventional relational database is the better fit there. **Presence**, covered already in Section 8.2, is not really a database at all in the traditional sense, it is a fast, ephemeral, in-memory store like Redis, because it does not need durability beyond a short TTL, it needs raw speed.

### 11.2 Sharding by chat_id

![Every message belonging to the same chat hashes to the same shard, so a whole conversation lives together on one machine](../images/design-whatsapp/1785229068421-390387433.png)

The message store is partitioned by **chatId**, not by userId and not by time. The reasoning is simple once you look at the access pattern: the overwhelming majority of reads against this table are "give me the recent messages in this one specific chat," which is a query that wants every relevant row sitting together on the same shard. Sharding by chatId gives exactly that, a whole conversation's history lives on one machine, turning the hottest query in the system into a fast, local range scan instead of a scatter-gather across dozens of shards.

### 11.3 What sharding by chat_id costs us

No sharding key is free, and this one has a real cost worth naming honestly: a single user's total message history is now scattered across as many shards as they have distinct chats, which would make a query like "show me everything Alice has ever sent, across every conversation" expensive. That query, though, essentially never happens in a real messaging product, nobody scrolls their entire lifetime of messages across every chat at once, they open one conversation at a time. Optimizing for the query that actually happens millions of times a second, at the cost of a query nobody runs, is exactly the right trade to make.

---

## 12. High-Level Data Flow

Pulling the write path and the read path apart cleanly, the way Section 7 already hinted at, makes the whole system much easier to reason about, because the two flows have almost nothing in common beyond sharing a database.

### 12.1 The write flow, sending a message

![A message travels from the sender, through the gateway, into the message service for a dedup check, gets persisted, and only then is a SENT acknowledgment sent back](../images/design-whatsapp/1785229070102-719110.png)

A message enters the system through a client's already-open WebSocket connection, gets forwarded by the gateway to the message service, passes a dedup check against its clientMessageId, gets durably persisted, and only then does the sender receive a SENT acknowledgment, the single grey tick. Everything that happens after that point, routing to a recipient, fan-out, offline queuing, is deliberately decoupled from this flow and does not block it, which is exactly why Alice's send feels instant regardless of how complicated delivering it turns out to be on the other end.

### 12.2 The read flow, opening a chat or syncing history

![Opening a chat checks a small recent-message cache first, only falling through to the sharded message store on a miss](../images/design-whatsapp/1785229071876-648035976.png)

Opening a chat, or a device catching up after being offline, is a straightforward read: check the small recent-messages cache described in Section 14 first, and only fall through to a range query against the sharded message store on a cache miss. This flow is read-heavy and latency-sensitive in a completely different way than the write flow, a user staring at a spinner while a chat loads notices it immediately, so it leans on caching the same way the URL shortener's redirect path did.

---

## 13. Detailed Workflows

Numbers and component diagrams only tell part of the story. Walking through one concrete message, from the moment it is typed to the moment it is read, is what actually proves the design holds together end to end.

### 13.1 Alice sends a message to Bob, who is offline

![The full journey of one message: sent while Bob is offline, queued, pushed via notification, and finally delivered and read once Bob reconnects](../images/design-whatsapp/1785229073703-84608399.png)

Alice types "running late" to Bob and hits send. Her phone generates a clientMessageId, encrypts the text using the session key already established with Bob's device, and sends a `SEND_MESSAGE` frame over her open connection to Gateway A. Gateway A forwards it to the message service, which persists it immediately with state **SENT** and sends an acknowledgment straight back to Alice, her single grey tick appears within a couple hundred milliseconds, well before anyone has even asked where Bob is.

Only after that does the message service ask the presence service where Bob is, and the answer comes back offline, no gateway currently holds his connection. Rather than treating that as a failure, the message service writes the message into Bob's offline queue and asks the push notification service to wake his phone through APNs or FCM. Minutes later, Bob's phone buzzes, the OS wakes the app in the background, and it reconnects, this time landing on Gateway A again purely by chance of load balancing. The moment that connection registers, the message service drains Bob's offline queue, finds the pending message, and delivers it down his freshly opened socket. Bob's client sends back an `ACK_DELIVERED`, the message service updates the stored state to **DELIVERED**, and Alice's client flips to a double grey tick. A little later, Bob actually opens the chat and reads it, his client fires an `ACK_READ`, the state moves to **READ**, and Alice sees the familiar double blue tick, the entire loop closed without either person ever having to refresh or retry anything manually.

### 13.2 What happens when Alice’s acknowledgment gets lost

![A lost SENT acknowledgment leads Alice’s client to retry the exact same clientMessageId, and the dedup check quietly absorbs the duplicate](../images/design-whatsapp/1785229075813-413438183.png)

![The dedup check is the single gate standing between an honest retry and an accidental duplicate message reaching Bob twice](../images/design-whatsapp/1785229077838-416136633.png)

Now consider the failure case that at-least-once delivery exists to handle. Alice sends message m7, the message service persists it and sends back a SENT acknowledgment, but her phone loses signal for a moment and never receives it. From her client's point of view, it genuinely does not know whether m7 made it or not, so after a short timeout, it does the only safe thing: it retries, resending the exact same frame with the exact same clientMessageId. The message service's dedup check recognizes m7 as already persisted, skips writing it a second time, and simply resends the SENT acknowledgment. Alice's client gets its grey tick, Bob never sees a duplicate message, and neither side ever had to know anything went wrong at all.

### 13.3 The receipt state machine

![A message moves through exactly three states in order, SENT, then DELIVERED, then READ, and the ticks on screen are a direct reflection of that state](../images/design-whatsapp/1785229079699-654020982.png)

It is worth stating the state machine explicitly, because the familiar tick marks are not a UI flourish, they are a literal rendering of server-tracked state. **SENT** means the server has durably accepted the message, a single grey tick. **DELIVERED** means at least one of the recipient's devices has actually received it over a live connection, a double grey tick. **READ** means the recipient opened the chat and their client explicitly acknowledged it, a double blue tick. Transitions only ever move forward, never backward, and for a group chat, the client typically shows the most conservative state, delivered only once every member has received it, read only once every member has read it, though some products relax that and show per-member detail instead.

### 13.4 Fanning a message out to a 200 person group

![One write, then a batch presence lookup for every member, splitting the group into an online set delivered immediately and an offline set queued for later](../images/design-whatsapp/1785229081507-336868359.png)

Alice sends a message into a 200 member group. It gets persisted exactly once, keyed by the group's chatId, and she gets her SENT acknowledgment immediately, just like the 1:1 case. But now the message service publishes a fan-out job onto an internal queue rather than trying to deliver to 200 people inline. A pool of fan-out workers picks up that job, asks the presence service for the status of all 200 members in a single batched lookup rather than 200 separate round trips, and splits the group cleanly: say 140 are online right now and get the message pushed immediately across whichever gateways happen to hold their connections, while the remaining 60 get it written into their individual offline queues exactly the way Bob's message was handled in Section 13.1. Alice's phone never waits for any of that, her send felt instant regardless of whether the group had two members or two hundred.

---

## 14. Caching Strategy

### 14.1 What actually gets cached

![Opening a chat checks a small Redis cache of recent messages before ever reaching the sharded message store](../images/design-whatsapp/1785229083485-203822228.png)

Three things in this system genuinely benefit from a cache in front of them. The **last 50 or so messages per active chat** sit in Redis, because opening a chat is one of the most frequent reads in the whole product and the underlying message store, while fast, is still slower and more expensive to hit than memory. **User profile and public key bundles** are cached too, since establishing an encrypted session with someone new means fetching their key material, and that same key bundle gets requested repeatedly as new sessions get established across a user's many contacts. The **connection registry itself**, described in Section 8.2, is really a cache in spirit even though it also functions as a system of record for routing, since a stale or missing entry there is never catastrophic, it just falls back safely to the offline path.

### 14.2 Invalidation and eviction

The recent-messages cache is append-only in the common case, a new message in a chat gets pushed onto the cached list and the oldest entry gets trimmed off, a simple fixed-length structure that never needs a complicated invalidation strategy. The profile and key-bundle cache uses a standard time-based TTL with explicit invalidation on the rare event that a user rotates their keys or updates their profile, since correctness matters more there than for chat history. Both caches degrade safely: a miss simply costs one extra trip to the underlying store, never an incorrect answer.

---

## 15. Message Queues & Asynchronous Processing

It is worth stating plainly what might already be obvious by this point: this entire system is, at its architectural core, a message queue with a chat interface bolted on top. Nearly every interesting piece of it, fan-out, offline delivery, push notifications, is fundamentally about durably queuing work and processing it asynchronously, so this section deserves real weight rather than a passing mention.

### 15.1 Where a queue sits in this design

![The message service produces work onto a chat-partitioned topic, and a pool of fan-out workers consumes it](../images/design-whatsapp/1785229085387-274499433.png)

Three distinct queues do real work here. A **fan-out queue** carries group delivery jobs from the message service to the fan-out worker pool, exactly as walked through in Section 13.4. An **offline delivery queue**, one logical queue per user, holds messages waiting for a recipient who is not currently connected, and gets drained the instant that user reconnects. A **push dispatch queue** decouples the act of deciding "this user needs a push notification" from the actual, sometimes slow or rate-limited, call out to APNs or FCM.

### 15.2 Producer and consumer design

The message service is the producer for both the fan-out queue and the offline queue, writing to them as a direct consequence of the persistence and routing decisions from Section 13. Consumers, the fan-out workers and the push dispatch workers, are simple, stateless, horizontally scalable pools that pull work, process it, and acknowledge completion, scaling independently of the gateway tier based purely on queue depth rather than connection count.

### 15.3 Retries and dead lettering

![A failed delivery job retries with exponential backoff a handful of times before landing in a dead letter queue for manual or automated inspection](../images/design-whatsapp/1785229087265-125074425.png)

A delivery job can fail for reasons that have nothing to do with the message itself, a downstream push provider having a bad minute, a transient network blip to a specific gateway. Every consumer retries a failed job a bounded number of times, typically five, with exponential backoff between attempts so a struggling downstream dependency does not get hammered harder by the retries meant to help it recover. A job that still fails after those attempts, commonly caused by something genuinely wrong like an expired device push token, lands in a dead letter queue rather than being silently dropped or retried forever, where it can be inspected, and in the push token case, trigger a cleanup of that stale registration.

---

## 16. Load Balancing Strategy

### 16.1 Why WebSocket load balancing is not like REST load balancing

![A WebSocket connection gets balanced exactly once, at handshake time, then stays pinned to that one gateway for its entire lifetime](../images/design-whatsapp/1785229089021-802071532.png)

A REST load balancer makes a fresh decision on every single request, and it is free to send two consecutive requests from the same client to two entirely different backend instances without anyone ever noticing. A connection gateway breaks that assumption completely: once a client's WebSocket handshake lands on Gateway A, every single frame for that connection, for the entire life of that session, has to go to Gateway A, because that is physically where the socket lives. There is no way to transparently hand a live TCP connection off to a different machine mid-flight. That is what people mean by a **sticky session**, and it is not a preference here, it is a hard constraint imposed by how TCP and WebSockets work.

### 16.2 Two tiers: connect-time and always-on

The load balancing story here actually has two distinct layers doing two different jobs. At **connect time**, a standard layer 4 or layer 7 load balancer picks which gateway a new WebSocket handshake lands on, typically using something close to round robin or least-connections, and that decision matters a lot because it is the only chance the system ever gets to balance that particular connection's load. After that single decision, the load balancer is essentially out of the picture for that connection's entire lifetime, all subsequent traffic for it flows directly, or through a lightweight pass-through, straight to the gateway that accepted the handshake. This is fundamentally different from the REST path, where the load balancer touches every single request, not just the first one.

---

## 17. Scaling Strategy

### 17.1 Horizontal scaling the gateway tier

![As concurrent connection count rises, an auto-scaling group simply adds more gateway instances to absorb it](../images/design-whatsapp/1785229090785-943094624.png)

The gateway tier scales the same way it was sized in Section 6.3: more connections means more boxes, in a straightforward horizontal relationship. Because gateways are pinned-state rather than stateless, scaling up is easy, a new instance simply starts accepting fresh connections, but scaling down requires the careful connection-draining process described in Section 27, since you cannot simply terminate a box holding tens of thousands of live sockets.

### 17.2 Scaling the message and fan-out tier

The message service and the fan-out worker pool are ordinary stateless services in the traditional sense, and scale on a completely different signal than the gateway tier: throughput and queue depth rather than connection count. A sudden spike in group message volume, a viral moment in a large group, can be absorbed by adding more fan-out workers without touching the gateway fleet at all, because those two tiers scale along entirely independent axes.

### 17.3 Auto-scaling signals

Each tier auto-scales on the metric that actually predicts its load. The gateway tier scales on concurrent connection count and file descriptor usage. The message and fan-out tiers scale on queue depth and processing latency. The database layer scales, as covered in Section 18, on a slower, more deliberate cycle tied to storage growth and shard hot-spotting rather than instantaneous request bursts.

---

## 18. Database Scaling

### 18.1 Replication

![Every shard has a leader plus follower replicas, so losing one machine never means losing that slice of data](../images/design-whatsapp/1785229092426-982369158.png)

Every message store shard is replicated, a leader handling writes with a small number of followers kept in sync behind it, so the loss of a single machine never risks losing a slice of chat history. Reads that can tolerate a few milliseconds of staleness, like history sync on reconnect, can be served from a follower to spread load, while the write path always goes to the leader to preserve the durability guarantee from Section 3.3.

### 18.2 Sharding and resharding

Sharding by chatId, as decided in Section 11.2, uses consistent hashing across the shard ring rather than a simple modulo scheme, specifically so that adding new shards as the system grows only requires moving a small fraction of chats to new homes, instead of reshuffling the entire dataset the way a naive modulo-based scheme would force.

### 18.3 Multi-region

![Users connect to their nearest region for low latency, and the two regions replicate across the wire to stay reachable from either side](../images/design-whatsapp/1785229093949-113973271.png)

A gateway connection is always regional, a user in Mumbai connects to the nearest region, not one on the other side of the planet, purely for latency reasons. The message store, however, has to remain reachable across regions, because two people chatting might live in entirely different parts of the world. The practical approach is regional message store clusters with cross-region replication, so a message written in the US region for a chat involving an APAC-based recipient still ends up durably available close to where that recipient will eventually reconnect, trading a small amount of replication lag for the ability to keep every region serving its local users at low latency.

---

## 19. Consistency & Availability

### 19.1 CAP, applied honestly to two different subsystems

![Presence leans toward availability and eventual consistency, message persistence leans toward consistency and durability](../images/design-whatsapp/1785229095551-849062234.png)

It is a mistake to answer "is this system CP or AP" as if the whole thing has to pick one side. The **presence and connection registry subsystem** deliberately leans **AP**, favoring availability, because a slightly stale answer to "is Bob online" costs at most one wasted delivery attempt that safely falls back to the offline queue, never a correctness violation. The **message persistence path**, on the other hand, leans **CP** for the specific act of acknowledging a send, the system will not tell Alice her message is SENT until it is durably written, even if that means a slightly slower acknowledgment during a partition, because losing an accepted message is the one failure mode this entire design refuses to accept.

### 19.2 Ordering versus availability

![Messages within one chat carry a strictly increasing sequence number assigned by whichever shard owns that chat](../images/design-whatsapp/1785229097175-329295822.png)

Strict ordering only needs to hold within a single chat, never globally across the whole system, and that scoping is what keeps it affordable. Because every message in a given chat is persisted by whichever single shard owns that chatId, as decided in Section 11.2, assigning a monotonically increasing sequence number is a purely local operation with no cross-shard coordination required. The trade-off worth naming honestly: a burst of messages into the same chat within the same instant briefly serializes through that single shard's write path to preserve order, a small, deliberate sacrifice of raw parallelism in exchange for a guarantee users would immediately notice the absence of, messages appearing to a reader in a different order than the sender actually typed them.

---

## 20. Reliability & Fault Tolerance

### 20.1 A gateway crashes with thousands of live sockets on it

![Every socket on a crashed gateway drops at once, and a jittered reconnect spreads those clients back across the healthy fleet instead of overwhelming it](../images/design-whatsapp/1785396013271-259607789.png)

This is one of the most instructive failure scenarios in the entire system, worth walking through in an interview even if nobody asks directly. Gateway 14 crashes, and every one of the roughly 50,000 sockets it was holding drops simultaneously. Each of those clients detects the disconnect and attempts to reconnect, but if all 50,000 retried at the exact same instant, they would slam the load balancer and whichever gateways happen to catch them with a sudden, correlated spike, a self-inflicted denial of service. The fix is **jittered exponential backoff**, each client waits a randomized amount of time before its first retry, spreading 50,000 simultaneous reconnect attempts into a smoothed-out wave over a few seconds instead of a single spike. Meanwhile, presence entries for those users go stale until either a heartbeat TTL expires or the new connection simply overwrites the old mapping, and any message routed to them in that window safely falls into the offline queue path rather than being lost, exactly the graceful degradation Section 3.5 asked for.

### 20.2 Disaster recovery

Beyond a single machine failing, the design has to survive a whole region having a bad day. Cross-region replication of the message store, described in Section 18.3, means a regional outage can be handled by promoting a replica in a healthy region and redirecting affected users' gateway connections there, at the cost of some replication lag translating into a small window of potentially delayed messages, never lost ones, since durability was never compromised on the write path in the first place.

---

## 21. Security Considerations

### 21.1 Authentication and authorization

![A phone number and OTP exchange produces a signed token, validated once when the WebSocket connection is established, not on every single frame](../images/design-whatsapp/1785229100455-435028703.png)

A user authenticates once, via phone number and OTP, to obtain a signed, device-bound token. That token is presented once, at WebSocket handshake time, and validated then, not re-checked on every single frame that flows over the connection afterward, since re-validating a signature on every one of hundreds of millions of frames per second would be a needless tax on the hottest path in the system. Authorization is enforced server-side on every write regardless of encryption, the message service checks that the sender is actually a participant in the target chat before persisting anything, a check that has nothing to do with reading content and everything to do with preventing someone from injecting messages into a conversation they were never part of.

### 21.2 End to end encryption, in depth

![An initial key agreement establishes a shared root key, and every subsequent message ratchets that key forward into a fresh, single-use key](../images/design-whatsapp/1785229102103-868309116.png)

This is the section that most separates a serious messaging design from a toy one, so it is worth genuine depth. Two devices that have never talked before first perform a key agreement, conceptually similar to the Signal protocol's **X3DH**, Extended Triple Diffie-Hellman, exchange, producing a shared secret neither the server nor anyone eavesdropping on the wire could derive on their own. From that shared secret, both sides derive a starting **root key**, and this is where the **double ratchet** idea comes in: every single message that follows advances the key material forward, deriving a fresh, single-use symmetric key for that one message alone, and periodically performing a new Diffie-Hellman step that ratchets the root key itself forward too. The payoff is two distinct and valuable properties. **Forward secrecy** means that if an attacker somehow compromises a device's current key material, they gain nothing about messages sent before that point, since those messages were encrypted with keys that no longer exist anywhere. **Post-compromise security** means the reverse, once the ratchet advances again after a compromise, future messages are protected again too, even without the user doing anything special. Group chats extend this with something called **Sender Keys**, where each member establishes one key that every other member can use to decrypt that sender's messages, so encrypting a group message costs roughly one encryption operation regardless of group size, rather than one separate pairwise encryption per recipient, which is what would happen if a group of 200 tried to reuse the pairwise ratchet directly.

### 21.3 What the server can and cannot do because of this

The server routes ciphertext it has no ability to read, full stop, and that single fact has real, unavoidable product consequences worth stating plainly rather than glossing over. **Server-side search** across message content is simply impossible, if search is a feature at all, it has to run entirely on-device, over content the client has already decrypted locally, with any index it builds staying local too. **Automated content moderation** of message bodies is equally impossible, which is exactly why real encrypted messaging platforms lean on metadata signals instead, sending rate, group report volume, spam-pattern detection on unencrypted routing information, rather than content scanning. **Rich link previews** for a shared URL have to be generated client-side too, since the server never sees the URL to fetch a preview for it itself. None of this is a gap in the design, it is the direct and honest trade-off of choosing real end-to-end encryption, and being able to explain it clearly is exactly the kind of depth that separates a strong system design answer from a shallow one.

### 21.4 Rate limiting and DDoS protection

![Every connection carries its own send-rate budget, requests within it flow through, requests over it get throttled before they ever reach the message service](../images/design-whatsapp/1785229103731-937193796.png)

Each connection carries a per-connection send-rate limit at the gateway edge, protecting the message service from a single compromised or buggy client flooding the system. Separately, the gateway edge enforces per-IP connection-attempt rate limits, protecting against a flood of new handshake attempts, and critically, that handshake path is kept isolated from the already-established data path, so a burst of new connection attempts during an attack degrades the ability to accept new connections without ever threatening the millions of already-live, already-authenticated sockets currently carrying real conversations.

---

## 22. Monitoring & Observability

![Every gateway emits metrics into a central aggregator, which feeds both live dashboards and an alerting pipeline](../images/design-whatsapp/1785229105316-708989682.png)

### 22.1 What to log

Every frame that moves through the system is logged with a correlation id, the messageId or clientMessageId, so a single message's entire journey, from the sender's gateway, through persistence, through routing or queuing, to final delivery and read receipt, can be reconstructed from logs across every service it touched. This is invaluable when a user reports "my message never arrived," turning a vague complaint into a traceable, debuggable sequence of events.

### 22.2 Metrics that actually matter here

- **Concurrent connections per gateway:** a sudden drop signals a crash, a sudden rise on one box signals imbalanced load balancing.
- **Message delivery latency, p50 and p99:** the direct measure of whether Section 3.4's performance target is actually being met.
- **Fan-out queue depth and consumer lag:** the earliest possible warning sign that group message delivery is falling behind.
- **Push notification delivery success rate:** a proxy for whether offline users are actually being woken up reliably.

### 22.3 Tracing and alerting

Distributed tracing spans follow a message across the gateway, message service, presence lookup, and fan-out worker boundaries, making it possible to see exactly which hop added latency on a slow send rather than guessing. Alerts fire on queue lag crossing a threshold, on delivery success rate dropping below the SLA, and on any gateway's connection count changing abruptly enough to suggest a crash rather than ordinary traffic variation.

---

## 23. Bottlenecks & Single Points of Failure

![The presence service sits on the critical path of every routing decision, and a single viral group chat can turn one shard unusually hot](../images/design-whatsapp/1785229106994-814787453.png)

### 23.1 The presence service

Every single routing decision in the system depends on a presence lookup, which makes it, if built naively as one unsharded instance, the most dangerous single point of failure in the whole design. The mitigation is twofold: run it as a sharded, replicated in-memory cluster rather than a single box, and, just as importantly, design every caller to treat a presence lookup failure or timeout as "assume offline" rather than an error that blocks the send. That second choice means a presence outage degrades the system to slightly slower, queue-based delivery for everyone, never a total failure.

### 23.2 A single viral group chat

Because sharding is by chatId, one extremely large or unusually active group chat, one that suddenly goes viral inside a company or a country, can create a hot shard, all of that chat's write traffic landing on one machine no matter how many shards exist elsewhere. Capping group size, as Section 5 already does at 256 members, bounds the worst case, and the fan-out work itself, unlike the underlying storage, is always parallelized across the whole worker pool regardless of which single shard owns the data.

### 23.3 An imbalanced gateway fleet

If connection-time load balancing is naive, a subtle skew can build up over time where a handful of gateways end up holding disproportionately more connections than others, eventually pushing them past their comfortable capacity while neighboring boxes sit half idle. Connection-count-aware load balancing at handshake time, rather than simple round robin, keeps the fleet balanced as it grows and shrinks.

---

## 24. Trade-Offs

Every non-trivial decision in this document quietly rejected an alternative. Making those rejected alternatives explicit is worth more in an interview than the decision itself, because it proves the choice was made on purpose.

| Decision | Chosen approach | Alternative considered | Why the alternative lost |
|---|---|---|---|
| Delivering a new message | Server pushes it down an open connection | Client polls periodically for new messages | Polling adds latency and wastes battery and bandwidth on empty checks at this scale |
| Offline delivery | Durable per-user queue plus push notification | Pure pub/sub with no persistence | A pure pub/sub message with no subscriber simply vanishes, which breaks the durability requirement in Section 3.3 |
| Message store sharding key | chatId | userId | userId sharding scatters a single conversation across two shards whenever sender and recipient hash differently, breaking the fast single-shard read pattern |
| Message ordering scope | Strict per-chat only | Strict global ordering across the whole system | Global ordering needs a single coordinating sequencer, an immediate scalability ceiling nobody at this scale can afford |

---

## 25. Cost Optimization

### 25.1 Connections per dollar

![Two independent cost levers: how many connections a single gateway box can hold, and how cheaply media storage scales with tiering and a CDN](../images/design-whatsapp/1785229108840-461338648.png)

The single biggest lever on gateway fleet cost is how many connections a single box can hold, since that number directly divides the fleet size computed in Section 6.3. A well-tuned event-driven runtime holding 50,000 connections per box is a reasonable, achievable baseline, but it is worth knowing the real ceiling is much higher, real production messaging systems built on connection-dense runtimes like Erlang have reported holding well over a million connections on a single machine, which shows that the number of boxes in this tier, and therefore its cost, is much more a function of software architecture than raw hardware spend.

### 25.2 Media storage

Storage cost for media is dominated by raw bytes, not request count, so the usual levers apply: aggressive CDN caching for popular or repeatedly forwarded media, and tiering older, rarely accessed media into cheaper cold storage classes after a retention window, all made possible precisely because Section 8.7 kept media entirely out of the hot real-time message path.

### 25.3 Offline queue retention

Capping undelivered offline messages at 30 days, as assumed in Section 5, bounds an otherwise unbounded storage liability, since a message for a user who genuinely never returns would otherwise sit in storage forever for no benefit to anyone.

---

## 26. Edge Cases

### 26.1 A phone flapping in and out of a subway tunnel

![A brief disconnect starts a short grace period timer rather than immediately marking a user offline, absorbing normal network flakiness](../images/design-whatsapp/1785229110510-614465264.png)

![A dropped reconnect attempt simply gets retried with jittered backoff until it lands successfully](../images/design-whatsapp/1785229112168-423675719.png)

Bob rides the subway, his phone loses and regains signal every thirty seconds as the train passes through tunnels. Naively marking him offline the instant his socket drops, and online again the instant he reconnects, would fire a storm of presence updates and, worse, could trigger a redundant push notification for a message that would have been delivered live within seconds anyway. A short grace period before a connection drop is treated as a real "offline" transition absorbs this kind of flapping cleanly, and reconnect attempts themselves use the same jittered backoff described in Section 20.1 so a train full of phones losing signal at once does not create its own miniature reconnect storm.

### 26.2 Traffic spikes on New Year’s Eve

Predictable annual spikes, midnight local time rolling across every timezone one after another, produce a wave of message volume many multiples above an ordinary day's peak, a pattern real messaging platforms explicitly plan capacity around every year. Because the timezone rollover is predictable in advance, pre-scaling the gateway and fan-out tiers ahead of each region's midnight, rather than relying purely on reactive auto-scaling, is the difference between a smooth night and a painful one.

### 26.3 Partial fan-out failure

A fan-out job for a 200 member group delivers to 100 members successfully before the worker processing it crashes. Because the job itself, not just the underlying message, is tracked durably in the fan-out queue rather than only living in a worker's in-memory state, a replacement worker picks up the same job and resumes, and because delivery to an individual recipient is itself idempotent, the fact that some of the first 100 might be retried causes no harm, they simply receive a delivery attempt for a message they may have already gotten, deduplicated the same way described in Section 13.2.

### 26.4 Alice sees delivered but Bob never actually got it

In rare races, a delivery acknowledgment can get out of sync with reality, perhaps a network blip after Bob's device sent its ACK_DELIVERED but before it actually rendered the message. The self-healing mechanism here is the same history sync flow from Section 12.2: any client, on reconnect, always asks "give me everything after the last message id I know about for this chat," which means even a missed real-time update gets corrected the next time that device talks to the server, without needing any special-cased reconciliation logic.

---

## 27. Production Considerations

### 27.1 Deploying the gateway tier without dropping sockets

![A new gateway version first takes a small slice of fresh connections in a canary pool before earning a full rollout](../images/design-whatsapp/1785229113751-740571058.png)

Deploying a new version of the gateway service cannot be a simple rolling restart, because killing a box outright drops every socket it holds, exactly the failure scenario walked through in Section 20.1, except deliberately self-inflicted. The correct approach is **connection draining**: a box being retired stops accepting new handshakes immediately, but keeps serving its existing connections until they naturally close or a bounded drain window expires, at which point remaining clients are nudged to reconnect, landing on the new version elsewhere in the fleet.

### 27.2 Protocol versioning

Because a staged rollout means old and new gateway code, and old and new client app versions, are inevitably running side by side for a period of time, every WebSocket frame carries a version field, and both gateways and clients are built to tolerate frames from an adjacent version rather than assuming perfect lockstep across the entire fleet at every moment.

### 27.3 Staged rollout

New gateway builds first take a small percentage, typically around 5%, of fresh connections in a canary pool, monitored closely against the delivery latency and success rate metrics from Section 22 before being promoted to the full fleet, with an automatic rollback trigger if those metrics regress during the canary window.

---

## 28. Future Improvements

This document deliberately scoped itself to the core messaging problem, but a handful of natural extensions build directly on the infrastructure already described here, rather than requiring anything fundamentally new.

- **Voice and video calling:** a genuinely different problem, real-time media relay and NAT traversal rather than store-and-forward messaging, but it would reuse the same connection registry to find a callee and the same signaling channel to set up the call.
- **Disappearing messages:** a natural extension of the retention policy already described in Section 5, just with a much shorter, user-configurable window.
- **Broadcast channels reaching tens of thousands of subscribers:** the fan-out model in Section 8.4 would need real rethinking at that scale, since batching and read-replica fan-out start to matter more than per-recipient delivery.
- **Client-side encrypted search:** a local index built and queried entirely on-device, respecting the constraint laid out in Section 21.3.
- **True multi-region active-active writes:** today's design keeps writes regional with cross-region replication, a more ambitious future version could allow low-latency local writes in every region simultaneously.

---

## 29. Follow-Up Questions

An interviewer who liked this design will almost always push into one of these next, and having a real answer ready, not a rehearsed one, is what separates a strong session from a merely adequate one.

- "How would you add typing indicators?" A lightweight, unpersisted frame type riding the same WebSocket connection, deliberately never durably stored since losing one is harmless.
- "How does multi-device work without breaking end-to-end encryption?" Each device has its own identity key and its own ratchet session with every contact, so a message gets encrypted once per recipient device rather than once per recipient account.
- "How would you detect spam without reading message content?" Behavioral and metadata signals, sending rate anomalies, a burst of new-chat creation, high report volume from recipients, never content inspection.
- "What changes for a channel with a hundred thousand subscribers instead of a two hundred person group?" Fan-out at that scale usually shifts from a push-to-everyone model toward a pull or CDN-backed broadcast model, since actively pushing to a hundred thousand sockets for one post stops being the right lever.
- "How do you handle a user blocking another user?" A check in the message service's authorization step, alongside the chat-membership check from Section 21.1, silently drops or rejects messages from a blocked sender before they are ever persisted.

---

## 30. Final Architecture Diagram

![The complete system: gateways holding live sockets, a message service coordinating persistence and routing, presence and offline queuing bridging the gap when a recipient is not connected, and group fanout, media, and monitoring all riding alongside](../images/design-whatsapp/1785229115425-682864964.png)

Pull back far enough and every earlier section is really an elaboration on this one picture. A message enters through a gateway holding a persistent connection (Section 7), gets durably persisted and dedup-checked by the message service (Sections 9 and 13), gets routed live or queued for later based on a presence lookup (Sections 8 and 19), fans out to potentially hundreds of recipients when the chat is a group (Sections 6 and 13), and falls back to a push notification handoff whenever the recipient is not there to receive it directly (Section 8.6). Every number in Section 6 exists to justify why this shape needs fifteen hundred gateways and a horizontally scaled fan-out tier instead of a handful of application servers, and every trade-off in Section 24 exists to explain why it looks exactly like this instead of something simpler.

---

## Complete Code Implementation

Everything up to this point described the shape of the system. This section makes the single most distinctive piece of it, connection tracking and at-least-once delivery with deduplication, concrete with real, working code across Java, Python, and C++. These are not pseudocode sketches, each one compiles and runs standalone, and together they implement the exact flow walked through in Section 13.

### ConnectionRegistry

The foundation everything else in this section depends on: a thread-safe map from a userId to exactly which gateway and socket currently holds that user's live connection, described conceptually back in Section 8.1 and Section 8.2.

**java**

```java
import java.util.concurrent.ConcurrentHashMap;
import java.util.Optional;

public class ConnectionRegistry {

    // A tiny immutable record of exactly where one user's live socket lives.
    public static class Connection {
        public final String gatewayId;
        public final String socketId;
        public final long lastHeartbeatMillis;

        public Connection(String gatewayId, String socketId, long lastHeartbeatMillis) {
            this.gatewayId = gatewayId;
            this.socketId = socketId;
            this.lastHeartbeatMillis = lastHeartbeatMillis;
        }
    }

    // In production this map is a sharded, replicated Redis cluster, not a
    // single JVM's memory, but the semantics it exposes are exactly this.
    private final ConcurrentHashMap<String, Connection> userToConnection = new ConcurrentHashMap<>();

    public void register(String userId, String gatewayId, String socketId) {
        userToConnection.put(userId, new Connection(gatewayId, socketId, System.currentTimeMillis()));
    }

    public void heartbeat(String userId) {
        Connection existing = userToConnection.get(userId);
        if (existing != null) {
            userToConnection.put(userId, new Connection(existing.gatewayId, existing.socketId, System.currentTimeMillis()));
        }
    }

    public void deregister(String userId) {
        userToConnection.remove(userId);
    }

    // A user only counts as online if a heartbeat has been seen recently,
    // which is what lets a crashed gateway's stale entries self-expire.
    public Optional<Connection> lookup(String userId, long staleAfterMillis) {
        Connection connection = userToConnection.get(userId);
        if (connection == null) return Optional.empty();
        boolean isStale = System.currentTimeMillis() - connection.lastHeartbeatMillis > staleAfterMillis;
        return isStale ? Optional.empty() : Optional.of(connection);
    }

    public static void main(String[] args) {
        ConnectionRegistry registry = new ConnectionRegistry();
        registry.register("bob_42", "gateway-A", "socket-8842");

        Optional<Connection> found = registry.lookup("bob_42", 30_000);
        System.out.println("Bob is on: " + (found.isPresent() ? found.get().gatewayId : "offline"));

        Optional<Connection> unknown = registry.lookup("carol_7", 30_000);
        System.out.println("Carol is on: " + (unknown.isPresent() ? unknown.get().gatewayId : "offline"));
    }
}
```

**python**

```python
import time
from dataclasses import dataclass
from threading import Lock
from typing import Optional


@dataclass
class Connection:
    # A tiny immutable record of exactly where one user's live socket lives.
    gateway_id: str
    socket_id: str
    last_heartbeat_millis: int


class ConnectionRegistry:
    def __init__(self):
        # In production this is a sharded, replicated Redis cluster, not a
        # single process's memory, but the semantics it exposes are the same.
        self._user_to_connection = {}
        self._lock = Lock()

    def register(self, user_id, gateway_id, socket_id):
        with self._lock:
            self._user_to_connection[user_id] = Connection(gateway_id, socket_id, int(time.time() * 1000))

    def heartbeat(self, user_id):
        with self._lock:
            existing = self._user_to_connection.get(user_id)
            if existing is not None:
                self._user_to_connection[user_id] = Connection(
                    existing.gateway_id, existing.socket_id, int(time.time() * 1000)
                )

    def deregister(self, user_id):
        with self._lock:
            self._user_to_connection.pop(user_id, None)

    def lookup(self, user_id, stale_after_millis) -> Optional[Connection]:
        # A user only counts as online if a heartbeat has been seen recently,
        # which is what lets a crashed gateway's stale entries self-expire.
        with self._lock:
            connection = self._user_to_connection.get(user_id)
            if connection is None:
                return None
            is_stale = int(time.time() * 1000) - connection.last_heartbeat_millis > stale_after_millis
            return None if is_stale else connection


if __name__ == "__main__":
    registry = ConnectionRegistry()
    registry.register("bob_42", "gateway-A", "socket-8842")

    found = registry.lookup("bob_42", 30_000)
    print(f"Bob is on: {found.gateway_id if found else 'offline'}")

    unknown = registry.lookup("carol_7", 30_000)
    print(f"Carol is on: {unknown.gateway_id if unknown else 'offline'}")
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

// A tiny immutable record of exactly where one user's live socket lives.
struct Connection {
    string gatewayId;
    string socketId;
    long long lastHeartbeatMillis;
};

class ConnectionRegistry {
public:
    void registerConnection(const string& userId, const string& gatewayId, const string& socketId) {
        lock_guard<mutex> guard(mtx);
        userToConnection[userId] = Connection{gatewayId, socketId, nowMillis()};
    }

    void heartbeat(const string& userId) {
        lock_guard<mutex> guard(mtx);
        auto it = userToConnection.find(userId);
        if (it != userToConnection.end()) {
            it->second.lastHeartbeatMillis = nowMillis();
        }
    }

    void deregister(const string& userId) {
        lock_guard<mutex> guard(mtx);
        userToConnection.erase(userId);
    }

    // A user only counts as online if a heartbeat has been seen recently,
    // which is what lets a crashed gateway's stale entries self-expire.
    optional<Connection> lookup(const string& userId, long long staleAfterMillis) {
        lock_guard<mutex> guard(mtx);
        auto it = userToConnection.find(userId);
        if (it == userToConnection.end()) return nullopt;
        bool isStale = (nowMillis() - it->second.lastHeartbeatMillis) > staleAfterMillis;
        return isStale ? nullopt : optional<Connection>(it->second);
    }

private:
    unordered_map<string, Connection> userToConnection;
    mutex mtx;

    static long long nowMillis() {
        return chrono::duration_cast<chrono::milliseconds>(
            chrono::system_clock::now().time_since_epoch()).count();
    }
};

int main() {
    ConnectionRegistry registry;
    registry.registerConnection("bob_42", "gateway-A", "socket-8842");

    auto found = registry.lookup("bob_42", 30000);
    cout << "Bob is on: " << (found.has_value() ? found->gatewayId : "offline") << endl;

    auto unknown = registry.lookup("carol_7", 30000);
    cout << "Carol is on: " << (unknown.has_value() ? unknown->gatewayId : "offline") << endl;
    return 0;
}
```

### PresenceService

A thin layer over the connection registry that answers the one question every routing decision needs answered, described conceptually in Section 8.2: is this user online, and if so, exactly where.

**java**

```java
import java.util.Optional;

public class PresenceService {

    private static final long STALE_AFTER_MILLIS = 30_000;

    private final ConnectionRegistry connectionRegistry;

    public PresenceService(ConnectionRegistry connectionRegistry) {
        this.connectionRegistry = connectionRegistry;
    }

    public boolean isOnline(String userId) {
        return connectionRegistry.lookup(userId, STALE_AFTER_MILLIS).isPresent();
    }

    // Returns the specific gateway holding this user's connection, or empty
    // if they are offline, which callers treat as "route to the offline path".
    public Optional<String> gatewayFor(String userId) {
        return connectionRegistry.lookup(userId, STALE_AFTER_MILLIS)
            .map(connection -> connection.gatewayId);
    }

    public static void main(String[] args) {
        ConnectionRegistry registry = new ConnectionRegistry();
        registry.register("bob_42", "gateway-A", "socket-8842");
        PresenceService presenceService = new PresenceService(registry);

        System.out.println("Bob online: " + presenceService.isOnline("bob_42"));
        System.out.println("Bob's gateway: " + presenceService.gatewayFor("bob_42").orElse("none"));
        System.out.println("Carol online: " + presenceService.isOnline("carol_7"));
    }
}
```

**python**

```python
class PresenceService:
    STALE_AFTER_MILLIS = 30_000

    def __init__(self, connection_registry):
        self._connection_registry = connection_registry

    def is_online(self, user_id) -> bool:
        return self._connection_registry.lookup(user_id, self.STALE_AFTER_MILLIS) is not None

    def gateway_for(self, user_id):
        # Returns the specific gateway holding this user's connection, or None
        # if they are offline, which callers treat as "route to the offline path".
        connection = self._connection_registry.lookup(user_id, self.STALE_AFTER_MILLIS)
        return connection.gateway_id if connection else None


if __name__ == "__main__":
    from connection_registry import ConnectionRegistry  # co-located module in a real service

    registry = ConnectionRegistry()
    registry.register("bob_42", "gateway-A", "socket-8842")
    presence_service = PresenceService(registry)

    print(f"Bob online: {presence_service.is_online('bob_42')}")
    print(f"Bob's gateway: {presence_service.gateway_for('bob_42') or 'none'}")
    print(f"Carol online: {presence_service.is_online('carol_7')}")
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

// Assume ConnectionRegistry and Connection from the previous file are
// available here via a shared header in a real build.

class PresenceService {
public:
    explicit PresenceService(ConnectionRegistry& registry) : connectionRegistry(registry) {}

    bool isOnline(const string& userId) {
        return connectionRegistry.lookup(userId, STALE_AFTER_MILLIS).has_value();
    }

    // Returns the specific gateway holding this user's connection, or empty
    // if they are offline, which callers treat as "route to the offline path".
    optional<string> gatewayFor(const string& userId) {
        auto connection = connectionRegistry.lookup(userId, STALE_AFTER_MILLIS);
        if (!connection.has_value()) return nullopt;
        return connection->gatewayId;
    }

private:
    static constexpr long long STALE_AFTER_MILLIS = 30000;
    ConnectionRegistry& connectionRegistry;
};

int main() {
    ConnectionRegistry registry;
    registry.registerConnection("bob_42", "gateway-A", "socket-8842");
    PresenceService presenceService(registry);

    cout << "Bob online: " << boolalpha << presenceService.isOnline("bob_42") << endl;
    cout << "Bob's gateway: " << presenceService.gatewayFor("bob_42").value_or("none") << endl;
    cout << "Carol online: " << boolalpha << presenceService.isOnline("carol_7") << endl;
    return 0;
}
```

### OfflineMessageQueue

A durable, per-user queue holding messages for a recipient who is not currently connected, drained the instant they reconnect, matching the flow walked through in Section 13.1.

**java**

```java
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;

public class OfflineMessageQueue {

    public static class QueuedMessage {
        public final String messageId;
        public final String chatId;
        public final String ciphertext;

        public QueuedMessage(String messageId, String chatId, String ciphertext) {
            this.messageId = messageId;
            this.chatId = chatId;
            this.ciphertext = ciphertext;
        }
    }

    // In production this is a durable, per-user partition in a wide-column
    // store, not an in-memory list, but the enqueue/drain contract is the same.
    private final ConcurrentHashMap<String, List<QueuedMessage>> queuesByUser = new ConcurrentHashMap<>();

    public void enqueue(String userId, QueuedMessage message) {
        queuesByUser.computeIfAbsent(userId, k -> Collections.synchronizedList(new ArrayList<>())).add(message);
    }

    // Drains and clears the queue atomically, so a message is never handed
    // out twice even if drain is called again before delivery finishes.
    public List<QueuedMessage> drain(String userId) {
        List<QueuedMessage> pending = queuesByUser.remove(userId);
        return pending == null ? Collections.emptyList() : pending;
    }

    public static void main(String[] args) {
        OfflineMessageQueue queue = new OfflineMessageQueue();
        queue.enqueue("bob_42", new QueuedMessage("m1", "chat_alice_bob", "<ciphertext>"));
        queue.enqueue("bob_42", new QueuedMessage("m2", "chat_alice_bob", "<ciphertext>"));

        List<QueuedMessage> drained = queue.drain("bob_42");
        System.out.println("Delivered on reconnect: " + drained.size() + " messages");

        List<QueuedMessage> drainedAgain = queue.drain("bob_42");
        System.out.println("Second drain finds: " + drainedAgain.size() + " messages");
    }
}
```

**python**

```python
from collections import defaultdict
from dataclasses import dataclass
from threading import Lock


@dataclass
class QueuedMessage:
    message_id: str
    chat_id: str
    ciphertext: str


class OfflineMessageQueue:
    def __init__(self):
        # In production this is a durable, per-user partition in a wide-column
        # store, not an in-memory dict, but the enqueue/drain contract is the same.
        self._queues_by_user = defaultdict(list)
        self._lock = Lock()

    def enqueue(self, user_id, message: QueuedMessage):
        with self._lock:
            self._queues_by_user[user_id].append(message)

    def drain(self, user_id):
        # Drains and clears the queue atomically, so a message is never handed
        # out twice even if drain is called again before delivery finishes.
        with self._lock:
            pending = self._queues_by_user.pop(user_id, [])
            return pending


if __name__ == "__main__":
    queue = OfflineMessageQueue()
    queue.enqueue("bob_42", QueuedMessage("m1", "chat_alice_bob", "<ciphertext>"))
    queue.enqueue("bob_42", QueuedMessage("m2", "chat_alice_bob", "<ciphertext>"))

    drained = queue.drain("bob_42")
    print(f"Delivered on reconnect: {len(drained)} messages")

    drained_again = queue.drain("bob_42")
    print(f"Second drain finds: {len(drained_again)} messages")
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct QueuedMessage {
    string messageId;
    string chatId;
    string ciphertext;
};

class OfflineMessageQueue {
public:
    void enqueue(const string& userId, const QueuedMessage& message) {
        lock_guard<mutex> guard(mtx);
        queuesByUser[userId].push_back(message);
    }

    // Drains and clears the queue atomically, so a message is never handed
    // out twice even if drain is called again before delivery finishes.
    vector<QueuedMessage> drain(const string& userId) {
        lock_guard<mutex> guard(mtx);
        auto it = queuesByUser.find(userId);
        if (it == queuesByUser.end()) return {};
        vector<QueuedMessage> pending = std::move(it->second);
        queuesByUser.erase(it);
        return pending;
    }

private:
    unordered_map<string, vector<QueuedMessage>> queuesByUser;
    mutex mtx;
};

int main() {
    OfflineMessageQueue queue;
    queue.enqueue("bob_42", QueuedMessage{"m1", "chat_alice_bob", "<ciphertext>"});
    queue.enqueue("bob_42", QueuedMessage{"m2", "chat_alice_bob", "<ciphertext>"});

    auto drained = queue.drain("bob_42");
    cout << "Delivered on reconnect: " << drained.size() << " messages" << endl;

    auto drainedAgain = queue.drain("bob_42");
    cout << "Second drain finds: " << drainedAgain.size() << " messages" << endl;
    return 0;
}
```

### MessageDeliveryService

The orchestrator itself, implementing exactly the flow from Section 13: dedup by clientMessageId, persist durably, look up presence, and either deliver live or fall back to the offline queue plus a push notification.

**java**

```java
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;

public class MessageDeliveryService {

    public enum State { SENT, DELIVERED, READ }

    public static class Message {
        public final String messageId;
        public final String chatId;
        public final String senderId;
        public final String recipientId;
        public final String ciphertext;
        public State state;

        public Message(String messageId, String chatId, String senderId, String recipientId, String ciphertext) {
            this.messageId = messageId;
            this.chatId = chatId;
            this.senderId = senderId;
            this.recipientId = recipientId;
            this.ciphertext = ciphertext;
            this.state = State.SENT;
        }
    }

    private final PresenceService presenceService;
    private final OfflineMessageQueue offlineQueue;

    // Dedup index: clientMessageId -> messageId already persisted for it.
    // This is what makes retrying a send safe, exactly as walked through
    // in Section 13.2.
    private final ConcurrentHashMap<String, String> seenClientMessageIds = new ConcurrentHashMap<>();
    private final ConcurrentHashMap<String, Message> messageStore = new ConcurrentHashMap<>();
    private int nextMessageId = 1;

    public MessageDeliveryService(PresenceService presenceService, OfflineMessageQueue offlineQueue) {
        this.presenceService = presenceService;
        this.offlineQueue = offlineQueue;
    }

    // Returns the persisted message. Safe to call twice with the same
    // clientMessageId, the second call returns the original without
    // creating a duplicate or re-triggering delivery side effects.
    public synchronized Message send(String clientMessageId, String chatId, String senderId,
                                      String recipientId, String ciphertext) {
        String existingMessageId = seenClientMessageIds.get(clientMessageId);
        if (existingMessageId != null) {
            return messageStore.get(existingMessageId);
        }

        String messageId = "m" + (nextMessageId++);
        Message message = new Message(messageId, chatId, senderId, recipientId, ciphertext);
        messageStore.put(messageId, message);
        seenClientMessageIds.put(clientMessageId, messageId);

        route(message, recipientId);
        return message;
    }

    private void route(Message message, String recipientId) {
        Optional<String> gateway = presenceService.gatewayFor(recipientId);
        if (gateway.isPresent()) {
            deliverLive(message, gateway.get());
        } else {
            offlineQueue.enqueue(recipientId,
                new OfflineMessageQueue.QueuedMessage(message.messageId, message.chatId, message.ciphertext));
            triggerPushNotification(recipientId);
        }
    }

    private void deliverLive(Message message, String gatewayId) {
        // In production this hops to the recipient's specific gateway over
        // an internal RPC, exactly as shown in the gateway message hop diagram.
        System.out.println("Delivering " + message.messageId + " live via " + gatewayId);
        message.state = State.DELIVERED;
    }

    private void triggerPushNotification(String recipientId) {
        System.out.println("Recipient " + recipientId + " offline, push notification queued");
    }

    public void markDelivered(String messageId) {
        Message message = messageStore.get(messageId);
        if (message != null) message.state = State.DELIVERED;
    }

    public void markRead(String messageId) {
        Message message = messageStore.get(messageId);
        if (message != null) message.state = State.READ;
    }

    public static void main(String[] args) {
        ConnectionRegistry registry = new ConnectionRegistry();
        PresenceService presenceService = new PresenceService(registry);
        OfflineMessageQueue offlineQueue = new OfflineMessageQueue();
        MessageDeliveryService deliveryService = new MessageDeliveryService(presenceService, offlineQueue);

        // Bob is offline: falls back to the offline queue plus a push notification.
        Message m1 = deliveryService.send("client-uuid-1", "chat_alice_bob", "alice_1", "bob_42", "<ciphertext>");
        System.out.println("First send state: " + m1.state);

        // Alice's client retries the exact same send after a lost ack.
        Message m1Retry = deliveryService.send("client-uuid-1", "chat_alice_bob", "alice_1", "bob_42", "<ciphertext>");
        System.out.println("Retry returns same messageId: " + (m1.messageId.equals(m1Retry.messageId)));

        // Bob reconnects, presence gets registered, a new send now delivers live.
        registry.register("bob_42", "gateway-A", "socket-8842");
        Message m2 = deliveryService.send("client-uuid-2", "chat_alice_bob", "alice_1", "bob_42", "<ciphertext>");
        System.out.println("Second send state: " + m2.state);
    }
}
```

**python**

```python
from dataclasses import dataclass
from enum import Enum
from threading import Lock
from typing import Dict


class State(Enum):
    SENT = "SENT"
    DELIVERED = "DELIVERED"
    READ = "READ"


@dataclass
class Message:
    message_id: str
    chat_id: str
    sender_id: str
    recipient_id: str
    ciphertext: str
    state: State = State.SENT


class MessageDeliveryService:
    def __init__(self, presence_service, offline_queue):
        self._presence_service = presence_service
        self._offline_queue = offline_queue
        # Dedup index: client_message_id -> message_id already persisted for it.
        # This is what makes retrying a send safe, exactly as walked through
        # in Section 13.2.
        self._seen_client_message_ids: Dict[str, str] = {}
        self._message_store: Dict[str, Message] = {}
        self._next_message_id = 1
        self._lock = Lock()

    def send(self, client_message_id, chat_id, sender_id, recipient_id, ciphertext) -> Message:
        # Safe to call twice with the same client_message_id, the second
        # call returns the original without creating a duplicate or
        # re-triggering delivery side effects.
        with self._lock:
            existing_message_id = self._seen_client_message_ids.get(client_message_id)
            if existing_message_id is not None:
                return self._message_store[existing_message_id]

            message_id = f"m{self._next_message_id}"
            self._next_message_id += 1
            message = Message(message_id, chat_id, sender_id, recipient_id, ciphertext)
            self._message_store[message_id] = message
            self._seen_client_message_ids[client_message_id] = message_id

        self._route(message, recipient_id)
        return message

    def _route(self, message: Message, recipient_id):
        gateway_id = self._presence_service.gateway_for(recipient_id)
        if gateway_id is not None:
            self._deliver_live(message, gateway_id)
        else:
            from offline_message_queue import QueuedMessage  # co-located module in a real service
            self._offline_queue.enqueue(
                recipient_id, QueuedMessage(message.message_id, message.chat_id, message.ciphertext)
            )
            self._trigger_push_notification(recipient_id)

    def _deliver_live(self, message: Message, gateway_id):
        # In production this hops to the recipient's specific gateway over
        # an internal RPC, exactly as shown in the gateway message hop diagram.
        print(f"Delivering {message.message_id} live via {gateway_id}")
        message.state = State.DELIVERED

    def _trigger_push_notification(self, recipient_id):
        print(f"Recipient {recipient_id} offline, push notification queued")

    def mark_delivered(self, message_id):
        message = self._message_store.get(message_id)
        if message:
            message.state = State.DELIVERED

    def mark_read(self, message_id):
        message = self._message_store.get(message_id)
        if message:
            message.state = State.READ


if __name__ == "__main__":
    from connection_registry import ConnectionRegistry
    from presence_service import PresenceService
    from offline_message_queue import OfflineMessageQueue

    registry = ConnectionRegistry()
    presence_service = PresenceService(registry)
    offline_queue = OfflineMessageQueue()
    delivery_service = MessageDeliveryService(presence_service, offline_queue)

    # Bob is offline: falls back to the offline queue plus a push notification.
    m1 = delivery_service.send("client-uuid-1", "chat_alice_bob", "alice_1", "bob_42", "<ciphertext>")
    print(f"First send state: {m1.state}")

    # Alice's client retries the exact same send after a lost ack.
    m1_retry = delivery_service.send("client-uuid-1", "chat_alice_bob", "alice_1", "bob_42", "<ciphertext>")
    print(f"Retry returns same message_id: {m1.message_id == m1_retry.message_id}")

    # Bob reconnects, presence gets registered, a new send now delivers live.
    registry.register("bob_42", "gateway-A", "socket-8842")
    m2 = delivery_service.send("client-uuid-2", "chat_alice_bob", "alice_1", "bob_42", "<ciphertext>")
    print(f"Second send state: {m2.state}")
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

enum class State { SENT, DELIVERED, READ };

string stateToString(State s) {
    switch (s) {
        case State::SENT: return "SENT";
        case State::DELIVERED: return "DELIVERED";
        case State::READ: return "READ";
    }
    return "UNKNOWN";
}

struct Message {
    string messageId;
    string chatId;
    string senderId;
    string recipientId;
    string ciphertext;
    State state = State::SENT;
};

class MessageDeliveryService {
public:
    MessageDeliveryService(PresenceService& presenceService, OfflineMessageQueue& offlineQueue)
        : presenceService(presenceService), offlineQueue(offlineQueue) {}

    // Safe to call twice with the same clientMessageId, the second call
    // returns the original without creating a duplicate or re-triggering
    // delivery side effects.
    Message send(const string& clientMessageId, const string& chatId, const string& senderId,
                 const string& recipientId, const string& ciphertext) {
        lock_guard<mutex> guard(mtx);
        // Dedup index: clientMessageId -> messageId already persisted for it.
        auto seenIt = seenClientMessageIds.find(clientMessageId);
        if (seenIt != seenClientMessageIds.end()) {
            return messageStore[seenIt->second];
        }

        string messageId = "m" + to_string(nextMessageId++);
        Message message{messageId, chatId, senderId, recipientId, ciphertext, State::SENT};
        messageStore[messageId] = message;
        seenClientMessageIds[clientMessageId] = messageId;

        route(messageStore[messageId], recipientId);
        return messageStore[messageId];
    }

    void markDelivered(const string& messageId) {
        auto it = messageStore.find(messageId);
        if (it != messageStore.end()) it->second.state = State::DELIVERED;
    }

    void markRead(const string& messageId) {
        auto it = messageStore.find(messageId);
        if (it != messageStore.end()) it->second.state = State::READ;
    }

private:
    void route(Message& message, const string& recipientId) {
        auto gatewayId = presenceService.gatewayFor(recipientId);
        if (gatewayId.has_value()) {
            deliverLive(message, gatewayId.value());
        } else {
            offlineQueue.enqueue(recipientId, QueuedMessage{message.messageId, message.chatId, message.ciphertext});
            triggerPushNotification(recipientId);
        }
    }

    void deliverLive(Message& message, const string& gatewayId) {
        // In production this hops to the recipient's specific gateway over
        // an internal RPC, exactly as shown in the gateway message hop diagram.
        cout << "Delivering " << message.messageId << " live via " << gatewayId << endl;
        message.state = State::DELIVERED;
    }

    void triggerPushNotification(const string& recipientId) {
        cout << "Recipient " << recipientId << " offline, push notification queued" << endl;
    }

    PresenceService& presenceService;
    OfflineMessageQueue& offlineQueue;
    unordered_map<string, string> seenClientMessageIds;
    unordered_map<string, Message> messageStore;
    int nextMessageId = 1;
    mutex mtx;
};

int main() {
    ConnectionRegistry registry;
    PresenceService presenceService(registry);
    OfflineMessageQueue offlineQueue;
    MessageDeliveryService deliveryService(presenceService, offlineQueue);

    // Bob is offline: falls back to the offline queue plus a push notification.
    Message m1 = deliveryService.send("client-uuid-1", "chat_alice_bob", "alice_1", "bob_42", "<ciphertext>");
    cout << "First send state: " << stateToString(m1.state) << endl;

    // Alice's client retries the exact same send after a lost ack.
    Message m1Retry = deliveryService.send("client-uuid-1", "chat_alice_bob", "alice_1", "bob_42", "<ciphertext>");
    cout << "Retry returns same messageId: " << boolalpha << (m1.messageId == m1Retry.messageId) << endl;

    // Bob reconnects, presence gets registered, a new send now delivers live.
    registry.registerConnection("bob_42", "gateway-A", "socket-8842");
    Message m2 = deliveryService.send("client-uuid-2", "chat_alice_bob", "alice_1", "bob_42", "<ciphertext>");
    cout << "Second send state: " << stateToString(m2.state) << endl;
    return 0;
}
```

> **Why this is the whole system in miniature**
> 
> Every guarantee this document promised shows up in this one class: the dedup map delivers the at-least-once-plus-dedup story from Section 13.2, the presence lookup and offline fallback deliver the routing story from Section 7, and the state field on Message is the receipt state machine from Section 13.3, all in well under a hundred lines.

### ReceiptStateMachine

A small, focused guard that enforces the state machine from Section 13.3 explicitly, rejecting any transition that tries to move backward or skip a state, since letting a receipt regress from READ back to SENT would be a visible, confusing bug.

**java**

```java
public class ReceiptStateMachine {

    public enum State { SENT, DELIVERED, READ }

    // Only forward transitions are legal: SENT -> DELIVERED -> READ.
    // Anything else, including a no-op transition to the same state, is rejected.
    public boolean canTransition(State from, State to) {
        if (from == State.SENT) return to == State.DELIVERED || to == State.READ;
        if (from == State.DELIVERED) return to == State.READ;
        return false; // READ is terminal, nothing legally follows it
    }

    public State transition(State current, State target) {
        if (!canTransition(current, target)) {
            throw new IllegalStateException("Cannot move from " + current + " to " + target);
        }
        return target;
    }

    public static void main(String[] args) {
        ReceiptStateMachine machine = new ReceiptStateMachine();

        State state = State.SENT;
        state = machine.transition(state, State.DELIVERED);
        System.out.println("After delivery: " + state);

        state = machine.transition(state, State.READ);
        System.out.println("After read: " + state);

        try {
            machine.transition(state, State.SENT);
        } catch (IllegalStateException e) {
            System.out.println("Rejected as expected: " + e.getMessage());
        }
    }
}
```

**python**

```python
from enum import Enum


class State(Enum):
    SENT = "SENT"
    DELIVERED = "DELIVERED"
    READ = "READ"


class ReceiptStateMachine:
    # Only forward transitions are legal: SENT -> DELIVERED -> READ.
    # Anything else, including a no-op transition to the same state, is rejected.
    def can_transition(self, current: State, target: State) -> bool:
        if current == State.SENT:
            return target in (State.DELIVERED, State.READ)
        if current == State.DELIVERED:
            return target == State.READ
        return False  # READ is terminal, nothing legally follows it

    def transition(self, current: State, target: State) -> State:
        if not self.can_transition(current, target):
            raise ValueError(f"Cannot move from {current} to {target}")
        return target


if __name__ == "__main__":
    machine = ReceiptStateMachine()

    state = State.SENT
    state = machine.transition(state, State.DELIVERED)
    print(f"After delivery: {state}")

    state = machine.transition(state, State.READ)
    print(f"After read: {state}")

    try:
        machine.transition(state, State.SENT)
    except ValueError as e:
        print(f"Rejected as expected: {e}")
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

enum class State { SENT, DELIVERED, READ };

string stateToString(State s) {
    switch (s) {
        case State::SENT: return "SENT";
        case State::DELIVERED: return "DELIVERED";
        case State::READ: return "READ";
    }
    return "UNKNOWN";
}

class ReceiptStateMachine {
public:
    // Only forward transitions are legal: SENT -> DELIVERED -> READ.
    // Anything else, including a no-op transition to the same state, is rejected.
    bool canTransition(State from, State to) {
        if (from == State::SENT) return to == State::DELIVERED || to == State::READ;
        if (from == State::DELIVERED) return to == State::READ;
        return false; // READ is terminal, nothing legally follows it
    }

    State transition(State current, State target) {
        if (!canTransition(current, target)) {
            throw runtime_error("Cannot move from " + stateToString(current) + " to " + stateToString(target));
        }
        return target;
    }
};

int main() {
    ReceiptStateMachine machine;

    State state = State::SENT;
    state = machine.transition(state, State::DELIVERED);
    cout << "After delivery: " << stateToString(state) << endl;

    state = machine.transition(state, State::READ);
    cout << "After read: " << stateToString(state) << endl;

    try {
        machine.transition(state, State::SENT);
    } catch (const exception& e) {
        cout << "Rejected as expected: " << e.what() << endl;
    }
    return 0;
}
```
