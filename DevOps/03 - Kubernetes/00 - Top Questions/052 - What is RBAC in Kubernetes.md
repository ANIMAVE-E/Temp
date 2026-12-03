# What is RBAC in Kubernetes

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-rbac-in-kubernetes

#### **Interviewer:**

What is RBAC in Kubernetes?

#### **Himanshu:**

Role Based Access Control. It determines exactly what actions a given user or ServiceAccount is allowed to perform within the cluster.

Rather than everyone having full unrestricted access RBAC lets you grant precisely scoped permissions matching what each identity needs.

#### **Interviewer:**

What are the core building blocks that make up RBAC in Kubernetes?

#### **Himanshu:**

- Roles define a set of permissions within a specific namespace
- ClusterRoles define a set of permissions across the entire cluster
- RoleBindings grant a Role to a specific user group or ServiceAccount within a namespace
- ClusterRoleBindings grant a ClusterRole across the entire cluster

#### **Interviewer:**

Why does Kubernetes distinguish between Roles and ClusterRoles rather than having just one single unified concept?

#### **Himanshu:**

Because permissions need to operate at two meaningfully different scopes. Within one specific namespace versus across the entire cluster.

A Role scoped to one namespace cannot accidentally grant access to resources in a completely different namespace.

That distinction is exactly what lets you apply the principle of least privilege precisely. It grants namespace level access when that is all that is needed rather than defaulting to broader cluster wide access.

#### **Interviewer:**

How would you go about designing an RBAC policy for a real team working within a shared cluster?

#### **Himanshu:**

Starting from what that team needs to do day to day rather than granting broad access and hoping to restrict it later is the right approach.

Namespace scoped Roles for their own specific namespace covering typical everyday actions. Read only ClusterRoles for anything needed at the broader cluster level.

Reviewing and tightening that policy periodically as real needs become clearer over time tends to work far better than trying to get it perfectly right from day one.

#### **Interviewer:**

Have you had to design or audit RBAC policy for a real cluster?

#### **Himanshu:**

Yes during a security review we found several ServiceAccounts had been granted cluster admin access purely out of convenience during initial setup.

Scoping each one down to just the specific namespaced permissions it needed meaningfully reduced our overall real risk without breaking anything those services depended on.

That review also became the basis for a much more deliberate RBAC design process for every new service added to the cluster going forward.
