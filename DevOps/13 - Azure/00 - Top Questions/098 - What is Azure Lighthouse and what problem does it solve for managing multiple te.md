# What is Azure Lighthouse and what problem does it solve for managing multiple tenants

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-azure-lighthouse-and-what-problem-does-it-solve-for-managing-multiple-tenants

#### **Interviewer:**

What is Azure Lighthouse and what problem does it solve for managing multiple tenants?

#### **Himanshu:**

Azure Lighthouse lets a service provider manage resources across multiple customer tenants from one single unified view.

It solves the problem of needing separate credentials and separate sign ins for every individual customer tenant being managed.

#### **Interviewer:**

Why does that unified cross tenant management matter so much for a service provider working with many separate customers?

#### **Himanshu:**

- Switching between separate credentials for each customer tenant is tedious and slows down day to day operational work
- Lighthouse lets an engineer manage resources across all customer tenants without repeatedly re authenticating
- That efficiency matters significantly for a provider managing dozens or hundreds of separate customer environments

#### **Interviewer:**

What kind of access control does Lighthouse provide to ensure a service provider only sees what each customer has explicitly authorized?

#### **Himanshu:**

Each customer explicitly delegates specific scoped access rather than granting the provider unrestricted visibility into their entire tenant.

That delegation model ensures customers retain control over exactly what the provider can see and do within their environment.

#### **Interviewer:**

Would you recommend Azure Lighthouse for an organization managing only their own single tenant with no external customer relationships?

#### **Himanshu:**

No Lighthouse's value is specifically for cross tenant management so a single tenant organization has little practical need for it.

Its adoption should be driven by a real multi tenant management requirement rather than applied without that real underlying need.

#### **Interviewer:**

Have you used Azure Lighthouse to manage resources across multiple customer tenants and seen it improve operational efficiency?

#### **Himanshu:**

Yes a managed service provider previously needed separate logins for every one of their dozens of customer tenants.

Adopting Lighthouse let their engineers manage all those customer environments from one unified view without constant re authentication.

That change meaningfully reduced the operational friction that had been slowing down their day to day customer support work.
