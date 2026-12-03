# What is EKS and how does it relate to standard Kubernetes

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-eks-and-how-does-it-relate-to-standard-kubernetes

#### **Interviewer:**

What is EKS and how does it relate to standard Kubernetes?

#### **Himanshu:**

EKS is AWS's managed Kubernetes service running the same open source Kubernetes you would run anywhere else.

AWS manages the control plane while giving you standard Kubernetes APIs and tooling to interact with your cluster normally.

#### **Interviewer:**

Why does running standard unmodified Kubernetes matter for teams choosing EKS over a proprietary AWS specific alternative?

#### **Himanshu:**

- Existing Kubernetes manifests tools and knowledge work without modification on EKS
- Teams are not locked into AWS specific concepts that would not transfer to another environment
- That compatibility preserves the broader Kubernetes ecosystem's tooling and community support

#### **Interviewer:**

What does AWS manage for you with EKS versus what remains your own responsibility?

#### **Himanshu:**

AWS manages the control plane's availability and patching while you remain responsible for worker nodes and workload configuration.

That split still leaves meaningful operational responsibility compared to a fully hands off serverless compute option.

#### **Interviewer:**

Would you say EKS removes the need to understand Kubernetes concepts or does it still require that same underlying knowledge?

#### **Himanshu:**

It still requires real Kubernetes knowledge since EKS is standard Kubernetes rather than a simplified abstraction on top of it.

Teams still need to understand pods deployments and services just as they would on any other Kubernetes distribution.

#### **Interviewer:**

Have you migrated a Kubernetes workload to EKS and confirmed that standard tooling worked without significant modification?

#### **Himanshu:**

Yes a team migrated an existing self managed Kubernetes cluster to EKS and their existing manifests deployed with almost no changes needed.

That smooth migration confirmed EKS's compatibility promise held up in practice rather than just being a marketing claim.

It reinforced why standard Kubernetes compatibility truly matters for teams with prior Kubernetes investment.
