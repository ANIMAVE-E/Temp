# What if you must design a rate limiter?

*LLD › Concurrency*

Difficulty: **Medium** · Read: 10 min · Tags: ratelimiter, tokenbucket, concurrency

> Designing a thread safe rate limiter with the token bucket algorithm and clean, swappable interfaces.

Source: https://algorithmxlr8.io/system-design-scenario/lld-design-rate-limiter

#### **Interviewer:**

What if you must design a rate limiter as a reusable component?

#### **Himanshu:**

A rate limiter decides whether a given action is allowed right now, based on how many times it has happened recently. As a component, it should expose a simple method like allow for a given key, hide the algorithm behind an interface so it can be swapped, and be thread safe because many requests will call it at the same time.

A good design has three concerns:

- the rule: how many actions are allowed per time window
- the algorithm: how we track and decide, such as token bucket
- the state: where the counts live, in memory or in a shared store

#### **Interviewer:**

Can you explain the core idea with a simple real world example?

#### **Himanshu:**

Sure.

Think of a bucket that drips in coins at a steady rate, say one coin every second, up to a maximum it can hold. Each time you want to act, you must take one coin. If the bucket has coins you proceed, and if it is empty you wait. Short bursts are fine because the bucket can hold a few coins, but the long term rate is fixed by the drip.

That bucket of coins is the token bucket. The coins are tokens, and each request spends one.

#### **Interviewer:**

How would you structure the classes?

#### **Himanshu:**

I would code to an interface so the strategy can change without touching callers.

- a RateLimiter interface with a single method, allow for a given key
- a TokenBucketLimiter implementation holding tokens, a refill rate, and a capacity
- the bucket refills based on elapsed time and removes a token on each allowed call
- a store, in memory for one server or a shared store like Redis for many servers

#### **Interviewer:**

How do you make it thread safe?

#### **Himanshu:**

Many threads will hit the same bucket at once, so the refill and the take must happen together without interference. I would make the check and decrement atomic, either by guarding the bucket with a lock for the short critical section, or by using atomic operations so two threads cannot both spend the last token. The critical section is tiny, just compute the refill and try to remove one token, so the locking cost stays low.

#### **Interviewer:**

How do you keep it flexible for the future?

#### **Himanshu:**

- hide the algorithm behind the interface so you can swap token bucket for sliding window
- make the limit and window configurable per key or per client tier
- keep the state behind a small abstraction so local and shared stores are interchangeable
- return not just allowed or denied, but how long to wait, so callers can back off

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

A rate limiter answers whether an action is allowed now, and it must be simple to use, swappable, and thread safe.

My approach is to:

- expose a RateLimiter interface with an allow method
- implement it with the token bucket algorithm for steady rates with small bursts
- make the check and token removal atomic so it is safe under concurrency
- keep the algorithm and the storage behind abstractions so both can change

The key idea is a clean interface over a token bucket, with the critical section kept small and atomic.
