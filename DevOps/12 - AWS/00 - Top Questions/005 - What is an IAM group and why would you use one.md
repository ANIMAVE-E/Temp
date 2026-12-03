# What is an IAM group and why would you use one

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-an-iam-group-and-why-would-you-use-one

#### **Interviewer:**

What is an IAM group and why would you use one?

#### **Himanshu:**

An IAM group is a collection of users that share the same set of attached permissions.

Using groups means managing permissions once at the group level rather than repeating the same policy across many individual users.

#### **Interviewer:**

Why does managing permissions at the group level scale so much better than managing them per individual user?

#### **Himanshu:**

- Adding a new team member only requires adding them to the right group rather than recreating policies
- Updating a permission once at the group level automatically applies to every member
- Group based management avoids the drift that happens when individual user policies slowly diverge over time

#### **Interviewer:**

Could a user belong to multiple groups at once and how would permissions combine in that case?

#### **Himanshu:**

Yes a user can belong to several groups and their effective permissions combine as the union of all attached policies.

That combination follows the same allow and explicit deny evaluation rules as any other IAM policy layering.

#### **Interviewer:**

Would you ever attach a policy directly to an individual user instead of through a group?

#### **Himanshu:**

Occasionally for a truly unique permission need specific to just that one person's role.

Even then it is worth questioning whether that unique need should really define a new group instead.

#### **Interviewer:**

Have you reorganized IAM users into groups after managing individual policies had become unmanageable?

#### **Himanshu:**

Yes an account had dozens of users each with their own separately maintained policy that had drifted out of sync.

Consolidating those into a handful of role based groups made permission management dramatically simpler going forward.

That reorganization also made onboarding new team members far faster since group assignment replaced manual policy writing.
