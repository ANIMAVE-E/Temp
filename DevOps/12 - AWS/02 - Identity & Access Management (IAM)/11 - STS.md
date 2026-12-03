# STS

*AWS › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-sts

Saanvi was a data engineer at a logistics SaaS company in Chennai. Every night at 2 AM a Python job on an EC2 instance assumed a role in the reporting account and wrote about 2.1 million shipment records to S3 for a large retail partner. The job usually took 50 minutes. Then the festive season doubled the data, the job stretched to 95 minutes, and it started dying at exactly the 60 minute mark with `ExpiredToken`.

Four nights in a row the partner got no file, and the contract charged ₹75,000 for every missed delivery. A teammate raised the role's maximum session to 4 hours and passed `DurationSeconds=14400`. The next run failed even earlier, at the AssumeRole call itself. Saanvi realised nobody on the team really understood the service handing out these keys. That service is AWS STS.

![Map of this topic. A black header node, STS, points to six parts. What STS does, issues session keys. Session policies, tags and source identity. The API calls, AssumeRole and friends. Debugging tools, who am I and why was I denied. Durations and role chaining. And interview questions, what they really ask.](../images/aws-sts/1796033301682-329154110.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What STS Is

> 💡 **In one line**
> 
> AWS Security Token Service (STS) is the global AWS service that issues temporary credentials, after checking who is asking and whether the role or federation they want is allowed to trust them.

Every role session in AWS passes through STS. When EC2 hands your app keys, when you click Switch role in the console, when GitHub Actions deploys with OIDC, STS does the issuing. It has no console page of its own and very few settings. It is a small API that sits under almost every secure access pattern in AWS.

STS calls are free. What matters is understanding its rules: how long sessions last, how permissions are calculated, and how to read its errors.

---

## 2. The STS API Calls You Will Meet

| API call | Who uses it | Typical use |
|---|---|---|
| AssumeRole | IAM users, roles, services | Switch into a role, often in another account |
| AssumeRoleWithWebIdentity | Apps with an OIDC token | GitHub Actions, EKS service accounts, Cognito |
| AssumeRoleWithSAML | Users from a SAML identity provider | Corporate login through Okta, Entra ID or ADFS |
| GetSessionToken | An IAM user | Get MFA backed session keys for the user itself |
| GetFederationToken | An IAM user, often in a broker app | Older pattern for federated users |
| GetCallerIdentity | Anyone with valid keys | Show the account and ARN behind the keys |
| DecodeAuthorizationMessage | Anyone allowed the action | Explain an encoded AccessDenied message |
| GetAccessKeyInfo | Anyone with valid keys | Find which account owns an access key ID |

Most daily work uses only the first two and GetCallerIdentity. The rest appear in interviews and in incident debugging.

One detail surprises people. AssumeRoleWithWebIdentity and AssumeRoleWithSAML do not need any AWS credentials at all. The caller proves who it is with a signed token or SAML assertion from an outside identity provider, and STS trusts that provider because you registered it in IAM. That is how a GitHub runner with no AWS secret can still deploy.

---

## 3. Inside an AssumeRole Call

![AssumeRole flow in two rows. Top row: the caller signs the request with its own keys. Then STS checks whether the source side allows it, through the identity policy and SCPs. Then, highlighted in yellow, whether the trust policy allows it, plus conditions. Bottom row: the session is built from the role policy and any session policy, highlighted in yellow. Then the keys are returned, an ASIA key, a token and an expiry. Finally a black node: the call is logged in CloudTrail.](../images/aws-sts/1796033308958-803633667.png)

*STS checks both sides before it builds the session.*

```bash
aws sts assume-role --role-arn arn:aws:iam::777788889999:role/PartnerExportRole --role-session-name nightly-export --duration-seconds 3600 --query 'Credentials.Expiration' --output text
```

*Assume the role and print only the expiry time.*

```plaintext
2026-11-30T21:31:07+00:00
```

*Output from AWS CLI v2 on the export instance; the time will differ for you.*

The `--role-session-name` matters more than it looks. It becomes part of the session ARN, `assumed-role/PartnerExportRole/nightly-export`, and appears in every CloudTrail event the session creates. Pick names that identify a person or job, never a fixed word like `session`.

---

## 4. Session Durations and Role Chaining

| Call | Minimum | Maximum | Default |
|---|---|---|---|
| AssumeRole | 15 minutes | The role's MaxSessionDuration, up to 12 hours | 1 hour |
| AssumeRole by role chaining | 15 minutes | 1 hour | 1 hour |
| AssumeRoleWithWebIdentity or SAML | 15 minutes | The role's MaxSessionDuration | 1 hour |
| GetSessionToken (IAM user) | 15 minutes | 36 hours | 12 hours |
| GetSessionToken (root user) | 15 minutes | 1 hour | 1 hour |

**Role chaining** means using role credentials to assume another role. An EC2 instance role assuming a role in another account is chaining, because the instance profile already gave the app role credentials. That was exactly Saanvi's case, and that is why the larger duration failed straight away:

```plaintext
An error occurred (ValidationError) when calling the AssumeRole operation: The requested DurationSeconds exceeds the 1 hour session limit for roles assumed by role chaining.
```

*The error Saanvi's job printed after the teammate's change.*

![Decision flow. A black node: a job needs a role in another account. A yellow decision asks: calling with role credentials? If no, from a user or SSO, the session can last up to MaxSessionDuration, 1 to 12 hours. If yes, it is role chaining, capped at 1 hour, and longer requests fail. From there a yellow node shows the fix: a refreshing profile where the SDK renews the session before expiry.](../images/aws-sts/1796033311360-103937687.png)

*Role chaining can never go past one hour, so long jobs must refresh instead.*

> **Note**
> 
> Raising MaxSessionDuration with aws iam update-role --max-session-duration helps only when the caller is not already a role. For chained sessions the answer is refresh, not longer sessions.

---

## 5. Session Policies, Tags and Source Identity

#### Session policies narrow a session

You can pass a policy on the AssumeRole call. The session gets only the overlap of the role's permissions and this session policy. It can never add permissions.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::shipfast-partner-drop/daily/*"
    }
  ]
}
```

*readonly-daily.json: a session policy that limits one job to reading the daily prefix.*

```bash
aws sts assume-role --role-arn arn:aws:iam::777788889999:role/PartnerExportRole --role-session-name audit-check --policy file://readonly-daily.json --tags Key=team,Value=data Key=job,Value=audit --source-identity saanvi
```

#### Session tags and source identity

- **Session tags:** key value pairs on the session. Policies can match them with `aws:PrincipalTag`, which is the base of attribute based access control.
- **Source identity:** a name, often the real person, that stays on the session even through role chaining and cannot be changed afterwards. It shows in CloudTrail as `sourceIdentity`.

Both need permission in the trust policy, or the call fails with AccessDenied:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "AWS": "arn:aws:iam::111122223333:role/ExportWorkerRole"
      },
      "Action": [
        "sts:AssumeRole",
        "sts:TagSession",
        "sts:SetSourceIdentity"
      ]
    }
  ]
}
```

