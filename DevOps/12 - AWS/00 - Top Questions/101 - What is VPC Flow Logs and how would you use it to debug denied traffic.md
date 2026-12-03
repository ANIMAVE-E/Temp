# What is VPC Flow Logs and how would you use it to debug denied traffic

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-vpc-flow-logs-and-how-would-you-use-it-to-debug-denied-traffic

#### **Interviewer:**

What is VPC Flow Logs and how would you use it to debug denied traffic?

#### **Himanshu:**

VPC Flow Logs capture metadata about network traffic flowing through a VPC including whether each flow was accepted or rejected.

You would use it to see exactly which traffic is being denied and by inference narrow down which security control is blocking it.

#### **Interviewer:**

Why does knowing traffic was rejected help narrow down which specific control is causing the block?

#### **Himanshu:**

- The rejected flow record shows the source destination and port giving concrete detail to investigate
- That detail lets you check the relevant security group and network ACL rules for that exact traffic pattern
- Without Flow Logs you would be guessing at which control might be responsible rather than confirming it directly

#### **Interviewer:**

What would a Flow Log entry show you that would help pinpoint whether the block came from a security group or a network ACL?

#### **Himanshu:**

The log itself does not directly state which control blocked it but the traffic pattern often points investigators toward the likely candidate.

Cross referencing the exact source destination and port against both rule sets usually reveals which one is responsible.

#### **Interviewer:**

Would you enable VPC Flow Logs proactively or only turn them on after a connectivity problem has already occurred?

#### **Himanshu:**

Proactively enabling them on critical VPCs means the data is already available the moment a problem needs investigating.

Turning them on reactively after a problem starts means losing visibility into exactly what happened before that point.

#### **Interviewer:**

Have you used VPC Flow Logs to debug a real denied traffic problem and identify the specific blocking rule?

#### **Himanshu:**

Yes Flow Logs showed traffic being rejected on a specific port which pointed directly to an overly restrictive security group rule.

Without that log data the team would have been guessing across several possible security controls instead of confirming the exact one.

It was a clear example of how Flow Logs turn a vague connectivity complaint into a precise actionable investigation.
