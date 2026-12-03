# What if you must choose between consistency and availability?

*HLD › Reliability*

Difficulty: **Hard** · Read: 10 min · Tags: cap, consistency, availability

> Using the CAP theorem to decide between strong consistency and high availability during a network partition.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-cap-tradeoff-needed

#### **Interviewer:**

What if you must choose between consistency and availability in a distributed system?

#### **Himanshu:**

This is the heart of the CAP theorem. In a distributed system, when a network partition happens and nodes cannot talk to each other, you can keep the system consistent or keep it available, but not both at the same time. So the real decision is what to do during a partition: reject requests to stay correct, or serve them and risk returning stale or conflicting data.

During a partition you are forced to pick one of two behaviours:

- stay consistent: refuse reads or writes that cannot be safely confirmed, so users may see errors
- stay available: keep answering, but some nodes may serve old data that is reconciled later

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Imagine two bank branches that normally share one ledger over the network. If the link between them breaks, they have a choice. They can freeze withdrawals until the link is back, which is safe but blocks customers. Or they can keep allowing withdrawals locally, which keeps customers happy but risks two branches letting the same money out twice.

Freezing is choosing consistency. Allowing local withdrawals is choosing availability. The broken link is the network partition that forces the choice.

#### **Interviewer:**

How do you decide which one to pick?

#### **Himanshu:**

I decide per feature, based on what is worse for the user: a wrong answer or no answer.

- choose consistency for money, inventory, bookings, and anything where a wrong value causes real harm
- choose availability for feeds, likes, profiles, and content where a brief stale value is harmless
- remember that when there is no partition, you can have both strong consistency and availability
- you can even mix levels: strong consistency on the few critical operations, high availability on the rest

#### **Interviewer:**

How do systems that pick availability stay correct in the end?

#### **Himanshu:**

They accept temporary disagreement and then reconcile. While partitioned, each side keeps working on its own copy. When the network heals, the system merges the changes using techniques like version numbers, last writer wins, or conflict free data types that can merge automatically. This is eventual consistency: the data is allowed to differ for a while but always converges to one agreed value.

#### **Interviewer:**

What trade offs should you keep in mind?

#### **Himanshu:**

- strong consistency adds latency because nodes must coordinate before answering
- high availability adds complexity because you must detect and resolve conflicts later
- most real systems are not all or nothing, they tune consistency per operation

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

CAP says that during a network partition you must choose between consistency and availability, so the design question is which one each feature needs.

My approach is to:

- pick consistency for critical data like payments and inventory
- pick availability for low risk data like feeds and profiles
- use eventual consistency and conflict resolution where I chose availability
- enjoy both when there is no partition, and tune the level per operation

The key idea is that you are not choosing one rule for the whole system, you are choosing the right behaviour for each piece of data.
