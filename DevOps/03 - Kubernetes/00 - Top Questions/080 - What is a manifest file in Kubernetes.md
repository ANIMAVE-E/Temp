# What is a manifest file in Kubernetes

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-manifest-file-in-kubernetes

#### **Interviewer:**

What is a manifest file in Kubernetes?

#### **Himanshu:**

A YAML or JSON file describing the desired state of one or more Kubernetes objects.

It defines things like a Deployment's replica count or a Service's selector in a form kubectl can submit to the API server.

#### **Interviewer:**

What are the actual required top level fields every manifest needs to be valid?

#### **Himanshu:**

- ApiVersion specifying which version of the API this object belongs to
- Kind specifying what type of object this is such as Deployment or Service
- Metadata holding the object's name and labels
- Spec describing the actual desired configuration for that object type

#### **Interviewer:**

Why does Kubernetes rely on plain text manifest files rather than requiring everything through imperative commands?

#### **Himanshu:**

Because a manifest can be version controlled reviewed and reapplied consistently. An imperative command leaves no durable record of what was run.

That is the foundation of infrastructure as code practices around Kubernetes. Git becomes the source of truth rather than someone's command history.

#### **Interviewer:**

Can a single manifest file define more than one object at once?

#### **Himanshu:**

Yes by separating multiple object definitions with a triple dash line within the same YAML file.

Many teams organize related objects like a Deployment and its Service together in one file for convenience even though splitting them across files works just as well.

#### **Interviewer:**

Have you run into a problem caused by a manifest file being out of sync with what was running in the cluster?

#### **Himanshu:**

Yes someone made a quick manual change directly with kubectl edit during an incident and never updated the corresponding manifest in git.

The next routine deployment silently reverted that manual fix since the outdated manifest was reapplied exactly as written in the repository.

That incident is why we later adopted a GitOps style workflow where manual cluster edits are strongly discouraged in favor of always going through the manifest source of truth.
