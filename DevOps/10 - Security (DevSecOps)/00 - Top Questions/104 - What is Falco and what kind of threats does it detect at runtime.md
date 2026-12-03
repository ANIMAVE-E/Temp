# What is Falco and what kind of threats does it detect at runtime

*Security (DevSecOps) › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-falco-and-what-kind-of-threats-does-it-detect-at-runtime

#### **Interviewer:**

What is Falco and what kind of threats does it detect at runtime?

#### **Himanshu:**

Falco is an open source runtime security tool watching system calls for behavior that violates defined security rules.

It detects things like unexpected shell execution inside a container sensitive file access or suspicious network activity.

#### **Interviewer:**

Why does watching system calls specifically give Falco visibility other detection approaches might miss?

#### **Himanshu:**

- System calls represent the actual low level actions a process performs on the underlying kernel
- That low level view is hard for malicious code to hide from since almost everything eventually touches a syscall
- Higher level monitoring could miss something a syscall level view naturally catches

#### **Interviewer:**

What would you need to define correctly for Falco to detect real threats without excessive false alarms?

#### **Himanshu:**

Rules tuned to your specific environment's normal behavior rather than relying purely on generic default rules.

Generic rules alone often flag legitimate activity that is completely normal for your specific workloads.

#### **Interviewer:**

Would you deploy Falco across every container in a cluster or only the most sensitive workloads?

#### **Himanshu:**

Broad deployment gives the best coverage though starting with the most sensitive workloads is a reasonable rollout approach.

Expanding coverage over time avoids the operational burden of tuning rules across everything all at once.

#### **Interviewer:**

Have you deployed Falco on a real cluster and did it catch a real runtime threat?

#### **Himanshu:**

Yes Falco flagged an unexpected shell spawning inside a container that had no legitimate reason to run one.

Investigating immediately confirmed active exploitation that no earlier build time scan had ever flagged as a concern.

That catch validated the investment in tuning Falco rules specifically for our own environment's real normal behavior.
