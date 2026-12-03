# WebSockets

*OpenShift › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-websockets

Pihu was the SRE on call for a food delivery company in Kochi. About 6,200 partner restaurants kept a tablet on the counter with the order dashboard open, and each tablet held a WebSocket to the `orders-live` service on a Red Hat OpenShift Service on AWS cluster in Mumbai. A new order showed up on the tablet within a second of a customer paying. At least, that was the plan.

In one week, 1,140 orders sat unseen for more than 10 minutes, and the company refunded about ₹3.1 lakh. The pattern was odd. Busy restaurants never had a problem. Quiet ones, after a long gap between orders, kept showing a green *Live* badge while new orders simply never arrived. Then on Thursday a router rollout during a cluster upgrade disconnected all 6,200 tablets at once, and they reconnected in the same two seconds, pushing the login service to 100% CPU. Pihu had two problems that both came from not understanding how long lived connections travel through OpenShift.

![Map of this topic. A black header node, WebSockets, points to six parts. The upgrade, where HTTP becomes a tunnel. Router support on every route type. Timeouts, both tunnel and load balancer. Heartbeats that keep idle sockets alive. Reloads and rollouts, Pihu's reconnect storm. And interview questions, what they really ask.](../images/openshift-websockets/1796025679119-367556303.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a WebSocket Is

> 💡 **In one line**
> 
> A WebSocket is a long lived, two way connection that starts as a normal HTTP/1.1 request with an `Upgrade: websocket` header, gets a `101 Switching Protocols` reply, and then carries messages in both directions over the same TCP connection until one side closes it.

Normal HTTP is request and response. The client asks, the server answers, and the server cannot speak first. WebSockets fix that. After the upgrade, the server can push an order to the tablet the moment it exists, with no polling.

The cost is that the connection stays open for minutes or hours. Every box on the path, the cloud load balancer, the OpenShift router and the pod, has to keep it open too, and each one has its own idea of how long an idle connection may live.

> A WebSocket is only as long lived as the shortest idle timeout on its path.

---

## 2. The Upgrade Handshake

You can watch the handshake with plain curl. The key in the request is the example value from the WebSocket RFC, so the accept value in the reply is predictable.

```bash
curl -s -i -N --http1.1 --max-time 3 \
  -H 'Connection: Upgrade' \
  -H 'Upgrade: websocket' \
  -H 'Sec-WebSocket-Version: 13' \
  -H 'Sec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==' \
  https://orders-live.apps.prod.example.in/ws
```

*`--http1.1` matters when HTTP/2 is on at the router, because this classic upgrade only exists in HTTP/1.1. `--max-time 3` stops curl from waiting forever on the open tunnel.*

Through the OpenShift router the reply looks like this. HAProxy forwards header names in lower case.

```plaintext
HTTP/1.1 101 Switching Protocols
upgrade: websocket
connection: Upgrade
sec-websocket-accept: s3pPLMBiTxaQ9kYGzzhZRbK+xOo=
```

- **101 Switching Protocols:** the server agreed. From here on, the connection carries WebSocket frames, not HTTP.
- **Sec-WebSocket-Accept:** a hash of the client's key, which proves the server really speaks WebSocket.
- **A 200 or 404 instead:** the request reached something that does not handle upgrades, such as the wrong path or the wrong Service port.

---

## 3. How the OpenShift Router Handles WebSockets

You do not need a special route type. The router supports WebSockets on plain HTTP, edge, re-encrypt and passthrough routes. On the first three HAProxy reads the upgrade request, forwards the 101 reply, and then switches that connection into **tunnel mode**, where it just copies bytes both ways. On passthrough it never sees HTTP at all, so it simply pipes the TLS stream.

![Path of a WebSocket from top to bottom. A restaurant tablet sends GET /ws with an Upgrade header. An AWS Network Load Balancer passes TCP and has a 350 second idle limit. The router pod, HAProxy, in yellow, passes the 101 reply and then works in tunnel mode. The orders-live pod, in black, pushes new orders.](../images/openshift-websockets/1796025679896-806178420.png)

*After the 101 reply, every box on the path just keeps one TCP connection open.*

- **One pod per socket:** a WebSocket is one TCP connection, so it stays on the pod it first reached. Balancing happens only when a new socket opens.
- **Sticky cookies:** matter for libraries like Socket.IO that start with HTTP long polling before upgrading. The router's default cookie keeps those polls on one pod.
- **Tunnel timeout:** once in tunnel mode, HAProxy uses the tunnel timeout for idle connections, not the normal request timeout. The Ingress Controller default is 1 hour.

---

## 4. Timeouts on the Path

Pihu listed every idle limit between a tablet and the pod. The shortest one wins.

| Where | Setting | Typical default | How to change it |
|---|---|---|---|
| AWS Network Load Balancer | TCP idle timeout | 350 seconds | Listener attribute, or keep traffic flowing |
| Router, all routes | tuningOptions.tunnelTimeout | 1 hour | Edit the IngressController |
| Router, one route | timeout-tunnel annotation | Uses the controller value | Annotate the route |
| Router, normal requests | timeout annotation | 30 seconds | Annotate the route |
| App server or library | Ping and idle settings | Depends on the library | App configuration |

Here is the route Pihu ended up with. The tunnel timeout is set on purpose, and new sockets go to the pod with the fewest connections.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: orders-live
  namespace: partner-prod
  annotations:
    haproxy.router.openshift.io/timeout-tunnel: 2h
    haproxy.router.openshift.io/balance: leastconn
spec:
  host: orders-live.apps.prod.example.in
  path: /ws
  to:
    kind: Service
    name: orders-live
    weight: 100
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
  wildcardPolicy: None
```

*orders-live-route.yaml*

- **timeout-tunnel: 2h:** idle WebSockets on this route may live two hours at the router. Raising it alone did not fix anything for Pihu, because the load balancer limit was much shorter.
- **balance: leastconn:** for long lived connections, sending each new socket to the least busy pod spreads load better than random or round robin choices.
- **path: /ws:** edge routes can match paths, so the WebSocket endpoint gets its own timeouts without changing the rest of the site.

To set the tunnel timeout for every route on a controller, edit its tuning options.

```bash
oc -n openshift-ingress-operator patch ingresscontroller/default --type=merge \
  -p '{"spec":{"tuningOptions":{"tunnelTimeout":"2h"}}}'
```

---

## 5. The Half Open Connection

This was the silent killer. When a restaurant got no orders for more than 350 seconds, nothing crossed the connection, and the Network Load Balancer quietly forgot it.

![Sequence of a half open WebSocket in two rows. First row: the restaurant is idle with no orders for 6 minutes. The NLB forgets the flow, in yellow, because the idle limit passed. A new order is pushed from the pod. Second row: the NLB sends a reset, in yellow, to the router side. The router closes the pod connection. In black, the tablet still shows Live and the order never arrives.](../images/openshift-websockets/1796025680619-816880971.png)

*The server side learns the socket is dead. The tablet side does not, because nothing ever reaches it.*

When the pod finally pushed an order, the load balancer had no record of the flow and answered with a TCP reset. The router and pod cleaned up, but the tablet never received anything. Its socket looked open, so the badge stayed green. On the app logs Pihu found the matching line:

```plaintext
2026-11-12T15:47:09.311Z WARN orders-live push failed restaurant=KOC-2291 order=ORD-771402 err="write ECONNRESET"
```

> **Note**
> 
> A load balancer idle limit is not a bug to remove. The real fix is to make sure no connection is ever idle that long, by sending small heartbeat messages.

---

## 6. Heartbeats and Reconnects

WebSocket has built in **ping** and **pong** frames. If the server sends a ping every 30 seconds, the connection is never idle long enough for the 350 second limit, and a dead peer is spotted within a minute. The client needs the other half: notice silence and reconnect, with random jitter so thousands of tablets do not reconnect at once.

Pihu wrote a small reference client in Python with the `websockets` library, so the Android team could copy the logic exactly.

```python
import asyncio
import random

import websockets

URL = "wss://orders-live.apps.prod.example.in/ws"


async def listen():
    delay = 1
    while True:
        try:
            async with websockets.connect(URL, ping_interval=30, ping_timeout=20) as ws:
                delay = 1
                async for message in ws:
                    print("order:", message)
        except (OSError, websockets.ConnectionClosed) as exc:
            wait = random.uniform(0, delay)
            print(f"disconnected ({exc}), retrying in {wait:.1f}s")
            await asyncio.sleep(wait)
            delay = min(delay * 2, 30)


asyncio.run(listen())
```

*live_client.py: pings every 30 seconds, gives up on a silent peer after 20 more, and reconnects with full jitter backoff capped at 30 seconds.*

- **ping_interval=30:** keeps traffic flowing well under the 350 second limit.
- **ping_timeout=20:** if no pong comes back in 20 seconds, the library closes the socket and the loop reconnects.
- **random.uniform(0, delay):** full jitter. After a mass disconnect, reconnects spread over seconds instead of landing together.

The server got the same treatment: a ping to every client every 30 seconds, and any socket that missed two pongs was closed.

---

## 7. Router Reloads and Rollouts

The router reloads HAProxy whenever routes or endpoints change. A reload starts a new HAProxy process for new connections, while the old process keeps serving the tunnels it already has. With thousands of long lived sockets, old processes can hang around for a long time and use memory. Cluster admins can cap that with the `hard-stop-after` annotation, after which old processes close their remaining connections.

```bash
oc annotate ingresses.config/cluster \
  ingress.operator.openshift.io/hard-stop-after=1h --overwrite
```

*After a reload, old HAProxy processes are stopped at most one hour later.*

A router *rollout*, during an upgrade or node drain, is harsher. The old router pods stop, and every socket on them closes. That is what hit Pihu on Thursday. The cure was not on the router side at all: the jittered reconnect logic spread 6,200 reconnects over about 30 seconds instead of 2.

---

## 8. Pihu's Fix, Step by Step

1. **List every idle limit** on the path: NLB 350 seconds, router tunnel 1 hour, app none.
2. **Add server pings** every 30 seconds and close sockets that miss two pongs.
3. **Ship client heartbeats** with jittered reconnects, copied from the Python reference client.
4. **Tune the route** with an explicit `timeout-tunnel` and `leastconn` balancing.
5. **Cap old HAProxy processes** with `hard-stop-after=1h`.
6. **Alert on push failures** by counting `ECONNRESET` lines per minute.

In the next two weeks, unseen orders older than 10 minutes dropped from 1,140 to 6, all from tablets that had lost Wi Fi. The next router rollout passed with the login service peaking at 41% CPU.

> 💡 **What changed**
> 
> Pihu stopped treating the WebSocket as a pipe that stays open by itself. Every hop had an idle limit, and only regular heartbeats plus smart reconnects made the connection trustworthy. The router settings helped, but the heartbeat did the real work.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: WebSockets work on every route type without special setup.
- Reality: raising router timeouts does nothing if a load balancer limit is shorter.
- Reality: an open looking socket can be dead; only heartbeats prove it is alive.
- Reality: router rollouts close sockets, so clients must reconnect well.

**❌ Cons**

- Myth: you need passthrough or a NodePort for WebSockets.
- Myth: a big timeout-tunnel value keeps sockets alive forever.
- Myth: if the badge says connected, messages are arriving.
- Myth: once a socket is open it stays open until the user leaves.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No heartbeat at all | Idle sockets die silently at the load balancer | Ping every 20 to 30 seconds |
| Reconnecting instantly with no jitter | Reconnect storms after every rollout | Use exponential backoff with full jitter |
| Disabling router cookies with Socket.IO | Polling hits different pods and fails | Keep sticky cookies on the route |
| Testing the upgrade with HTTP/2 curl | No 101 reply, confusing results | Use --http1.1 for the handshake test |
| Only raising timeout-tunnel | Load balancer still drops idle flows | Find the shortest limit on the path |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does a WebSocket start? | HTTP/1.1 GET with Upgrade header, 101 Switching Protocols, then frames |
| Does the OpenShift router support WebSockets? | Yes on all route types; tunnel mode after the upgrade |
| Which timeout applies to an open WebSocket? | Tunnel timeout: route timeout-tunnel or the controller tunnelTimeout, default 1 hour |
| Why do idle sockets die after a few minutes? | Load balancer idle limit shorter than the router's; fix with heartbeats |
| What happens during a router rollout? | Sockets on old pods close; clients need jittered reconnects |

#### A weak answer and a strong one

> WebSockets keep the connection open, so we just increase the timeout on the route.

> A WebSocket upgrades an HTTP/1.1 request with a 101 reply, and the router then runs it in tunnel mode, where the tunnel timeout applies. But every hop has its own idle limit, like 350 seconds on an AWS NLB, so I add 30 second pings and client reconnects with jitter. I also plan for router rollouts, because those close every socket on the old pods.

The strong answer goes past the router setting to the whole path, which is where real incidents live.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local (CRC).

- **Deploy:** run any small WebSocket echo server image and expose it with `oc create route edge`.
- **Handshake:** use the curl command from section 2 and confirm the 101 reply and the accept value.
- **Annotate:** set `haproxy.router.openshift.io/timeout-tunnel=5m` with `oc annotate route`.
- **Watch it close:** connect the Python client with `ping_interval=None`, stay idle for over 5 minutes, then turn pings back on and repeat.

---

## 12. Key Takeaways

- A WebSocket starts as an HTTP/1.1 upgrade with a 101 reply, then becomes a two way tunnel.
- The OpenShift router supports WebSockets on every route type and uses the tunnel timeout once upgraded.
- The shortest idle limit on the path wins, and it is often the cloud load balancer, not the router.
- Server pings plus client reconnects with jitter are the real fix for silent drops and reconnect storms.
- Router reloads keep old tunnels on old processes, while router rollouts close them.
- Next up is **Network troubleshooting**, which brings these tools together to trace a failing request from the client through the router and Services to the pod.
