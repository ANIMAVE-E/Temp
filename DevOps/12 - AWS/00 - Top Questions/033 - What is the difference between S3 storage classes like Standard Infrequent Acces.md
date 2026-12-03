# What is the difference between S3 storage classes like Standard Infrequent Access and Glacier

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-s3-storage-classes-like-standard-infrequent-access-and-glacier

#### **Interviewer:**

What is the difference between S3 storage classes like Standard Infrequent Access and Glacier?

#### **Himanshu:**

Standard is optimized for frequently accessed data while Infrequent Access and Glacier trade lower storage cost for slower or less frequent retrieval.

Choosing the right class means matching access patterns to the cost and retrieval tradeoff each one offers.

#### **Interviewer:**

Why does matching storage class to actual access pattern matter so much for controlling overall storage cost?

#### **Himanshu:**

- Storing frequently accessed data in a cheaper infrequent access class incurs costly retrieval fees
- Storing rarely accessed data in the standard class wastes money on unnecessary storage premium
- Getting this match right can meaningfully reduce total storage spend at scale

#### **Interviewer:**

How would you determine which storage class is appropriate for a given dataset?

#### **Himanshu:**

Analyze actual access frequency using S3 analytics rather than guessing based on assumptions about the data.

Real access data often reveals patterns that differ from what the team originally assumed about the dataset.

#### **Interviewer:**

Would you ever automate the transition of data between these storage classes over time?

#### **Himanshu:**

Yes lifecycle policies can automatically move data to cheaper classes as it ages and becomes less frequently accessed.

That automation removes the need for manual intervention as access patterns naturally shift over an object's lifetime.

#### **Interviewer:**

Have you used storage class analysis to meaningfully reduce S3 costs for a real workload?

#### **Himanshu:**

Yes analyzing access patterns on an old logs bucket revealed most objects were never accessed after thirty days.

Moving that aging data into Glacier through an automated lifecycle policy cut storage cost for that bucket significantly.

It was a straightforward optimization once the real access data made the right storage class obvious.
