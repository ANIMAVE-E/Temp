# What if stale cache causes financial inconsistency?

*LLD › Caching*

Difficulty: **Hard** · Read: 9 min · Tags: cache-invalidation, consistency, ttl

> Strong consistency reads for financial paths, version-tagged cache entries, and write-through for money-critical data.

Source: https://algorithmxlr8.io/system-design-scenario/lld-stale-cache-financial

#### **Interviewer:**

What if stale cache causes financial inconsistency?

#### **Himanshu:**

If stale cache causes financial inconsistency, then users may see outdated financial data, which can lead to incorrect business decisions or wrong transactions.

This is very dangerous in systems like:

- banking
- trading platforms
- payment systems
- wallet applications

Because financial systems require very high data accuracy.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine a wallet application.

Suppose a user originally has ₹10,000 balance stored in cache.

Now the user sends ₹4,000 to someone.

The database updates correctly and the actual balance becomes ₹6,000.

But due to delayed cache refresh, the cache still shows ₹10,000 for some time.

Now if another transaction happens immediately using stale cached data, the system may incorrectly allow extra spending.

This creates financial inconsistency because users are seeing outdated balance information.

#### **Interviewer:**

Why does stale cache happen?

#### **Himanshu:**

Because cache and database are separate systems.

Sometimes:

- cache refresh gets delayed
- invalidation fails
- replication is slow
- network issues occur

So the cache may temporarily contain old data even though the database already has newer values.

#### **Interviewer:**

Why is stale cache especially dangerous in financial systems?

#### **Himanshu:**

Because financial systems require strong consistency.

Even small inconsistencies can create:

- incorrect balances
- duplicate transactions
- overspending
- accounting mismatches

Unlike social media or recommendation systems, outdated financial data can directly affect money and trust.

#### **Interviewer:**

So how do companies handle this problem?

#### **Himanshu:**

For critical financial operations, systems usually avoid depending only on cache.

Important validations are often done directly against the database or strongly consistent storage.

Caching may still be used for performance, but sensitive operations verify fresh data before final processing.

#### **Interviewer:**

Can cache invalidation help here?

#### **Himanshu:**

Yes.

Proper cache invalidation is very important.

Whenever financial data changes:

- cache should update immediately
- or old cache entries should be removed safely

Otherwise stale data may continue serving incorrect information.

#### **Interviewer:**

Do some systems avoid caching financial balances completely?

#### **Himanshu:**

Yes.

Some highly critical systems avoid caching sensitive balances entirely or use very short cache lifetimes.

Because consistency is often more important than performance in financial workflows.

#### **Interviewer:**

Can distributed systems make this problem harder?

#### **Himanshu:**

Definitely.

In distributed systems:

- multiple services
- replicas
- caches
- asynchronous updates

all increase the possibility of stale data temporarily existing.

That is why financial systems are designed very carefully around consistency guarantees.

#### **Interviewer:**

Have you seen similar issues in real projects?

#### **Himanshu:**

Yes.

I saw situations where cached user-related data was slightly delayed compared to the database during heavy traffic.

Although it was not financial data, it showed how stale cache can create inconsistent user experience.

We improved cache invalidation and reduced dependency on cached values for critical operations.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Caching improves performance, but stale cache can become dangerous when strong consistency is required.

Especially in financial systems, correctness is always more important than speed.

So critical operations should always validate important data carefully instead of blindly trusting cached values.
