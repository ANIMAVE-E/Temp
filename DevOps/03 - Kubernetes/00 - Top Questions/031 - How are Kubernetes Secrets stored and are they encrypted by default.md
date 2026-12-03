# How are Kubernetes Secrets stored and are they encrypted by default

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-are-kubernetes-secrets-stored-and-are-they-encrypted-by-default

#### **Interviewer:**

How are Kubernetes Secrets stored and are they encrypted by default?

#### **Himanshu:**

They are stored in etcd. That is the cluster's own backing key value store where every other Kubernetes object also lives.

By default they are only base64 encoded there. Not encrypted at all.

#### **Interviewer:**

Why does that base64 encoding provide such little real security on its own?

#### **Himanshu:**

Base64 is just an encoding scheme. It is not encryption in any meaningful sense at all.

Anyone with access to the raw data can trivially decode it back to plain text within seconds. It provides essentially zero actual protection against a determined reader.

#### **Interviewer:**

How would you enable encryption at rest for Secrets in a real cluster?

#### **Himanshu:**

- Configure an encryption provider for the API server through an EncryptionConfiguration resource
- Choose an actual encryption method like AES rather than relying purely on the default identity provider that leaves things unencrypted
- Ensure proper key management and rotation practices are in place for the encryption keys themselves

#### **Interviewer:**

Does enabling encryption at rest also protect Secrets from someone who already has legitimate API access within the cluster?

#### **Himanshu:**

No it specifically protects data sitting in etcd itself. Not access through the normal Kubernetes API.

Anyone with legitimate RBAC permission to read a Secret through the API can still read its actual real value regardless of whether encryption at rest is enabled or not.

Encryption at rest and proper RBAC access control are separate concerns that both need real deliberate attention.

#### **Interviewer:**

Have you had to set up encryption at rest for a real cluster and what was involved?

#### **Himanshu:**

Yes for a cluster handling sensitive customer data we enabled AES based encryption at rest for Secrets.

It required configuring the API server with a proper EncryptionConfiguration and carefully planning key rotation so old Secrets remained readable even after the encryption key itself eventually changed.

That specific key rotation planning turned out to be the trickiest part of the whole setup. Getting it wrong could have left some already existing Secrets permanently unreadable after a rotation.
