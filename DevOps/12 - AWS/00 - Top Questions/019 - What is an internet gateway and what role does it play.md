# What is an internet gateway and what role does it play

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-an-internet-gateway-and-what-role-does-it-play

#### **Interviewer:**

What is an internet gateway and what role does it play?

#### **Himanshu:**

An internet gateway is the VPC component that enables communication between resources in a VPC and the public internet.

It plays the role of the actual entry and exit point that a public subnet's route table points traffic toward.

#### **Interviewer:**

Why is an internet gateway alone not sufficient to make a subnet public without additional configuration?

#### **Himanshu:**

- The subnet's route table must explicitly route internet bound traffic to the gateway
- Instances also need a public IP address for the gateway to reach them at all
- Missing any one of these pieces leaves the subnet without real internet connectivity despite the gateway existing

#### **Interviewer:**

How would you troubleshoot a subnet that has an internet gateway attached but still cannot reach the internet?

#### **Himanshu:**

Check the route table for a route to the gateway and confirm instances have a public IP and permissive enough security rules.

Working through each of those pieces methodically usually reveals which specific link in the chain is missing.

#### **Interviewer:**

Would every VPC need an internet gateway attached even if none of its resources need direct internet access?

#### **Himanshu:**

No a fully private VPC with no public facing resources has no need for an internet gateway at all.

Attaching one unnecessarily only adds a potential exposure path without providing any real benefit.

#### **Interviewer:**

Have you debugged a connectivity issue that traced back to a missing route to the internet gateway?

#### **Himanshu:**

Yes a newly created subnet had the internet gateway attached at the VPC level but its own route table was never updated.

Adding the missing route immediately resolved connectivity and highlighted how easy that specific step is to overlook.

It reinforced why checking the full chain rather than assuming one piece implies the rest matters during this kind of debugging.
