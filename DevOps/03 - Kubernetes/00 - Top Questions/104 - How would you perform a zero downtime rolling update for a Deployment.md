# How would you perform a zero downtime rolling update for a Deployment

*Kubernetes › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-would-you-perform-a-zero-downtime-rolling-update-for-a-deployment

#### **Interviewer:**

How would you perform a zero downtime rolling update for a Deployment?

#### **Himanshu:**

Configure the rolling update strategy with sensible maxSurge and maxUnavailable values and make sure readiness probes are properly set.

Kubernetes then replaces old Pods with new ones gradually while always keeping enough ready capacity available to serve traffic.

#### **Interviewer:**

Why does a properly configured readiness probe matter so much for achieving zero downtime?

#### **Himanshu:**

Because Kubernetes only routes traffic to Pods that report themselves as ready.

Without a real readiness probe a Pod might get traffic the instant it starts even before its application code has finished initializing. Causing real request failures during the rollout.

#### **Interviewer:**

What other settings besides maxSurge and maxUnavailable matter for a smooth rollout?

#### **Himanshu:**

- A properly tuned readiness probe with sensible initial delay and timeout values
- A reasonable terminationGracePeriodSeconds so old Pods can finish in flight requests before shutting down
- A preStop hook if the application needs extra time to deregister itself cleanly before termination

#### **Interviewer:**

Why would a Pod shutting down abruptly without any grace period cause dropped requests even with everything else configured correctly?

#### **Himanshu:**

Because a request already in flight to that Pod could get cut off mid response if the container is killed the instant termination begins.

The grace period combined with a preStop hook gives the Pod time to finish existing requests and deregister from load balancing before it shuts down.

#### **Interviewer:**

Have you achieved zero downtime on a real rollout and what made the difference compared to earlier attempts?

#### **Himanshu:**

Yes early on our rollouts caused a small number of dropped requests every single deploy because we had no readiness probe configured at all.

Adding a proper readiness probe along with a short preStop hook delay completely eliminated those dropped requests on every rollout after that.

It took measuring request success rate during a deploy to realize the problem existed in the first place. It was not obvious just from watching the rollout status alone.
