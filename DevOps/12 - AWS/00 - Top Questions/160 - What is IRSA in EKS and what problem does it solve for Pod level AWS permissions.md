# What is IRSA in EKS and what problem does it solve for Pod level AWS permissions

*AWS › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-irsa-in-eks-and-what-problem-does-it-solve-for-pod-level-aws-permissions

#### **Interviewer:**

What is IRSA in EKS and what problem does it solve for Pod level AWS permissions?

#### **Himanshu:**

IRSA lets individual Kubernetes pods assume a specific IAM role rather than sharing the broader permissions of the entire worker node.

It solves the problem of overly broad node level permissions being available to every pod scheduled on that same node.

#### **Interviewer:**

Why is sharing node level permissions across every pod on that node such a real security concern?

#### **Himanshu:**

- A pod compromise could grant an attacker access to every permission the underlying node has been granted
- That risk grows significantly as more unrelated workloads with different permission needs share the same node
- IRSA scopes permissions down to exactly what each individual pod truly needs rather than the whole node's access

#### **Interviewer:**

How does IRSA technically achieve this pod level permission scoping under the hood?

#### **Himanshu:**

It uses a service account annotation mapping a Kubernetes service account to a specific IAM role through OIDC federation.

That mapping lets the pod obtain temporary credentials scoped specifically to its own assigned role rather than the node's broader access.

#### **Interviewer:**

Would you say IRSA is essential for any EKS cluster running multiple workloads with different AWS permission needs?

#### **Himanshu:**

Yes without IRSA those different workloads would either need to share overly broad node permissions or run on separate dedicated nodes entirely.

IRSA solves that problem elegantly without requiring the operational overhead of maintaining separate node pools per permission requirement.

#### **Interviewer:**

Have you implemented IRSA to fix an overly broad permission setup where multiple pods shared the same node level access?

#### **Himanshu:**

Yes a cluster had every pod inheriting the same broad node IAM role regardless of what each individual workload truly needed.

Implementing IRSA scoped each workload down to its own specific role which closed a significant unnecessary blast radius risk.

That change reflected the same least privilege discipline that matters for any IAM identity applied specifically to the Kubernetes pod level.
