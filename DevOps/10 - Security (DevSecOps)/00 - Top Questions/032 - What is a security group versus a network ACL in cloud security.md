# What is a security group versus a network ACL in cloud security

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-a-security-group-versus-a-network-acl-in-cloud-security

#### **Interviewer:**

What is a security group versus a network ACL in cloud security?

#### **Himanshu:**

A security group operates at the instance level and is stateful tracking connections automatically.

A network ACL operates at the subnet level and is stateless requiring explicit rules for both directions of traffic.

#### **Interviewer:**

Why does that stateful versus stateless distinction matter so much for how you configure each one?

#### **Himanshu:**

- A stateful security group automatically allows return traffic for an already permitted connection
- A stateless network ACL needs a separate explicit rule for that same return traffic
- Forgetting that difference is a common source of confusing connectivity problems

#### **Interviewer:**

Why would you use both a security group and a network ACL together rather than just one?

#### **Himanshu:**

They provide two independent layers so a misconfiguration in one does not automatically expose everything.

The network ACL acts as a coarser subnet wide backstop behind the more granular instance level security group.

#### **Interviewer:**

What would you check first when troubleshooting unexpected blocked traffic between two cloud resources?

#### **Himanshu:**

The security group rules first since they are usually the more commonly misconfigured of the two.

Only after ruling those out would checking the network ACL's stateless rules typically make sense.

#### **Interviewer:**

Have you debugged a real connectivity issue that turned out to be a network ACL rather than a security group problem?

#### **Himanshu:**

Yes traffic was mysteriously failing despite security group rules looking completely correct on review.

The actual cause was a missing return traffic rule on the stateless network ACL that security groups would never have needed.

That investigation reinforced why understanding the stateful versus stateless distinction matters during real troubleshooting.
