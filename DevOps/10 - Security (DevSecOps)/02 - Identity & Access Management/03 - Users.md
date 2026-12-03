# Users

*Security (DevSecOps) › Identity & Access Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-users

Zara was a DevOps engineer at a digital lending NBFC in Mumbai with about 4 lakh active borrowers. In March the company's auditors, preparing for a regulatory inspection, asked a simple question: "Give us a list of every person who can reach production, and show us that people who left can no longer reach it." The deadline was ten working days away, and Zara thought it would take one afternoon.

It took nine days. Across three AWS accounts there were 58 IAM users. Fourteen belonged to people who had already left, one of them four months earlier. A user called `ops` was shared by nine engineers, so CloudTrail could not say which of them had changed a security group in January. On the production bastion host, everyone logged in as `ubuntu` with one SSH key that had been copied to 22 laptops. And one leaver's access key had been used six days ago. After a tense morning Zara traced it to a reporting cron job on a forgotten EC2 instance, not an attacker, but nobody could have proved that before the trace. The real problem was not any single account. It was that nobody treated a **user** as something with a beginning, a middle and an end.

![Map of this topic. A black header node labelled Users points to six parts. What a user is, one person and one identity. Users on servers, Linux accounts and SSH keys. Kinds of users, identity provider, AWS, Linux and Kubernetes. Zara's audit, 14 leavers still active. The lifecycle, joiner, mover and leaver. And interview questions, what they really ask.](../images/security-devsecops-users/1796026310011-666182183.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a User Actually Is

> 💡 **In one line**
> 
> A user is an identity that stands for exactly one human being, with that person's own credentials, so every login and every action can be traced back to them and switched off the day they leave.

Two rules follow from that definition, and most of this topic is about keeping them. First, **one person, one identity**: no shared logins, ever. Second, **every user has an owner and an end date**: someone knows why the account exists, and it is removed when that reason ends.

Programs are not users. A Jenkins server, a cron job or a pod needs its own workload identity, such as an IAM role or a service account, which a later topic in this module covers. Zara's leaver key being used by a cron job is the classic example of mixing the two.

> If you cannot name the one person behind an account, it is not a user. It is a risk.

---

## 2. The Kinds of Users You Will Manage

A DevOps engineer touches human identities in several places. They do not all work the same way.

| Where | What a user looks like | How they authenticate | Who should own it |
|---|---|---|---|
| Identity provider (Entra ID, Okta, Google Workspace) | The company account for one employee | Password plus MFA, passkeys | IT or HR driven, the source of truth |
| AWS IAM Identity Center | Workforce user, usually synced from the IdP | SSO through the IdP | Created automatically by SCIM sync |
| AWS IAM user | Long lived user inside one account | Password, MFA, access keys | Rare: break glass or legacy tools only |
| Linux server | Local account in /etc/passwd | SSH key, sometimes password | Config management, or avoided with SSM |
| Kubernetes | No user object at all | Client certificate or OIDC token | Comes from the IdP through OIDC |

The pattern to aim for is simple. The identity provider is the *one* place where a person is created and removed, and every other system follows it. Any system that keeps its own separate list of people is a place where leavers get forgotten.

---

## 3. The User Lifecycle: Joiner, Mover, Leaver

Security teams describe a user's life in three events. Each one should be a routine, not a favour someone does when they have time.

![User lifecycle in two rows. Top row from left to right: an HR record sets the joining date. Joiner, in yellow, creates the identity provider account with MFA and groups. Mover takes the old groups out and puts the new ones in. Bottom row: Leaver, in yellow, is disabled on the last working day. Then access is gone everywhere, SSO, keys and servers, shown in black.](../images/security-devsecops-users/1796026310887-244574470.png)

*Every step is driven by HR data, so nobody depends on memory.*

- **Joiner:** the account is created before day one, MFA is enrolled on day one, and access comes only from group membership.
- **Mover:** when someone changes teams, the old groups are removed in the same change that adds the new ones. Skipping this creates *privilege creep*, where long serving staff quietly collect access to everything.
- **Leaver:** the identity is disabled on the last working day, sessions are revoked, and any personal keys are deactivated. Deletion can follow after a short holding period, once logs and files are handed over.

---

## 4. Users in AWS the Right Way

For engineers, the modern setup is IAM Identity Center connected to the company identity provider. Users usually arrive through SCIM sync, but you can see and create them from the CLI. The output below is from a lab account; the IDs will differ.

```bash
aws identitystore create-user \
  --identity-store-id d-9f6712ab34 \
  --user-name zara.khan@example.com \
  --display-name "Zara Khan" \
  --name GivenName=Zara,FamilyName=Khan \
  --emails Value=zara.khan@example.com,Type=work,Primary=true
```

*Creates one workforce user. In most companies SCIM does this automatically when HR adds the person.*

```plaintext
{
    "UserId": "9c67a2e4-6081-70f1-4b3d-2d8e5f1a7c90",
    "IdentityStoreId": "d-9f6712ab34"
}
```

When Zara signs in, Identity Center hands out a short lived role session for the permission set Zara has been given, and that session carries Zara's own name. This is what makes actions traceable.

![Flow from top to bottom. Zara signs in through company SSO with MFA. IAM Identity Center, in yellow, picks a permission set. A role session is created, named after Zara. CloudTrail records the event, shown in black, with who did it, what they did, when and from where.](../images/security-devsecops-users/1796026311565-550798070.png)

*Each action in CloudTrail points to one named person, which a shared ops user can never do.*

> **Note**
> 
> In CloudTrail an Identity Center session shows up as an ARN like `arn:aws:sts::123456789012:assumed-role/AWSReservedSSO_DevOpsAccess_1a2b3c4d5e6f7a8b/zara.khan@example.com`. The permission set is in the middle and the person is at the end.

IAM users still have a place, such as one break glass user per account for when SSO itself is down. Give it an owner tag, MFA, no access keys, and an alarm on every login.

```bash
aws iam create-user --user-name breakglass-prod --tags Key=owner,Value=zara.khan Key=purpose,Value=sso-outage
aws iam list-access-keys --user-name breakglass-prod --query 'AccessKeyMetadata[].Status' --output text
```

*The empty second output confirms the break glass user has no access keys.*

---

## 5. Users on Linux Servers

Linux keeps users in `/etc/passwd`, and each person should have their own account and their own SSH key. Logging in as a shared `ubuntu` or `ec2-user` account makes `last`, `auth.log` and sudo logs useless for finding out who did what.

```bash
sudo useradd -m -s /bin/bash -c "Zara Khan" zara
sudo usermod -aG sudo zara
id zara
```

*`-m` creates the home directory, `-c` records the real name, `-aG` appends a group without removing others.*

```plaintext
uid=1003(zara) gid=1003(zara) groups=1003(zara),27(sudo)
```

Removing a leaver on Linux has a trap. `passwd -l` or `usermod -L` only locks the password, and SSH key logins keep working. Expiring the account blocks every login method that checks the account through PAM, including keys.

```bash
sudo usermod -L -e 1 vikram
sudo chage -l vikram | grep 'Account expires'
```

*`-e 1` sets the expiry to 2 January 1970, which is always in the past.*

```plaintext
Account expires						: Jan 02, 1970
```

By hand this does not scale beyond a few servers. Zara moved the user list into an Ansible playbook, so adding or removing a person is one line in Git that gets reviewed.

```yaml
- name: Manage engineer accounts
  hosts: app_servers
  become: true
  vars:
    engineers:
      - name: zara
        comment: Zara Khan
        state: present
        key: ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIExampleKeyForZara zara@laptop
      - name: vikram
        comment: Vikram Rao
        state: absent
  tasks:
    - name: Create or remove each engineer
      ansible.builtin.user:
        name: "{{ item.name }}"
        comment: "{{ item.comment }}"
        shell: /bin/bash
        groups: sudo
        append: true
        state: "{{ item.state }}"
        remove: "{{ item.state == 'absent' }}"
      loop: "{{ engineers }}"

    - name: Create each current engineer's .ssh folder
      ansible.builtin.file:
        path: "/home/{{ item.name }}/.ssh"
        state: directory
        owner: "{{ item.name }}"
        group: "{{ item.name }}"
        mode: "0700"
      loop: "{{ engineers | selectattr('state', 'equalto', 'present') | list }}"

    - name: Install each current engineer's SSH key
      ansible.builtin.copy:
        dest: "/home/{{ item.name }}/.ssh/authorized_keys"
        content: "{{ item.key }}\n"
        owner: "{{ item.name }}"
        group: "{{ item.name }}"
        mode: "0600"
      loop: "{{ engineers | selectattr('state', 'equalto', 'present') | list }}"
```

*users.yml. Writing the whole authorized_keys file means any key not listed here is removed on the next run.*

Even better, many teams now avoid personal Linux accounts on cloud servers entirely. AWS Systems Manager Session Manager gives a shell through IAM, with no open SSH port and every session logged under the person's own identity.

---

## 6. Finding Stale Users and Keys

An access review is only useful if it finds the forgotten things. This script lists every IAM user's access keys with their age and last use, which is exactly how Zara found the cron job.

```bash
#!/usr/bin/env bash
set -euo pipefail

for user in $(aws iam list-users --query 'Users[].UserName' --output text); do
  for key in $(aws iam list-access-keys --user-name "$user" --query 'AccessKeyMetadata[].AccessKeyId' --output text); do
    created=$(aws iam list-access-keys --user-name "$user" --query "AccessKeyMetadata[?AccessKeyId=='$key'].CreateDate" --output text)
    used=$(aws iam get-access-key-last-used --access-key-id "$key" --query 'AccessKeyLastUsed.LastUsedDate' --output text)
    printf '%-16s %s created=%s last_used=%s\n' "$user" "$key" "${created:0:10}" "${used:0:10}"
  done
done
```

*key-audit.sh. Read only: it lists keys and never changes them.*

```plaintext
ops              AKIA4EXAMPLEOPS00001 created=2023-06-14 last_used=2026-03-11
vikram.rao       AKIA4EXAMPLEVKR00002 created=2024-09-02 last_used=2026-03-05
reporting-old    AKIA4EXAMPLERPT00003 created=2022-01-20 last_used=None
```

Read it against the HR leaver list. `vikram.rao` left in November 2025, yet the key was used in March: a human key used by a machine. `reporting-old` has never been used and can go. A key that shows `None` for last use has not been used since AWS started tracking it.

---

## 7. Zara's Audit, Done Properly

With the evidence in hand, Zara fixed the pattern rather than just the 14 accounts.

1. **Contain:** deactivate the 14 leaver keys with `aws iam update-access-key --status Inactive` and remove their console passwords the same day.
2. **Fix the cron job:** give the reporting instance an IAM role, then deactivate the leaver key it had been borrowing.
3. **Kill shared logins:** retire the `ops` IAM user and the shared `ubuntu` key; everyone signs in as themselves.
4. **One source of truth:** connect IAM Identity Center to the company identity provider with SCIM, so HR events drive joiners and leavers.
5. **Servers:** move bastion access to Session Manager and manage the few remaining Linux accounts with the Ansible playbook.
6. **Review monthly:** run the key audit and the credential report every month and file the output as evidence.

> 💡 **What changed**
> 
> At the next audit, the same question took Zara about 20 minutes: export the users from the identity provider, show the leaver report, and show that Identity Center had disabled every leaver within hours of their last day. Every CloudTrail event now showed one named person instead of ops.

---

## 8. Common Myths

**✅ Pros**

- Reality: shared logins destroy accountability, and auditors treat them as a finding.
- Reality: locking a Linux password leaves SSH key logins working; expire the account too.
- Reality: most engineers should not have IAM users at all, only SSO identities.
- Reality: a leaver's key used by a machine still has to be replaced and disabled.

**❌ Cons**

- Myth: a shared admin login is fine inside a small, trusted team.
- Myth: passwd -l fully blocks a person from a server.
- Myth: every engineer needs an IAM user with access keys.
- Myth: if a leaver's key is only used by a script, it can stay.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Shared accounts like ops or ubuntu | Nobody can tell who made a change | One identity per person, always |
| Creating users by hand in each system | Leavers stay active somewhere | Create once in the IdP, sync everywhere |
| Not removing old groups on team change | Privilege creep builds up over years | Swap groups in one change on every move |
| Using a person's key in a script | Disabling the leaver breaks production | Give the workload its own role |
| Only locking the Linux password | The person still logs in with an SSH key | usermod -L -e 1 and remove the key |

---

## 10. Interview Questions on This Topic

Questions about users test whether you think about the full lifecycle, not just creating accounts.

| Question | What a strong answer includes |
|---|---|
| Why avoid shared accounts? | Accountability, audit trails, clean offboarding, no shared secrets |
| What is joiner, mover, leaver? | HR driven lifecycle, groups swapped on moves, same day disable |
| IAM user or Identity Center user? | Identity Center with SSO for people; IAM users only for break glass |
| How do you offboard on Linux? | Expire the account, remove keys, ideally use central SSO or SSM |
| A leaver's key was used yesterday. What now? | Check CloudTrail, find the caller, deactivate, give workloads roles |

#### A weak answer and a strong one

> I create a user for every new joiner in AWS and delete them when HR tells me they have left.

> People are created once in the identity provider and reach AWS through IAM Identity Center with MFA, so access comes from groups and every action in CloudTrail has a name. Leavers are disabled from the HR feed on their last day, and a monthly key audit catches anything missed. In one audit I found a leaver's key used by a cron job, moved the job to an IAM role and then disabled the key.

The strong answer names one source of truth, explains the lifecycle and proves it with a real catch that most people would have missed.

---

## 11. Try This Today

All of this works on a free tier AWS account and a local Linux VM or WSL.

- **Count your users:** in CloudShell, run `aws iam list-users --query 'Users[].UserName'` and write down the owner of each one. Any user without an owner is your first finding.
- **Run the key audit:** save the script from section 6, run `shellcheck key-audit.sh`, then run it and mark every key older than 90 days.
- **Practise on Linux:** in a VM, create a user with `useradd`, give it an SSH key, then expire it with `usermod -L -e 1` and confirm the key login now fails.
- **Try Identity Center:** enable IAM Identity Center in a free tier account, create one user for yourself and sign in through the access portal.

---

## 12. Key Takeaways

- A user is one identity for one human; shared logins break accountability.
- The identity provider should be the single place where people are created and removed.
- Joiner, mover and leaver events should be routine and driven by HR data.
- On Linux, expire the account and remove keys, because locking the password alone does not stop SSH key logins.
- Machines need their own roles; a person's key in a script turns every leaver into an outage or a risk.
- Next up is **Groups**, which shows how to give the same access to many users at once without granting anything to individuals.
