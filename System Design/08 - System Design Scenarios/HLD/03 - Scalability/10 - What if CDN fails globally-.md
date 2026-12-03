# What if CDN fails globally?

*HLD › Scalability*

Difficulty: **Hard** · Read: 10 min · Tags: cdn, multi-cdn, origin-fallback

> CDN health checks, origin fallback, multi-CDN routing, edge cache purge strategies, and DNS-based failover.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-cdn-fails

#### **Interviewer:**

What if the CDN fails globally?

#### **Himanshu:**

If a CDN fails globally, then users across multiple regions may suddenly lose access to cached content or experience very high latency.

Since many modern systems depend heavily on CDNs for:

- static assets
- images
- videos
- API acceleration
- DDoS protection

a global CDN failure can affect a huge number of users very quickly.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine a video streaming platform using a CDN to deliver images, videos, and frontend assets worldwide.

Normally users receive content from nearby edge servers, which makes the platform fast.

Now suppose the CDN provider experiences a global outage.

Suddenly:

- static files stop loading
- videos buffer heavily
- frontend assets fail
- APIs routed through CDN become inaccessible

Even though the origin servers may still be healthy, users across the world start experiencing failures because traffic depended heavily on the CDN.

#### **Interviewer:**

Why is CDN dependency so critical today?

#### **Himanshu:**

Because CDNs improve:

- speed
- scalability
- availability
- global content delivery

Without CDN support, origin servers may suddenly receive massive direct traffic.

This can overload backend infrastructure very quickly during a CDN outage.

#### **Interviewer:**

What happens to backend servers during such failures?

#### **Himanshu:**

Normally CDNs absorb a huge amount of traffic.

If the CDN suddenly fails:

- requests bypass cache
- traffic directly hits origin servers
- bandwidth usage spikes
- databases and APIs receive more load

If backend systems are not prepared, they may also become slow or unavailable.

#### **Interviewer:**

So how do companies reduce CDN failure risk?

#### **Himanshu:**

One common approach is multi-CDN strategy.

Instead of depending on only one CDN provider, traffic can switch between multiple CDN networks during outages.

This improves resilience significantly.

#### **Interviewer:**

Can caching at the application side help too?

#### **Himanshu:**

Yes.

Applications often use:

- browser caching
- local caching
- edge caching
- fallback static assets

This reduces dependency on real-time CDN availability for every request.

#### **Interviewer:**

What if APIs are also routed through the CDN?

#### **Himanshu:**

Then API availability may also get affected.

That is why critical APIs sometimes have fallback routing paths so traffic can bypass CDN if needed during major outages.

#### **Interviewer:**

Have you seen CDN-related outages in real systems?

#### **Himanshu:**

Yes.

There have been real-world incidents where CDN outages affected many large websites globally at the same time.

Even though backend systems were healthy, users could not access applications properly because traffic routing and static asset delivery depended heavily on CDN infrastructure.

These incidents showed how important redundancy and fallback planning are.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

CDNs greatly improve performance and scalability, but they are still external dependencies that can fail.

So distributed systems should always plan for fallback strategies, redundancy, and graceful degradation instead of assuming any single infrastructure layer will always remain available.
