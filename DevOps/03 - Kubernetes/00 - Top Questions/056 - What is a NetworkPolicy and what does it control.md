# What is a NetworkPolicy and what does it control

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-networkpolicy-and-what-does-it-control

#### **Interviewer:**

What is a NetworkPolicy and what does it control?

#### **Himanshu:**

A resource that controls which Pods are allowed to talk to which other Pods over the network.

Without one every Pod in the cluster can reach every other Pod freely by default.

#### **Interviewer:**

How does a NetworkPolicy select which Pods it applies to?

#### **Himanshu:**

Through a label selector matching specific Pods just like a Service uses selectors to find its backends.

Once at least one NetworkPolicy targets a Pod that Pod's traffic is restricted to only what the matching policies explicitly allow.

#### **Interviewer:**

What kinds of rules can go inside a NetworkPolicy?

#### **Himanshu:**

- Ingress rules controlling what traffic is allowed into the selected Pods
- Egress rules controlling what traffic those Pods are allowed to send out
- Rules can match by Pod selector namespace selector or raw IP block

#### **Interviewer:**

Does a NetworkPolicy work on every Kubernetes cluster out of the box?

#### **Himanshu:**

No it depends entirely on the CNI plugin supporting NetworkPolicy enforcement.

Some basic CNI plugins simply ignore NetworkPolicy objects entirely which means they silently do nothing even though the object was created successfully.

#### **Interviewer:**

Have you had to debug a NetworkPolicy that appeared to have no effect at all?

#### **Himanshu:**

Yes we applied a NetworkPolicy expecting it to isolate a sensitive internal service and traffic kept flowing exactly as before.

It turned out the cluster's CNI plugin at the time did not enforce NetworkPolicy objects at all despite accepting them without any error.

Switching to a CNI plugin with enforcement support was the only real fix. Not anything about how the policy itself was written.
