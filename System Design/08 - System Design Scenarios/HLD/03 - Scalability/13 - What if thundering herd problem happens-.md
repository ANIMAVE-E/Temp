# What if thundering herd problem happens?

*HLD › Scalability*

Difficulty: **Hard** · Read: 9 min · Tags: cache-stampede, coalescing, mutex

> Cache stampede prevention via probabilistic early expiry, mutex locks, request coalescing, and background refresh.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-thundering-herd

#### **Interviewer:**

What if a thundering herd problem happens in your system?

#### **Himanshu:**

A thundering herd happens when a large number of requests all rush to do the same expensive thing at the same moment. The classic case is a popular cache key expiring: suddenly thousands of requests miss the cache together and all hit the database at once to rebuild the same value, overwhelming it.

Thundering herds usually appear when:

- a hot cache entry expires and every request rebuilds it at the same time
- a service restarts and all clients reconnect at once
- many clients retry on the exact same schedule after a failure
- a scheduled job triggers a flood of identical requests

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Imagine a shop selling concert tickets that go on sale at exactly 10 in the morning. A minute before, nobody is there, then at 10 sharp a huge crowd hits the door together. The shop is not sized for that instant spike, so it jams even though the average daily traffic is small.

In software the expiring cache key is that opening moment, and all the requests are the crowd arriving at the same instant.

#### **Interviewer:**

How do you prevent or handle a thundering herd?

#### **Himanshu:**

- use a lock so only one request rebuilds a missing value while the others wait for the result
- add random jitter to cache expiry and retry timing so clients do not all act at the same instant
- refresh hot values in the background before they expire instead of on a miss
- serve a slightly stale value while one worker recomputes the fresh one
- coalesce identical concurrent requests so they share a single backend call

#### **Interviewer:**

Can you go deeper on the single rebuild idea?

#### **Himanshu:**

Yes. When a popular key is missing, instead of letting every request rebuild it, only the first request takes a lock and does the expensive work. All other requests for the same key wait briefly and then read the value the first request just stored. This turns thousands of duplicate database calls into a single call.

Combined with jitter on expiry, this both removes the duplicate work and avoids everyone arriving at the same time.

#### **Interviewer:**

How does jitter help with retries?

#### **Himanshu:**

When many clients fail and retry, if they all use the same fixed delay they will hit again together, causing repeated herds. Adding randomness to the backoff, called jitter, spreads the retries over a window so the load smooths out instead of arriving in sharp waves.

#### **Interviewer:**

How do you detect it?

#### **Himanshu:**

- watch for sudden spikes of identical requests or cache misses
- monitor database load that lines up with cache expiry times
- track retry storms right after a failure
- alert on sharp short bursts rather than only on averages

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

A thundering herd is many requests doing the same expensive thing at the same instant, often after a cache expiry or a failure.

To handle it I would:

- let only one request rebuild a value while others wait
- add jitter to expiry and retry timing
- refresh hot values in the background before they expire
- serve stale data briefly while recomputing
- coalesce identical requests into one

The core idea is to spread work out over time and to deduplicate identical work, so a sudden crowd does not crush a shared resource.
