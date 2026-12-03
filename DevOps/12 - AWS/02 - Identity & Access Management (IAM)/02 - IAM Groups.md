# IAM Groups

*AWS › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-iam-groups

Aadhya managed AWS for a healthtech company in Chennai that stores lab reports for 40 hospitals. Over four years the account had grown to 62 IAM users, and every one of them had policies attached directly: three for some people, seven for others, plus a few inline policies nobody remembered writing. New joiners got access by copying whatever a teammate had.

Then a large hospital client sent a security review with one blunt question: *who can delete objects in the patient reports bucket?* Aadhya spent two full days building a spreadsheet of about 280 policy attachments. The answer was worse than expected: nine users had AdministratorAccess, and two of them were interns who had left in March but still had active logins. The fix was not more spreadsheets. It was IAM groups.

![Map of this topic. A black header node reads IAM Groups and points to six parts. What a group is, permissions for a job role. Effective permissions, how policies combine. Rules and limits, no nesting and not a principal. Auditing and cleanup, who has what access. Building groups with the CLI, policies and Terraform. And interview questions, what they really ask.](../images/aws-iam-groups/1796032989450-342563462.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an IAM Group Is

> 💡 **In one line**
> 
> An IAM group is a named collection of IAM users that share the same permissions: you attach policies to the group once, and every user in it gets those permissions for as long as they are a member.

A group is purely a way to **manage permissions for many users at once**. It has no credentials and cannot sign in. When someone joins the data team, you add them to the DataAnalysts group. When they move to another team, you move them to another group. When they leave, you remove them from the group and their access is gone.

The question "who can delete patient reports?" becomes "which groups have that permission, and who is in them?", which takes minutes instead of days.

---

## 2. How Groups Work: The Rules

![Left to right: user meera.r, a developer, belongs to the Developers group. User karan.m, a developer and analyst, belongs to both the Developers group and the DataAnalysts group. The Developers group has PowerUserAccess plus a ProdGuardrail deny policy. The DataAnalysts group has the DataScientist job function policy plus access to the user's own S3 folder. Groups are yellow and policy sets are black.](../images/aws-iam-groups/1796032990593-83063777.png)

*Users get the combined permissions of every group they belong to.*

- **Permissions add up:** a user's effective permissions are the union of their own policies and every group's policies.
- **No nesting:** a group can contain users only, never another group.
- **Not a principal:** you cannot name a group in a bucket policy or a role trust policy. Only users, roles, accounts and services can be principals.
- **No default group:** there is no built in "all users" group. If you want one, create it and add everyone yourself.
- **Global and free:** groups belong to the account, not a Region, and cost nothing.

| Limit | Default value |
|---|---|
| Groups per account | 300, can be raised to 500 |
| Groups a user can belong to | 10 |
| Managed policies attached per group | 10, can be raised to 20 |
| Group name length | Up to 128 characters |

Groups are often confused with roles because both bundle permissions. The difference is who uses them. A group is a label on users that never changes how they sign in. A role is a separate identity that a user, a service or another account *assumes* to get temporary credentials. You will often use both: a Developers group whose policy allows assuming a deploy role in production.

---

## 3. Designing Groups Around Job Roles

Name groups after what people do, not after people. Aadhya mapped the 62 users into five groups using AWS managed policies, including the *job function* policies AWS publishes for common roles.

| Group | Policies attached | Who goes in it |
|---|---|---|
| Admins | AdministratorAccess | Two senior platform engineers |
| Developers | PowerUserAccess, ProdGuardrail (a deny policy) | Backend and frontend engineers |
| DataAnalysts | job-function/DataScientist, AnalystHomeFolder | Data and reporting team |
| Billing | job-function/Billing | Finance team |
| ReadOnly | job-function/ViewOnlyAccess | Support, auditors, new joiners in their first week |

Keep the list short. Five to ten groups cover most companies with one AWS account. If you find yourself creating a group for a single person, that is a sign the person needs a role for a specific task, not a new group. Review the list every quarter, because teams change faster than IAM does.

> **Note**
> 
> PowerUserAccess allows almost everything except most IAM, Organizations and account management actions. It is a common starting point for developers, but pair it with deny policies for anything sensitive.

---

## 4. Building Groups From the CLI

These outputs come from a test account; your IDs and dates will differ.

```bash
aws iam create-group --group-name Developers
```

*Group IDs start with AGPA, just as user IDs start with AIDA.*

```plaintext
{
    "Group": {
        "Path": "/",
        "GroupName": "Developers",
        "GroupId": "AGPA4EXAMPLE2LMNOP567",
        "Arn": "arn:aws:iam::111122223333:group/Developers",
        "CreateDate": "2026-11-20T04:15:36+00:00"
    }
}
```

```bash
aws iam attach-group-policy --group-name Developers \
  --policy-arn arn:aws:iam::aws:policy/PowerUserAccess

aws iam create-group --group-name Billing
aws iam attach-group-policy --group-name Billing \
  --policy-arn arn:aws:iam::aws:policy/job-function/Billing

aws iam add-user-to-group --user-name meera.r --group-name Developers
aws iam add-user-to-group --user-name karan.m --group-name Developers

aws iam get-group --group-name Developers --query 'Users[].UserName' --output text
aws iam list-groups-for-user --user-name karan.m --query 'Groups[].GroupName' --output text
```

*attach-group-policy and add-user-to-group print nothing on success, so the last two commands confirm the result.*

```plaintext
karan.m	meera.r
DataAnalysts	Developers
```

#### A guardrail every developer inherits

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "NoDeletingPatientReports",
      "Effect": "Deny",
      "Action": ["s3:DeleteObject", "s3:DeleteObjectVersion", "s3:DeleteBucket"],
      "Resource": [
        "arn:aws:s3:::chn-patient-reports",
        "arn:aws:s3:::chn-patient-reports/*"
      ]
    }
  ]
}
```

*prod-guardrail.json: an explicit deny that beats the broad allow in PowerUserAccess.*

```bash
aws iam create-policy --policy-name ProdGuardrail \
  --policy-document file://prod-guardrail.json
