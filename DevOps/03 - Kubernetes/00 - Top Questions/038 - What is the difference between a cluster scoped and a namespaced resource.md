# What is the difference between a cluster scoped and a namespaced resource

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-a-cluster-scoped-and-a-namespaced-resource

#### **Interviewer:**

What is the difference between a cluster scoped and a namespaced resource?

#### **Himanshu:**

A namespaced resource lives within a specific Namespace and only makes sense in that context.

A cluster scoped resource exists independently of any Namespace at all. It applies to the entire cluster as a whole.

#### **Interviewer:**

Can you give some concrete examples of each type?

#### **Himanshu:**

- Pods Deployments Services and ConfigMaps are all namespaced resources
- Nodes PersistentVolumes and ClusterRoles are all cluster scoped resources
- Namespaces themselves are cluster scoped since they exist above the namespace level entirely

#### **Interviewer:**

Why does it make sense for something like a Node to be cluster scoped rather than namespaced?

#### **Himanshu:**

A physical or virtual machine backing a Node is a shared piece of infrastructure.

It does not belong to any single Namespace conceptually since Pods from many different namespaces can all run on that exact same node simultaneously.

#### **Interviewer:**

How would you tell whether a given Kubernetes resource type is namespaced or cluster scoped without already knowing from memory?

#### **Himanshu:**

Kubectl api-resources shows a column indicating exactly whether each resource type is namespaced or not.

That is the most reliable way to check rather than trying to guess or rely purely on memory. It matters especially for less common resource types you do not work with every single day.

#### **Interviewer:**

Have you run into a real mistake caused by confusing a namespaced resource with a cluster scoped one? Or perhaps the reverse mistake?

#### **Himanshu:**

Yes someone tried applying a namespace flag to a ClusterRoleBinding assuming it was namespaced like a regular RoleBinding.

Kubectl correctly rejected that since ClusterRoleBindings are cluster scoped and simply do not accept a namespace at all.

That specific error message made the underlying scope distinction clear immediately. It is a good example of Kubernetes tooling itself often being the fastest way to learn this kind of distinction in practice.
