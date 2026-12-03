# What are resource requests and limits

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-are-resource-requests-and-limits

#### **Interviewer:**

What are resource requests and limits in Kubernetes?

#### **Himanshu:**

A request is the amount of CPU or memory Kubernetes reserves and guarantees for a container.

A limit is the absolute maximum that container is allowed to use.

#### **Interviewer:**

How does the scheduler use requests specifically when deciding where to place a Pod?

#### **Himanshu:**

It looks for a node with enough unreserved capacity to satisfy the Pod's requested amount.

Requests are what the scheduler reasons about for placement decisions. Limits do not factor into that specific initial placement decision at all.

#### **Interviewer:**

What happens if a container tries to use more than its configured limit?

#### **Himanshu:**

- For CPU the container gets throttled. It is slowed down rather than killed outright
- For memory the container gets OOM killed immediately once it exceeds the limit
- This difference exists because CPU can be shared and rationed gradually while memory fundamentally cannot be reclaimed the same way

#### **Interviewer:**

Why would you want to set a request lower than the limit rather than just setting them to the exact same value?

#### **Himanshu:**

Setting them equal gives you predictable guaranteed behavior but sacrifices some real efficiency.

Requests reserve capacity whether or not the container is using it at any given moment.

A lower request than limit lets a container burst above its typical baseline usage when needed while still keeping the node's overall resource accounting realistic and honest for scheduling purposes.

#### **Interviewer:**

Have you had to tune requests and limits to fix a real production issue?

#### **Himanshu:**

Yes a service had no resource limits configured at all and a memory leak in it eventually consumed enough memory to affect other Pods sharing that same node.

Adding both a proper request and a proper limit meant that same leak would now only affect that one specific container. It would get OOM killed within its own configured boundary instead of impacting its neighbors on the node.

That single change turned a noisy neighbor problem into a fully contained isolated one.
