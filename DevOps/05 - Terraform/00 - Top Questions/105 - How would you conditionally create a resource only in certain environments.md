# How would you conditionally create a resource only in certain environments

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-conditionally-create-a-resource-only-in-certain-environments

#### **Interviewer:**

How would you conditionally create a resource only in certain environments?

#### **Himanshu:**

Using count set to zero or one based on a condition. Effectively toggling whether that resource exists at all.

A ternary expression comparing your environment variable against the target environment is the common way to compute that zero or one value.

#### **Interviewer:**

Why does using count for this rather than a different mechanism work correctly here?

#### **Himanshu:**

- Count zero means the resource simply does not exist at all
- Count one means exactly one instance is created normally
- This effectively acts as a conditional toggle even though count's primary purpose is repetition

#### **Interviewer:**

What would happen if you referenced that conditionally created resource's attribute from somewhere else in your configuration?

#### **Himanshu:**

You would need to account for the possibility it does not exist. Typically through an index based reference combined with a fallback value.

Forgetting that possibility and referencing it as if it always exists would cause an error whenever the condition evaluates false and the resource is not created.

#### **Interviewer:**

Is there a cleaner alternative to this count based toggle pattern for conditional resource creation?

#### **Himanshu:**

Some teams prefer splitting different environment configurations into separate files or modules entirely rather than toggling individual resources within one shared configuration.

That approach can be clearer for larger structural differences while the count toggle pattern remains convenient for smaller more targeted conditional resources.

#### **Interviewer:**

Have you used this count based conditional pattern for a real environment specific resource?

#### **Himanshu:**

Yes we used it to conditionally create a debugging sidecar container only in our development environment while keeping it absent everywhere else.

The count toggle based on our environment variable kept that one specific resource optional without needing an entirely separate configuration file just for that single small difference.

It was a clean fit for that narrow use case even though we did later split some larger structural differences into separate environment specific files rather than trying to toggle everything this same way.
