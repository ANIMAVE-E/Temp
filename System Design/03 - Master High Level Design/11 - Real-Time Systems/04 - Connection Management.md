# Connection Management

*Master High Level Design › Real-Time Systems*

Source: https://algorithmxlr8.io/hld/connection-management

A live cricket score app in Rajkot sends ball by ball updates to fans across Gujarat. During big matches about 8 lakh phones keep a WebSocket open to receive scores within a second of each ball.

One evening during a close India match the team deployed a small fix. The deploy restarted gateway servers one after another. Every restart dropped about 50,000 connections at once. All those phones reconnected in the same second and the remaining gateways were swamped. Their CPUs spiked and more connections dropped. Within five minutes the whole app was in a reconnect storm and fans saw a spinning loader during the last over.

The team rebuilt **connection management**. Clients now reconnect with exponential backoff and random jitter. Gateways drain slowly during deploys and ask clients to move in small batches. A connection registry tracks which gateway holds each user. Heartbeats detect dead connections quickly. The next deploy during a final went unnoticed by fans.

![Lakhs of phones connect by WebSocket through a load balancer to gateway 1 and gateway 2 which each hold 50,000 sockets and register users in a connection registry that maps users to gateways and the score service looks up the gateway in the registry and publishes updates](../images/connection-management/arch.png)

*Gateways hold sockets and a registry knows where each user is connected*

This topic explains **connection management** for real time systems. You will learn the protocols used for long lived connections and how gateways hold them at scale. You will also learn heartbeats and reconnect strategies and graceful draining. Finally you will see how to route messages to the right gateway and the operating system limits that matter.

---

## 1. Long Lived Connections

Real time apps keep a connection open so the server can send data at any moment.

| Option | Direction | Notes |
|---|---|---|
| Short polling | Client asks every few seconds | Simple but wasteful and slow |
| Long polling | Server holds a request until data arrives | Works everywhere but heavy |
| Server Sent Events | Server to client only | Simple over HTTP and auto reconnect |
| WebSocket | Both directions | The usual choice for chat and games |
| MQTT | Both directions with topics | Light and popular for IoT and mobile |

Each open connection uses memory and a file descriptor on the server. A single well tuned gateway can hold tens of thousands to a few lakh idle connections. The **WebSockets** and **Long Polling vs WebSockets** topics compare these options.

> 💡 **Think of a Telephone Exchange**
> 
> An old telephone exchange had operators connecting calls on switchboards. Each board could hold a limited number of lines. When a board failed every call on it dropped and all those people tried to call back at the same moment.
> 
> A smart exchange asked people to wait a little and try again at slightly different times. It also moved calls off a board before servicing it. And it kept a register of which board each line was on.
> 
> **Gateways are the switchboards. Backoff with jitter spreads the callbacks. Draining moves calls before maintenance. The registry knows where each line is.**

---

## 2. Gateways and the Registry

Most designs split connection handling from business logic.

- **Gateway servers:** hold sockets and handle heartbeats and authentication. They contain little business logic.
- **Backend services:** produce messages such as score updates without knowing about sockets.
- **Connection registry:** maps user or device to the gateway that holds its connection. Often stored in Redis.
- **Pub sub layer:** backend services publish to a topic and gateways subscribed to that topic forward to their sockets.

For broadcasts such as a cricket score every gateway subscribes to the match topic and sends to all its local fans. For one to one messages the registry tells the backend which gateway to target. The **Fan-Out and Fan-In** topic explains broadcast delivery.

### 2.1 Sticky State in Gateways

Keep as little state as possible inside a gateway. A gateway that holds only the socket and a user id can die without losing anything important. Session data such as subscriptions and cursors should live in Redis or travel with the client so any gateway can pick up a reconnecting user. This makes gateways easy to replace and scale.

---

## 3. Load Balancing Long Connections

Load balancing long lived connections is different from normal requests.

