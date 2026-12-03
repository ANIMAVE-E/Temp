# How would you check if a Service's Endpoints are populated correctly

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-would-you-check-if-a-services-endpoints-are-populated-correctly

#### **Interviewer:**

How would you check if a Service's Endpoints are populated correctly?

#### **Himanshu:**

With kubectl get endpoints against that Service's name to see the actual list of backing Pod IPs and ports.

An empty or missing Endpoints object is the clearest possible sign that the Service is not finding any matching Pods.

#### **Interviewer:**

What would you check first if Endpoints comes back completely empty?

#### **Himanshu:**

- Compare the Service's selector directly against the labels on the Pods you expect it to match
- Confirm those Pods exist in the same namespace as the Service
- Check whether those Pods are passing their readiness probes

#### **Interviewer:**

Why would a Pod that is running and appears healthy still be missing from a Service's Endpoints list?

#### **Himanshu:**

Because Endpoints only includes Pods that are both label matching and currently passing their readiness probe.

A Pod stuck failing its readiness check stays excluded from Endpoints even though kubectl get pods might still show it as Running.

#### **Interviewer:**

Is there a faster way to spot this mismatch than manually comparing labels by eye?

#### **Himanshu:**

Kubectl get pods with a label selector matching the Service's own selector directly shows you exactly which Pods the Service should be finding.

Comparing that output against the actual Endpoints list side by side usually makes the mismatch obvious almost immediately.

#### **Interviewer:**

Have you caught a real selector mismatch this way before it caused a bigger outage?

#### **Himanshu:**

Yes during a routine label refactor a Deployment's Pod template label was updated but the Service's own selector was accidentally left unchanged.

Checking Endpoints right after the rollout showed it had dropped to empty which caught the mistake within minutes rather than after customers started reporting errors.

Fixing the Service's selector to match the new labels resolved it immediately and it became a checklist item for every future label change after that.