*Trust policy on PartnerExportRole allowing tags and source identity from the worker role.*

---

## 6. Endpoints and Debugging Tools

STS has a legacy global endpoint, `sts.amazonaws.com`, and regional endpoints such as `sts.ap-south-1.amazonaws.com`. Use the regional one close to your workload for lower latency and to avoid depending on another Region. AWS CLI v2 already uses regional endpoints by default; older SDKs read `sts_regional_endpoints = regional` in the config file.

#### Three commands that save hours

```bash
aws sts get-caller-identity
aws sts get-access-key-info --access-key-id AKIAIOSFODNN7EXAMPLE
```

*GetCallerIdentity needs no IAM permission, so it works even when everything else is denied. GetAccessKeyInfo tells you which account owns a key found in a log or repository.*

```plaintext
{
    "UserId": "AROA3XEXAMPLE7QRSTU:nightly-export",
    "Account": "777788889999",
    "Arn": "arn:aws:sts::777788889999:assumed-role/PartnerExportRole/nightly-export"
}
{
    "Account": "111122223333"
}
```

Some services, EC2 in particular, return an *encoded authorization failure message* instead of a plain AccessDenied. STS decodes it, if you are allowed `sts:DecodeAuthorizationMessage`:

```bash
aws sts decode-authorization-message --encoded-message "$MSG" --query DecodedMessage --output text | python3 -m json.tool
```

```plaintext
{
  "allowed": false,
  "explicitDeny": false,
  "matchedStatements": {
    "items": []
  },
  "failures": {
    "items": []
  },
  "context": {
    "principal": {
      "id": "AROA3XEXAMPLE7QRSTU:nightly-export",
      "arn": "arn:aws:sts::777788889999:assumed-role/PartnerExportRole/nightly-export"
    },
    "action": "ec2:RunInstances",
    "resource": "arn:aws:ec2:ap-south-1:777788889999:instance/*"
  }
}
```

*Trimmed output. allowed is false and no statement matched, so the role simply lacks ec2:RunInstances.*

> 💡 **How to think about STS**
> 
> STS never decides what you can do on S3 or EC2. It decides whether you get a session at all, for how long, and with which limits attached. After that, normal IAM policy evaluation takes over on every call.

---

## 7. Saanvi's Fix, Step by Step

The original script called AssumeRole once and froze the keys into a client:

