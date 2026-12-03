# What is a Deployment and how does it manage rollouts

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-deployment-and-how-does-it-manage-rollouts

#### **Interviewer:**

What is a Deployment and how does it manage rollouts?

#### **Himanshu:**

It is a controller that manages a set of identical Pods. It ensures the desired number stay running and handles rolling out new versions.

You describe the desired state. How many replicas. Which image. The Deployment continuously works to make reality match that description.

#### **Interviewer:**

How does a Deployment roll out a new version without causing downtime?

#### **Himanshu:**

- It creates new Pods running the updated version gradually
- It waits for each new Pod to become ready before continuing
- It removes old Pods only after enough new ones are confirmed healthy
- Traffic shifts naturally to the new Pods as they come online and old ones are removed

#### **Interviewer:**

What controls how aggressive or cautious that rollout process is?

#### **Himanshu:**

MaxSurge and maxUnavailable settings control that specifically.

MaxSurge controls how many extra Pods beyond the desired count can exist temporarily during the rollout.

MaxUnavailable controls how many existing Pods can be down at once during that same process.

#### **Interviewer:**

Does a Deployment create Pods directly itself or is there another layer involved?

#### **Himanshu:**

There is another layer. A Deployment manages a ReplicaSet which is what creates and owns the Pods themselves.

When you update a Deployment it creates a brand new ReplicaSet for the updated version and gradually shifts the replica count from the old ReplicaSet to the new one.

#### **Interviewer:**

Have you had to tune Deployment rollout settings for a real production service?

#### **Himanshu:**

Yes for a service where even a brief reduction in available replicas during a deploy was noticeable to users.

We set maxUnavailable to zero so every single existing Pod stayed up the whole time and only maxSurge allowed extra capacity temporarily during the rollout.

That specific setting meaningfully smoothed out our deploys since capacity never dipped below what we needed even for a moment during the update.
