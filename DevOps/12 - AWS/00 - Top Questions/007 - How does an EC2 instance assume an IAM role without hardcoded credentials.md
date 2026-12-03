# How does an EC2 instance assume an IAM role without hardcoded credentials

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-how-does-an-ec2-instance-assume-an-iam-role-without-hardcoded-credentials

#### **Interviewer:**

How does an EC2 instance assume an IAM role without hardcoded credentials?

#### **Himanshu:**

The instance queries its local metadata service which returns temporary credentials generated for its attached role.

Applications running on the instance use those temporary credentials transparently without ever storing a static key.

#### **Interviewer:**

Why is this metadata based approach so much safer than storing static access keys directly on the instance?

#### **Himanshu:**

- Temporary credentials automatically rotate and expire reducing the impact of any potential exposure
- Static keys stored on disk or in configuration files can be accidentally committed or leaked
- Removing the need for any stored secret eliminates an entire category of credential management risk

#### **Interviewer:**

What would happen if an application on the instance tried to use these credentials after they expired?

#### **Himanshu:**

The AWS SDK automatically refreshes credentials from the metadata service before they expire without any manual handling.

Applications built with the standard SDK never need to manage that rotation themselves at all.

#### **Interviewer:**

Are there any security considerations specific to this metadata service that teams should be aware of?

#### **Himanshu:**

Yes the metadata endpoint should be protected against server side request forgery which newer instance metadata versions address directly.

Enforcing that newer protected version is a meaningful security hardening step worth applying across an account.

#### **Interviewer:**

Have you migrated an application from hardcoded credentials to instance role based authentication?

#### **Himanshu:**

Yes an older application had its access keys stored directly in a configuration file checked into source control.

Switching it to use the instance role removed that exposed credential entirely and simplified secret management going forward.

That migration is a textbook example of removing a standing risk through a well established AWS native pattern.