aws iam attach-group-policy --group-name Developers \
  --policy-arn arn:aws:iam::111122223333:policy/ProdGuardrail
```

#### Moving someone to another team

When meera.r moved from development to the data team, nothing about the user changed. Aadhya removed one membership and added another, and the access followed the job.

```bash
aws iam remove-user-from-group --user-name meera.r --group-name Developers
aws iam add-user-to-group --user-name meera.r --group-name DataAnalysts
```

---

## 5. One Policy, a Different Folder for Each Member

Policy variables let one group policy behave differently for each member. `${aws:username}` is replaced by the name of the user making the request, so every analyst gets a private folder without writing 12 policies.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ListOwnFolder",
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::chn-analytics-scratch",
      "Condition": {
        "StringLike": { "s3:prefix": ["home/${aws:username}/*"] }
      }
    },
    {
      "Sid": "ReadWriteOwnFolder",
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"],
      "Resource": "arn:aws:s3:::chn-analytics-scratch/home/${aws:username}/*"
    }
  ]
}
```

*analyst-home-folder.json, attached to DataAnalysts as AnalystHomeFolder. Keep it in a file so your shell does not try to expand the variable.*

When karan.m lists the bucket, AWS checks the prefix against `home/karan.m/*`. A request for `home/meera.r/` matches no allow, so it is denied.

---

## 6. Effective Permissions: How It All Combines

