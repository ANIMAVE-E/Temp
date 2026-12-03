# What if millions of websocket connections drop together?

*HLD › Real-time*

Difficulty: **Hard** · Read: 11 min · Tags: websocket, reconnect, jitter

> Reconnect storms, exponential backoff with jitter, connection state recovery, and server-sent events fallback.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-websocket-mass-disconnect

#### **Interviewer:**

What if millions of WebSocket connections drop together?

#### **Himanshu:**

If millions of WebSocket connections drop together, then the system may suddenly experience a massive reconnection storm when all clients try to reconnect at the same time.

This can overload servers very quickly because WebSocket connections are long-lived and maintaining them requires memory, CPU, and network resources.

As a result:

- servers may become overloaded
- reconnection requests may spike heavily
- latency may increase
- some users may fail to reconnect

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine a large real-time chat or stock trading application with millions of active WebSocket users.

Now suppose:

- one load balancer fails
- a network outage happens
- or a Kubernetes node crashes

Suddenly millions of connections disconnect together.

Now all client applications immediately try reconnecting at the same time.

This creates a huge spike in:

- connection requests
- authentication traffic
- session restoration
- backend load

Even healthy servers may struggle under this sudden reconnection storm.

#### **Interviewer:**

Why is reconnecting so expensive for the system?

#### **Himanshu:**

Because each reconnect is not just a simple network request.

Usually the system also needs to:

- authenticate the user
- restore session state
- subscribe to channels
- synchronize missed data

When millions of clients do this simultaneously, infrastructure load increases massively.

#### **Interviewer:**

So how do companies handle this situation?

#### **Himanshu:**

One very important technique is exponential backoff with jitter.

Instead of reconnecting immediately, clients wait for a random delay before retrying.

For example:

- one client reconnects after 2 seconds
- another after 5 seconds
- another after 10 seconds

This spreads reconnect traffic gradually instead of creating one massive spike.

#### **Interviewer:**

Can load balancing help here?

#### **Himanshu:**

Yes.

WebSocket traffic is usually distributed across multiple servers and regions.

This prevents one server from handling all reconnections alone.

Companies also use autoscaling and connection sharding to distribute load more evenly during spikes.

#### **Interviewer:**

What happens if reconnect traffic still becomes too large?

#### **Himanshu:**

Then systems may temporarily:

- rate limit reconnects
- prioritize critical users
- reject excessive retries temporarily

The goal is to protect the overall system from collapsing completely.

Sometimes it is better to recover gradually than allowing total overload.

#### **Interviewer:**

Can message loss happen during disconnects?

#### **Himanshu:**

Yes.

While clients are disconnected, they may miss real-time events.

That is why many systems support:

- event replay
- sequence numbers
- message synchronization after reconnect

So clients can safely recover missed updates once the connection is restored.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

I saw situations where temporary infrastructure issues caused large numbers of WebSocket clients to reconnect simultaneously.

Initially, reconnect spikes increased server load heavily.

We improved the system using staggered reconnect logic, better load balancing, and optimized connection recovery handling.

After that, the platform became much more stable during reconnect storms.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

In large-scale real-time systems, connection drops are unavoidable.

The real challenge is not preventing disconnects completely.

The real challenge is handling reconnections gradually and safely without overwhelming the infrastructure.
