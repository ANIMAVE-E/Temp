# What is a Custom Resource Definition and how does it relate to Operators

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-custom-resource-definition-and-how-does-it-relate-to-operators

#### **Interviewer:**

What is a Custom Resource Definition and how does it relate to Operators?

#### **Himanshu:**

A CRD extends the Kubernetes API with a brand new object type that did not exist before.

An Operator typically defines a CRD to represent the application it manages and then watches that custom resource for changes.

#### **Interviewer:**

Can you walk through a concrete example of what a custom resource looks like once a CRD defines it?

#### **Himanshu:**

Say a CRD defines a resource called PostgresCluster.

A user can then create a PostgresCluster object in YAML just like any built in resource. Specifying things like the number of replicas or the storage size they want.

#### **Interviewer:**

How does the Operator know to react when someone creates or updates that custom resource?

#### **Himanshu:**

- The Operator runs a controller that watches the API server for changes to its specific custom resource type
- When it sees a new or updated PostgresCluster object it reconciles the actual cluster state to match
- This is the exact same watch and reconcile pattern built in controllers use for native resources

#### **Interviewer:**

Why is this custom resource approach better than just using a ConfigMap to represent similar configuration?

#### **Himanshu:**

Because a CRD gets full API server validation a proper schema and native kubectl support like get and describe.

A ConfigMap is just opaque data. Kubernetes has no idea what it means or how to validate it structurally.

#### **Interviewer:**

Have you worked with a CRD directly either writing one or using one from an existing Operator?

#### **Himanshu:**

Yes we used a CRD from a certificate management Operator that let us declare a Certificate object describing exactly what TLS certificate we needed.

The Operator watched for that custom resource and automatically handled requesting issuing and renewing the actual certificate without any manual certificate management on our part.

It replaced what had previously been a manual and easy to forget certificate renewal process with something that just worked reliably in the background.
