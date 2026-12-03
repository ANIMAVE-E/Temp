# What if a celebrity post triggers a fanout storm?

*HLD › Real-time*

Difficulty: **Hard** · Read: 10 min · Tags: fanout, timeline, hotkey

> Handling the celebrity problem in feeds by mixing fanout on write for normal users with fanout on read for huge accounts.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-celebrity-fanout-storm

#### **Interviewer:**

What if a celebrity with millions of followers posts and triggers a fanout storm?

#### **Himanshu:**

This is the famous celebrity problem in feed systems. Normally, when someone posts, we copy that post into the feed of each follower, which is called fanout on write. It makes reading the feed fast. But when a celebrity with millions of followers posts, that single action means millions of writes at once, which floods the system.

The fanout storm shows up as:

- one post causing millions of feed writes in a burst
- the system overloading and feed updates lagging for everyone
- huge wasted work, since many followers may not even open the app soon

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Imagine a town crier who normally tells news to a few people on each street, which is quick. Now imagine a famous person whose announcement must be hand delivered as a separate letter to a million homes at the very same moment. The delivery service simply cannot push that many letters out at once without collapsing.

Hand delivering to every follower is fanout on write. For a celebrity, that is the storm we must avoid.

#### **Interviewer:**

How do you solve the celebrity problem?

#### **Himanshu:**

The trick is to use a hybrid of two strategies based on follower count.

- for normal users, keep fanout on write: copy the post into each follower feed so reads stay fast
- for celebrities, switch to fanout on read: do not copy the post out, store it once
- when a user opens their feed, pull in posts from the few huge accounts they follow and merge them with their precomputed feed
- this turns millions of writes into a small number of reads at view time

#### **Interviewer:**

Why does fanout on read fix the storm?

#### **Himanshu:**

Because the expensive work only happens for users who actually look, and only for the handful of celebrity accounts they follow. Instead of one post causing millions of immediate writes, the celebrity post is stored once and merged into each feed lazily when that user reads. The cost moves from a giant write burst to a small, on demand read, which is far cheaper overall.

#### **Interviewer:**

How do you keep the merged feed fast?

#### **Himanshu:**

- cache each celebrity recent posts so the read side merge is cheap
- precompute and cache the normal part of each user feed
- merge the two at read time and cache the final feed briefly
- pick the threshold for who counts as a celebrity by follower count and tune it

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

A celebrity post causes a fanout storm because copying it to millions of followers at once overwhelms the system.

My approach is to:

- use fanout on write for normal users so their followers read fast
- use fanout on read for celebrities so one post is stored once, not copied millions of times
- merge celebrity posts into a user feed when they open the app
- cache both sides so the merge stays fast

The key idea is to avoid doing millions of writes for one post by pulling celebrity content in lazily at read time.
