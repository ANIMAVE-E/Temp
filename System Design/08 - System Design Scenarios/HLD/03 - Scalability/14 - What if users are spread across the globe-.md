# What if users are spread across the globe?

*HLD › Scalability*

Difficulty: **Hard** · Read: 10 min · Tags: geo, cdn, multiregion

> Serving a global audience with low latency using edge caching, multiple regions, and geo routing.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-global-low-latency-needed

#### **Interviewer:**

What if your users are spread across the globe and all expect low latency?

#### **Himanshu:**

If everything runs in one region, users on the other side of the world suffer, because their requests travel a long physical distance and back, which adds real latency no amount of code can remove. To serve a global audience quickly, you have to move data and computation closer to where users actually are.

A single region setup hurts distant users because:

- network round trips across continents add unavoidable delay
- all traffic funnels to one place, which is far for most of the world
- a problem in that one region affects everyone everywhere

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Imagine a single warehouse for the whole world. Customers far away wait days for shipping. So large retailers build regional warehouses, and your order ships from the one nearest you, arriving quickly. The goods are placed close to demand.

In a system, regional data centers and edge caches are those nearby warehouses, placing content close to users.

#### **Interviewer:**

How would you design for low global latency?

#### **Himanshu:**

I would push static and cacheable content to the edge, and run the application in multiple regions.

- use a content delivery network so images, scripts, and cacheable responses are served from edge locations near users
- deploy the application in multiple regions so dynamic requests are handled close to the user
- route each user to the nearest healthy region using geo aware DNS or anycast
- keep a copy of the data each region needs nearby, rather than always reaching back to one home region

#### **Interviewer:**

How do you keep data consistent across regions?

#### **Himanshu:**

This is the hard part, because syncing data across the globe takes time. A common pattern is one region that owns writes for a piece of data while other regions keep read replicas for fast local reads. Writes go to the owner and replicate outward, so reads are fast everywhere and writes are consistent at the owner. For data that can tolerate it, you allow each region to accept writes and reconcile later with conflict resolution. The choice depends on how strict that data must be.

#### **Interviewer:**

What trade offs come with going multi region?

#### **Himanshu:**

- more regions mean more operational complexity and cost
- cross region data sync introduces lag and possible conflicts
- you must decide per data type whether reads can be local and slightly stale
- failover between regions must be tested so a region outage is survivable

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

Serving a global audience with low latency means moving content and computation close to users instead of keeping everything in one place.

My approach is to:

- serve cacheable content from a content delivery network at the edge
- run the application in multiple regions and route users to the nearest one
- keep nearby read copies of data, with a clear owner for writes
- decide consistency per data type and test region failover

The key idea is that distance is latency, so you bring the system to the user rather than the user to the system.
