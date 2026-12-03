# What is a Request Unit in Cosmos DB

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-a-request-unit-in-cosmos-db

#### **Interviewer:**

What is a Request Unit in Cosmos DB?

#### **Himanshu:**

A Request Unit is the normalized measure of the cost of any operation in Cosmos DB abstracting away CPU memory and IO costs.

Every read write or query consumes a specific number of Request Units letting you provision and reason about throughput consistently.

#### **Interviewer:**

Why does abstracting operation cost into this single normalized unit matter compared to reasoning about raw CPU or IO directly?

#### **Himanshu:**

- A single unit lets you provision throughput without needing to understand underlying hardware resource details
- Request Units are consistent regardless of item size or query complexity making capacity planning predictable
- That abstraction significantly simplifies reasoning about cost and performance for application developers

#### **Interviewer:**

What factors would cause one query to consume significantly more Request Units than a simpler operation?

#### **Himanshu:**

Query complexity like cross partition queries or large result sets consumes far more Request Units than a simple point read.

Understanding those cost differences helps a team design queries that use Request Units efficiently rather than wastefully.

#### **Interviewer:**

How would you diagnose a container that is throttling due to exceeding its provisioned Request Unit capacity?

#### **Himanshu:**

Review the container's metrics to identify which specific operations are consuming the most Request Units during peak load.

That investigation often reveals an inefficient query pattern that could be optimized rather than simply requiring more provisioned capacity.

#### **Interviewer:**

Have you optimized a Cosmos DB workload's Request Unit consumption and seen a meaningful reduction in required throughput?

#### **Himanshu:**

Yes an inefficient cross partition query was consuming a disproportionate share of the container's total provisioned Request Units.

Rewriting that query to target a single partition cut its Request Unit cost dramatically and freed up capacity for the rest of the workload.

That optimization avoided needing to simply throw more provisioned throughput at what was really an inefficient query design problem.
