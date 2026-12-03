# What is a network policy's role in limiting the blast radius of a compromised Pod

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-a-network-policys-role-in-limiting-the-blast-radius-of-a-compromised-pod

#### **Interviewer:**

What is a network policy's role in limiting the blast radius of a compromised Pod?

#### **Himanshu:**

A network policy restricts which Pods can communicate with each other rather than allowing unrestricted traffic by default.

If one Pod gets compromised the policy limits which other Pods it can reach over the network at all.

#### **Interviewer:**

Why would default open networking between every Pod in a cluster be a real risk worth addressing?

#### **Himanshu:**

- A compromised Pod with unrestricted network access can reach every other workload in the cluster
- That unrestricted lateral movement turns one small breach into a much larger cluster wide problem
- Restricting network paths ahead of time closes that lateral movement before it can ever happen

#### **Interviewer:**

How would you decide which specific network paths a network policy should allow in practice?

#### **Himanshu:**

Mapping out real required communication between services and denying everything outside that explicit mapping.

Starting from deny by default and adding only what is truly needed keeps the policy meaningfully restrictive.

#### **Interviewer:**

Would you apply network policies to every namespace or only the most sensitive ones?

#### **Himanshu:**

Ideally every namespace though a team might reasonably prioritize the most sensitive ones first during rollout.

Partial coverage still leaves a real gap so full coverage should remain the eventual goal.

#### **Interviewer:**

Have you used a network policy to limit real damage from a compromised Pod?

#### **Himanshu:**

Yes a Pod was compromised through an application vulnerability but its network policy prevented it from reaching sensitive backend services.

That containment kept a real breach limited to a much smaller blast radius than it could have otherwise reached.

It reinforced why network policies matter as a real containment layer rather than an optional configuration detail.
