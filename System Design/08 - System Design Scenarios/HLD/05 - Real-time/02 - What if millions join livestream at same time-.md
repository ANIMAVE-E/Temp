# What if millions join livestream at same time?

*HLD › Real-time*

Difficulty: **Hard** · Read: 12 min · Tags: cdn, origin-shield, fan-out

> CDN fan-out, origin shield, adaptive manifest chunking, graceful degradation to audio-only.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-millions-join-livestream

#### **Interviewer:**

What if millions of users join a livestream at the same time?

#### **Himanshu:**

When millions join a livestream together, the system has to deliver the same video to a massive audience at once, all in real time. The challenge is fan out: a single source has to reach millions of viewers without overloading the origin servers or the network. If we try to serve every viewer directly from the origin, it collapses instantly.

At that scale the pressure shows up as:

- a huge outbound bandwidth demand from a single source
- origin servers that cannot handle millions of direct connections
- rising latency and buffering if delivery is not distributed
- sudden spikes when everyone joins within the same few seconds

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Think of a concert being shown to the whole country. You would never run a separate cable from the stage to every single home. Instead the signal goes to regional broadcast towers, and each tower serves the homes near it. The work is spread out close to the viewers.

In streaming, the content delivery network and its edge servers are those regional towers, and the viewers are the homes.

#### **Interviewer:**

How do you serve millions of viewers at once?

#### **Himanshu:**

The core idea is to push the content close to users and reuse it instead of serving everyone from one place.

- use a content delivery network so video is cached and served from edge locations near each viewer
- break the video into small segments that edge servers can cache and many viewers can share
- use segmented streaming like HLS or DASH so standard caching works and clients can adapt quality
- let each client adapt its bitrate to its network so weaker connections still play smoothly
- for truly interactive low latency use WebRTC, but for huge audiences prefer segmented streaming through a CDN

#### **Interviewer:**

Can you go deeper on how a CDN handles the fan out?

#### **Himanshu:**

Yes. The origin produces the stream once and sends it to the CDN, which has thousands of edge servers around the world. The first viewer in a region pulls a segment through the nearest edge, the edge caches it, and every other viewer in that region is served the same cached segment. So the origin sends each segment only a few times while the edges multiply it out to millions. That is how one source reaches a massive audience.

#### **Interviewer:**

How do you absorb the spike when everyone joins together?

#### **Himanshu:**

- pre provision capacity ahead of a known event instead of reacting after the spike
- let the CDN absorb the connection load so the origin stays protected
- add jitter to client reconnects so they do not all retry at the same instant
- stagger non essential work like analytics so it does not compete with delivery

#### **Interviewer:**

How do you detect problems?

#### **Himanshu:**

- monitor origin bandwidth and the CDN cache hit ratio
- watch viewer side buffering and startup time
- track the concurrent viewer count against capacity
- alert when the cache hit ratio drops, since that means more load is reaching the origin

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

Serving a livestream to millions is a fan out problem. The origin cannot reach every viewer directly, so we distribute the work.

To handle it I would:

- serve video from a content delivery network and edge caches near users
- segment the stream so edges can cache and share it
- use adaptive bitrate so all networks play smoothly
- pre provision for known spikes and let the CDN absorb the connection load
- monitor cache hit ratio and origin bandwidth to stay ahead of trouble

The key idea is to produce the stream once and let a distributed edge network multiply it out to the whole audience.
