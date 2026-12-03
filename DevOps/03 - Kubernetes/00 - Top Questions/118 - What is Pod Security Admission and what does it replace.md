# What is Pod Security Admission and what does it replace

*Kubernetes › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-pod-security-admission-and-what-does-it-replace

#### **Interviewer:**

What is Pod Security Admission and what does it replace?

#### **Himanshu:**

A built in admission controller that enforces Pod security standards at the namespace level.

It replaces PodSecurityPolicy which was deprecated and eventually removed from Kubernetes entirely.

#### **Interviewer:**

Why was PodSecurityPolicy removed rather than just being improved incrementally?

#### **Himanshu:**

It had a confusing authorization model that many teams found difficult to reason about correctly in practice.

Pod Security Admission was designed specifically to be simpler. Applying one of a small set of predefined security levels directly through a namespace label rather than a complex policy object.

#### **Interviewer:**

How does Pod Security Admission get applied to a namespace in practice?

#### **Himanshu:**

- Through a label on the namespace itself specifying the desired security level
- It can be set to enforce audit or warn depending on how strictly you want violations handled
- Different labels can target different modes independently for the same namespace

#### **Interviewer:**

Why would a team want the audit or warn modes rather than jumping straight to enforce?

#### **Himanshu:**

Because switching straight to enforce on an existing namespace full of Pods could immediately break workloads that violate the policy.

Warn and audit let you see what would be affected first. Giving you a safe way to fix violations before the policy starts blocking anything.

#### **Interviewer:**

Have you rolled out Pod Security Admission across a real cluster and what approach did you take?

#### **Himanshu:**

Yes we started every namespace in warn mode first to see what would be flagged without breaking anything immediately.

After fixing the handful of Pods that were running with unnecessarily broad privileges we switched those namespaces over to enforce mode with confidence that nothing would suddenly break.

That gradual rollout approach avoided the kind of surprise outage that jumping straight to enforce mode could easily have caused.
