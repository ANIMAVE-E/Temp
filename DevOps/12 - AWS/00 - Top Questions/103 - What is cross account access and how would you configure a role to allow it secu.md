# What is cross account access and how would you configure a role to allow it securely

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-cross-account-access-and-how-would-you-configure-a-role-to-allow-it-securely

#### **Interviewer:**

What is cross account access and how would you configure a role to allow it securely?

#### **Himanshu:**

Cross account access lets an identity in one AWS account assume a role in another account without needing separate credentials.

Configuring it securely means a trust policy scoping exactly which external account or identity is permitted to assume that role.

#### **Interviewer:**

Why is scoping the trust policy tightly so important rather than broadly trusting an entire external account?

#### **Himanshu:**

- A broad trust means any identity in the trusted account could potentially assume the role
- Scoping to a specific role or user in that account narrows exactly who can gain access
- That precision matters especially for roles granting meaningful permissions in the trusting account

#### **Interviewer:**

What additional condition would you add to a cross account trust policy for extra security beyond basic account trust?

#### **Himanshu:**

An external ID condition prevents a confused deputy scenario where a third party might be tricked into assuming the role unintentionally.

That extra condition is a well established AWS recommended pattern for third party cross account access specifically.

#### **Interviewer:**

Would you grant broad permissions to a cross account role or scope it as tightly as any other IAM role?

#### **Himanshu:**

Scope it just as tightly following the same least privilege principle that applies to any other role in the account.

Cross account access does not deserve different treatment just because the request originates from outside the account.

#### **Interviewer:**

Have you configured secure cross account access for a real integration and had to carefully think through the trust policy scope?

#### **Himanshu:**

Yes a partner integration needed access to a specific S3 bucket and the trust policy was scoped to their exact role ARN with an external ID.

That careful scoping meant only their specific system could assume the role rather than trusting their entire AWS account broadly.

It was a clean example of applying the same rigor to cross account access that any sensitive internal role would receive.
