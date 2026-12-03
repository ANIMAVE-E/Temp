# What if cache becomes inconsistent with DB?

*HLD › Storage*

Difficulty: **Medium** · Read: 9 min · Tags: cache-invalidation, write-through, ttl

> Cache invalidation strategies: write-through, write-behind, cache-aside, TTL tuning, and distributed cache coherence.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-cache-inconsistent

#### **Interviewer:**

What if cache becomes inconsistent with the database?

#### **Himanshu:**

If cache becomes inconsistent with the database, then users may see outdated or incorrect data even though the database contains the latest information.

This is a very common challenge in distributed systems because cache and database are separate systems and updates may not always happen at the exact same time.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an e-commerce application.

Suppose a product price changes from ₹1000 to ₹800.

The database updates successfully, but the cache still contains the old value ₹1000.

Now some users may continue seeing the old price from cache while others see the updated value from the database.

This creates inconsistent user experience and can even create business problems.

#### **Interviewer:**

Why does cache inconsistency happen?

#### **Himanshu:**

Because cache updates are often asynchronous.

Sometimes:

- cache invalidation fails
- cache refresh gets delayed
- network issues occur
- multiple services update data simultaneously

So for a short period, cache and database may contain different values.

#### **Interviewer:**

Why is this dangerous?

#### **Himanshu:**

Because applications may make decisions using incorrect data.

For example:

- users may see outdated balances
- inventory counts may become incorrect
- stale prices may appear
- duplicate processing may happen

In critical systems like finance or payments, stale cache can create serious consistency issues.

#### **Interviewer:**

So how do companies handle this problem?

#### **Himanshu:**

One common approach is proper cache invalidation.

Whenever database data changes, the related cache entry is either:

- updated immediately
- or removed so fresh data gets loaded next time

This helps reduce stale data problems.

#### **Interviewer:**

Can TTL help here?

#### **Himanshu:**

Yes.

Caches often use TTL (Time To Live).

After a certain duration, cached data automatically expires and gets refreshed.

This reduces the chance of stale data remaining forever.

But very long TTL values can increase inconsistency risk.

#### **Interviewer:**

Do systems always trust cache for critical operations?

#### **Himanshu:**

Not always.

For highly critical operations like payments or financial balances, systems often verify data directly from the database instead of blindly trusting cache.

Because correctness is more important than speed in such cases.

#### **Interviewer:**

Can distributed systems make this harder?

#### **Himanshu:**

Definitely.

In distributed systems:

- multiple caches
- multiple replicas
- asynchronous updates
- concurrent writes

all increase the possibility of temporary inconsistency.

That is why cache consistency becomes a major architectural challenge at scale.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

I once saw situations where cached user data was not getting refreshed properly after updates.

As a result, some users temporarily saw outdated information.

We improved cache invalidation logic and reduced dependency on stale cached values for critical flows.

After that, consistency became much better.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Caching improves performance, but consistency between cache and database must be handled very carefully.

Systems should always assume stale cache can happen temporarily and design workflows accordingly, especially for critical business operations.
