# What is the difference between a role and a policy in IAM

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-the-difference-between-a-role-and-a-policy-in-iam

#### **Interviewer:**

What is the difference between a role and a policy in IAM?

#### **Himanshu:**

A role is an identity something can assume while a policy is the set of permissions attached to that identity.

The role is who you become and the policy defines what that identity is allowed to do.

#### **Interviewer:**

Why would separating the identity from the permissions matter rather than combining them into one thing?

#### **Himanshu:**

- The same policy can be reused across multiple different roles without duplicating its rules
- A role's permissions can be updated by changing its attached policy without redefining the identity itself
- That separation keeps the permission model flexible and easier to maintain over time

#### **Interviewer:**

Would you attach multiple policies to a single role or keep each role limited to one policy?

#### **Himanshu:**

Multiple focused policies combined together often work better than one large monolithic policy covering everything.

Smaller policies are easier to review understand and reuse across different roles as needed.

#### **Interviewer:**

What would you check first if a role seemed to have more access than intended?

#### **Himanshu:**

Every policy attached to that role since the effective permissions are the combination of all of them together.

A forgotten leftover policy attachment is a common reason a role ends up broader than anyone realized.

#### **Interviewer:**

Have you found a real role with more access than intended due to accumulated policy attachments?

#### **Himanshu:**

Yes a role had accumulated several policies over time none of which anyone remembered attaching for a clear reason.

Reviewing and removing the unnecessary ones brought that role back down to its truly intended scope.

It became a standard practice to review every policy attachment whenever a role's access seemed surprising.
