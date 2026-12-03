# What is a Pod in Kubernetes

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-pod-in-kubernetes

#### **Interviewer:**

What is a Pod in Kubernetes?

#### **Himanshu:**

It is the smallest deployable unit in Kubernetes.

It wraps one or more containers that share networking and storage and always get scheduled together onto the same node.

#### **Interviewer:**

What does a Pod get from Kubernetes that a plain standalone container running on its own does not?

#### **Himanshu:**

- A stable internal IP address shared by every container inside that Pod
- Coordinated scheduling as one single unit rather than each container being placed independently
- A shared lifecycle where containers in the same Pod generally start and stop together

#### **Interviewer:**

Are Pods themselves meant to be long lived things you manage directly?

#### **Himanshu:**

No. Pods are disposable and ephemeral by design.

You almost never create a Pod directly in real practice. You define a higher level controller like a Deployment which then creates and manages Pods on your behalf.

#### **Interviewer:**

Why is that indirection through a controller preferred over just creating Pods directly yourself?

#### **Himanshu:**

A Pod created directly has no automatic recovery behavior at all. If it dies it simply stays dead.

A Deployment on the other hand continuously watches and ensures the desired number of Pods exist. It automatically replaces one that disappears.

That self healing behavior is really one of Kubernetes's most valuable features and it only applies when you go through a proper controller rather than creating Pods directly yourself.

#### **Interviewer:**

Have you ever created a Pod directly rather than through a controller and run into that lack of recovery?

#### **Himanshu:**

Yes early on I created a Pod directly for some quick testing and it got evicted during a node maintenance event.

It simply never came back on its own since nothing was watching to recreate it.

That experience is exactly what taught me to always go through a Deployment even for quick throwaway testing since the recovery behavior is worth having even for something temporary.
