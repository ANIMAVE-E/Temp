# What is the difference between a RoleBinding and a ClusterRoleBinding

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-a-rolebinding-and-a-clusterrolebinding

#### **Interviewer:**

What is the actual difference between a RoleBinding and a ClusterRoleBinding?

#### **Himanshu:**

A RoleBinding grants permissions within one specific namespace only.

A ClusterRoleBinding grants permissions across the entire cluster regardless of namespace.

#### **Interviewer:**

Can a RoleBinding reference a ClusterRole rather than only a namespaced Role?

#### **Himanshu:**

Yes and this is a really common pattern.

A single reusable ClusterRole can be bound in many different namespaces through separate RoleBindings each scoping that same permission set down to just one namespace.

#### **Interviewer:**

Why would that pattern of reusing a ClusterRole through namespaced RoleBindings be preferred over just defining separate Roles everywhere?

#### **Himanshu:**

- One ClusterRole definition stays consistent and easy to audit across every namespace using it
- Teams avoid duplicating near identical Role definitions in every namespace
- Updating the permission set only requires changing the one shared ClusterRole

#### **Interviewer:**

What is the actual risk of accidentally using a ClusterRoleBinding when a namespaced RoleBinding would have been correct?

#### **Himanshu:**

It grants that permission across every namespace in the cluster instead of just the one it was meant for.

This is a common way overly broad access accidentally gets granted. Someone reaches for the cluster wide binding out of convenience without meaning to.

#### **Interviewer:**

Have you caught a case where a ClusterRoleBinding was granting broader access than intended?

#### **Himanshu:**

Yes during an access review we found a deployment automation ServiceAccount bound with a ClusterRoleBinding that should have only ever needed access to one namespace.

It had effectively been able to modify resources across every team's namespace for months without anyone needing that broad scope.

Replacing it with a properly scoped RoleBinding closed that gap without breaking any of the automation that depended on it.
