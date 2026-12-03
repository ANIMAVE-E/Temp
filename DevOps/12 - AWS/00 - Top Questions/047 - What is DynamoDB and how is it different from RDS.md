# What is DynamoDB and how is it different from RDS

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-dynamodb-and-how-is-it-different-from-rds

#### **Interviewer:**

What is DynamoDB and how is it different from RDS?

#### **Himanshu:**

DynamoDB is AWS's fully managed NoSQL key value and document database built for massive scale and low latency access.

RDS is relational and structured around tables joins and SQL while DynamoDB trades that structure for horizontal scale and simplicity.

#### **Interviewer:**

Why would a team choose DynamoDB's simpler data model over the richer querying capability of a relational database?

#### **Himanshu:**

- DynamoDB scales horizontally to handle massive throughput that would strain a traditional relational database
- Its predictable low latency access pattern suits workloads needing consistent fast performance at scale
- Giving up complex joins is a reasonable tradeoff when the access pattern is simple and well understood upfront

#### **Interviewer:**

What kind of application would be a poor fit for DynamoDB given its data model tradeoffs?

#### **Himanshu:**

An application needing complex ad hoc queries joins or transactions across many different data relationships.

That kind of flexible relational querying is exactly where a traditional database like RDS remains the better fit.

#### **Interviewer:**

Would you ever use both RDS and DynamoDB together within the same overall application architecture?

#### **Himanshu:**

Yes many applications use RDS for complex relational data while using DynamoDB for a specific high throughput simple access pattern.

That combination lets each database handle the part of the workload it is best suited for.

#### **Interviewer:**

Have you chosen DynamoDB over RDS for a specific workload and had that choice pay off at scale?

#### **Himanshu:**

Yes a high throughput event tracking system needed to handle massive write volume that would have strained a relational database.

DynamoDB handled that scale smoothly while a relational alternative would have required significant additional engineering to keep up.

That choice reinforced why matching the database to the actual access pattern matters more than defaulting to a familiar tool.
