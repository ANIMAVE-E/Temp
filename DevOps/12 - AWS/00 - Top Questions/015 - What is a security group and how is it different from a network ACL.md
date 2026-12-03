# What is a security group and how is it different from a network ACL

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-a-security-group-and-how-is-it-different-from-a-network-acl

#### **Interviewer:**

What is a security group and how is it different from a network ACL?

#### **Himanshu:**

A security group is a virtual firewall attached to individual instances controlling inbound and outbound traffic.

A network ACL operates at the subnet level controlling traffic for every resource within that subnet at once.

#### **Interviewer:**

Why would an architecture need both of these layers rather than relying on just one for network security?

#### **Himanshu:**

- Security groups give fine grained per instance control while network ACLs give broad subnet wide protection
- Layering both provides defense in depth so a misconfiguration in one layer does not fully expose a resource
- Different teams sometimes own each layer giving separate points of control over network security

#### **Interviewer:**

Could you give an example scenario where a network ACL would catch something a security group might miss?

#### **Himanshu:**

A network ACL can explicitly block a known malicious IP range across an entire subnet in one single rule.

Applying that same block individually across every security group in the subnet would be far more error prone.

#### **Interviewer:**

Would you say most teams should rely primarily on security groups or primarily on network ACLs for daily security work?

#### **Himanshu:**

Security groups tend to be the primary daily tool while network ACLs serve more as a broad additional safety net.

That split reflects how security groups offer the finer control most day to day access decisions need.

#### **Interviewer:**

Have you used a network ACL to address a security concern that security groups alone could not handle cleanly?

#### **Himanshu:**

Yes a broad IP range needed blocking across dozens of instances and updating each security group individually was impractical.

A single network ACL rule at the subnet level handled that block cleanly without touching any individual security group.

It was a clear example of when the subnet level layer is the more practical tool for a broad blocking rule.
