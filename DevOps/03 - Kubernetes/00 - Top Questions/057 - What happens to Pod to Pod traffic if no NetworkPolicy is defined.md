# What happens to Pod to Pod traffic if no NetworkPolicy is defined

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-happens-to-pod-to-pod-traffic-if-no-networkpolicy-is-defined

#### **Interviewer:**

What happens to Pod to Pod traffic if no NetworkPolicy is defined at all?

#### **Himanshu:**

Every Pod can reach every other Pod across the entire cluster by default.

Namespaces do not provide any network isolation on their own without an explicit NetworkPolicy in place.

#### **Interviewer:**

Why does Kubernetes default to that fully open behavior rather than being locked down by default?

#### **Himanshu:**

Because requiring explicit policy for every single connection out of the box would make the platform hard to get started with.

The tradeoff is that teams need to actively add NetworkPolicies themselves once they care about restricting traffic. It does not happen automatically.

#### **Interviewer:**

What is the actual security risk of leaving that fully open default in place for a production cluster?

#### **Himanshu:**

- A compromised Pod can freely reach any other Pod in any namespace
- Sensitive services like databases have no network level protection beyond application layer authentication
- Lateral movement during a real security incident becomes far easier for an attacker

#### **Interviewer:**

What is a common first step teams take to start locking this down without breaking everything at once?

#### **Himanshu:**

Starting with a default deny all policy in a namespace and then adding specific allow rules for the traffic that is needed.

Rolling that out gradually namespace by namespace is usually safer than trying to lock down the whole cluster in one single change.

#### **Interviewer:**

Have you rolled out a default deny NetworkPolicy in a real cluster and what did it break at first?

#### **Himanshu:**

Yes we rolled out a default deny policy in a namespace holding several internal services.

It immediately broke DNS resolution for those Pods since we had forgotten to explicitly allow egress to the cluster's DNS service.

Adding that one specific egress rule for DNS fixed it and became a standard part of every default deny rollout we did after that.
