# What is the Change Feed in Cosmos DB and what is it used for

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-the-change-feed-in-cosmos-db-and-what-is-it-used-for

#### **Interviewer:**

What is the Change Feed in Cosmos DB and what is it used for?

#### **Himanshu:**

The Change Feed provides an ordered log of changes made to items in a container that downstream consumers can process in real time.

It is used to trigger event driven workflows or replicate data to other systems whenever underlying data changes.

#### **Interviewer:**

Why does having a native ordered change log matter compared to consumers polling the container repeatedly for updates?

#### **Himanshu:**

- Polling repeatedly wastes throughput checking for changes that may not have happened yet
- The Change Feed pushes an efficient real time stream of actual changes rather than requiring repeated full scans
- That efficiency matters significantly at scale where polling overhead would otherwise become substantial

#### **Interviewer:**

What kind of downstream system would typically consume the Change Feed to stay synchronized with Cosmos DB?

#### **Himanshu:**

A search index or a cache that needs to reflect the latest data whenever the underlying source container changes.

The Change Feed lets that downstream system stay eventually consistent without needing to be tightly coupled to every write operation.

#### **Interviewer:**

Would you use the Change Feed for every scenario needing to react to data changes or are there simpler alternatives sometimes?

#### **Himanshu:**

For truly event driven downstream processing the Change Feed fits well while a simple scheduled batch job might suffice for less time sensitive needs.

The right choice depends on how real time the downstream reaction to changes truly needs to be for that specific use case.

#### **Interviewer:**

Have you used the Change Feed to build a real time synchronization pipeline between Cosmos DB and another system?

#### **Himanshu:**

Yes a search index needed to stay synchronized with a Cosmos DB container as products were added or updated throughout the day.

Consuming the Change Feed kept that search index reliably up to date without any manual synchronization process needing to be built separately.

It was a clean example of using a native platform feature to solve a common synchronization need without custom polling logic.