![Policy evaluation, top to bottom. A black request node: karan.m deletes a report. IAM collects every policy, the user's direct policies plus those of all groups. A yellow question asks whether there is an explicit deny anywhere. If yes, the request is denied because deny always wins, in grey. If no, a second yellow question asks whether there is any allow. If yes, the request is allowed. If no, it is an implicit deny, the default, in grey.](../images/aws-iam-groups/1796032992150-404452222.png)

*Group policies join the pool. An explicit deny anywhere beats every allow.*

karan.m is in Developers and DataAnalysts. Developers gives a broad allow through PowerUserAccess, but ProdGuardrail denies deletes on the patient reports bucket. Because an explicit deny always wins, karan.m cannot delete a report even though one policy says yes. You can test this before anyone tries it:

```bash
aws iam simulate-principal-policy \
  --policy-source-arn arn:aws:iam::111122223333:user/karan.m \
  --action-names s3:DeleteObject \
  --resource-arns arn:aws:s3:::chn-patient-reports/2026/11/report-48213.pdf \
  --query 'EvaluationResults[].[EvalActionName,EvalDecision]' --output text
```

*The policy simulator includes policies from every group the user belongs to.*

```plaintext
s3:DeleteObject	explicitDeny
```

---

## 7. Auditing, Cleanup and Groups as Code

#### Who has a policy?

```bash
aws iam list-entities-for-policy \
  --policy-arn arn:aws:iam::aws:policy/AdministratorAccess
```

```plaintext
{
    "PolicyGroups": [
        {
            "GroupName": "Admins",
            "GroupId": "AGPA4EXAMPLE8QRSTU901"
        }
    ],
    "PolicyUsers": [],
    "PolicyRoles": []
}
```

Empty `PolicyUsers` is the goal: admin access flows only through the Admins group. To find users who still have direct policies, Aadhya ran this:

```bash
#!/usr/bin/env bash
set -euo pipefail

for user in $(aws iam list-users --query 'Users[].UserName' --output text); do
  managed=$(aws iam list-attached-user-policies --user-name "$user" --query 'length(AttachedPolicies)' --output text)
  inline=$(aws iam list-user-policies --user-name "$user" --query 'length(PolicyNames)' --output text)
  if [ "$managed" -gt 0 ] || [ "$inline" -gt 0 ]; then
    echo "$user managed=$managed inline=$inline"
  fi
done
```

*direct-policies.sh lists every user who still has policies outside groups.*

```plaintext
arjun.p managed=4 inline=1
intern.lab2 managed=1 inline=0
support.bot managed=1 inline=0
```

#### Deleting a group

IAM refuses to delete a group that still has members or policies:

```plaintext
An error occurred (DeleteConflict) when calling the DeleteGroup operation: Cannot delete entity, must remove users from group first.
```

```bash
aws iam remove-user-from-group --group-name OldContractors --user-name vendor.ops
aws iam detach-group-policy --group-name OldContractors \
  --policy-arn arn:aws:iam::aws:policy/ReadOnlyAccess
aws iam delete-group --group-name OldContractors
```

*Remove members, detach managed policies, delete any inline policies, then delete the group.*

#### Groups in Terraform

```hcl
resource "aws_iam_group" "developers" {
  name = "Developers"
}

resource "aws_iam_group_policy_attachment" "developers_power_user" {
  group      = aws_iam_group.developers.name
  policy_arn = "arn:aws:iam::aws:policy/PowerUserAccess"
}

resource "aws_iam_user_group_membership" "karan" {
  user   = "karan.m"
  groups = [aws_iam_group.developers.name, "DataAnalysts"]
}
```

*aws_iam_user_group_membership manages one user's groups. The older aws_iam_group_membership owns a group's entire member list and can silently remove members added elsewhere.*

---

## 8. Aadhya's Account, Fixed Properly

1. **Removed leavers first:** deleted the two former interns' users after checking the credential report.
2. **Created five role groups:** Admins, Developers, DataAnalysts, Billing and ReadOnly, with the policies in the table above.
3. **Added guardrails:** attached ProdGuardrail to Developers and tested it with the policy simulator.
4. **Moved people into groups:** added all 60 remaining users, cutting AdministratorAccess down to two people.
5. **Detached direct policies:** ran direct-policies.sh until it printed nothing.
6. **Moved groups into Terraform:** membership changes now go through a pull request that a second engineer reviews.

When the hospital asked the same question at the next yearly review, Aadhya answered in ten minutes: two commands, one table, and a policy simulator result showing `explicitDeny` for every developer.

> 💡 **What changed**
> 
> The number of people did not change and nobody lost the access they needed. What changed was where permissions live: on five groups that match real jobs, instead of scattered across 62 users.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: groups contain users only; IAM does not support nested groups.
- Reality: groups cannot appear as a Principal in resource policies.
- Reality: a user in several groups gets the union of all of them, and any explicit deny still wins.
- Reality: roles, not groups, are how EC2, Lambda and pipelines get permissions.

**❌ Cons**

- Myth: you can put the Developers group inside an Engineering group.
- Myth: a bucket policy can grant access to a group directly.
- Myth: the most restrictive group decides what a user can do.
- Myth: an EC2 instance can be added to a group to get permissions.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One group per person | Same mess as direct policies, with extra steps | One group per job role |
| Mixing direct and group policies | Nobody can explain a user's access | Keep user policies empty and audit for them |
| Putting everyone in Admins to save time | Every user can change anything, including IAM itself | Start in ReadOnly and promote on request |
| Removing a policy but forgetting other groups | Access stays through a second group | Use list-groups-for-user and the simulator |
| Using aws_iam_group_membership everywhere | Terraform runs remove members added elsewhere | Prefer aws_iam_user_group_membership |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an IAM group? | A set of users sharing policies; no credentials; not a principal |
| Can groups be nested? | No; use job role groups and multiple memberships instead |
| User is in two groups, one allows and one denies. Result? | Explicit deny wins; otherwise the union of allows |
| How do you find who can delete a bucket? | list-entities-for-policy, get-group, simulate-principal-policy |
| Groups versus roles? | Groups organise users; roles give temporary credentials to anyone allowed to assume them |

#### A weak answer and a strong one

> A group is like a folder of users. You give the group admin access and add people to it.

> An IAM group is a collection of users that share attached policies. It has no credentials, cannot be nested and cannot be a principal. I build groups around job roles, keep user level policies empty, and add deny guardrails to broad groups. At my last company I moved 62 users from direct policies into five groups, and audit questions went from two days to ten minutes.

---

## 11. Try This Today

About 20 minutes in your own account. IAM is free.

- **Create:** two groups, `lab-readonly` with ViewOnlyAccess and `lab-devs` with PowerUserAccess.
- **Add a guardrail:** attach a small deny policy to `lab-devs` that blocks `s3:DeleteBucket` on one test bucket.
- **Test:** create a user, add it to both groups, and run `simulate-principal-policy` for `s3:DeleteBucket` to see explicitDeny.
- **Clean up:** remove the user from both groups, detach the policies, delete the groups, then the user.

---

## 12. Key Takeaways

- An IAM group attaches policies to many users at once; it has no credentials of its own.
- Groups hold users only: no nesting, and they cannot be principals in resource policies.
- Effective permissions are the union of user and group policies, and an explicit deny always wins.
- Design groups around job roles, keep user policies empty, and audit with list-entities-for-policy and the simulator.
- Next up is **IAM Roles**, which gives EC2, Lambda, pipelines and other accounts temporary credentials without any long term keys.
