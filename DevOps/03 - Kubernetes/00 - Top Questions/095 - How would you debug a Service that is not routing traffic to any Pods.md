# How would you debug a Service that is not routing traffic to any Pods

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-would-you-debug-a-service-that-is-not-routing-traffic-to-any-pods

#### **Interviewer:**

How would you debug a Service that is not routing traffic to any Pods?

#### **Himanshu:**

Start by checking the Service's Endpoints to see whether it has found any backing Pods at all.

An empty Endpoints list almost always means the Service's selector is not matching any Pod's labels.

#### **Interviewer:**

What is the most common actual cause of that selector mismatch in real clusters?

#### **Himanshu:**

- A typo in either the Service's selector or the Pod's labels
- Pods that have not reached a ready state yet
- The Service pointing at a different namespace than where the Pods run

#### **Interviewer:**

If Endpoints shows Pod IPs correctly but traffic still is not reaching them what would you check next?

#### **Himanshu:**

Whether the readiness probe on those Pods is passing since a Pod that is running but not ready gets excluded from Endpoints even if it matches the selector.

Also checking the actual target port configuration on the Service against the container's actual listening port for any mismatch there.

#### **Interviewer:**

What tool would you reach for to directly test connectivity to a Pod bypassing the Service entirely?

#### **Himanshu:**

Running a temporary debug Pod inside the cluster and curling the target Pod's IP directly on its container port.

If that direct connection also fails the problem is with the application itself. Not with the Service or its routing at all.

#### **Interviewer:**

Have you debugged a real Service routing issue down to its root cause using this kind of process?

#### **Himanshu:**

Yes a Service showed populated Endpoints but requests through it kept timing out.

Testing a direct curl straight to one of the Pod IPs on the container port also failed which ruled out the Service layer entirely and pointed us at the application itself.

It turned out the application was listening on a different port than what the container spec and Service both assumed. Fixing that port mismatch resolved it immediately.
