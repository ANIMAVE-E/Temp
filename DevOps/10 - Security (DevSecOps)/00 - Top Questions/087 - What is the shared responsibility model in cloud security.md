# What is the shared responsibility model in cloud security

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-the-shared-responsibility-model-in-cloud-security

#### **Interviewer:**

What is the shared responsibility model in cloud security?

#### **Himanshu:**

It defines which security responsibilities belong to the cloud provider and which belong to the customer.

Generally the provider secures the underlying infrastructure while the customer secures what they build on top of it.

#### **Interviewer:**

Why does misunderstanding this division cause real security problems in practice so often?

#### **Himanshu:**

- A team might assume the provider handles something that is really their own responsibility
- That false assumption leaves a real gap nobody is actively covering
- Misconfiguration by the customer remains one of the most common causes of real cloud security incidents

#### **Interviewer:**

What kind of responsibility clearly falls on the customer side regardless of which cloud provider is used?

#### **Himanshu:**

Configuring access control encrypting sensitive data and securing the application code running on the infrastructure.

The provider secures the platform itself but has no visibility into how a customer chooses to use it.

#### **Interviewer:**

Would this division of responsibility ever shift depending on the specific cloud service being used?

#### **Himanshu:**

Yes a fully managed service shifts more responsibility to the provider than a raw infrastructure service would.

Understanding exactly where that line sits for each specific service matters more than assuming one blanket rule everywhere.

#### **Interviewer:**

Have you seen a real incident caused by a team misunderstanding where the shared responsibility line sat?

#### **Himanshu:**

Yes a team assumed the cloud provider handled encryption for a specific service when that responsibility was really theirs.

Data sat unencrypted for a period until an audit caught the gap and clarified where that responsibility truly belonged.

It reinforced why explicitly understanding this division matters rather than assuming it favorably without checking.
