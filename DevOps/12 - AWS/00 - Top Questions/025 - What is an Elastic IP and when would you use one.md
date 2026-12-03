# What is an Elastic IP and when would you use one

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-an-elastic-ip-and-when-would-you-use-one

#### **Interviewer:**

What is an Elastic IP and when would you use one?

#### **Himanshu:**

An Elastic IP is a static public IP address you can allocate and attach to a resource independent of its lifecycle.

You would use one when a resource needs a fixed IP that stays the same even if the underlying instance is replaced.

#### **Interviewer:**

Why does an instance's default public IP not already solve this need for a fixed stable address?

#### **Himanshu:**

- A default public IP changes whenever an instance stops and starts again
- Any system relying on a fixed IP like DNS or a firewall allowlist would break with that changing address
- An Elastic IP decouples the address from the instance's own lifecycle entirely

#### **Interviewer:**

Would you recommend using Elastic IPs broadly across an infrastructure or reserving them for specific cases?

#### **Himanshu:**

Reserve them for cases truly needing a fixed address since load balancers already provide stable DNS names for most traffic.

Overusing Elastic IPs adds unnecessary management overhead when a load balancer's DNS name would work just as well.

#### **Interviewer:**

What would happen to an Elastic IP if you released it without detaching it from a running resource first?

#### **Himanshu:**

Releasing an attached Elastic IP immediately disconnects it and the resource loses that specific address right away.

Being careful about that order avoids an unexpected outage caused by losing a fixed address a system depends on.

#### **Interviewer:**

Have you used an Elastic IP to solve a real problem caused by a changing instance address?

#### **Himanshu:**

Yes a legacy system whitelisted a specific IP for a partner integration and needed that address to never change.

Assigning an Elastic IP to the instance kept that partner integration stable through several instance replacements over time.

It was a simple fix for a constraint that would otherwise have required coordinating IP changes with an external partner repeatedly.
