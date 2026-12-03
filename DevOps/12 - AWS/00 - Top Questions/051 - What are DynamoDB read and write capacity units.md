# What are DynamoDB read and write capacity units

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-are-dynamodb-read-and-write-capacity-units

#### **Interviewer:**

What are DynamoDB read and write capacity units?

#### **Himanshu:**

Capacity units measure the throughput a DynamoDB table can handle expressed as a defined amount of read or write work per second.

Provisioning enough capacity units ensures the table can handle expected load without throttling requests.

#### **Interviewer:**

Why does under provisioning these capacity units cause such a specific and predictable failure mode?

#### **Himanshu:**

- Requests exceeding provisioned capacity get throttled with an explicit error rather than simply queuing
- That throttling directly translates into failed operations the application needs to handle gracefully
- Predicting real load correctly is essential to avoid frequent throttling under provisioned capacity

#### **Interviewer:**

How would you determine the right amount of capacity units to provision for a new table?

#### **Himanshu:**

Estimate expected read and write volume from projected usage and monitor real metrics to adjust after launch.

Starting with a reasonable estimate and refining based on real observed traffic beats guessing at a fixed number upfront.

#### **Interviewer:**

What would you do if a table's traffic pattern varied significantly throughout the day making fixed capacity hard to plan?

#### **Himanshu:**

Consider on demand capacity mode which scales automatically rather than requiring manually provisioned fixed units.

That mode trades some cost efficiency for eliminating the planning burden of matching provisioned capacity to variable traffic.

#### **Interviewer:**

Have you had to diagnose and fix a throttling problem caused by under provisioned DynamoDB capacity units?

#### **Himanshu:**

Yes a table began throttling during an unexpected traffic spike that exceeded its provisioned write capacity.

Increasing provisioned capacity and later moving that table to on demand mode resolved the recurring throttling for good.

That incident is why I now default to on demand mode for any table with truly unpredictable traffic patterns.
