# What is the difference between provisioned and on demand capacity mode in DynamoDB

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-provisioned-and-on-demand-capacity-mode-in-dynamodb

#### **Interviewer:**

What is the difference between provisioned and on demand capacity mode in DynamoDB?

#### **Himanshu:**

Provisioned mode requires manually setting a fixed read and write capacity while on demand mode scales automatically based on actual traffic.

Provisioned mode is cheaper for predictable steady traffic while on demand suits unpredictable or spiky workloads better.

#### **Interviewer:**

Why would provisioned mode be more cost effective for predictable traffic despite requiring manual capacity planning?

#### **Himanshu:**

- On demand pricing carries a premium per request compared to provisioned capacity pricing
- Steady predictable traffic can be matched closely to provisioned capacity without much waste
- That close match makes the extra planning effort worth the resulting cost savings

#### **Interviewer:**

What risk does on demand mode eliminate that provisioned mode leaves a team exposed to?

#### **Himanshu:**

On demand mode eliminates the risk of throttling during an unexpected traffic spike that exceeds provisioned capacity.

That automatic scaling removes the need to predict traffic accurately in advance for every possible scenario.

#### **Interviewer:**

Would you switch a table between these two modes as its traffic pattern matures over time?

#### **Himanshu:**

Yes starting on demand during an uncertain early period then switching to provisioned once traffic patterns become predictable is common.

That progression captures on demand's safety early on and provisioned's cost efficiency once the pattern is well understood.

#### **Interviewer:**

Have you switched a table's capacity mode based on how its traffic pattern evolved over time?

#### **Himanshu:**

Yes a new table started on demand during launch uncertainty and later moved to provisioned once traffic stabilized predictably.

That switch reduced ongoing cost significantly once the team had enough confidence in the table's steady state traffic pattern.

It was a good example of letting real operational data drive a cost optimization decision rather than guessing upfront.
