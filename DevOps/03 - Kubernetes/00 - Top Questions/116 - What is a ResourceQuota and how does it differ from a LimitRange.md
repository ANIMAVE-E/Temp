# What is a ResourceQuota and how does it differ from a LimitRange

*Kubernetes › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-resourcequota-and-how-does-it-differ-from-a-limitrange

#### **Interviewer:**

What is a ResourceQuota and how does it differ from a LimitRange?

#### **Himanshu:**

A ResourceQuota caps the total resource consumption across an entire namespace.

A LimitRange sets default and boundary values for individual containers or Pods within that namespace instead.

#### **Interviewer:**

Can you give an example showing how these two work together in the same namespace?

#### **Himanshu:**

A ResourceQuota might cap the whole namespace at twenty CPU cores total across every Pod.

A LimitRange within that same namespace might set a default request of half a core per container for anyone who does not explicitly specify one themselves.

#### **Interviewer:**

What would happen if a namespace had a ResourceQuota but no LimitRange at all?

#### **Himanshu:**

- Every Pod would be required to explicitly specify its own resource requests and limits
- Without a LimitRange there is no automatic default to fall back on
- A Pod created without explicit requests would be rejected once a ResourceQuota is in place

#### **Interviewer:**

Why does a ResourceQuota force that explicit requirement on every Pod rather than just tracking usage passively?

#### **Himanshu:**

Because tracking a total quota against Pods with undefined resource usage would make the quota meaningless. There would be nothing concrete to measure against the cap.

Requiring explicit requests once a quota is active is what makes that total cap enforceable in a real and predictable way.

#### **Interviewer:**

Have you configured both a ResourceQuota and a LimitRange together for a real namespace and what problem did it solve?

#### **Himanshu:**

Yes for a shared development namespace we set a ResourceQuota to prevent any single team from accidentally consuming the entire cluster's capacity.

We paired it with a LimitRange providing sensible defaults so developers deploying quick test Pods without thinking about resource requests would not immediately get rejected by the quota.

That combination struck a good balance between protecting shared capacity and not creating friction for everyday development work.
