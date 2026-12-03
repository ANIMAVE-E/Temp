# Groups

*Security (DevSecOps) › Identity & Access Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-groups

Neel joined an edtech company in Pune as its second DevOps engineer. The company had grown from 20 engineers to 85 in eighteen months, and the AWS account had grown with it, one person at a time. Every new joiner got an IAM user, and whoever was free that day attached whatever policies seemed right. Nobody thought much about it until a large school chain asked for a security review before signing a contract worth ₹1.2 crore a year.

The review took Neel three full days. The account had 112 IAM users. 46 of them had `AdministratorAccess` attached directly. Nine users belonged to people who had already left, and one former contractor's access key had last been used eleven days earlier. There was no list of who should have what, because the only record was the policies themselves, scattered across 112 users. Fixing one person was easy. Fixing the pattern needed something better, and that something is the humble **group**.

![Map of this topic. A black header node labelled Groups points to six parts. What a group is, many users sharing one policy set. Groups as code, Terraform and membership. Why not direct grants, Neel's 112 IAM users. Across clouds, Entra, Google and Kubernetes. How permissions flow, from policy to group to user. And interview questions, what they really ask.](../images/security-devsecops-groups/1796024028808-978908790.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Group Actually Is

> 💡 **In one line**
> 
> A group is a named collection of users that holds permissions on their behalf, so you grant access to the group once and every member gets it through membership instead of through grants on each person.

In AWS IAM, a **user group** is an identity you can attach policies to, but nobody can sign in as a group. It exists only to pass its permissions on to its members. Add a user and they get the group's permissions. Remove them and those permissions stop working as soon as the change propagates, usually within seconds.

Every major platform has the same idea under a slightly different name. Microsoft Entra ID has security groups, Google Cloud uses Google groups as principals, Linux has groups in `/etc/group`, and Kubernetes accepts group names from whatever authenticates your users. The rules differ in detail, but the purpose is the same everywhere: manage access for a team, not for individuals.

> Grant to groups, put people in groups. Never grant to people.

---

## 2. Why Direct Grants Stop Working

With five engineers, attaching policies to each user feels faster. With 85 it becomes the mess Neel found. This table shows what changes.

| Question | Policies on each user | Policies on groups |
|---|---|---|
| Who has admin access? | Check every user one by one | Look at one group's member list |
| New backend engineer joins | Copy policies from a colleague and hope | Add them to backend-devs |
| Engineer moves to the data team | Old grants usually stay forever | Move them between two groups |
| Engineer leaves | Hunt down every attached policy | Remove from groups, then disable the user |
| Auditor asks for proof | Spreadsheet built by hand | Group list plus policy documents |

Groups do not give anyone more power. They make the existing access *visible*. When access is visible, people notice when it is wrong, and that is most of the security value.

---

## 3. How Permissions Flow Through a Group

Policies are attached to the group. Users are members of the group. When a user makes a request, AWS evaluates every policy that applies to that user: the ones attached to the user directly, plus the ones attached to every group the user belongs to.

![Permission flow from top to bottom. A white box of attached policies, ReadOnlyAccess and DeployToStaging, points to the yellow IAM group backend-devs. The group points to three white member boxes, neel, priya and arjun. All three members point to a black box, effective permissions, which is the group policies plus any direct grants.](../images/security-devsecops-groups/1796024029458-736344503.png)

*Users inherit whatever is attached to their groups, on top of anything attached to them directly.*

- **Union of allows:** permissions from all groups and direct grants add up. A user in three groups gets the allows from all three.
- **An explicit deny still wins:** if any applicable policy denies an action, no group allow can override it. You will see this evaluation in the Policies topic.
- **Groups are not principals:** you cannot name a group in an S3 bucket policy or a role trust policy. Those need a user, role, account or service.
- **No nesting:** an IAM group cannot contain another group. Entra ID and Google groups can be nested, IAM cannot.
- **Limits to know:** a user can belong to at most 10 IAM groups, and an account can have 300 groups by default.

---

## 4. Working With IAM Groups on the CLI

These are the commands Neel used during the cleanup. They need the AWS CLI v2 and credentials with IAM permissions. The outputs below are from a test account; your IDs and dates will differ.

#### Create a group and attach policies

```bash
aws iam create-group --group-name backend-devs
aws iam attach-group-policy --group-name backend-devs \
  --policy-arn arn:aws:iam::aws:policy/ReadOnlyAccess
aws iam add-user-to-group --group-name backend-devs --user-name neel
```

*`create-group` prints the new group. `attach-group-policy` and `add-user-to-group` print nothing when they succeed.*

```plaintext
{
    "Group": {
        "Path": "/",
        "GroupName": "backend-devs",
        "GroupId": "AGPA4XKZ7QWERT2EXAMPL",
        "Arn": "arn:aws:iam::123456789012:group/backend-devs",
        "CreateDate": "2026-11-02T09:12:44+00:00"
    }
}
```

#### Who is in a group, and which groups is a user in?

```bash
aws iam get-group --group-name backend-devs --query 'Users[].UserName'
aws iam list-groups-for-user --user-name neel --query 'Groups[].GroupName'
```

*The `--query` flag uses JMESPath to keep only the names from the full JSON response.*

```plaintext
[
    "neel",
    "priya",
    "arjun"
]
[
    "backend-devs",
    "oncall-readonly"
]
```

#### Find what a group actually grants

```bash
aws iam list-attached-group-policies --group-name backend-devs
aws iam list-group-policies --group-name backend-devs
```

*The first lists managed policies attached to the group. The second lists inline policies, which live only inside that group.*

```plaintext
{
    "AttachedPolicies": [
        {
            "PolicyName": "ReadOnlyAccess",
            "PolicyArn": "arn:aws:iam::aws:policy/ReadOnlyAccess"
        },
        {
            "PolicyName": "DeployToStaging",
            "PolicyArn": "arn:aws:iam::123456789012:policy/DeployToStaging"
        }
    ]
}
{
    "PolicyNames": []
}
```

> **Note**
> 
> Prefer managed policies on groups over inline ones. A managed policy is a separate object with versions you can review and reuse, while an inline policy is hidden inside one group and easy to forget during an audit.

---

## 5. Groups as Code With Terraform

Clicking groups together in the console brings back the old problem: nobody can see why a change happened. Neel moved the groups into Terraform so every change went through a pull request.

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

resource "aws_iam_group" "backend_devs" {
  name = "backend-devs"
  path = "/teams/"
}

resource "aws_iam_group_policy_attachment" "backend_readonly" {
  group      = aws_iam_group.backend_devs.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

resource "aws_iam_group_policy_attachment" "backend_staging_deploy" {
  group      = aws_iam_group.backend_devs.name
  policy_arn = "arn:aws:iam::123456789012:policy/DeployToStaging"
}

resource "aws_iam_user_group_membership" "neel" {
  user   = "neel"
  groups = [aws_iam_group.backend_devs.name]
}
```

*One group, two policy attachments and one membership. Adding an engineer becomes a one line change that someone reviews.*

Watch out for one trap. Terraform has two membership resources. `aws_iam_group_membership` owns the *entire* member list of a group, so any user added outside Terraform gets removed on the next apply. `aws_iam_user_group_membership` only manages the groups listed for one user and leaves everything else alone. Pick one style per group and do not mix them.

---

## 6. Groups Across Clouds and Kubernetes

Most companies use more than one platform, and groups are the thread that connects them. The best setup keeps groups in one identity provider and lets every platform read them.

| Platform | What the group is | How access is granted |
|---|---|---|
| AWS IAM | IAM user group, only for IAM users | Attach managed or inline policies to the group |
| AWS IAM Identity Center | Group synced from your identity provider | Assign a permission set to the group for chosen accounts |
| Microsoft Entra ID and Azure | Security group, can be dynamic | Azure role assignment with the group as principal |
| Google Cloud | Google group email address | IAM binding with member group:name@domain |
| Kubernetes | A string from the authenticator, such as an OIDC groups claim | RoleBinding or ClusterRoleBinding with a Group subject |

#### Google Cloud and Azure

```bash
gcloud projects add-iam-policy-binding edu-prod-4471 \
  --member="group:backend-devs@example.com" --role="roles/viewer"

az role assignment create --assignee-object-id 5f2c8a10-1111-4c2e-9a7b-0d3e4f5a6b7c \
  --assignee-principal-type Group --role "Reader" \
  --scope "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-edu-prod"
```

*Both grant read access to a whole group. Passing `--assignee-principal-type Group` in Azure avoids a lookup that can fail right after the group is created.*

#### Kubernetes

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: backend-devs-view
  namespace: payments
subjects:
  - kind: Group
    name: backend-devs
    apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: view
  apiGroup: rbac.authorization.k8s.io
```

*Anyone whose login carries the group backend-devs gets the built in view role in the payments namespace.*

Kubernetes has no group objects of its own. It trusts the group names that the authenticator hands it, so the name in the binding must match the claim exactly, including case.

---

## 7. Neel's Cleanup, Done Properly

Neel did not delete 112 users in a panic. The cleanup ran over two weeks in clear steps, so nobody lost access they genuinely needed.

1. **Find direct grants:** run an audit script that lists every user with policies attached directly.
2. **Design groups by job:** backend-devs, data-team, oncall-readonly and platform-admins, named after work, never after people.
3. **Create the groups in Terraform** with managed policies, reviewed in a pull request by a second engineer.
4. **Add users to groups first**, then remove their direct policies one team at a time.
5. **Disable leavers:** deactivate the nine old users' access keys and console passwords, then delete the users after a week.
6. **Move humans to IAM Identity Center:** groups sync from Google Workspace, so a leaver loses AWS access when HR closes the account.

```bash
#!/usr/bin/env bash
set -euo pipefail

aws iam list-users --query 'Users[].UserName' --output text | tr '\t' '\n' | while read -r user; do
  attached=$(aws iam list-attached-user-policies --user-name "$user" --query 'length(AttachedPolicies)' --output text)
  inline=$(aws iam list-user-policies --user-name "$user" --query 'length(PolicyNames)' --output text)
  groups=$(aws iam list-groups-for-user --user-name "$user" --query 'Groups[].GroupName' --output text)
  if [ "$attached" -gt 0 ] || [ "$inline" -gt 0 ]; then
    printf '%-16s attached=%-3s inline=%-3s groups=%s\n' "$user" "$attached" "$inline" "${groups:-none}"
  fi
done
```

*find-direct-grants.sh prints only users who still have policies attached to them directly.*

```plaintext
ankit.verma      attached=2   inline=0   groups=none
ci-legacy        attached=1   inline=1   groups=none
meera.k          attached=1   inline=0   groups=data-team
rohan.contract   attached=3   inline=0   groups=none
```

On the first run the list had 103 lines. After two weeks it had one: `ci-legacy`, an old pipeline user Neel replaced with a role in the next sprint.

![Leaver flow in two rows. Top row from left to right: HR marks a leaver on the last working day, the identity provider removes the user from groups, highlighted in yellow, and SCIM sync pushes the change. Bottom row: IAM Identity Center updates the group membership, highlighted in yellow, and the black outcome box says access is gone from every account with one change.](../images/security-devsecops-groups/1796024030139-71720877.png)

*With groups synced from the identity provider, one change in HR removes access everywhere.*

> 💡 **What changed**
> 
> The school chain's reviewer asked who could change production. Earlier the honest answer was a three day spreadsheet. Now it was the member list of platform-admins: four names, each with MFA, each reviewed every quarter. The contract was signed the following month.

One detail worth knowing: removing someone from a group stops new sign ins and new role sessions, but a session that was already issued can keep working until it expires. That is why leaver checklists also revoke active sessions and keep session durations short.

---

## 8. Common Myths

**✅ Pros**

- Reality: groups add no new power; they make existing access visible and reviewable.
- Reality: even a ten person team benefits, because the habit is cheap to start and expensive to fix later.
- Reality: an IAM group cannot be named in a bucket policy or trust policy, only users, roles, accounts and services can.
- Reality: removing a user from a group does not end sessions that were already issued.

**❌ Cons**

- Myth: groups are just a convenience and do nothing for security.
- Myth: groups only matter once a company has hundreds of engineers.
- Myth: you can grant a group access to an S3 bucket through the bucket policy.
- Myth: once someone leaves the group, every bit of their access is gone instantly.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Naming groups after people, like rahul-access | One person's grants spread to everyone who joins later | Name groups after jobs, like backend-devs |
| One giant engineers group with admin | Every engineer can change production | Split by job and keep admin groups tiny |
| Keeping direct grants as well as groups | Removing a user from the group leaves access behind | Move every grant into groups, then audit for direct ones |
| Mixing two Terraform membership resources | Applies keep adding and removing the same users | Use one membership style per group |
| Never reviewing membership | People who changed teams keep old access | Review every group's members each quarter |

---

## 10. Interview Questions on This Topic

Groups come up early in IAM interviews, often as a lead in to roles and policies.

| Question | What a strong answer includes |
|---|---|
| What is an IAM group? | A collection of users that holds policies; members inherit them; nobody signs in as a group |
| Group vs role? | A group is standing membership for users; a role is assumed for temporary credentials and can be used by services |
| Can a group be a principal? | No. It cannot appear in a resource based policy or a trust policy |
| How do you offboard quickly? | Groups synced from the identity provider, disable the user, revoke sessions and keys |
| How do you find drift? | Audit for direct user grants and inline policies, review members regularly |

#### A weak answer and a strong one

> A group is a set of users. You attach a policy and all users get it. It makes management easy.

> A group holds policies so members inherit them, which turns access into a list you can review. In AWS, IAM groups cannot be nested or named in resource policies, and a user can be in up to 10. For people I prefer IAM Identity Center with groups synced from the identity provider, so a leaver loses access in every account through one change. At my last job I ran an audit for direct user grants and moved 103 users onto job based groups.

The strong answer explains why groups matter, names real limits and ends with work the candidate actually did.

---

## 11. Try This Today

This exercise costs nothing. IAM itself is free, and you only create identities and policies, no running resources.

- **Set up:** in a personal AWS account, create two IAM users named test-dev and test-ops with no policies.
- **Create groups:** make a group called readers with `ReadOnlyAccess` and a group called s3-admins with `AmazonS3FullAccess`.
- **Add members:** put test-dev in readers and test-ops in both groups, then run `aws iam list-groups-for-user` for each.
- **Test removal:** remove test-ops from s3-admins and open the user's Permissions tab in the IAM console. `AmazonS3FullAccess` is no longer listed.
- **Clean up:** delete both users and both groups when you are done.

---

## 12. Key Takeaways

- A group holds permissions for its members, so access is granted once and managed through membership.
- Effective permissions are the union of group and direct grants, and an explicit deny still wins.
- IAM groups cannot be nested, cannot be principals, and a user can join at most 10 of them.
- Name groups after jobs, keep them in code and review their members every quarter.
- For people, prefer IAM Identity Center groups synced from your identity provider.
- Next up is **Roles**, which covers identities you assume for short lived credentials, used by people and services alike.
