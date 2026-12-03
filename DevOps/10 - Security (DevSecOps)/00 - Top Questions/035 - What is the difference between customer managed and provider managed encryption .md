# What is the difference between customer managed and provider managed encryption keys

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-the-difference-between-customer-managed-and-provider-managed-encryption-keys

#### **Interviewer:**

What is the difference between customer managed and provider managed encryption keys?

#### **Himanshu:**

Provider managed keys are created and rotated automatically by the cloud provider with no customer control.

Customer managed keys give the customer control over rotation permissions and revocation of the key itself.

#### **Interviewer:**

Why would a team choose customer managed keys given the extra responsibility that comes with them?

#### **Himanshu:**

- Some compliance frameworks specifically require customer control over encryption keys
- Revoking a customer managed key immediately cuts off access to the encrypted data
- That level of control is not possible with a provider managed key at all

#### **Interviewer:**

What real risk does customer managed key control introduce that provider managed keys avoid entirely?

#### **Himanshu:**

Losing the key yourself means losing access to your own data permanently with no provider recovery option.

That risk means customer managed keys demand real operational discipline around backup and access control.

#### **Interviewer:**

Would you recommend customer managed keys for every workload given that added control?

#### **Himanshu:**

No the added responsibility only makes sense where compliance or specific control requirements justify it clearly.

For most everyday workloads provider managed keys are simpler and perfectly adequate.

#### **Interviewer:**

Have you used customer managed keys for a real system and did the added control matter?

#### **Himanshu:**

Yes a compliance requirement specifically mandated customer managed keys for a particular dataset.

Having that direct control let us demonstrate exactly who could access the key during an audit.

That level of detail would have been impossible to show with a provider managed key instead.