- **Layer 4 or layer 7:** both work but must support WebSocket upgrades and long idle times.
- **Idle timeouts:** raise load balancer idle timeouts above the heartbeat interval.
- **Least connections:** send new connections to the gateway holding the fewest.
- **Imbalance over time:** old gateways stay full while new ones stay empty because connections last for hours.

New gateways added during a spike receive only new connections. To rebalance, a busy gateway can ask a slice of its clients to reconnect. The **Load Balancing Algorithms** topic covers least connections.

---

## 4. Heartbeats and Dead Connections

A connection can die silently. A phone enters a tunnel or a router forgets the connection.

- **Ping and pong:** WebSocket has built in ping frames. The client or server sends one every 20 to 30 seconds.
- **Timeout:** if no pong arrives within a set time the connection is closed and cleaned up.
- **NAT and carrier timeouts:** mobile networks often drop idle connections after a minute or two so heartbeats keep them alive.
- **Cleanup:** closing a dead connection removes it from the registry so messages are not sent into nowhere.

The **Presence, Online Status and Typing Indicators** topic builds online status on the same heartbeats.

---

## 5. Reconnect Storms

When many connections drop at once they all try to reconnect together.

![A chart compares the peak reconnects in one second where a restart with no jitter causes 50 thousand and a restart with backoff and jitter causes about 6 thousand and a graceful drain causes about 200](../images/connection-management/reconnect.png)

*Jitter and draining turn one huge spike into a gentle wave*

1. **Exponential backoff:** wait 1 then 2 then 4 then 8 seconds up to a maximum such as 60 seconds.
2. **Random jitter:** wait a random time between zero and the backoff value.
3. **Server hint:** the server can send a reconnect after value when closing.
4. **Resume instead of restart:** send the last received id so the server sends only what was missed.

### 5.1 Resume Tokens

Discord gives each connection a session id and numbers every event it sends. A client that drops sends both values when it reconnects. If the server still has the missed events it replays them. Otherwise it tells the client to start a fresh session. This keeps reconnects cheap for short blips and correct for long ones.

Without jitter 50,000 phones that disconnected together all retry at exactly 1 second and then 2 seconds and so on. With jitter they spread across the whole window. AWS has published guidance showing that full jitter greatly reduces the load from retries.

---

## 6. Graceful Draining

Deploys and scaling down must not drop everyone at once.

![A deploy starts and the gateway is marked draining with no new connections then it asks 200 clients a second to reconnect and they reconnect to other gateways with their resume id while stragglers are closed at the time limit and then the gateway stops and the new version starts](../images/connection-management/drain.png)

*Drain connections slowly before stopping a gateway*

1. Remove the gateway from the load balancer so it gets no new connections.
2. Send a reconnect message to a small batch of clients every few seconds.
3. Clients reconnect to other gateways with their resume id.
4. Stop the gateway once its connections are gone or after a time limit.
5. Deploy one gateway at a time and wait for others to settle.

Clients should treat a drain message differently from a crash. A drain message means reconnect soon but not instantly so the client picks a random delay within a few seconds. A crash means the backoff rules apply. Both paths use the resume id so no updates are lost.

Draining 50,000 connections over five minutes means about 170 reconnects a second instead of 50,000 in one second. This is the same idea as replacing servers one at a time but with much longer waits than for normal web servers.

---

## 7. Authentication and Security

A long connection needs care beyond a normal request.

- **Authenticate on connect:** check a token during the upgrade request.
- **Token expiry:** connections may outlive tokens so re-check or ask clients to refresh.
- **Use WSS:** WebSocket over TLS only.
- **Check origin:** reject browser connections from unknown sites.
- **Limit per user:** cap connections per user and per IP to stop abuse.
- **Rate limit messages:** a client sending thousands of frames a second should be throttled.

---

## 8. Operating System Limits

Holding lakhs of connections needs tuning.

| Limit | Why It Matters | Typical Change |
|---|---|---|
| Open file descriptors | Each socket is a file | Raise ulimit to a few lakh |
| Memory per connection | Buffers and session state | Keep per connection state small |
| Ephemeral ports | Limits outbound connections from proxies | Widen the port range or add IPs |
| Event loop model | Thread per connection does not scale | Use epoll based async servers |

