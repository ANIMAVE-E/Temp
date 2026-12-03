# What is the difference between a route table and a security group

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-a-route-table-and-a-security-group

#### **Interviewer:**

What is the difference between a route table and a security group?

#### **Himanshu:**

A route table decides where network traffic goes while a security group decides whether that traffic is allowed at all.

Traffic first needs a valid route to reach its destination and then needs to pass any security group rules along the way.

#### **Interviewer:**

Why is it important to understand both of these separately when troubleshooting a connectivity problem?

#### **Himanshu:**

- A missing route causes traffic to never even reach its intended destination in the first place
- A blocking security group rule stops otherwise correctly routed traffic from being accepted
- Confusing these two causes looking in the wrong place during troubleshooting and wastes time

#### **Interviewer:**

How would you determine whether a connectivity failure is a routing problem or a security group problem?

#### **Himanshu:**

Check whether traffic reaches the destination at the network level first before investigating security rules at all.

Tools like VPC flow logs or reachability analyzer help distinguish between these two very different failure categories.

#### **Interviewer:**

Could a resource have a perfectly correct route table and still be unreachable due to a security group issue?

#### **Himanshu:**

Yes routing only gets traffic to the right destination while the security group still independently decides whether to accept it.

Both layers need to be correct simultaneously for a connection to succeed end to end.

#### **Interviewer:**

Have you debugged a connectivity issue where the root cause turned out to be routing rather than a security group?

#### **Himanshu:**

Yes a service could not reach a peered VPC despite perfectly correct security group rules on both sides.

The missing route to the peering connection in the route table was the actual root cause the whole time.

That investigation reinforced why checking routing before diving deep into security group rules often saves real time.
