# What if users see stale data?

*HLD › Storage*

Difficulty: **Medium** · Read: 8 min · Tags: consistency, eventual-consistency, cache-busting

> Eventual vs strong consistency, read-your-writes guarantee, sticky sessions, and cache-busting on critical paths.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-users-see-stale-data

#### **Interviewer:**

What if users see stale data in your system?

#### **Himanshu:**

Stale data means a user reads a value that is no longer the latest, because a more recent update has not reached the copy they read from. It usually happens in systems that use caching or read replicas, where a read can be served from a place that is slightly behind the source of truth.

Stale reads commonly show up when:

- a write goes to the primary but the read comes from a replica that has not caught up
- a cached value is returned after the underlying record already changed
- a CDN or browser serves an older cached response
- two services keep their own copies of the data and they drift apart

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Imagine you change your profile picture. The write updates the primary database, but your friend loads the page from a read replica that has not received the update yet, so for a few seconds they still see the old picture.

The data is not wrong forever, it is just behind for a short window. This is the normal behaviour of an eventually consistent system.

#### **Interviewer:**

Why do we even allow stale data instead of always reading the latest value?

#### **Himanshu:**

Because always reading the absolute latest value is expensive. It forces every read to go to a single source of truth and often to wait for replication or coordination, which hurts performance and availability. Most products accept a small staleness window in exchange for speed and scale, as long as the data eventually becomes consistent.

Allowing a little staleness buys us a lot:

- reads stay fast because they can use caches and replicas
- the system scales because read load is spread across many copies
- it stays available even if the primary is briefly unreachable

#### **Interviewer:**

How do you control or reduce staleness when it actually matters?

#### **Himanshu:**

I pick the right consistency level for each feature instead of forcing one rule everywhere. The main techniques are:

- read your own writes: after a user writes, route their next reads to the primary or to a replica known to be caught up
- use short cache expiry so stale values cannot live long
- invalidate or update the cache the moment the underlying data changes
- version data with a number or timestamp so clients can detect and ignore older values
- for critical data like payments or inventory, read from the primary with strong consistency

#### **Interviewer:**

Can you go deeper on read your own writes?

#### **Himanshu:**

Yes. The most jarring staleness is when a user does an action and then does not see their own change. Read your own writes consistency fixes this by making sure that after a user updates something, their following reads reflect that update, usually by pinning their session to the primary for a short time or by tracking the version they last wrote.

Other users may still see slightly stale data for a moment, which is usually fine, but the person who made the change always sees it immediately.

#### **Interviewer:**

How would you detect staleness problems in production?

#### **Himanshu:**

- monitor replication lag between the primary and its replicas
- track cache hit ratio and the expiry settings on hot keys
- watch for user reports that their changes do not show up
- add metrics that compare the version served by reads against the latest written version

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

Stale data happens when reads come from a cache or replica that is behind the source of truth. It is an expected trade off for speed and scale in an eventually consistent system.

To keep it under control I would:

- give users read your own writes consistency
- use short cache expiry and active cache invalidation
- version data so clients can detect old values
- read critical data straight from the primary

The goal is not to remove staleness everywhere, but to make sure it is small, bounded, and never visible where correctness really matters.
