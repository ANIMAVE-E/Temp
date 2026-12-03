# What is Azure Cosmos DB and what consistency models does it offer

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-azure-cosmos-db-and-what-consistency-models-does-it-offer

#### **Interviewer:**

What is Azure Cosmos DB and what consistency models does it offer?

#### **Himanshu:**

Cosmos DB is Azure's globally distributed multi model database service built for low latency access at massive scale.

It offers five consistency models ranging from strong to eventual letting you choose the right tradeoff between consistency and performance.

#### **Interviewer:**

Why does offering multiple consistency models rather than just one matter for how a team designs their application on Cosmos DB?

#### **Himanshu:**

- Strong consistency guarantees correctness but sacrifices latency and availability during network partitions
- Eventual consistency offers the best latency but risks returning stale data under certain conditions
- The middle tier models let teams tune that tradeoff precisely to their specific application's actual requirements

#### **Interviewer:**

What kind of application would specifically need Cosmos DB's strong consistency model despite its latency cost?

#### **Himanshu:**

A financial transaction system where reading stale data right after a write could cause a real correctness problem needs that guarantee.

The latency cost is a worthwhile tradeoff there given how serious the consequences of stale data would otherwise be.

#### **Interviewer:**

Would you default to strong consistency across every Cosmos DB application to avoid ever worrying about staleness?

#### **Himanshu:**

No defaulting to strong consistency everywhere sacrifices latency and availability benefits many applications do not need at all.

Choosing the right consistency model deliberately per application gives better overall performance than a blanket conservative default.

#### **Interviewer:**

Have you chosen a specific Cosmos DB consistency model for a real application based on its actual correctness requirements?

#### **Himanshu:**

Yes a shopping cart application used session consistency since users needed to see their own writes immediately without a global strong guarantee.

That middle ground gave the application the correctness it truly needed without paying the full latency cost of strong consistency everywhere.

It was a deliberate choice grounded in the application's real requirements rather than defaulting to either extreme without consideration.
