# How would you secure secrets injected into Kubernetes Pods

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-how-would-you-secure-secrets-injected-into-kubernetes-pods

#### **Interviewer:**

How would you secure secrets injected into Kubernetes Pods?

#### **Himanshu:**

Mounting secrets as files rather than environment variables and enabling encryption at rest for the underlying store.

Restricting which Pods and service accounts can access a given secret through proper access control policies.

#### **Interviewer:**

Why would mounting secrets as files be preferred over environment variables for sensitive values?

#### **Himanshu:**

- Environment variables can leak more easily through logs crash dumps or debugging tools
- A file mounted secret stays more contained within the intended access path
- That reduced exposure surface makes file mounting the generally safer default choice

#### **Interviewer:**

Why does encryption at rest for the secret store matter beyond just controlling who can access secrets?

#### **Himanshu:**

It protects against someone gaining direct access to the underlying storage bypassing the normal API access controls entirely.

Without that encryption a storage level compromise could expose every secret regardless of the access policies in place.

#### **Interviewer:**

Would you rotate Kubernetes secrets the same way you would rotate any other credential?

#### **Himanshu:**

Yes the same rotation principles apply and Pods consuming a rotated secret need a mechanism to pick up the new value.

A secret that never rotates carries the same long term exposure risk as any other unrotated credential would.

#### **Interviewer:**

Have you secured Kubernetes secrets on a real cluster and did it close a real exposure gap?

#### **Himanshu:**

Yes we found secrets stored unencrypted at rest in an older cluster that had never been configured for encryption.

Enabling encryption at rest and restricting access closed a real gap that had existed since the cluster was first set up.

It reinforced why secret handling deserves the same scrutiny as any other sensitive credential in a system.
