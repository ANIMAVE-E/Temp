# What are Kubernetes Workloads

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-are-kubernetes-workloads

#### **Interviewer:**

What counts as a Kubernetes Workload?

#### **Himanshu:**

The general term for any object type responsible for running and managing Pods.

Deployments StatefulSets DaemonSets and Jobs are all different kinds of Workload resources.

#### **Interviewer:**

Why does Kubernetes provide several different Workload types instead of just one general purpose one?

#### **Himanshu:**

Because different applications need different guarantees around identity ordering and completion.

A stateless web server a database and a one time batch task each have meaningfully different requirements that a single generic type could not cleanly express.

#### **Interviewer:**

Can you map each common Workload type to the kind of application it fits best?

#### **Himanshu:**

- Deployment for stateless replaceable application instances
- StatefulSet for applications needing stable identity and storage
- DaemonSet for something that must run on every node
- Job for a task that runs to completion once
- CronJob for a task that runs on a repeating schedule

#### **Interviewer:**

Why not just build every workload on top of a raw Pod directly instead of going through these higher level types?

#### **Himanshu:**

Because a raw Pod on its own has no self healing behavior. If it dies nothing brings it back automatically.

Workload types like Deployments add that reconciliation layer. Constantly checking the actual state against the desired state and correcting drift.

#### **Interviewer:**

Have you had to pick between two different Workload types for a real application and second guessed the choice later?

#### **Himanshu:**

Yes we initially ran a scheduled data export as a Deployment with a sleep loop inside the container which was honestly the wrong tool for the job.

Switching it to a proper CronJob gave us native scheduling retry behavior and clean completion tracking that the Deployment based approach never had.

It was a good reminder to think through which Workload type matches the real shape of the task rather than defaulting to whatever felt familiar.
