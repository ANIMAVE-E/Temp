# What is the difference between a Gateway endpoint and an Interface endpoint

*AWS › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-a-gateway-endpoint-and-an-interface-endpoint

#### **Interviewer:**

What is the difference between a Gateway endpoint and an Interface endpoint?

#### **Himanshu:**

A Gateway endpoint works through route table entries and supports only S3 and DynamoDB specifically.

An Interface endpoint uses an elastic network interface with a private IP and supports a much broader range of AWS services.

#### **Interviewer:**

Why does AWS use two different underlying mechanisms rather than one unified approach for all VPC endpoints?

#### **Himanshu:**

- Gateway endpoints predate Interface endpoints and were built specifically for the two highest volume services
- Interface endpoints generalize the pattern to work with a far broader range of AWS services
- That historical evolution explains the split rather than it being an intentional permanent architectural choice

#### **Interviewer:**

Why does a Gateway endpoint being free matter compared to an Interface endpoint which carries an hourly cost?

#### **Himanshu:**

S3 and DynamoDB traffic volume tends to be very high making a free Gateway endpoint particularly valuable for cost savings.

That cost difference is worth understanding when choosing between the two for a service that happens to support both types.

#### **Interviewer:**

Would you always prefer a Gateway endpoint over an Interface endpoint when a service supports both options?

#### **Himanshu:**

Yes since S3 supports Gateway endpoints the free option is generally preferable unless a specific Interface endpoint feature is needed.

That said only S3 and DynamoDB even offer this choice since every other service requires an Interface endpoint exclusively.

#### **Interviewer:**

Have you had to choose between a Gateway and an Interface endpoint for accessing S3 and understood the cost implication?

#### **Himanshu:**

Yes a team initially set up an Interface endpoint for S3 access without realizing the free Gateway endpoint option existed.

Switching to the Gateway endpoint eliminated an unnecessary recurring hourly cost for traffic that never needed the Interface option's added features.

That small correction reinforced why understanding endpoint types matters even for a seemingly minor infrastructure choice.
