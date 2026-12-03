# How do you roll back a Deployment to a previous revision

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-do-you-roll-back-a-deployment-to-a-previous-revision

#### **Interviewer:**

How do you roll back a Deployment to a previous revision?

#### **Himanshu:**

With kubectl rollout undo deployment against that Deployment's name.

Kubernetes then reverts the Pod template back to the previous ReplicaSet's spec and rolls the change out the same way it rolls forward.

#### **Interviewer:**

How does Kubernetes know what the previous revision even was?

#### **Himanshu:**

Every Deployment keeps a revision history of its old ReplicaSets around by default rather than deleting them immediately.

Each ReplicaSet stores the exact Pod template from that point in time so rolling back means simply switching back to an older ReplicaSet's spec.

#### **Interviewer:**

Can you roll back to a specific revision further back than just the immediately previous one?

#### **Himanshu:**

- Kubectl rollout history shows the list of stored revisions for a Deployment
- Kubectl rollout undo with a specific revision number rolls back to that exact one
- The revisionHistoryLimit field controls how many old ReplicaSets are kept around

#### **Interviewer:**

Does rolling back cause the same kind of temporary disruption that a forward rollout would?

#### **Himanshu:**

No it follows the exact same rolling update mechanics. Respecting maxSurge and maxUnavailable the whole way through.

So a rollback is just as safe from an availability standpoint as any other rolling update would be.

#### **Interviewer:**

Have you had to roll back a real production Deployment and how did it go?

#### **Himanshu:**

Yes a release introduced a subtle bug in how it handled a specific request type that only showed up under real production traffic.

We ran kubectl rollout undo within a couple of minutes of noticing the error rate spike and traffic returned to normal almost immediately.

That fast rollback was only possible because we had kept a reasonable revisionHistoryLimit. Trimming it too aggressively would have left us without that previous good revision to fall back to.
