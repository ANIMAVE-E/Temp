# What if you need globally unique IDs at scale?

*HLD › Storage*

Difficulty: **Medium** · Read: 10 min · Tags: uniqueid, snowflake, distributed

> Generating unique, roughly ordered IDs across many servers without a central bottleneck using a Snowflake style scheme.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-unique-id-generation

#### **Interviewer:**

What if you need to generate globally unique IDs across many servers at scale?

#### **Himanshu:**

Many systems need a unique identifier for every new record, like an order or a message. At small scale a database auto increment works, but at large scale, with many servers creating records at once, a single counter becomes a bottleneck and a single point of failure. So the challenge is generating IDs that are unique everywhere, fast to create, and ideally sortable by time, without all servers asking one central source.

A good ID scheme should be:

- unique across every server with no collisions
- generated locally and fast, without a network round trip per ID
- roughly ordered by time so records sort naturally and indexes stay efficient

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Think of how different cities issue vehicle number plates. Each city has its own prefix, so two cities never clash even though neither has to call a central office for every plate. Each city generates plates on its own, and together they stay unique across the country.

Each server is like a city with its own prefix, so it can mint IDs independently while the whole system stays collision free.

#### **Interviewer:**

How would you design such an ID?

#### **Himanshu:**

A popular and proven approach is a Snowflake style ID, which packs several parts into one number:

- a timestamp, so IDs increase over time and sort roughly in order
- a machine or worker id, so two servers never produce the same value
- a per machine sequence number, so a single server can mint many IDs in the same millisecond

Because every part is known locally, each server builds IDs on its own with no coordination, and the timestamp keeps them roughly sorted.

#### **Interviewer:**

What are some alternatives and their trade offs?

#### **Himanshu:**

- UUIDs are simple and fully decentralized, but they are random, so they do not sort by time and can hurt index performance
- a central database sequence is simple and ordered, but it is a bottleneck and a single point of failure
- handing each server a range of IDs to use is fast, but ranges can be wasted and ordering is weaker
- Snowflake style IDs balance all of this: unique, local, and time ordered

#### **Interviewer:**

What pitfalls should you watch for?

#### **Himanshu:**

The main one is clock movement. Since the ID depends on time, if a server clock jumps backward you could repeat a timestamp. I would handle that by refusing to go backward, waiting until the clock catches up, or using a monotonic counter. I would also make sure every machine has a distinct worker id, usually assigned by a coordination service at startup.

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

Generating unique IDs at scale means avoiding a single central counter while keeping IDs unique and ideally time ordered.

My approach is to:

- use a Snowflake style ID built from a timestamp, a machine id, and a sequence number
- let each server generate IDs locally with no per request coordination
- keep them roughly sorted by time so indexes stay efficient
- guard against clock moving backward and assign each machine a unique worker id

The key idea is to give each generator its own space so it can work independently while the whole system stays unique.
