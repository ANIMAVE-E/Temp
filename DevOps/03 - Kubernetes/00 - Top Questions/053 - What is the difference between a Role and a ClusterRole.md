# What is the difference between a Role and a ClusterRole

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-a-role-and-a-clusterrole

#### **Interviewer:**

What is the actual difference between a Role and a ClusterRole?

#### **Himanshu:**

A Role defines permissions scoped to a single namespace.

A ClusterRole defines permissions that can apply across the entire cluster or be reused across multiple namespaces.

#### **Interviewer:**

If a ClusterRole can apply across the whole cluster why would anyone still use a plain Role at all?

#### **Himanshu:**

Because most application level permissions only need to apply within one specific namespace.

Using a Role instead of a ClusterRole for those cases keeps the blast radius of that permission grant properly contained to just the namespace it is meant for.

#### **Interviewer:**

Can a ClusterRole be bound just within a single namespace rather than cluster wide?

#### **Himanshu:**

- Yes a ClusterRole can be referenced by a namespace scoped RoleBinding
- That gives you a reusable permission set you can apply consistently in several different namespaces
- It is different from binding the same ClusterRole with a ClusterRoleBinding which applies it everywhere at once

#### **Interviewer:**

What are some resources that require a ClusterRole rather than a namespaced Role?

#### **Himanshu:**

Anything that is not itself namespaced such as Nodes or PersistentVolumes or the Namespace objects themselves.

Permissions over those cluster scoped resources simply cannot be expressed through a plain namespaced Role at all.

#### **Interviewer:**

Have you had to decide between a Role and a ClusterRole for a real permission grant?

#### **Himanshu:**

Yes a monitoring agent needed to read Pod metrics across every namespace in the cluster rather than just one.

We used a ClusterRole bound through a ClusterRoleBinding for that specific need while every application team's own permissions stayed scoped to plain namespaced Roles.

Keeping that distinction clear made our later security review much simpler since cluster wide permissions were easy to spot and count.
