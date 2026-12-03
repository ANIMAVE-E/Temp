# What is the difference between soft and hard multi tenancy in Kubernetes

*Kubernetes › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-soft-and-hard-multi-tenancy-in-kubernetes

#### **Interviewer:**

What is the actual difference between soft and hard multi tenancy in Kubernetes?

#### **Himanshu:**

Soft multi tenancy assumes tenants are cooperative and mostly trustworthy. Isolation is enforced through namespaces RBAC and policy.

Hard multi tenancy assumes tenants might be actively hostile toward each other and requires much stronger isolation like separate node pools or separate clusters entirely.

#### **Interviewer:**

Why would namespace based soft multi tenancy be insufficient against a hostile tenant?

#### **Himanshu:**

Because tenants under soft multi tenancy still share the same underlying kernel and node resources.

A sufficiently sophisticated attacker could potentially exploit shared kernel level vulnerabilities to affect other tenants despite namespace boundaries looking solid on the surface.

#### **Interviewer:**

What are some concrete techniques that strengthen isolation toward hard multi tenancy?

#### **Himanshu:**

- Dedicated node pools per tenant so workloads never share the same physical or virtual machine
- Using a sandboxed container runtime like gVisor or Kata Containers for stronger kernel level isolation
- In the most extreme case running fully separate clusters per tenant

#### **Interviewer:**

What would push a team to accept the higher cost and complexity of hard multi tenancy rather than staying with the simpler soft approach?

#### **Himanshu:**

Hosting external customers or competitors where a security failure crossing tenant boundaries would be an unacceptable business risk.

For internal teams within one company the trust level is usually high enough that soft multi tenancy remains a perfectly reasonable and far cheaper choice.

#### **Interviewer:**

Have you had to move from soft toward harder multi tenancy for a real business reason?

#### **Himanshu:**

Yes when we started hosting workloads for external enterprise customers our existing soft multi tenant internal cluster was no longer an acceptable isolation model.

We moved those specific customer workloads onto dedicated node pools with a sandboxed runtime rather than sharing the same nodes as our internal tenants.

That change was directly driven by contractual security requirements from those customers. Not just an internal engineering preference.
