# What if you must rate limit a public API?

*HLD › Security*

Difficulty: **Medium** · Read: 10 min · Tags: ratelimiting, tokenbucket, api

> Protecting a public API with token bucket and sliding window limits, shared state, and clear client feedback.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-rate-limit-public-api

#### **Interviewer:**

What if you must rate limit a public API?

#### **Himanshu:**

Rate limiting controls how many requests a client can make in a given time window. The goal is to protect the service from abuse and accidental overload, to share capacity fairly between clients, and to keep the system stable when one caller sends far too much traffic.

Without rate limiting a single client can:

- flood the service and starve everyone else
- drive up cost and latency for all users
- accidentally cause an outage with a retry loop or a bad script

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Think of a theme park ride that lets a fixed number of people on every minute. If a huge crowd shows up, the staff still only admit that fixed number each minute and the rest wait. This keeps the ride safe and the experience smooth, instead of everyone pushing in at once and breaking it.

The API is the ride and the per minute limit is the rate limit. Everyone gets served, just at a controlled pace.

#### **Interviewer:**

How would you actually implement the limit?

#### **Himanshu:**

The most common and practical algorithm is the token bucket.

- each client has a bucket that refills with tokens at a steady rate
- every request removes one token, and if the bucket is empty the request is rejected
- the bucket has a maximum size, which allows short bursts but caps the long term rate
- a sliding window counter is another good option when you want a smooth count over the last interval

I would key the limit by API key, user, or IP depending on who I am protecting against.

#### **Interviewer:**

How do you keep the limit consistent across many servers?

#### **Himanshu:**

If each server counts on its own, a client can multiply its allowance by spreading requests across servers. So the counter must be shared. I would store the counters in a fast central store like Redis, which all servers read and update atomically. For very high traffic I might allow a small local cache per server and accept slight imprecision in exchange for speed, since being approximately fair is usually good enough.

#### **Interviewer:**

What should the client experience be when limited?

#### **Himanshu:**

It should be clear and predictable. I would return a standard rejection status, the well known 429 too many requests, along with headers that say the limit, how many requests remain, and when the window resets. I would also tell clients to back off and retry later. Good feedback turns rate limiting from a mystery into something clients can design around.

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

Rate limiting protects a public API by capping how fast each client can call it, which keeps the service fair and stable.

My approach is to:

- use a token bucket so clients get a steady rate with small bursts allowed
- key the limit by API key, user, or IP
- store counters in a shared fast store so the limit holds across all servers
- return a 429 with clear headers so clients know the limit and when to retry

The key idea is to admit traffic at a controlled pace and to tell clients exactly where they stand.
