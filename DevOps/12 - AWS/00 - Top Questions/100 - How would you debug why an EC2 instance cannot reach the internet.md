# How would you debug why an EC2 instance cannot reach the internet

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-how-would-you-debug-why-an-ec2-instance-cannot-reach-the-internet

#### **Interviewer:**

How would you debug why an EC2 instance cannot reach the internet?

#### **Himanshu:**

Work through the chain methodically checking route table internet or NAT gateway security group and network ACL in that order.

Each layer needs to be correctly configured for outbound connectivity to work end to end.

#### **Interviewer:**

Why is following that specific order important rather than jumping straight to checking security group rules first?

#### **Himanshu:**

- A missing route makes traffic never even attempt to leave the subnet regardless of security rules
- Checking routing first quickly rules out the most fundamental possible cause before investigating finer details
- That systematic order avoids wasting time on security rules when the actual problem is more basic

#### **Interviewer:**

What would a public subnet instance specifically need to have configured correctly to reach the internet directly?

#### **Himanshu:**

A route to an internet gateway a public IP address and security group rules permitting the outbound traffic in question.

Missing any single one of those three specific pieces would break internet connectivity despite the other two being correct.

#### **Interviewer:**

How would the debugging process differ for a private subnet instance that also needs outbound internet access?

#### **Himanshu:**

Check for a route to a NAT gateway instead of an internet gateway since private subnet instances route outbound traffic differently.

That distinction is exactly why understanding the public versus private subnet difference matters during this kind of troubleshooting.

#### **Interviewer:**

Have you debugged a real EC2 connectivity problem where the root cause was different from what you initially suspected?

#### **Himanshu:**

Yes an instance in a private subnet could not reach the internet and the initial suspicion was a security group misconfiguration.

The actual root cause turned out to be a missing NAT gateway route which the security groups had nothing to do with at all.

Working through the chain systematically rather than jumping to the first suspicion found the real cause much faster.
