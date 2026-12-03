# What is a PersistentVolumeClaim and how does it relate to a PersistentVolume

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-persistentvolumeclaim-and-how-does-it-relate-to-a-persistentvolume

#### **Interviewer:**

What is a PersistentVolumeClaim and how does it relate to a PersistentVolume?

#### **Himanshu:**

A PersistentVolumeClaim is a request for storage made by a Pod's owner. Specifying size and access mode.

Kubernetes matches that claim against an available PersistentVolume and binds them together.

#### **Interviewer:**

Why does a Pod reference the claim instead of referencing a PersistentVolume directly?

#### **Himanshu:**

Because the claim abstracts away exactly which physical volume is backing it.

A developer writing a Pod spec should not need to know or care whether storage is backed by an EBS volume an NFS share or anything else underneath.

#### **Interviewer:**

What happens if no PersistentVolume exists yet that matches a new claim's request?

#### **Himanshu:**

- With static provisioning the claim simply stays pending until a matching volume is manually created
- With dynamic provisioning a StorageClass automatically creates a new matching volume on demand
- Most modern clusters rely on dynamic provisioning so this case rarely needs manual intervention

#### **Interviewer:**

What happens to a PersistentVolumeClaim's data if the Pod using it gets deleted?

#### **Himanshu:**

The claim and its underlying volume are not deleted automatically just because the Pod is gone.

A new Pod referencing that same claim can reattach and see exactly the same data that was there before. That persistence is the entire point.

#### **Interviewer:**

Have you run into an issue with a PersistentVolumeClaim staying stuck in a pending state?

#### **Himanshu:**

Yes a claim requested an access mode that no available StorageClass in that cluster supported.

It sat pending indefinitely with no obvious error until we described the claim directly and saw the exact reason in its events.

Switching to an access mode the underlying storage backend supported resolved it and it bound within seconds.
