# What is the difference between a built in role and a custom role in Azure

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-the-difference-between-a-built-in-role-and-a-custom-role-in-azure

#### **Interviewer:**

What is the difference between a built in role and a custom role in Azure?

#### **Himanshu:**

A built in role is a predefined permission set Azure provides covering common access patterns like Contributor or Reader.

A custom role lets you define an exact set of permissions when no built in role precisely matches a specific organizational need.

#### **Interviewer:**

Why would a team need a custom role rather than simply using the closest matching built in role available?

#### **Himanshu:**

- Built in roles are often broader than what least privilege truly requires for a specific job function
- A custom role can grant exactly the narrow permission set a specific team or automation needs
- That precision matters especially for identities where least privilege discipline is a real security priority

#### **Interviewer:**

What would the process look like for defining and testing a new custom role before rolling it out broadly?

#### **Himanshu:**

Define the exact permissions needed then test it against a real workflow to confirm nothing essential was accidentally omitted.

That validation step catches gaps before the custom role is assigned broadly and blocks a legitimate necessary action.

#### **Interviewer:**

Would you recommend defaulting to built in roles or custom roles for most day to day access assignment needs?

#### **Himanshu:**

Default to built in roles for most cases since they are simpler to manage and custom roles should be reserved for real precision needs.

Overusing custom roles adds unnecessary management overhead when a built in role would have served the purpose just as well.

#### **Interviewer:**

Have you created a custom role to solve a real least privilege gap that built in roles could not adequately address?

#### **Himanshu:**

Yes a CI CD pipeline needed permission to deploy specific resource types but the closest built in role granted far broader access.

Creating a custom role scoped exactly to the pipeline's actual deployment needs closed that unnecessary permission gap significantly.

That change reflected the same least privilege discipline that matters for any identity regardless of whether it is human or automated.