Measure memory per connection early. If each connection holds 50 KB of buffers then 1 lakh connections need about 5 GB before any real work. Small read and write buffers and compressed messages keep this number low.

Async servers such as Node.js and Go and Netty based Java servers handle many idle connections with few threads. WhatsApp famously ran around two million connections on a single Erlang server in 2012 after careful tuning.

---

## 9. A Worked Example

Here is the Rajkot cricket app after the change.

> 💡 **Dry Run**
> 
> - **Peak:** about 8 lakh concurrent WebSockets during big matches.
> - **Gateways:** 20 gateways each holding about 40,000 connections at peak.
> - **Before:** deploys dropped 50,000 connections at once and caused a five minute reconnect storm.
> - **Backoff:** clients wait a random time up to 1 second then up to 2 then up to 4 with a cap of 30 seconds.
> - **Draining:** each gateway asks 200 clients a second to move and stops after about 4 minutes.
> - **Resume:** clients send the last ball id and get only missed updates.
> - **Heartbeat:** ping every 25 seconds and close after 60 seconds of silence.
> - **Registry:** Redis maps user to gateway for personal alerts and match topics handle broadcasts.
> - **Result:** a full deploy of all 20 gateways took about 90 minutes during a final and the score delay stayed under one second.

| Measure | Before | After |
|---|---|---|
| Reconnects in the first second of a restart | About 50,000 | About 200 |
| Fan visible outage during deploy | About 5 minutes | None |
| Dead connection cleanup | Never | Within 60 seconds |
| Score delay at peak | Several seconds during storms | Under 1 second |

---

## 10. Real World Examples

Large real time systems all invest in connection management.

| Example | Practice |
|---|---|
| WhatsApp | Erlang servers holding millions of connections each |
| Slack | Gateway servers for WebSocket connections separate from the API |
| Discord | Gateways with heartbeats and resume using session ids and sequence numbers |
| Disney+ Hotstar | Handles tens of millions of live viewers during cricket |
| AWS API Gateway WebSocket | Managed connections with connection ids for routing |

---

## 11. Common Mistakes

These mistakes turn small blips into outages.

- **Reconnecting immediately without jitter:** causes reconnect storms.
- **Restarting gateways all at once:** drops everyone together.
- **No heartbeats:** dead connections pile up and waste memory.
- **Load balancer idle timeout too short:** healthy connections get cut.
- **Business logic in gateways:** every change needs a risky gateway deploy.
- **No resume:** reconnecting clients reload everything.
- **Default OS limits:** gateways refuse connections far below capacity.

---

## 12. Questions Interviewers Ask

Connection management appears in chat and live update designs.

- **Why separate gateways from services?** Gateways hold sockets and services stay simple and deploy freely.
- **How do you route a message to one user?** Look up the user's gateway in a registry.
- **How do you broadcast to many users?** Gateways subscribe to a topic and forward locally.
- **How do you detect dead connections?** Ping and pong heartbeats with a timeout.
- **What is a reconnect storm?** Many clients reconnecting at once after a drop.
- **How do you prevent it?** Exponential backoff with random jitter and graceful draining.
- **How do you deploy gateways safely?** Drain slowly and deploy one at a time.
- **What OS limits matter?** File descriptors and memory per connection and ports.

> **Golden Rule**
> 
> Keep gateways thin and know where every user is connected. Spread reconnects with jitter and drain gateways slowly so a deploy never becomes an outage.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Protocols | WebSocket and SSE and MQTT |
| Gateways | Hold sockets with little logic |
| Registry | User to gateway map |
| Broadcast | Topic per match or room |
| Load balancing | Least connections and long idle timeouts |
| Heartbeat | Ping every 20 to 30 seconds |
| Backoff | Exponential with a cap |
| Jitter | Random wait spreads retries |
| Resume | Send last received id |
| Draining | Small batches before stopping |
| Security | Token on connect and WSS |
| OS limits | File descriptors and memory |
