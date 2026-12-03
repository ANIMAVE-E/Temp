# What is the difference between a Label and an Annotation

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-a-label-and-an-annotation

#### **Interviewer:**

What is the actual difference between a Label and an Annotation in Kubernetes?

#### **Himanshu:**

Labels are meant to be queried by selectors for identifying and grouping objects.

Annotations hold arbitrary metadata that is not meant to be queried against at all.

#### **Interviewer:**

What kind of information typically belongs in an annotation rather than a label?

#### **Himanshu:**

- Build information like a commit hash or a CI pipeline run ID
- Free form descriptions or contact information for the owning team
- Configuration read by third party tools like an ingress controller
- Timestamps or change history that do not need to be searchable

#### **Interviewer:**

Why does that distinction matter technically rather than just being a naming convention?

#### **Himanshu:**

Labels have strict formatting rules since they are indexed and used for efficient selector queries across the cluster.

Annotations accept much larger and more free form values since they are never used for that kind of lookup or filtering.

#### **Interviewer:**

Can you give an example of an annotation that changes real cluster behavior rather than just being documentation?

#### **Himanshu:**

Ingress controllers frequently read specific annotations on an Ingress object to configure behavior like rewrite rules or SSL settings.

Those annotations are not queried by Kubernetes itself but are read directly by the controller's own reconciliation logic.

#### **Interviewer:**

Have you seen a real case where someone used a label when an annotation would have been the correct choice?

#### **Himanshu:**

Yes a team put a full changelog description as a label value on their Deployment which caused validation errors from exceeding the label length limit.

Moving that same information into an annotation fixed it immediately since annotations do not have that same strict length constraint.

It became a useful teaching example for the difference. Labels are for what you need to query. Annotations are for everything else.
