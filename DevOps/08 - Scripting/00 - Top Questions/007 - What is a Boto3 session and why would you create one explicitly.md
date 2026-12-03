# What is a Boto3 session and why would you create one explicitly

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-a-boto3-session-and-why-would-you-create-one-explicitly

#### **Interviewer:**

What is a Boto3 session and why would you create one explicitly?

#### **Himanshu:**

A session holds configuration like credentials and region that every client or resource created from it shares.

Creating one explicitly gives control over which credentials or region a script uses rather than relying on implicit defaults.

#### **Interviewer:**

Why would relying on implicit default credentials be risky in a real automation script?

#### **Himanshu:**

- The default credential chain picks up whatever happens to be configured on that machine
- That could mean the wrong account or role gets used without anyone noticing
- An explicit session makes exactly which credentials get used clear and intentional

#### **Interviewer:**

When would an explicit session matter most compared to just letting Boto3 use its default behavior?

#### **Himanshu:**

Any script that needs to operate across multiple AWS accounts or assume a specific role for a particular task.

An explicit session lets each part of the script target the correct account rather than accidentally sharing one global default.

#### **Interviewer:**

How would you create a session targeting a specific assumed role rather than the default credentials?

#### **Himanshu:**

Calling STS to assume the role first then building a session from the temporary credentials that call returns.

That pattern lets a script safely operate against a different account without ever touching its own long lived credentials directly.

#### **Interviewer:**

Have you built a script that needed explicit sessions to operate across multiple AWS accounts?

#### **Himanshu:**

Yes I wrote a script auditing resources across a dozen AWS accounts in our organization using assumed roles.

Each account got its own explicit session built from temporary assumed role credentials rather than one shared default session.

That explicit approach made it obvious in the code exactly which account any given API call was targeting.
