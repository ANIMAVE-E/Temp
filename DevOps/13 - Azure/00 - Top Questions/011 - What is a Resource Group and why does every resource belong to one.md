# What is a Resource Group and why does every resource belong to one

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-a-resource-group-and-why-does-every-resource-belong-to-one

#### **Interviewer:**

What is a Resource Group and why does every resource belong to one?

#### **Himanshu:**

A Resource Group is a logical container holding related Azure resources that share a common lifecycle.

Every resource belongs to one because Azure uses resource groups as the fundamental unit for organizing access control and lifecycle management.

#### **Interviewer:**

Why does organizing resources by shared lifecycle matter for how a team manages deployment and cleanup?

#### **Himanshu:**

- Deleting a resource group deletes every resource within it in one clean operation
- That grouping makes cleanup of an entire application or environment simple rather than deleting resources one by one
- Resources with unrelated lifecycles mixed into the same group complicate that clean deletion behavior

#### **Interviewer:**

How would you decide the boundary for what belongs in one resource group versus a separate one?

#### **Himanshu:**

Group resources that would naturally be created and deleted together like all the pieces of one specific application deployment.

Resources with truly independent lifecycles are better placed in their own separate resource groups instead.

#### **Interviewer:**

Would you organize resource groups by application or by environment for a company running multiple applications across several environments?

#### **Himanshu:**

Often both dimensions combine such as naming groups by application and environment together for clear organization along each axis.

That combined naming convention keeps resources easy to locate and reason about as the number of applications and environments grows.

#### **Interviewer:**

Have you organized resource groups in a way that made cleanup or management significantly easier for a real environment?

#### **Himanshu:**

Yes a temporary testing environment organized into its own dedicated resource group could be deleted entirely with one simple operation.

Without that clean grouping cleanup would have required manually tracking and deleting each individual resource separately.

It was a small design choice that made a routine cleanup task trivial instead of tedious and error prone.
