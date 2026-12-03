# What is Workload Identity and what problem does it solve for GKE workloads accessing GCP APIs

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-workload-identity-and-what-problem-does-it-solve-for-gke-workloads-accessing-gcp-apis

#### **Interviewer:**

What is Workload Identity and what problem does it solve for GKE workloads accessing GCP APIs?

#### **Himanshu:**

Workload Identity lets individual Kubernetes pods assume a specific GCP service account rather than sharing the broader permissions of the entire node.

It solves the problem of overly broad node level permissions being available to every pod scheduled on that same node.

#### **Interviewer:**

Why is sharing node level permissions across every pod on that node such a real security concern?

#### **Himanshu:**

- A pod compromise could grant an attacker access to every permission the underlying node has been granted
- That risk grows significantly as more unrelated workloads with different permission needs share the same node
- Workload Identity scopes permissions down to exactly what each individual pod truly needs rather than the whole node's access

#### **Interviewer:**

How does Workload Identity technically achieve this pod level permission scoping under the hood?

#### **Himanshu:**

It maps a Kubernetes service account to a GCP service account letting the pod obtain temporary credentials scoped specifically to its own assigned identity.

That mapping lets the pod authenticate to GCP APIs without any node level credential ever being directly exposed to it.

#### **Interviewer:**

Would you say Workload Identity is essential for any GKE cluster running multiple workloads with different GCP permission needs?

#### **Himanshu:**

Yes without Workload Identity those different workloads would either need to share overly broad node permissions or run on separate dedicated nodes entirely.

Workload Identity solves that problem elegantly without requiring the operational overhead of maintaining separate node pools per permission requirement.

#### **Interviewer:**

Have you implemented Workload Identity to fix an overly broad permission setup where multiple pods shared the same node level access?

#### **Himanshu:**

Yes a cluster had every pod inheriting the same broad node service account regardless of what each individual workload truly needed.

Implementing Workload Identity scoped each workload down to its own specific service account which closed a significant unnecessary blast radius risk.

That change reflected the same least privilege discipline that matters for any identity applied specifically to the Kubernetes pod level.
