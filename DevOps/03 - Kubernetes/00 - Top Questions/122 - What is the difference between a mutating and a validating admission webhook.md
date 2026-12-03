# What is the difference between a mutating and a validating admission webhook

*Kubernetes › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-a-mutating-and-a-validating-admission-webhook

#### **Interviewer:**

What is the actual difference between a mutating and a validating admission webhook?

#### **Himanshu:**

A mutating webhook can change the object before it is persisted. Adding defaults or modifying fields.

A validating webhook can only accept or reject the object. It cannot modify anything itself.

#### **Interviewer:**

Why does Kubernetes run mutating webhooks before validating ones in that specific order?

#### **Himanshu:**

Because a mutation might change the object in a way that affects whether it should pass validation.

Running mutation first means validation always sees the final fully modified version of the object rather than an incomplete one that might still change afterward.

#### **Interviewer:**

Can you give a concrete real world example of something a mutating webhook does in practice?

#### **Himanshu:**

- Automatically injecting a sidecar container into every Pod matching certain criteria
- Adding default resource requests to containers that did not specify their own
- Injecting environment variables or labels based on organizational conventions

#### **Interviewer:**

What is a real risk of relying too heavily on mutating webhooks for critical defaults?

#### **Himanshu:**

If the webhook itself becomes unavailable new object creation across the cluster can start failing or silently missing those expected defaults entirely.

This is exactly why webhook availability and failure policy configuration matter. A poorly configured webhook can become a surprising single point of failure for the whole cluster.

#### **Interviewer:**

Have you run into an issue caused by a webhook's availability or failure policy?

#### **Himanshu:**

Yes a mutating webhook responsible for injecting a required sidecar had its failure policy set to fail closed.

When that webhook's own Pod briefly went down every single new Pod creation across the entire cluster started failing until it recovered.

We reconsidered that failure policy afterward for anything non critical enough to tolerate briefly running without the mutation rather than blocking cluster wide scheduling entirely.
