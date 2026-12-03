# What is the risk of storing Kubernetes Secrets unencrypted in etcd

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-the-risk-of-storing-kubernetes-secrets-unencrypted-in-etcd

#### **Interviewer:**

What is the risk of storing Kubernetes Secrets unencrypted in etcd?

#### **Himanshu:**

Anyone with direct access to etcd's storage can read every secret in plain text bypassing the Kubernetes API entirely.

That risk exists regardless of how carefully access control is configured at the API level.

#### **Interviewer:**

Why would strong API level access control not fully protect against this specific risk?

#### **Himanshu:**

- API access control governs requests through the Kubernetes API not direct access to the underlying storage
- Someone with access to the storage layer itself bypasses that API entirely
- That separate access path is exactly what encryption at rest is specifically meant to close

#### **Interviewer:**

Would you consider unencrypted etcd storage an acceptable risk for a truly low sensitivity cluster?

#### **Himanshu:**

Even then it is worth avoiding since enabling encryption at rest is a relatively low cost fix for a real exposure.

The cost of enabling it rarely outweighs the risk of leaving secrets unencrypted at that storage layer.

#### **Interviewer:**

What would you check to confirm a real cluster's etcd storage is truly encrypted at rest?

#### **Himanshu:**

Verifying the encryption configuration is properly applied and testing that a raw etcd read returns encrypted data.

A configuration that looks correct on paper is not proof it is truly working as intended in practice.

#### **Interviewer:**

Have you audited a real cluster and found etcd storing secrets unencrypted?

#### **Himanshu:**

Yes an older cluster had never enabled encryption at rest for its etcd storage since it predated that being a standard practice.

Enabling it and verifying with an actual raw storage read confirmed the fix truly closed that real exposure gap.

That audit became a standard check applied to every cluster going forward regardless of its perceived sensitivity.
