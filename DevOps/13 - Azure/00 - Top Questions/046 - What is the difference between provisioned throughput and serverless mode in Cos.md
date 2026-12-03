# What is the difference between provisioned throughput and serverless mode in Cosmos DB

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-the-difference-between-provisioned-throughput-and-serverless-mode-in-cosmos-db

#### **Interviewer:**

What is the difference between provisioned throughput and serverless mode in Cosmos DB?

#### **Himanshu:**

Provisioned throughput reserves a fixed amount of Request Unit capacity you pay for regardless of actual usage.

Serverless mode charges based purely on actual consumption without any need to provision or manage capacity ahead of time.

#### **Interviewer:**

Why would a workload with unpredictable or infrequent traffic benefit from serverless mode over provisioned throughput?

#### **Himanshu:**

- Provisioned throughput requires paying for reserved capacity even during periods of little or no actual usage
- Serverless mode only charges for what is truly consumed which suits infrequent or spiky traffic patterns well
- That pay per use model avoids wasting money on idle reserved capacity for unpredictable workloads

#### **Interviewer:**

What kind of workload would be a poor fit for serverless mode despite its attractive pay per use pricing?

#### **Himanshu:**

A high sustained throughput workload would likely cost more under serverless pricing than a well sized provisioned throughput plan.

Serverless mode's value is specifically for unpredictable or infrequent traffic rather than steady high volume workloads.

#### **Interviewer:**

Would you recommend starting a new Cosmos DB workload on serverless mode before committing to provisioned throughput?

#### **Himanshu:**

Yes starting serverless during an uncertain early period then switching to provisioned once traffic patterns become predictable is reasonable.

That progression captures serverless's flexibility early on and provisioned throughput's cost efficiency once the pattern is well understood.

#### **Interviewer:**

Have you switched a Cosmos DB workload's capacity mode based on how its actual traffic pattern evolved over time?

#### **Himanshu:**

Yes a new container started on serverless mode during launch uncertainty and later moved to provisioned throughput once traffic stabilized predictably.

That switch reduced ongoing cost significantly once the team had enough confidence in the container's steady state traffic pattern.

It was a good example of letting real operational data drive a cost optimization decision rather than guessing upfront.
