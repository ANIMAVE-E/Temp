# Sticky Sessions

*Master High Level Design › Load Balancing*

Source: https://algorithmxlr8.io/hld/sticky-sessions

A coaching institute in Jaipur runs online mock tests for 10,000 students every Sunday. The test portal keeps each student's answers in the memory of the server that handled their login. Five servers sit behind a load balancer.

On the first Sunday students kept seeing a session expired message. Each click could land on a different server and that server had never seen their answers. The team switched on sticky sessions so every student stayed on one server and the errors disappeared.

Three weeks later one server crashed in the middle of a test. Every student on that server lost all their answers at once. Sticky sessions had fixed the first problem and quietly created a bigger one.

![The load balancer reads a sticky cookie and always sends Asha to server 2 and Ravi to server 4](../images/sticky-sessions/overview.png)

*Sticky sessions pin each user to one server*

This topic explains **sticky sessions**. It covers how they work and what they cost and why most modern systems avoid them.

---

## 1. What Are Sticky Sessions?

Sticky sessions mean the load balancer sends every request from the same user to the same backend server for a period of time. The feature is also called **session affinity**.

Normally a load balancer picks any healthy server for each request. With stickiness it remembers which server a user started on and keeps them there.

> 💡 **Think of a Bank Branch**
> 
> At some bank branches a customer is always sent to the same relationship manager. That manager remembers the customer's file and does not need to ask questions again.
> 
> It works well until the manager goes on leave. Then the customer waits or starts over with someone who knows nothing about the account.
> 
> **Sticky sessions are the personal manager. Service feels smooth while that one person is available and falls apart when they are not.**

---

## 2. Why Teams Use Them

Stickiness is almost always a workaround for state stored inside a server.

- **Sessions in memory:** login state or a shopping cart or test answers kept in a server's RAM.
- **Older stateful apps:** frameworks built in the days of a single server often assume the user returns to the same machine.
- **Local caches:** a user's data cached on one server is faster to serve from that same server.
- **Multi step uploads:** large files sent in parts that one server stitches together.

---

## 3. How Load Balancers Make Sessions Sticky

There are a few common methods. Each one identifies the user and maps them to a server.

| Method | How It Works | Main Risk |
|---|---|---|
| Load balancer cookie | The balancer sets its own cookie that names the server | Cookie lasts longer than the server |
| Application cookie | The balancer follows the app's own session cookie | Needs the app and balancer to agree on the name |
| Source IP hash | The client IP decides the server | Many users behind one IP land on one server |
| Header or user ID hash | A hash of a header picks the server | Uneven spread if a few IDs are very busy |

Cookie based stickiness is the most common. The AWS Application Load Balancer and HAProxy and NGINX all support it. IP based stickiness is simple but breaks badly when users share one public IP or change networks on a phone.

### 3.1 Cookie Stickiness Step by Step

Here is what happens for one user with a load balancer cookie.

![Server 2 is chosen for the first request and a cookie keeps later requests from the same browser on server 2](../images/sticky-sessions/cookie-flow.png)

*A load balancer cookie keeps a browser on one server*

1. The first request arrives with no sticky cookie so the load balancer picks a server the normal way.
2. On the way back it adds a cookie that names the chosen server in an encoded form.
3. Every later request carries the cookie so it reaches the same server.
4. The cookie expires after its duration such as one hour and the next request may land anywhere.
5. If the named server is unhealthy a new one is chosen and the cookie is rewritten. Any state on the old server is lost.

AWS offers two flavours. Duration based stickiness uses a cookie the load balancer generates. Application based stickiness follows a cookie your app sets so stickiness ends when your session ends.

---

## 4. The Problems

Stickiness solves the session problem by making servers special. Special servers cause trouble in every part of operations.

### 4.1 A Failed Server Takes Its Users With It

All session state on a crashed server is gone. Every user pinned to it is logged out or loses work. This is exactly what happened to the test portal.

### 4.2 Uneven Load

The load balancer can no longer move a busy user to a quiet server. A few heavy users or a large office behind one IP can overload a single server while others sit idle.

### 4.3 Scaling and Deploys Get Slow

A new server added by the autoscaler only gets new users. Existing users stay on the old servers so the new capacity helps slowly. Removing a server is worse because the team must wait for its sessions to end or log those users out. Rolling deploys face the same problem.

---

## 5. A Worked Example

Let us compare sticky sessions with a shared session store for the Jaipur test portal. There are 10,000 students spread across 5 servers so each server holds about 2,000 sessions.

> 💡 **Dry Run**
> 
> - **Server 3 crashes with sticky sessions:** the 2,000 students on it lose their answers. That is 20% of everyone taking the test.
> - **The same crash with Redis:** sessions live in Redis and not on server 3. The next click from each of those students goes to another server which reads their session. Nobody loses anything.
> - **The cost of Redis:** each request reads the session over the network. Inside one data center that adds roughly a millisecond.
> - **IP hash trouble:** a hostel of 800 students shares one public IP. With IP based stickiness all 800 land on one server. The other 9,200 students spread over all 5 servers at about 1,840 each so the hostel server carries about 2,640.
> - **Scaling down after the test:** with sticky cookies that last 30 minutes the team must wait or log people out. With Redis any server can be removed right away.

| Event | Sticky Sessions | Shared Session Store |
|---|---|---|
| One server crashes | 2,000 students lose answers | No one loses answers |
| 800 students behind one IP | One server overloaded | Spread evenly |
| Remove a server | Wait or log users out | Remove at once |
| Extra latency | None | About 1 ms per request |

