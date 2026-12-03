# What is the difference between a security group being stateful and a network ACL being stateless

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-a-security-group-being-stateful-and-a-network-acl-being-stateless

#### **Interviewer:**

What is the difference between a security group being stateful and a network ACL being stateless?

#### **Himanshu:**

A stateful security group automatically allows return traffic for any connection it already permitted inbound or outbound.

A stateless network ACL requires explicit rules for both directions since it does not track connection state at all.

#### **Interviewer:**

Why does this statefulness difference matter so much for how you would write rules for each of these?

#### **Himanshu:**

- A security group rule allowing inbound traffic automatically permits the matching outbound response
- A network ACL needs a separate explicit outbound rule or the response traffic gets silently blocked
- Forgetting that distinction is a common source of confusing connectivity problems for newer engineers

#### **Interviewer:**

Could you walk through a concrete example of a mistake this statelessness difference commonly causes?

#### **Himanshu:**

Someone allows inbound HTTP on a network ACL but forgets the matching outbound rule for the ephemeral response ports.

The request reaches the server but the response never makes it back out breaking connectivity in a confusing way.

#### **Interviewer:**

How would you debug a connectivity issue that turned out to be caused by this exact kind of statelessness mistake?

#### **Himanshu:**

Check network ACL rules in both directions since a stateful security group misconfiguration rarely produces this specific symptom.

Recognizing that symptom pattern quickly points toward the network ACL rather than the security group as the likely cause.

#### **Interviewer:**

Have you debugged a connectivity problem that traced back to a missing outbound network ACL rule?

#### **Himanshu:**

Yes a service could receive requests but responses never returned and the security group rules looked completely correct.

The network ACL was missing an outbound rule for the ephemeral port range which silently blocked every response.

Adding that missing rule resolved the issue and reinforced why this stateless behavior needs to be understood explicitly.
