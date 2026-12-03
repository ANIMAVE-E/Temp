# What is the difference between CloudTrail and VPC Flow Logs

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-cloudtrail-and-vpc-flow-logs

#### **Interviewer:**

What is the difference between CloudTrail and VPC Flow Logs?

#### **Himanshu:**

CloudTrail records API calls made against AWS services while VPC Flow Logs record actual network traffic flowing through a VPC.

CloudTrail tells you what actions were taken through the AWS API while Flow Logs tell you what network traffic really moved.

#### **Interviewer:**

Why would a security investigation need both of these very different kinds of records rather than just one?

#### **Himanshu:**

- CloudTrail shows an API call that opened a security group rule but not whether traffic ever used it
- Flow Logs show the actual network traffic but not who or what triggered the underlying configuration change
- Together they give both the configuration story and the real traffic story for a complete picture

#### **Interviewer:**

Could you give an example investigation where combining both of these logs was necessary to fully understand what happened?

#### **Himanshu:**

Investigating unauthorized access might use CloudTrail to find who opened a port and Flow Logs to see what traffic used it.

Neither log alone tells the complete story that combining both together reveals clearly.

#### **Interviewer:**

Would you enable VPC Flow Logs on every VPC by default given their security investigation value?

#### **Himanshu:**

Generally yes the storage cost is usually reasonable relative to the investigative value they provide during a real incident.

Some teams selectively enable them only on sensitive subnets to manage cost at very large scale specifically.

#### **Interviewer:**

Have you combined CloudTrail and VPC Flow Logs to fully investigate a real security incident?

#### **Himanshu:**

Yes an unusual outbound traffic pattern was traced through Flow Logs while CloudTrail revealed the compromised credential that enabled it.

Neither data source alone would have given the complete picture that combining both provided during that investigation.

It reinforced why enabling both log types matters for truly thorough security investigation capability.
