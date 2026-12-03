# How would you authenticate Boto3 using an IAM role instead of hardcoded credentials

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-authenticate-boto3-using-an-iam-role-instead-of-hardcoded-credentials

#### **Interviewer:**

How would you authenticate Boto3 using an IAM role instead of hardcoded credentials?

#### **Himanshu:**

Letting the script run on infrastructure like an EC2 instance or Lambda function with an attached IAM role.

Boto3 picks up temporary credentials from that role automatically through its default credential chain without any hardcoded keys.

#### **Interviewer:**

Why would this be safer than hardcoding access keys directly into the script?

#### **Himanshu:**

- Role based credentials rotate automatically without anyone having to manage them
- There is no long lived secret sitting in code or config that could leak
- Access can be scoped tightly to exactly what that specific role needs

#### **Interviewer:**

What would you do if the script needed to run somewhere without an attachable IAM role like a developer's laptop?

#### **Himanshu:**

Using short lived credentials from an assumed role through STS rather than falling back to permanent hardcoded keys.

Tools that handle temporary credential caching locally let a developer authenticate without ever touching long lived secrets.

#### **Interviewer:**

Would you consider hardcoded credentials acceptable for a quick throwaway script?

#### **Himanshu:**

Even then it is worth avoiding since a throwaway script has a habit of sticking around longer than intended.

A quick script committed with hardcoded keys risks accidentally leaking into version control where it should never be.

#### **Interviewer:**

Have you seen a real incident caused by hardcoded credentials in an automation script?

#### **Himanshu:**

Yes a script got committed to a public repository with hardcoded access keys still embedded inside it.

Those keys were picked up by automated scanners within minutes and had to be rotated immediately as an emergency response.

After that incident the team enforced IAM roles everywhere and banned hardcoded credentials from ever entering the codebase again.
