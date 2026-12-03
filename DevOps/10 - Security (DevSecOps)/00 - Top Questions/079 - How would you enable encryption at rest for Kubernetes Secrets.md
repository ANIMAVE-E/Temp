# How would you enable encryption at rest for Kubernetes Secrets

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-how-would-you-enable-encryption-at-rest-for-kubernetes-secrets

#### **Interviewer:**

How would you enable encryption at rest for Kubernetes Secrets?

#### **Himanshu:**

Configuring an encryption provider on the API server so Secrets get encrypted before being written to etcd.

Existing secrets already stored need to be rewritten once to pick up that new encryption after enabling it.

#### **Interviewer:**

Why would existing secrets need to be explicitly rewritten rather than automatically becoming encrypted once the setting changes?

#### **Himanshu:**

- The encryption setting only applies going forward to new writes by default
- Data already stored unencrypted stays unencrypted until it is touched again by a write
- A forced rewrite ensures every existing secret gets covered by the new encryption too

#### **Interviewer:**

What key management choice would you need to make as part of setting up this encryption?

#### **Himanshu:**

Deciding whether to manage the encryption key yourself or delegate it to a managed key management service.

A managed service typically simplifies key rotation and reduces the operational burden of handling that key safely.

#### **Interviewer:**

Would you verify this encryption worked correctly after enabling it rather than trusting the configuration alone?

#### **Himanshu:**

Yes performing a raw read against etcd directly confirms the stored value is truly encrypted rather than assuming success.

That verification step catches a misconfiguration the API server's own reported status might not surface clearly.

#### **Interviewer:**

Have you enabled encryption at rest for a real cluster's secrets and verified it worked correctly?

#### **Himanshu:**

Yes we enabled it and performed a raw etcd read confirming the previously readable secret values now appeared as encrypted data.

That direct verification gave real confidence beyond just trusting the configuration file looked correct on paper.

It became a standard step in our cluster setup checklist for every new cluster going forward.
