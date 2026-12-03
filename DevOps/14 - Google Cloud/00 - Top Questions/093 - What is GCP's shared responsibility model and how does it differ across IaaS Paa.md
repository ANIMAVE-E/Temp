# What is GCP's shared responsibility model and how does it differ across IaaS PaaS and serverless

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-gcps-shared-responsibility-model-and-how-does-it-differ-across-iaas-paas-and-serverless

#### **Interviewer:**

What is GCP's shared responsibility model and how does it differ across IaaS PaaS and serverless?

#### **Himanshu:**

The shared responsibility model divides security duties between Google and the customer with the exact split shifting based on the service model used.

IaaS leaves the most responsibility with the customer while serverless shifts most infrastructure level responsibility to Google instead.

#### **Interviewer:**

Why does understanding where that responsibility line sits matter so much when evaluating a service's real security posture?

#### **Himanshu:**

- Assuming Google covers something the customer is responsible for creates a dangerous security gap
- That gap often goes unnoticed until an incident reveals the assumption was wrong
- Understanding the exact split ensures nothing falls through unaddressed between the two parties

#### **Interviewer:**

What specifically does the customer remain responsible for even when using a fully serverless GCP service like Cloud Run?

#### **Himanshu:**

Application code IAM configuration and data handling remain the customer's responsibility even though Google manages the underlying infrastructure.

Assuming serverless means zero security responsibility is a common and risky misunderstanding of what the shared model covers.

#### **Interviewer:**

Would you apply the same security assumptions to an IaaS Compute Engine VM as you would to a serverless Cloud Function?

#### **Himanshu:**

No a Compute Engine VM leaves far more responsibility with the customer including operating system patching that serverless removes entirely.

Applying the same assumptions across both models risks leaving a real gap unaddressed in whichever model demands more customer responsibility.

#### **Interviewer:**

Have you clarified a shared responsibility misunderstanding that could have created a real security gap on a project?

#### **Himanshu:**

Yes a team assumed Google patched their Compute Engine VM's operating system the same way it patches a fully serverless service.

Clarifying that IaaS leaves OS patching with the customer led to setting up a proper patching process that had been missing entirely.

That clarification closed a real gap the team had not realized existed until the shared responsibility model was explicitly reviewed.
