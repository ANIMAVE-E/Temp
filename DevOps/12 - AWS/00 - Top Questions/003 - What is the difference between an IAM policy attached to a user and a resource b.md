# What is the difference between an IAM policy attached to a user and a resource based policy

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-an-iam-policy-attached-to-a-user-and-a-resource-based-policy

#### **Interviewer:**

What is the difference between an IAM policy attached to a user and a resource based policy?

#### **Himanshu:**

An identity based policy attaches to a user group or role defining what that identity can do.

A resource based policy attaches directly to a resource like an S3 bucket defining who can access that specific resource.

#### **Interviewer:**

Why would AWS need both of these approaches rather than relying purely on identity based policies?

#### **Himanshu:**

- Resource policies enable cross account access without needing to create an identity in the resource owner's account
- They let a resource owner control access directly at the resource level for extra clarity
- Some services only support resource based policies for certain kinds of cross account permission grants

#### **Interviewer:**

How would access get evaluated when both an identity policy and a resource policy apply to the same request?

#### **Himanshu:**

AWS evaluates both together and the request is allowed only if neither policy contains an explicit deny and at least one allows it.

An explicit deny anywhere in either policy type always overrides any allow granted elsewhere.

#### **Interviewer:**

Would you recommend using resource based policies for every resource that supports them?

#### **Himanshu:**

Not necessarily identity based policies alone are simpler to manage when cross account access is not needed.

Reserve resource policies for cases truly requiring cross account or public access grants.

#### **Interviewer:**

Have you used a resource based policy to enable cross account access without creating duplicate IAM identities?

#### **Himanshu:**

Yes a shared S3 bucket needed access from three separate AWS accounts without creating a user in each one.

A bucket policy granting access to each account's role ARN handled that cleanly without any duplicated identity management.

It was a much simpler solution than trying to replicate identities across every account needing access.
