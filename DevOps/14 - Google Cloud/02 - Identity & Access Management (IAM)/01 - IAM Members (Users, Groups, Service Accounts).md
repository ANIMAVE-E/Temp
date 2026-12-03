# IAM Members (Users, Groups, Service Accounts)

*Google Cloud › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-iam-members-users-groups-service-accounts

Ira was the only platform engineer at a payroll software company in Pune with about 140 business customers. In March, a private bank that wanted to sign up sent a security questionnaire. Question 14 was simple: "List every identity that can read salary data in production, and explain why each one has access." Ira opened the IAM page for the `payroll-prod` project and found 58 role bindings.

Thirty one of them were individual email addresses. Four were personal Gmail accounts from early freelancers. Three belonged to people who had left the company months ago, and one of those still had the Editor role. The nightly salary export ran on a VM using the Compute Engine default service account, which also had Editor. It took Ira two full days and a lot of Slack messages to answer one question, and the honest answer was embarrassing.

The problem was not a missing tool. Google Cloud already had everything needed. The problem was that nobody had thought about *who* should receive access in the first place: a person, a team or a program. This lesson is about exactly that choice.

![Map of this topic. A black header node, IAM Members, points to six parts. What a member is, who gets the access. The member types, prefixes like user: and group:. How a grant works, bindings on a resource. Service accounts, identities for code. Ira's cleanup, 58 bindings down to 9. Interview questions, what they really ask.](../images/gcp-iam-members-users-groups-service-accounts/1796026355040-142807136.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an IAM Member Is

> 💡 **In one line**
> 
> An IAM member, which Google now calls a principal, is the identity that receives a role in Google Cloud: a person, a group of people, a program running as a service account, or a special identifier like allUsers.

Every access decision in Google Cloud answers three questions: **who**, **can do what**, **on which resource**. Roles answer "can do what", and you will study them a few topics from now. The resource is a project, folder, bucket or something similar. The member answers "who".

Older documentation and the `gcloud` flag still say `--member`. Newer documentation says **principal**. They mean the same thing, so do not get confused when you see both words in the same week.

> Getting the role right but the member wrong still leaves you with a mess. Most IAM clean ups are really member clean ups.

---

## 2. The Member Types at a Glance

Each member is written as a type prefix followed by an identifier. The prefix matters: `user:ira@example.com` and `group:ira@example.com` are different members, and a typo in the prefix fails the command.

| Prefix | Example | Represents | Use it when |
|---|---|---|---|
| user: | user:ira@example.com | One human with a Google account | Rarely, for one person and a short time |
| group: | group:sec-payroll-devs@example.com | Every member of a Google group | Almost always for humans |
| serviceAccount: | serviceAccount:salary-export@payroll-prod.iam.gserviceaccount.com | A program or workload | Code running in Google Cloud |
| domain: | domain:example.com | Every account in a Workspace or Cloud Identity domain | Company wide read access, very rarely |
| principal:// and principalSet:// | Workforce or workload identity pool identities | Users or workloads from an external identity provider | Okta or Entra ID logins, GitHub Actions, AWS workloads |
| allAuthenticatedUsers | allAuthenticatedUsers | Anyone signed in to any Google account | Almost never; it is not your company |
| allUsers | allUsers | Anyone on the internet, signed in or not | Only for truly public content like a website bucket |

A **user** can be a Google Workspace account, a Cloud Identity account managed by your company, or a personal Gmail account. Only the first two are under your control. If someone leaves, your admin disables their company account and every grant to it stops working. A personal Gmail account stays with the person forever.

When an account in a binding is deleted, Google Cloud shows it with a `deleted:` prefix, for example `deleted:user:old.intern@example.com?uid=1234567890`. These are harmless leftovers, but they make audits noisy, so remove them.

> **Note**
> 
> The `allAuthenticatedUsers` identifier confuses many beginners. It does not mean "users of my company". It means any of the billions of people with a Google account. Treat it exactly like `allUsers`.

---

## 3. How a Grant Works: Bindings on a Resource

Access is stored in an **allow policy** attached to a resource. The policy is a list of **bindings**, and each binding joins one role to one or more members. A policy set on a project is inherited by everything inside it, so a binding on `payroll-prod` also applies to its buckets, VMs and BigQuery datasets.

![How a grant is stored, in two rows. Top row: a member, group:sec-payroll-devs, highlighted in yellow, and a role, roles/logging.viewer, both point into a binding, which is a member plus a role. Bottom row: the binding goes into an allow policy attached to a resource, which applies to the project payroll-prod and everything inside it, shown in black.](../images/gcp-iam-members-users-groups-service-accounts/1796026356972-785011914.png)

*A member never holds access on its own. It is always one half of a binding inside a resource's policy.*

You can read a project's policy with one command. The `--flatten` flag gives one row per member, which is perfect for audits.

```bash
gcloud projects get-iam-policy payroll-prod \
  --flatten="bindings[].members" \
  --format="table(bindings.role, bindings.members)"
```

*Lists every role and member pair on the project.*

On Ira's project, before the clean up, the first rows looked like this. Your project will show different names.

```plaintext
ROLE                              MEMBERS
roles/editor                      serviceAccount:418203776154-compute@developer.gserviceaccount.com
roles/editor                      user:arjun.freelance@gmail.com
roles/editor                      deleted:user:karan@example.com?uid=108372615509277104523
roles/owner                       user:ira@example.com
roles/viewer                      user:meera@example.com
roles/viewer                      user:sahil@example.com
```

The raw policy is plain data. Every binding has a role and a members list, and the `etag` protects against two people overwriting each other's changes.

```json
{
  "bindings": [
    {
      "role": "roles/logging.viewer",
      "members": [
        "group:sec-payroll-devs@example.com",
        "serviceAccount:salary-export@payroll-prod.iam.gserviceaccount.com"
      ]
    }
  ],
  "etag": "BwYkQ3Zr1aE=",
  "version": 1
}
```

*One binding can hold several members of different types.*

---

## 4. Users and Groups in Practice

#### Granting a role to one user

The same command adds any member type. Only the prefix changes.

```bash
gcloud projects add-iam-policy-binding payroll-prod \
  --member="user:meera@example.com" \
  --role="roles/viewer"
```

*Grants the Viewer role to one person on the whole project.*

```plaintext
Updated IAM policy for project [payroll-prod].
bindings:
- members:
  - user:meera@example.com
  role: roles/viewer
etag: BwYkQ4Lh9cM=
version: 1
```

The real command prints the whole policy, so expect a much longer output on a busy project. If a person really needs access only for a short task, add an expiry with an IAM condition so you never have to remember to remove it.

```bash
gcloud projects add-iam-policy-binding payroll-prod \
  --member="user:auditor@example.com" \
  --role="roles/viewer" \
  --condition='expression=request.time < timestamp("2026-12-31T00:00:00Z"),title=expires-dec-2026'
```

*The grant stops working on its own after 31 December 2026.*

#### Granting to a group instead

```bash
gcloud projects add-iam-policy-binding payroll-prod \
  --member="group:sec-payroll-devs@example.com" \
  --role="roles/logging.viewer"
```

*Every current and future member of the group gets this role.*

With the group grant in place, onboarding a new developer is a change to group membership, not to IAM. When someone leaves, removing them from the group removes the access everywhere the group was used. You will go deep into groups in the next topic.

---

## 5. Service Accounts: Members for Code

A **service account** is an identity for a program. It has an email address like `salary-export@payroll-prod.iam.gserviceaccount.com`, it can hold roles like any other member, and it cannot log in to the console with a password. Code running on a VM, Cloud Run service or GKE pod gets short lived tokens for the service account attached to it.

```bash
gcloud iam service-accounts create salary-export \
  --project=payroll-prod \
  --display-name="Nightly salary export job"
```

*Creates a dedicated service account for one job.*

```plaintext
Created service account [salary-export].
```

Two other kinds of service account appear in every project and confuse people during audits:

- **Default service accounts:** created when you enable some services, like `PROJECT_NUMBER-compute@developer.gserviceaccount.com` for Compute Engine. In older projects they were automatically given the Editor role. Organizations created since May 2024 enforce a policy that stops this automatic grant, but many existing projects still carry it.
- **Service agents:** Google managed accounts like `service-PROJECT_NUMBER@gcp-sa-pubsub.iam.gserviceaccount.com` that let a Google service act inside your project. Leave their roles alone unless the documentation says otherwise.

Choosing the member type becomes easy once you ask one question first: who, or what, actually needs this access?

![Decision diagram for picking a member type. A black node asks who needs access. Three branches follow. A person: grant to their team group, and for one person on a short task, a user grant with an expiry. Code inside Google Cloud, highlighted in yellow: a dedicated service account, which is attached to the resource with no key files, shown in black. Code outside Google Cloud: workload identity federation, which swaps the external token for short lived credentials.](../images/gcp-iam-members-users-groups-service-accounts/1796026358186-39366114.png)

*Most of the time the answer is a group for people and a dedicated service account for code.*

---

## 6. Ira's Cleanup, Done Properly

Ira gave the clean up one focused week. Most of it was talking to teams; the commands were quick.

1. **Export the current state:** run the flattened `get-iam-policy` command and save it as a CSV so every change has a before picture.
2. **Create four groups:** `sec-payroll-devs`, `sec-payroll-oncall`, `sec-payroll-finance-read` and `sec-payroll-admins`, each with a clear owner.
3. **Grant roles to groups:** one binding per group with the narrowest role that fits, instead of Viewer or Editor for everyone.
4. **Move people into groups:** then remove the 31 individual user bindings, starting with the four Gmail accounts.
5. **Give code its own identity:** create `salary-export` and two other service accounts, attach them to their workloads and remove Editor from the default service account.
6. **Block outsiders for good:** ask the organization admin to set the `iam.allowedPolicyMemberDomains` constraint so only the company's Cloud Identity customer ID can be added.

```bash
gcloud projects remove-iam-policy-binding payroll-prod \
  --member="user:arjun.freelance@gmail.com" \
  --role="roles/editor"
```

*Removes one old personal account binding.*

At the end, `payroll-prod` had 9 bindings: four groups, three dedicated service accounts and two Google service agents. The next questionnaire from another bank arrived in June. Ira answered question 14 in 20 minutes by pasting the group names, their owners and the three service accounts with one line each about what job they run.

> 💡 **What changed**
> 
> The roles barely changed. What changed was who held them. People got access through groups that match real teams, code got its own narrow identity, and outsiders could no longer be added at all.

---

## 7. Common Myths

**✅ Pros**

- Reality: groups are the normal way to give humans access, and user grants are the exception.
- Reality: a service account is a full member and can be granted roles on any resource, even in other projects.
- Reality: allAuthenticatedUsers means any Google account in the world, not your employees.
- Reality: removing a person from your company directory removes their access only if access came through company accounts or groups.

**❌ Cons**

- Myth: granting roles to each user directly is more precise and therefore safer.
- Myth: service accounts only work inside the project where they were created.
- Myth: allAuthenticatedUsers is a safe way to share with colleagues.
- Myth: once someone leaves, every grant they had disappears automatically.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Granting roles to personal Gmail accounts | The company cannot disable them when the person leaves | Use company accounts and block other domains with an org policy |
| One binding per engineer | Dozens of bindings, impossible to audit | Grant to a team group and manage membership |
| Running workloads as the default service account | Every app shares one identity, often with Editor | Create one dedicated service account per workload |
| Using allUsers to "test quickly" | Data becomes public to the whole internet | Use signed URLs or a test group instead |
| Wrong prefix, like user: for a group email | The command fails or grants the wrong thing | Check the type and use group: or serviceAccount: as needed |

---

## 9. Interview Questions on This Topic

IAM member questions are common in cloud and platform interviews because they show whether you have run a real project or only followed tutorials.

| Question | What a strong answer includes |
|---|---|
| What member types does Google Cloud IAM support? | user, group, serviceAccount, domain, allUsers, allAuthenticatedUsers and federated principals |
| Why grant roles to groups instead of users? | Fewer bindings, easy on and off boarding, audits map to teams |
| What is a service account? | An identity for code, holds roles, uses short lived tokens when attached |
| What is the risk with default service accounts? | Shared by many workloads and often hold Editor in older projects |
| How do you stop outsiders being added? | The allowedPolicyMemberDomains organization policy constraint |

#### A weak answer and a strong one

> IAM members are the users you add in the IAM page so they can access the project.

> A member, or principal, is who receives a role in an allow policy binding. For people I grant roles to groups that match teams, so access follows group membership. For code I create one service account per workload and attach it, so there are no key files. allUsers and allAuthenticatedUsers I treat as public. In my last project I cut 58 bindings to 9 that way and set the domain restriction policy so personal accounts could not come back.

The strong answer explains the model, gives a rule for each member type and ends with a measurable result. It also shows awareness of the organization level guardrail, which interviewers love.

---

## 10. Try This Today

This exercise uses only Cloud Shell and a free project. New Google Cloud customers also get free trial credits, and nothing here costs money.

- **List members:** open Cloud Shell and run the flattened `get-iam-policy` command on your project. Count how many bindings are users, groups and service accounts.
- **Create a service account:** run `gcloud iam service-accounts create lab-reader --display-name="Lab reader"` and then `gcloud iam service-accounts list`.
- **Grant and check:** grant it `roles/viewer` on your project with `add-iam-policy-binding`, then run the audit command again and find the new row.
- **Clean up:** remove the binding with `remove-iam-policy-binding` and delete the account with `gcloud iam service-accounts delete`.

---

## 11. Key Takeaways

- A member, also called a principal, is the who in every IAM binding.
- Members are written with a prefix: user:, group:, serviceAccount:, domain:, or the special allUsers and allAuthenticatedUsers.
- Policies attach to resources, and a project policy is inherited by everything inside it.
- Give people access through groups and give code its own dedicated service account.
- Personal accounts, deleted users and broad default service accounts are what audits find first.
- Next up is **Google Groups**, which shows how to create security groups, manage membership and connect them to IAM properly.
