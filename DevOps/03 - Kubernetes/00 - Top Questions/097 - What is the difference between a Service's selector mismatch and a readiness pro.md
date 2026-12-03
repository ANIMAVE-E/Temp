# What is the difference between a Service's selector mismatch and a readiness probe failure

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-a-services-selector-mismatch-and-a-readiness-probe-failure

#### **Interviewer:**

What is the actual difference between a Service's selector mismatch and a readiness probe failure? They both seem to result in no traffic reaching a Pod.

#### **Himanshu:**

A selector mismatch means the Service never even considered that Pod a candidate in the first place.

A readiness probe failure means the Pod was correctly matched but is being deliberately excluded because it reported itself as not ready yet.

#### **Interviewer:**

How would you tell these two apart when looking at kubectl output?

#### **Himanshu:**

- Kubectl get pods --show-labels lets you compare Pod labels directly against the Service's selector
- Kubectl describe pod shows the current readiness condition and why it might be failing
- A Pod excluded by a mismatch never shows up as a candidate at all while a readiness failure shows the Pod as Running but not Ready

#### **Interviewer:**

Why does that distinction matter for how urgently you should treat the issue?

#### **Himanshu:**

A selector mismatch usually means a configuration mistake that needs a manifest fix.

A readiness probe failure often points at an actual application health problem. Something wrong with the Pod itself rather than just a routing misconfiguration.

#### **Interviewer:**

Can a Pod ever look completely healthy from the outside while still failing its readiness probe?

#### **Himanshu:**

Yes if the readiness probe checks something narrower than overall Pod health. Like a specific downstream dependency the probe pings that has nothing to do with the container process itself.

This is a really common source of confusion. The Pod's process is fine but the readiness check is failing for a completely unrelated reason.

#### **Interviewer:**

Have you confused these two causes while debugging a real incident before figuring out the actual root cause?

#### **Himanshu:**

Yes I initially assumed a selector mismatch when a set of Pods was missing from a Service's Endpoints.

It turned out the labels matched fine but the readiness probe was checking a downstream cache dependency that was temporarily unavailable. Making every Pod correctly but unhelpfully report itself as not ready.

Once we understood the real cause we fixed the cache dependency issue rather than wasting time double checking labels that were never the problem.
