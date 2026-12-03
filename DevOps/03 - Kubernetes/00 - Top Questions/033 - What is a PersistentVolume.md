# What is a PersistentVolume

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-persistentvolume

#### **Interviewer:**

What is a PersistentVolume in Kubernetes?

#### **Himanshu:**

A cluster level piece of storage provisioned ahead of time or dynamically for Pods to use.

It exists independently of any single Pod's lifecycle so data survives even after the Pod using it is gone.

#### **Interviewer:**

Why does storage even need to be modeled as a separate cluster level object instead of just being part of the Pod spec directly?

#### **Himanshu:**

Because a Pod is meant to be disposable while data often is not.

Keeping storage as its own object means a new Pod can reattach to the exact same underlying data after the old Pod is gone or rescheduled elsewhere.

#### **Interviewer:**

What actual backends can a PersistentVolume be provisioned from?

#### **Himanshu:**

- Cloud block storage like an AWS EBS volume or a GCP persistent disk
- Network file systems like NFS
- Local storage physically attached to a specific node
- Distributed storage systems like Ceph or Longhorn

#### **Interviewer:**

How does a Pod end up using a specific PersistentVolume in practice?

#### **Himanshu:**

Through a PersistentVolumeClaim that requests storage matching certain criteria like size and access mode.

Kubernetes binds that claim to a matching PersistentVolume and the Pod then mounts the claim. Not the volume directly.

#### **Interviewer:**

Have you had to work with PersistentVolumes directly rather than relying entirely on dynamic provisioning?

#### **Himanshu:**

Yes for an on premises cluster without a cloud provider handling dynamic provisioning automatically.

We had to manually create PersistentVolume objects pointing at pre provisioned NFS shares before any Pod could claim and use that storage.

That manual step made us appreciate how much dynamic provisioning in cloud environments saves once we later migrated a different cluster to a managed provider.
