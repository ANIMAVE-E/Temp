# What is the difference between a public and a private subnet in a VPC

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-a-public-and-a-private-subnet-in-a-vpc

#### **Interviewer:**

What is the difference between a public and a private subnet in a VPC?

#### **Himanshu:**

A public subnet has a route to an internet gateway allowing direct internet access while a private subnet does not.

Resources in a private subnet typically reach the internet only indirectly through a NAT gateway if they need outbound access.

#### **Interviewer:**

Why would you deliberately place a resource in a private subnet rather than giving it a simpler direct public connection?

#### **Himanshu:**

- A private subnet significantly reduces the attack surface exposed directly to the internet
- Databases and internal services rarely need to be reachable from the public internet at all
- Keeping sensitive resources private is a foundational network security best practice

#### **Interviewer:**

What would typically live in a public subnet versus what would typically live in a private one?

#### **Himanshu:**

Load balancers and bastion hosts commonly sit in public subnets while application servers and databases sit in private ones.

That layout keeps only the minimal necessary entry points exposed while protecting everything behind them.

#### **Interviewer:**

How would a resource in a private subnet reach an external API it depends on without being publicly exposed itself?

#### **Himanshu:**

Traffic routes out through a NAT gateway in the public subnet which lets outbound connections work without any inbound exposure.

That asymmetry lets the private resource initiate connections outward while remaining unreachable from outside.

#### **Interviewer:**

Have you redesigned an architecture to move sensitive resources from a public subnet into a private one?

#### **Himanshu:**

Yes a database had been accidentally placed in a public subnet with a security group as its only real protection.

Moving it into a private subnet added a real network layer of defense rather than relying on a single security control alone.

That change reduced the database's exposure significantly even though the security group rules stayed exactly the same.