```python
import boto3

sts = boto3.client("sts")
resp = sts.assume_role(
    RoleArn="arn:aws:iam::777788889999:role/PartnerExportRole",
    RoleSessionName="nightly-export",
)
creds = resp["Credentials"]
s3 = boto3.client(
    "s3",
    aws_access_key_id=creds["AccessKeyId"],
    aws_secret_access_key=creds["SecretAccessKey"],
    aws_session_token=creds["SessionToken"],
)

```

*export_job.py before: keys never refresh, so the job dies at 60 minutes. Passes py_compile.*

1. **Confirm the cause:** CloudTrail showed one AssumeRole event per night and the ExpiredToken errors began exactly an hour later.
2. **Stop fighting the limit:** the teammate's 4 hour change was reverted, since chaining is capped at 1 hour.
3. **Add a profile:** a profile with `credential_source = Ec2InstanceMetadata` lets botocore assume the role and renew it before expiry.
4. **Use the profile in code:** the script creates a session from the profile instead of copying keys.
5. **Tag the session:** a clear session name, `nightly-export`, so CloudTrail shows which job did what.

```plaintext
[profile partner-export]
role_arn = arn:aws:iam::777788889999:role/PartnerExportRole
credential_source = Ec2InstanceMetadata
role_session_name = nightly-export
region = ap-south-1
```

*/home/ec2-user/.aws/config on the export instance.*

```python
import boto3

session = boto3.Session(profile_name="partner-export")
s3 = session.client("s3")
paginator = s3.get_paginator("list_objects_v2")
for page in paginator.paginate(Bucket="shipfast-partner-drop", Prefix="daily/"):
    for obj in page.get("Contents", []):
        print(obj["Key"], obj["Size"])

```

*export_job.py after: the session refreshes itself. Passes py_compile.*

The next night the job ran for 98 minutes. CloudTrail showed two AssumeRole events for `nightly-export`, about 45 minutes apart, which was botocore renewing the session in the background. The partner got the file at 3:38 AM, and it has not missed one since.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: STS issues sessions; IAM policies still decide every later API call.
- Reality: role chaining is capped at one hour no matter what the role allows.
- Reality: a session policy can only remove permissions, never add them.
- Reality: GetCallerIdentity works without any IAM permission.

**❌ Cons**

- Myth: if STS gives you keys, you can do anything the trust policy mentions.
- Myth: raising MaxSessionDuration fixes every expiry problem.
- Myth: a session policy can grant extra access for one job.
- Myth: you need sts:GetCallerIdentity in a policy to check who you are.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Calling AssumeRole once in a long job | ExpiredToken after the session ends | Use a profile or SDK provider that refreshes |
| Asking for more than 1 hour when chaining | ValidationError at the AssumeRole call | Refresh instead of longer sessions |
| Same session name for every job | CloudTrail cannot tell jobs or people apart | Use a name per person or job |
| Passing tags without sts:TagSession | AccessDenied on AssumeRole | Allow sts:TagSession in the trust policy |
| Huge session policies and many tags | PackedPolicyTooLarge error | Keep session policies and tags small |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does STS do? | Issues temporary credentials after checking trust; free, global with regional endpoints |
| AssumeRole vs AssumeRoleWithWebIdentity? | Signed AWS caller vs OIDC token from an outside provider |
| What is role chaining and its limit? | Role credentials assuming another role, capped at 1 hour |
| What is a session policy? | Passed at assume time, result is the intersection, never adds |
| How do you debug an encoded AccessDenied? | sts decode-authorization-message with the right permission |

#### A weak answer and a strong one

> STS gives temporary credentials. You call AssumeRole and get keys for some time.

> STS issues every temporary credential in AWS. AssumeRole for AWS principals, AssumeRoleWithWebIdentity for OIDC like GitHub Actions, AssumeRoleWithSAML for corporate login. Sessions default to one hour, can go to twelve, but role chaining is capped at one hour, so long jobs must refresh. I fixed a nightly export that died at 60 minutes by switching it to a refreshing profile instead of copying keys.

---

## 11. Try This Today

- **Who am I:** run `aws sts get-caller-identity` with each of your profiles and compare the ARNs.
- **Feel the limit:** assume any role, then from that session try `--duration-seconds 7200` on a second role and read the ValidationError.
- **Narrow a session:** assume a role with a small session policy and confirm a call outside it is denied.
- **Find it in the logs:** open CloudTrail Event history, filter by event name AssumeRole and look for your session name.

All of this works on a free tier account, since STS calls and IAM roles cost nothing.

---

## 12. Key Takeaways

- STS issues every temporary credential in AWS and is free to call.
- AssumeRole, AssumeRoleWithWebIdentity and GetCallerIdentity cover most daily work.
- Sessions run from 15 minutes up to the role's maximum, but role chaining stops at one hour.
- Session policies, session tags and source identity shape and label a session.
- For long jobs, let the SDK refresh sessions instead of asking for longer ones.
- Next up is **MFA**, which shows how a second factor protects sign ins and how STS sessions can require it.
