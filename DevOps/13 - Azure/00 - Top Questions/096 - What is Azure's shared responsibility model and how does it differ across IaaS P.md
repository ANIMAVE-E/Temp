# What is Azure's shared responsibility model and how does it differ across IaaS PaaS and SaaS

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-azures-shared-responsibility-model-and-how-does-it-differ-across-iaas-paas-and-saas

#### **Interviewer:**

What is Azure's shared responsibility model and how does it differ across IaaS PaaS and SaaS?

#### **Himanshu:**

The shared responsibility model defines which security and operational responsibilities belong to Azure versus the customer.

That split shifts progressively toward Azure as you move from IaaS through PaaS to SaaS with the customer retaining less operational burden each step.

#### **Interviewer:**

Why does understanding exactly where this responsibility boundary sits matter for real security planning?

#### **Himanshu:**

- Assuming Azure handles something it does not leaves a real security gap nobody is truly covering
- Assuming the customer must handle something Azure already covers wastes unnecessary duplicate effort
- Clarity on this boundary is foundational to building a correct and complete security strategy

#### **Interviewer:**

What responsibility does a customer retain even when using a fully managed SaaS application?

#### **Himanshu:**

Data classification access management and appropriate usage remain the customer's responsibility regardless of how managed the service is.

Even at the SaaS end of the spectrum the customer never fully hands off every single responsibility to the provider.

#### **Interviewer:**

Would you say moving to a more managed service always reduces a customer's total security burden?

#### **Himanshu:**

It reduces operational burden significantly but the customer still retains meaningful responsibility that requires ongoing real attention.

Assuming a managed service means zero remaining responsibility is a common and potentially costly misunderstanding.

#### **Interviewer:**

Have you had to clarify a misunderstanding about where the shared responsibility boundary truly sat for a specific Azure service?

#### **Himanshu:**

Yes a team assumed Azure fully handled data backup for a PaaS database service when the customer was still responsible for retention configuration.

Clarifying that boundary led the team to properly configure their own backup retention rather than assuming it was already fully covered.

That conversation closed a real gap that had existed simply because of a misunderstanding about where responsibility truly fell.
