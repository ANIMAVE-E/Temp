# Google Groups

*Google Cloud › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-google-groups

Dhruv ran the DevOps side of a healthtech startup in Hyderabad that booked doctor appointments for about 900 clinics. The company had 72 engineers in six squads and 11 Google Cloud projects. Every time a new engineer joined, Dhruv received a ticket that said "same access as Neha", and then spent an hour finding out what Neha actually had. A typical new developer needed 19 separate IAM grants across five projects. The onboarding queue was always two days behind.

Offboarding was worse. During the ISO 27001 audit in August, the auditor picked one name at random: an engineer who had moved from the data squad to the sales team five months earlier. That person could still read the BigQuery dataset holding patient appointment history. Nobody had done anything wrong on purpose. The grant had simply been forgotten, because it was one of 19.

Dhruv's fix was not a new tool. It was Google Groups, used the way Google intends them to be used for access control. This lesson walks through that fix step by step.

![Map of this topic. A black header node, Google Groups, points to six parts. What a group is, one email for many members. Where groups live, Cloud Identity and Workspace. Creating a group with gcloud. Membership, add, list and remove. Group design, teams and nesting. Interview questions, what they really ask.](../images/gcp-google-groups/1796026523262-601093025.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Google Group Is in IAM

> 💡 **In one line**
> 
> A Google group is a named collection of identities with its own email address, and when you grant a role to that address with the group: prefix, every member of the group, including members of nested groups, receives that role.

A group is not a login. Nobody can sign in as `sec-orders-devs@example.com`, and a group has no password or keys. It is purely a way to say "all of these identities together".

A group can contain three kinds of members:

- **Users:** company accounts from Google Workspace or Cloud Identity, and sometimes outside accounts if the group allows them.
- **Service accounts:** useful when several workloads need the same access, though one account per workload is usually cleaner.
- **Other groups:** this is called nesting. IAM follows nested membership, so a member of a child group gets roles granted to the parent group.

Inside the group, each membership has a role of its own: **OWNER**, **MANAGER** or **MEMBER**. Owners and managers can change who is in the group. Do not confuse these with IAM roles; they only control the group itself.

---

## 2. Where Groups Live

Groups for access control should belong to your company's identity system, not to an individual. Google offers a few places to create them, and the difference matters in an audit.

| Kind of group | Created in | Who controls it | Good for IAM? |
|---|---|---|---|
| Workspace or Cloud Identity group | Admin console, groups.google.com or the Cloud console Groups page | Your company's admins | Yes, the normal choice |
| Security group | Same places, with the security label added | Your company's admins | Yes, the best choice for access |
| Consumer group on googlegroups.com | groups.google.com with a personal account | Whoever created it | Avoid; your company cannot control it |
| Groups synced from a directory | Google Cloud Directory Sync or Microsoft Entra ID provisioning | Your directory, synced into Cloud Identity | Yes, for larger companies |

If your company does not use Google Workspace, the free edition of **Cloud Identity** gives you managed accounts and groups for Google Cloud. Every Google Cloud organization is tied to one Workspace or Cloud Identity account, which Google calls the customer.

A **security group** is a normal group with an extra label, `cloudidentity.googleapis.com/groups.security`. The label tells admins, auditors and tools that this group controls access, so it should never be treated like a casual mailing list. Once you add the security label, it cannot be removed.

---

## 3. How a Group Grant Is Checked

When Dhruv opens a project, IAM does not only look for Dhruv's own email in the policy. It also looks at every group Dhruv belongs to, directly or through nesting.

![How access through a group is checked, in two rows. Top row: Dhruv, a user, is a direct member of sec-orders-devs, highlighted in yellow, which is itself a member of the parent group sec-eng-all. Bottom row: a binding on the tools-shared project gives sec-eng-all the Viewer role, so access is allowed through nested membership, shown in black.](../images/gcp-google-groups/1796026524006-968305983.png)

*Dhruv never appears in the tools-shared policy, yet gets access because a parent group does.*

This is the whole point. The project policy stays short and stable, while the list of people changes in the groups. Membership changes usually take effect within a few minutes, though they are not always instant, so do not panic if a new member sees a permission error right after being added.

> **Note**
> 
> Nesting is powerful but can hide access. If a group three levels up has Editor on production, everyone below it has Editor too. Keep nesting shallow, ideally one or two levels.

---

## 4. Creating a Security Group with gcloud

You can create groups in the Admin console or the Cloud console, but the command line is repeatable and easy to review. Creating groups needs a Workspace or Cloud Identity admin role, or the Groups Admin role, on the identity side.

```bash
gcloud identity groups create sec-orders-devs@example.com \
  --organization="482915730214" \
  --display-name="Orders squad developers" \
  --description="Engineers on the orders squad. Owner: Dhruv" \
  --labels="cloudidentity.googleapis.com/groups.discussion_forum,cloudidentity.googleapis.com/groups.security"
```

*Creates the group with both the standard label and the security label.*

Check what you created with `describe`. The output below is the shape Cloud Identity returns; your IDs and times will differ.

```bash
gcloud identity groups describe sec-orders-devs@example.com
```

```plaintext
createTime: '2026-11-03T06:12:44.381Z'
description: 'Engineers on the orders squad. Owner: Dhruv'
displayName: Orders squad developers
groupKey:
  id: sec-orders-devs@example.com
labels:
  cloudidentity.googleapis.com/groups.discussion_forum: ''
  cloudidentity.googleapis.com/groups.security: ''
name: groups/03x8tuzt2k1qa5m
parent: customers/C03ab12cd
updateTime: '2026-11-03T06:12:44.381Z'
```

Notice `parent: customers/C03ab12cd`. That is the Cloud Identity customer the group belongs to, the same ID you use in the domain restriction policy from the previous topic.

#### Connecting the group to IAM

```bash
gcloud projects add-iam-policy-binding orders-dev \
  --member="group:sec-orders-devs@example.com" \
  --role="roles/run.developer"
```

*One binding for the whole squad.*

---

## 5. Managing Membership

Once groups are bound to roles, day to day access work becomes membership work.

```bash
gcloud identity groups memberships add \
  --group-email="sec-orders-devs@example.com" \
  --member-email="dhruv@example.com" \
  --roles=MEMBER
```

*Adds a person to the group. Use MEMBER,MANAGER for someone who should also manage membership.*

```bash
gcloud identity groups memberships list \
  --group-email="sec-orders-devs@example.com" \
  --format="value(preferredMemberKey.id)"
```

*Prints one member email per line.*

```plaintext
dhruv@example.com
neha@example.com
rohit@example.com
sec-orders-contractors@example.com
```

The last line is a nested group. That is easy to miss in a long list, which is one reason to name groups with a clear `sec-` prefix.

```bash
gcloud identity groups memberships delete \
  --group-email="sec-orders-devs@example.com" \
  --member-email="rohit@example.com"
```

*Removes access everywhere this group is used, in one step.*

Dhruv wrapped onboarding into a tiny script so a new engineer joins exactly the groups for their squad, and nothing else.

```bash
#!/usr/bin/env bash
set -euo pipefail

email="$1"
squad="$2"

for group in "sec-${squad}-devs" "sec-eng-all"; do
  gcloud identity groups memberships add \
    --group-email="${group}@example.com" \
    --member-email="${email}"
  echo "added ${email} to ${group}"
done
```

*Run it as ./onboard.sh priya@example.com orders. Checked with shellcheck.*

---

## 6. Designing a Group Structure That Lasts

A good structure maps groups to real teams and real duties, then binds each group to the narrowest role it needs on the right projects.

![Example group design. A black parent group, sec-eng-all with 72 engineers, contains three groups: sec-orders-devs for the orders squad, sec-payments-devs for the payments squad, and sec-prod-oncall, a rotation of 6 people, highlighted in yellow. sec-orders-devs has roles/run.developer on the orders-dev project. sec-payments-devs has roles/run.developer on the payments-dev project. sec-prod-oncall has roles/logging.viewer on all prod projects, shown in black.](../images/gcp-google-groups/1796026524735-427075029.png)

*Squad groups get development access; a small on call group is the only one that reaches production.*

- **Name with intent:** `sec-<team>-<duty>`, such as `sec-payments-devs` or `sec-prod-oncall`, so an auditor knows what a group is for from its name.
- **Give every group an owner:** a named person or team in the description who approves new members.
- **Keep join settings strict:** access groups should not allow anyone to join by themselves or allow outside members.
- **Separate environments:** a group for development access and a different, smaller group for production.
- **Start with Google's admin groups:** the Google Cloud setup checklist suggests groups like `gcp-organization-admins`, `gcp-billing-admins` and `gcp-network-admins` for organization level duties.

---

## 7. Dhruv's Onboarding, Fixed

Dhruv spent two weeks moving the company to groups. The plan was simple and boring, which is exactly what you want for access control.

1. **Export every binding** from the 11 projects into one sheet and mark which ones belong to people.
2. **Create 14 security groups**: one per squad, one for on call, one for data readers and a few admin groups, each with an owner.
3. **Bind roles to groups** on each project, using the narrowest role that matched what the squad actually did.
4. **Move people into groups** and then remove all individual user bindings, project by project.
5. **Hand membership to squad leads** as MANAGER in their own group, so Dhruv was no longer the bottleneck.
6. **Review quarterly** by listing each group's members and asking its owner to confirm them.

Onboarding dropped from 19 grants and two days to one script run of about 10 minutes. When the next engineer moved to another team, the squad lead removed them from `sec-data-readers`, and their BigQuery access to patient data ended that same day.

> 💡 **What changed**
> 
> IAM policies stopped changing every week. They now described teams, which change rarely. All the daily churn moved into group membership, where squad leads who actually know their people can manage it.

---

## 8. Common Myths

**✅ Pros**

- Reality: groups are the recommended way to grant roles to people, and Google's own setup guide is built around them.
- Reality: IAM follows nested groups, so access can come from a parent group you did not look at.
- Reality: a group cannot sign in; it only collects identities that already exist.
- Reality: groups in your company's Cloud Identity are controlled by your admins, unlike consumer groups.

**❌ Cons**

- Myth: groups are just mailing lists and have nothing to do with security.
- Myth: if a user is not listed in the policy, they cannot have access.
- Myth: a group email is a shared account that the team logs in with.
- Myth: any Google group works equally well for access control.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using an old mailing list for IAM | Anyone added for emails also gets cloud access | Create separate security groups for access |
| Open join settings on access groups | People add themselves to production access | Make access groups invite only with named owners |
| Deep nesting | Nobody can tell who really has a role | Keep nesting to one or two levels |
| One giant group with Editor everywhere | Same over access as before, just hidden | Group per team and environment with narrow roles |
| Expecting instant effect | Confusion when a new member gets denied for a few minutes | Wait a few minutes, then test again |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why use groups for IAM? | Short stable policies, onboarding and offboarding through membership, audits per team |
| Does IAM follow nested groups? | Yes, and that is why nesting should stay shallow |
| What is a security group? | A group with the security label, meant for access control, label cannot be removed |
| Where do groups come from in a big company? | Cloud Identity or Workspace, often synced from AD with GCDS or from Entra ID |
| How do you review access? | List group members regularly and have each group owner confirm them |

#### A weak answer and a strong one

> Groups let you add many users at once so you do not have to add them one by one.

> I grant roles only to security groups that map to teams and environments, like sec-payments-devs and sec-prod-oncall. Membership is managed in Cloud Identity by each group's owner, and IAM follows nesting, so I keep it to two levels. At my last company that took onboarding from 19 manual grants to one script, and offboarding became removing a person from their groups.

The strong answer shows design thinking, knows how nesting behaves and ties it to a measurable improvement.

---

## 11. Try This Today

You need a Google Cloud organization for Cloud Identity groups. If you only have a personal account, you can still practise the IAM side for free.

- **With an organization:** create a test security group with `gcloud identity groups create`, add yourself with `memberships add` and list members.
- **Bind it:** grant the group `roles/viewer` on a sandbox project, then run the flattened `get-iam-policy` command to see one group row instead of many users.
- **Without an organization:** create a free group at groups.google.com, grant it `roles/viewer` on a free project and add a second account of yours to see access appear.
- **Clean up:** remove the binding and delete the test group.

---

## 12. Key Takeaways

- A Google group is an email address for many identities; granting a role to it grants the role to every member.
- Use Workspace or Cloud Identity security groups for access, not consumer groups or old mailing lists.
- IAM follows nested groups, so keep nesting shallow and visible.
- Bind roles to team and environment groups, then manage people through membership.
- Give each group an owner and review its members regularly.
- Next up is **Service Accounts**, which covers identities for code, how they get tokens and why key files are the risk to avoid.
