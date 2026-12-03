# What is a ServiceAccount and how do Pods use it

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-serviceaccount-and-how-do-pods-use-it

#### **Interviewer:**

What is a ServiceAccount and how do Pods use it?

#### **Himanshu:**

An identity a Pod uses to authenticate against the Kubernetes API server.

Every Pod runs as some ServiceAccount whether explicitly set or the default one for its namespace.

#### **Interviewer:**

Why would a Pod ever need to talk to the Kubernetes API server at all?

#### **Himanshu:**

Plenty of real workloads need to. A controller watching for changes to resources or a CI runner creating Jobs dynamically for example.

The ServiceAccount is what determines exactly what that Pod is allowed to do through the API when it makes those calls.

#### **Interviewer:**

What happens if a team just uses the default ServiceAccount for everything without creating dedicated ones?

#### **Himanshu:**

- Every Pod in that namespace ends up sharing the exact same identity and permissions
- It becomes far harder to tell which specific workload performed a given API action
- Tightening permissions for one workload without a dedicated ServiceAccount risks breaking every other workload sharing that same default identity

#### **Interviewer:**

How does a Pod authenticate to the API server using its ServiceAccount under the hood?

#### **Himanshu:**

Kubernetes automatically mounts a token for that ServiceAccount into the Pod's filesystem.

The application or client library inside the Pod reads that token and presents it with every API request it makes.

#### **Interviewer:**

Have you had to create a dedicated ServiceAccount for a specific automated workload?

#### **Himanshu:**

Yes for a CI pipeline runner that needed to create and monitor Jobs inside a specific namespace.

We created a dedicated ServiceAccount scoped with exactly the permissions that runner needed rather than letting it use the default one shared by everything else in that namespace.

When we later needed to tighten what that runner could do we could change just its own RoleBinding without touching any other workload's access at all.