![A load balancer without stickiness sends requests to four servers that all read sessions from Redis](../images/sticky-sessions/shared-store.png)

*Stateless servers with one shared session store*

Moving the state out of the servers removes the reason for stickiness. The **Stateful vs Stateless Architecture** topic explains this pattern in depth.

---

## 6. The Alternatives in Detail

Removing stickiness means moving state out of the servers. There are three common places to put it.

| Approach | How It Works | Strengths | Weaknesses |
|---|---|---|---|
| Shared session store | Sessions live in Redis and every server reads them | Easy logout and small cookies | One more system to run and about 1 ms per read |
| Signed tokens such as JWT | The session data travels inside a signed token with each request | No server side storage at all | Hard to revoke and tokens grow large |
| Database sessions | Sessions stored in the main database | Simple when traffic is low | Adds load to the database on every request |

Many systems mix them. A short lived JWT proves who the user is while a Redis entry holds the cart and other changing data. The **Session vs Token Based Authentication** topic compares the login side in depth.

### 6.1 Designing a Shared Session Store

A Redis session store is simple but a few choices decide whether it is fast and safe.

| Choice | Good Default | Why |
|---|---|---|
| Key | session: followed by a long random ID | Random IDs cannot be guessed |
| Expiry | 30 minutes refreshed on every request | Active users stay logged in and idle sessions clean themselves up |
| Size | A few kilobytes at most | Large sessions slow every request |
| High availability | Redis with a replica and automatic failover | A single Redis would log everyone out when it dies |
| Cookie | Holds only the session ID with Secure and HttpOnly | The data itself never travels to the browser |

Plan for the store failing too. If Redis is down users may be logged out but the site should still serve public pages. That keeps a session store outage from becoming a full outage.

### 6.2 Moving Away From Stickiness

1. Find every piece of state kept in server memory such as sessions and carts and upload progress.
2. Move each one to Redis or a token or the database.
3. Shorten the sticky cookie duration so users spread out faster.
4. Watch for errors as users land on servers that never saw them before.
5. Turn stickiness off once nothing breaks.

### 6.3 Measuring Imbalance

If you must keep stickiness for a while measure how uneven it makes the load. A simple number is the busiest server divided by the average.

In the Jaipur example the hostel server carried about 2,640 students while the average was 2,000. That is 2,640 ÷ 2,000 = 1.32 so the busiest server works about a third harder than average. Capacity must be planned for that busiest server and not for the average.

---

## 7. Stickiness in Kubernetes

Kubernetes offers stickiness in two places and both are worth knowing.

- **Service session affinity:** setting sessionAffinity to ClientIP sends traffic from one client IP to the same pod. The default timeout is 10,800 seconds which is three hours.
- **Ingress cookie affinity:** the NGINX ingress controller can add a cookie much like a cloud load balancer does.

Both carry the same risks as before. Pods are replaced often during deploys and scaling so stickiness in Kubernetes breaks even more often than with long lived servers.

---

## 8. When Stickiness Is Still Fine

Sticky sessions are not always wrong. They are a poor place to keep the only copy of important data.

- **As a speed boost only:** stickiness keeps a user's cache warm while the real session also lives in a shared store. Losing the server costs only a cache miss.
- **Long lived connections:** a WebSocket stays on one server by nature for its whole life. Reconnection logic still needs shared state.
- **Legacy apps during a migration:** stickiness can buy time while the team moves state out.
- **Short affinity windows:** a few minutes of stickiness for a multi step upload is reasonable.

---

## 9. Common Mistakes

These mistakes turn a small convenience into an outage.

- **Keeping the only copy of state on the server:** one crash loses user data.
- **Using source IP stickiness for mobile apps:** phones change IPs and many users share carrier IPs.
- **Very long sticky cookies:** users stay pinned to old servers for days after scaling or deploys.
- **Forgetting stickiness during capacity planning:** averages hide the overloaded server that holds the busiest users.

---

## 10. Questions Interviewers Ask

Interviewers often ask how a user stays logged in across many servers. A strong answer moves away from stickiness.

- **What are sticky sessions?** The load balancer sends every request from one user to the same server using a cookie or an IP hash.
- **What goes wrong with them?** A crash loses the sessions on that server and load becomes uneven and scaling and deploys slow down.
- **How do you avoid them?** Make servers stateless with sessions in Redis or in signed tokens.
- **Is IP hashing a good way to stick users?** Rarely. Offices and mobile carriers share one public address across many people and phones change addresses often.
- **Are WebSockets sticky?** Each connection stays on one server for its life. Reconnects can land anywhere so shared state is still needed.

> **Golden Rule**
> 
> Treat stickiness as a performance hint and never as the place where state lives. If losing a server loses user data the design is not finished.

---

## 11. Quick Revision

Use this page to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Definition | The load balancer pins a user to one server |
| Other name | Session affinity |
| Methods | Load balancer cookie or app cookie or IP hash or header hash |
| Main risk | A crash loses every session on that server |
| Other risks | Uneven load and slow scaling and slow deploys |
| IP hash trap | An office or carrier IP can pin hundreds of people to one machine |
| Better design | Stateless servers with sessions in Redis or tokens |
| Token trade off | No storage but hard to revoke |
| Fine uses | Cache warmth and short multi step uploads |
| WebSockets | Sticky per connection but reconnects need shared state |
