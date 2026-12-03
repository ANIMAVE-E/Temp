# What is a multi container Pod and when would you use one

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-multi-container-pod-and-when-would-you-use-one

#### **Interviewer:**

What is a multi container Pod and when would you reach for one?

#### **Himanshu:**

A Pod running more than one container that are meant to work closely together as a single logical unit.

You would reach for this when one container needs to support another rather than being an independent workload of its own.

#### **Interviewer:**

What are the common patterns for structuring a multi container Pod?

#### **Himanshu:**

- Sidecar containers that extend the main container such as a log shipper or a proxy
- Init containers that run and complete before the main container even starts
- Ambassador containers that proxy network connections on behalf of the main container

#### **Interviewer:**

Why not just run those helper responsibilities as their own completely separate Pod instead of bundling them together?

#### **Himanshu:**

Because a separate Pod would not share the same network namespace or the same lifecycle as the main container.

A sidecar handling something like log shipping needs to start and stop alongside the container producing those logs. Not run independently on its own schedule.

Bundling them into one Pod is what guarantees they are always co-located and always scheduled together.

#### **Interviewer:**

Have you built a multi container Pod and what tradeoff did you run into?

#### **Himanshu:**

Yes we ran an authentication proxy as an ambassador container in front of our main application container inside the same Pod.

The main container talked to localhost and the proxy handled the actual external authentication flow. Simplifying the application code a lot.

The tradeoff was that both containers now shared the same resource limits and the same restart behavior which meant we had to size the Pod carefully so one container's load did not starve the other.
