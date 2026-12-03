# How would you write a script to enforce naming conventions on newly created cloud resources

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-enforce-naming-conventions-on-newly-created-cloud-resources

#### **Interviewer:**

How would you write a script to enforce naming conventions on newly created cloud resources?

#### **Himanshu:**

Listing recently created resources and checking each name against a defined naming pattern using regex or a rule set.

Anything violating the convention gets flagged for review rather than automatically renamed without any actual context.

#### **Interviewer:**

Why would you flag a violation for review rather than automatically renaming the resource to fix it?

#### **Himanshu:**

- Renaming a resource could break something else referencing it by its current name
- A naming violation might reflect an intentional exception someone had a reason for
- Manual review lets a human confirm the fix before anything changes automatically

#### **Interviewer:**

Would you run this check reactively after resources are created or try to prevent violations upfront?

#### **Himanshu:**

Preventing them upfront through policy enforcement at creation time is stronger than catching violations after the fact.

A reactive check still adds value as a safety net for anything that slipped past upfront prevention somehow.

#### **Interviewer:**

What would you include in a report of naming convention violations to make it useful?

#### **Himanshu:**

The resource id its actual current name and specifically which part of the convention it fails to match.

That specific detail saves whoever reviews the report from having to re-derive what rule was violated.

#### **Interviewer:**

Have you built and run this kind of naming convention check and did it catch a real violation?

#### **Himanshu:**

Yes a scheduled script checked newly created resources against our naming convention weekly.

It once caught a batch of resources created without the required environment prefix due to a bypassed provisioning process.

That catch let us fix the naming and investigate why the standard provisioning process had been skipped.
