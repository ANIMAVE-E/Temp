# How would you write a script that needs to be idempotent when creating cloud infrastructure imperatively

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-that-needs-to-be-idempotent-when-creating-cloud-infrastructure-imperatively

#### **Interviewer:**

How would you write a script that needs to be idempotent when creating cloud infrastructure imperatively?

#### **Himanshu:**

Checking whether each resource already exists before attempting to create it rather than assuming a clean slate.

That existence check is what makes rerunning the script safe rather than producing duplicate resources every time.

#### **Interviewer:**

Why would you need this idempotency specifically for imperative scripts rather than declarative tools like Terraform?

#### **Himanshu:**

- Declarative tools inherently compare desired state against actual state automatically
- An imperative script has to explicitly implement that same comparison logic itself
- Without explicit checks an imperative script would just blindly recreate everything on every rerun

#### **Interviewer:**

What would you do if checking for existence itself was expensive or slow for a particular resource type?

#### **Himanshu:**

Caching known existing resources within a single run to avoid repeatedly checking the same actual resource multiple times.

That caching reduces redundant API calls without sacrificing the correctness the existence check provides.

#### **Interviewer:**

Would you consider this imperative approach a good long term strategy or eventually migrate to a declarative tool?

#### **Himanshu:**

For simple or one off provisioning imperative scripts work fine. For anything larger a declarative tool scales better.

I would migrate once the imperative script's complexity started rivaling what a declarative tool would handle more cleanly.

#### **Interviewer:**

Have you written this kind of idempotent imperative provisioning script and did it prove reliable?

#### **Himanshu:**

Yes a script provisioned a small set of resources for a specific one off use case not worth a full Terraform module.

Building existence checks into every creation step made reruns safe after a partial failure without ever creating duplicates.

That reliability held up well for its narrow scope though I would not have scaled that same approach to something larger.
