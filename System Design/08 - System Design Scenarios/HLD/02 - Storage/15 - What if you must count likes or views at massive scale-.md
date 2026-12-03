# What if you must count likes or views at massive scale?

*HLD › Storage*

Difficulty: **Medium** · Read: 10 min · Tags: counters, aggregation, approximate

> Counting likes and views at scale with in memory counters, batching, sharded counters, and approximate counts.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-counting-at-scale

#### **Interviewer:**

What if you must count likes or views at a massive scale, like millions per second?

#### **Himanshu:**

Counting sounds trivial, but at massive scale it becomes hard. If every like or view does an immediate write to a single database row, that row becomes a hot spot, and millions of updates per second to one place will overwhelm the database and cause contention.

The naive approach breaks because:

- one popular item means millions of writes to the same row
- all those writes contend for the same lock and serialize
- the database cannot keep up and latency spikes

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Imagine counting people entering a huge stadium by making every single person sign one shared notebook at one desk. The line would be enormous. Instead you put a clicker counter at every gate, and at the end you add up all the clickers. Each gate counts independently and you total them later.

The single notebook is the hot database row. The clickers at each gate are local counters that are added up afterward.

#### **Interviewer:**

How would you design counting at scale?

#### **Himanshu:**

The core idea is to not write every event to one place immediately. Instead, count cheaply first and aggregate later.

- increment a fast in memory counter, for example in Redis, instead of the main database on every event
- batch many increments together and flush the total to the database periodically
- use sharded counters: split one count into many sub counters and sum them when reading
- for views, it is fine to count asynchronously through a stream rather than synchronously

#### **Interviewer:**

Can you go deeper on sharded counters?

#### **Himanshu:**

Yes. Instead of one row for a count, you keep several sub counters for the same item, say ten of them. Each increment goes to a randomly chosen sub counter, which spreads the writes across ten places and removes the single hot spot. When you need the total, you read all ten and add them up. You trade a slightly more expensive read for a hugely cheaper and more scalable write.

#### **Interviewer:**

Is it ever acceptable for the count to be approximate?

#### **Himanshu:**

Very often, yes. For likes and especially view counts, being off by a tiny amount for a moment does not matter to the user. That lets us batch and delay updates, and even use probabilistic structures that estimate large counts with very little memory. For something that must be exact, like paid transactions, I would not approximate, but for engagement metrics approximate and eventually correct is the right trade off.

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

Counting at massive scale fails if every event writes to one row, because that row becomes a hot spot.

My approach is to:

- increment fast in memory counters instead of the database on each event
- batch increments and flush totals periodically
- use sharded counters to spread writes and sum on read
- accept approximate, eventually correct counts for engagement metrics

The key idea is to count cheaply in many places and add it all up later, instead of hammering one row.
