# What if cache data becomes stale after DB update?

*LLD › Caching*

Difficulty: **Medium** · Read: 8 min · Tags: cache-invalidation, write-through, ttl

> Cache invalidation strategies: write-through, write-behind, cache-aside, TTL, and event-driven invalidation.

Source: https://algorithmxlr8.io/system-design-scenario/lld-cache-stale-after-db

#### **Interviewer:**

What if cache data becomes stale after a database update?

#### **Himanshu:**

If cache data becomes stale after a database update, then users may see old or incorrect information even though the database already contains the latest data.

This happens because cache and database are separate systems, and updates may not happen at the exact same time.

As a result, the application may temporarily serve outdated data.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an e-commerce application where product prices are cached in Redis.

Suppose a product price changes from ₹1000 to ₹800 in the database.

But the cache still contains the old value ₹1000.

Now users visiting the product page continue seeing the old price until the cache gets refreshed or invalidated.

So even though the database has correct data, the application serves stale information from cache.

#### **Interviewer:**

Why does stale cache happen?

#### **Himanshu:**

Usually because cache updates are delayed or invalidation does not happen properly.

Sometimes:

- cache refresh fails
- network issues occur
- multiple services update data simultaneously

As a result, cache and database temporarily become inconsistent.

#### **Interviewer:**

Why is this dangerous?

#### **Himanshu:**

Because applications may make decisions using outdated data.

In critical systems, stale cache can cause:

- incorrect balances
- outdated inventory
- wrong prices
- inconsistent user experience

The impact becomes more serious when strong consistency is important.

#### **Interviewer:**

So how do companies solve this problem?

#### **Himanshu:**

One common approach is cache invalidation.

Whenever database data changes, the related cache entry is removed or updated immediately.

This forces future requests to fetch fresh data from the database.

#### **Interviewer:**

Can TTL help here too?

#### **Himanshu:**

Yes.

Caches often use TTL (Time To Live), which automatically expires old cache entries after some duration.

This reduces the chance of stale data staying forever.

#### **Interviewer:**

Do systems always trust cache for critical operations?

#### **Himanshu:**

Not always.

For highly critical workflows like payments or financial transactions, systems often verify fresh data directly from the database instead of fully depending on cache.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

I saw situations where cached data was not refreshed properly after updates, causing users to temporarily see outdated information.

We improved cache invalidation and reduced dependency on stale cached values for critical operations.

After that, consistency improved significantly.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Caching improves performance, but stale cache is always possible in distributed systems.

So applications should never blindly assume cached data is always perfectly fresh.

Good system design balances both performance and consistency carefully.
