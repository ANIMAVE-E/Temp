# Group management

*OpenShift › Authentication & Authorization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-group-management

Arjun ran the OpenShift platform for the IT team of a private bank in Mumbai. About 120 developers in 9 teams worked across 35 projects, and every one of them had been given access one user at a time. Over two years that grew to more than 640 role bindings. A new joiner waited two working days for access because someone had to copy the right bindings from a teammate, project by project.

Then the yearly audit arrived. The auditor asked a simple question: who can change anything in `loans-prod`? Arjun needed three days and a spreadsheet to answer, and found 11 people who had moved teams but still had edit rights there. The fix was not more careful spreadsheets. It was to stop granting access to people and start granting it to **groups**, with membership coming from the bank's Active Directory.

![Map of this topic. A black header node reading Group management points to six parts. What a group is, a named list of users. Kinds of groups, manual, synced and system. Editing groups with oc adm groups. Roles for groups, one binding per team. LDAP group sync, Arjun's bank cleanup. Interview questions, what they really ask.](../images/openshift-group-management/1796024369148-992611761.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Group Is

> 💡 **In one line**
> 
> An OpenShift group is a cluster scoped Group object holding a list of usernames, so you can bind a role once to the group and every member gets it, and access changes by editing membership instead of editing role bindings.

A `Group` lives in the `user.openshift.io/v1` API and does not belong to any project. It is just a name and a list of users. The power comes from RBAC: a RoleBinding or ClusterRoleBinding can name a Group as its subject, and the API server checks group membership on every request.

This flips the daily work. When Farhan joins the loans team, you add one name to one group. When Meera moves to cards, you remove one name. The role bindings stay the same for years.

> Bind roles to teams, and put people in teams. Never the other way round.

---

## 2. Kinds of Groups

| Kind | Where membership comes from | Example |
|---|---|---|
| Manual group | An admin runs oc adm groups or applies YAML | loans-devs |
| LDAP synced group | oc adm groups sync copies groups from LDAP or Active Directory | ocp-loans-devs |
| Groups from an OIDC login | The groups claim in the token, if the OpenID Connect provider is set up to use it | payments-team |
| System groups | Added automatically by the API server, never stored as objects | system:authenticated, system:serviceaccounts |

System groups are worth knowing by name. `system:authenticated` is everyone who has logged in, `system:authenticated:oauth` is everyone who logged in through the OAuth server, and `system:serviceaccounts` is every service account. You cannot see them with `oc get groups`, but you will see them in role bindings and in `who-can` output.

![Decision diagram. A black header asks where membership lives. Three branches. A small team with no company directory leads to manual groups managed with oc adm groups and kept in Git. LDAP or Active Directory run by HR leads to synced groups with oc adm groups sync. OIDC single sign on whose token has a groups claim leads to groups from login, updated at each sign in. The three outcomes are yellow.](../images/openshift-group-management/1796024372595-786433776.png)

*Keep membership in the system that already knows who works where.*

---

## 3. Creating and Editing Groups by Hand

For a small team or a lab cluster, manual groups are fine. The outputs below are from an OpenShift 4.18 cluster as a cluster admin.

```bash
oc adm groups new loans-devs arjun meera
oc adm groups add-users loans-devs farhan
oc adm groups remove-users loans-devs meera
oc get groups
```

*Create a group with two members, add one, remove one, then list all groups.*

```plaintext
group.user.openshift.io/loans-devs created
group.user.openshift.io/loans-devs added: "farhan"
group.user.openshift.io/loans-devs removed: "meera"
NAME            USERS
loans-devs      arjun, farhan
platform-sre    arjun, sneha, tarun
```

If you manage the cluster with GitOps, keep groups as YAML in Git instead of running commands. Then every membership change is a reviewed pull request with a name and a date, which is exactly what auditors want.

```yaml
apiVersion: user.openshift.io/v1
kind: Group
metadata:
  name: loans-devs
users:
  - arjun
  - farhan
```

*A manual group as a manifest. Users are listed by username, not by Identity.*

> **Note**
> 
> Group members are plain usernames. If the username does not match what the identity provider creates at login, the member silently gets nothing. Check with `oc get users` after a first login.

---

## 4. Granting Roles to Groups

```bash
oc adm policy add-role-to-group edit loans-devs -n loans-dev
oc adm policy add-role-to-group view loans-devs -n loans-prod
oc adm policy add-cluster-role-to-group cluster-reader platform-sre
```

*Edit in development, view in production, and a read only cluster role for the SRE group.*

```plaintext
clusterrole.rbac.authorization.k8s.io/edit added: "loans-devs"
clusterrole.rbac.authorization.k8s.io/view added: "loans-devs"
clusterrole.rbac.authorization.k8s.io/cluster-reader added: "platform-sre"
```

The same binding as a manifest looks like this. Note the `kind: Group` subject.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: loans-devs-edit
  namespace: loans-dev
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: edit
subjects:
  - apiGroup: rbac.authorization.k8s.io
    kind: Group
    name: loans-devs
```

*One RoleBinding replaces a binding per developer.*

```bash
oc auth can-i update deployments -n loans-dev --as=farhan --as-group=loans-devs
oc auth can-i update deployments -n loans-prod --as=farhan --as-group=loans-devs
```

*Test a member's access by impersonating the user together with the group.*

```plaintext
yes
no
```

Farhan can update deployments in development and cannot in production, which is the intended split. To answer an auditor, run `oc adm policy who-can update deployments -n loans-prod` and read the Users and Groups lists. With group based access that list is short.

---

## 5. Syncing Groups From LDAP or Active Directory

At a bank, HR and the service desk already maintain Active Directory groups. Copying them by hand into OpenShift would just create a second list that drifts. `oc adm groups sync` reads LDAP and creates or updates OpenShift groups to match.

![LDAP group sync flow in three rows of two steps. First row: the Active Directory group ocp-loans-devs, then oc adm groups sync running as an hourly CronJob, in yellow. Second row: the OpenShift Group with members named by sAMAccountName, in yellow, then a RoleBinding giving edit in loans-dev. Third row: Farhan logs in through the LDAP identity provider with the same username, and access is granted through the group, shown in black.](../images/openshift-group-management/1796024370400-615953159.png)

*Membership is managed in Active Directory. OpenShift only copies it and applies the bindings.*

```yaml
kind: LDAPSyncConfig
apiVersion: v1
url: ldaps://ad.bank.internal:636
bindDN: "CN=svc-ocp-sync,OU=Service Accounts,DC=bank,DC=internal"
bindPassword:
  file: /etc/secrets/bindPassword
ca: /etc/secrets/ca.crt
insecure: false
augmentedActiveDirectory:
  groupsQuery:
    baseDN: "OU=OpenShift,OU=Groups,DC=bank,DC=internal"
    scope: sub
    derefAliases: never
    pageSize: 0
  groupUIDAttribute: dn
  groupNameAttributes: [cn]
  usersQuery:
    baseDN: "OU=Staff,DC=bank,DC=internal"
    scope: sub
    derefAliases: never
    filter: (objectclass=person)
    pageSize: 0
  userNameAttributes: [sAMAccountName]
  groupMembershipAttributes: [memberOf]
```

*An augmented Active Directory sync config. Groups are found under one OU and named by their cn.*

- **url and ca:** use `ldaps` on port 636 with the directory's CA, so the bind password never crosses the network in clear text.
- **bindPassword.file:** reads the password from a file instead of writing it into the config.
- **groupsQuery and groupNameAttributes:** only groups under the OpenShift OU are synced, and each is named after its `cn`.
- **userNameAttributes:** must match the attribute your LDAP identity provider uses as the preferred username, here `sAMAccountName`. If they differ, members never match real logins.

One more detail matters in Active Directory. Plain `memberOf` only sees direct members. If the bank nests teams inside other groups, use `memberOf:1.2.840.113556.1.4.1941:` in `groupMembershipAttributes`, which asks Active Directory to expand nested membership. Test it with a dry run first, because large nested trees can make each sync noticeably slower.

```bash
oc adm groups sync --sync-config=ldap-sync.yaml
oc adm groups sync --sync-config=ldap-sync.yaml --confirm
oc adm prune groups --sync-config=ldap-sync.yaml --confirm
```

*First a dry run that prints the groups it would write, then the real sync, then removal of OpenShift groups whose LDAP group was deleted.*

```plaintext
group/ocp-loans-devs
group/ocp-cards-devs
group/ocp-platform-sre
```

*Output of the run with --confirm. Your group names will differ.*

Synced groups carry annotations such as `openshift.io/ldap.uid` and `openshift.io/ldap.url`, so the next sync knows which LDAP entry each one came from. Do not edit their members by hand; the next sync overwrites your change. Run the sync on a schedule, usually an hourly CronJob in its own project with a service account allowed only to manage groups.

---

## 6. Using a Group to Control Project Creation

By default every user who logs in through OAuth can create projects, because the `self-provisioners` ClusterRoleBinding grants the `self-provisioner` role to `system:authenticated:oauth`. Arjun found 23 abandoned test projects this way. The fix is to hand that right to one group.

```bash
oc patch clusterrolebinding.rbac self-provisioners -p '{"subjects": null}'
oc annotate clusterrolebinding.rbac self-provisioners 'rbac.authorization.kubernetes.io/autoupdate=false' --overwrite
oc adm policy add-cluster-role-to-group self-provisioner ocp-platform-sre
```

*Remove everyone from self-provisioners, stop the cluster from restoring the default, then let only the platform SRE group create projects.*

> 💡 **Why groups scale**
> 
> Arjun's audit question became one command. Every binding in loans-prod names a group, every group comes from Active Directory, and Active Directory already records who approved each membership. OpenShift no longer has its own private list of people to keep correct.

---

## 7. Arjun's Cleanup, Step by Step

1. **Map teams:** list the 9 teams and the access each needs in development and production.
2. **Create AD groups:** the service desk creates `ocp-` groups under one OU and adds members.
3. **Sync:** dry run, then `oc adm groups sync --confirm`, then schedule it hourly.
4. **Bind roles to groups:** about 70 group RoleBindings, kept as YAML in Git.
5. **Remove user bindings:** delete the old per user bindings project by project and test with `can-i`.
6. **Lock project creation:** restrict self-provisioner to the SRE group.

Six weeks later the cluster had about 70 role bindings instead of 640. A joiner got access within an hour of being added to an AD group, and the next audit question took Arjun two minutes with `who-can`.

---

## 8. Common Myths

**✅ Pros**

- Reality: groups cut role bindings to one per team per project and make audits quick.
- Reality: LDAP sync is one command plus a config file, run on a schedule.
- Reality: synced groups are overwritten on each sync, so changes belong in LDAP.
- Reality: system groups exist even though oc get groups never shows them.

**❌ Cons**

- Myth: groups are only worth it for very large companies.
- Myth: connecting OpenShift to Active Directory groups needs a paid add on.
- Myth: you can fix a synced group by editing it in OpenShift.
- Myth: if oc get groups is empty, no group based access exists.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Granting roles to each user | Hundreds of bindings nobody can audit | Bind roles to groups only |
| userNameAttributes not matching the IdP | Synced members never match real logins | Use the same attribute as the LDAP provider |
| Editing synced groups by hand | The next sync silently reverts the change | Change membership in LDAP |
| Syncing every group in the directory | Thousands of useless groups in the cluster | Limit groupsQuery to one OU |
| Leaving self-provisioner on system:authenticated:oauth | Anyone creates projects and quota disappears | Give it to one group |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why use groups instead of user bindings? | One binding per team, membership changes without RBAC changes, easy audits |
| How do you sync groups from Active Directory? | LDAPSyncConfig, oc adm groups sync with --confirm, schedule, prune |
| What are system groups? | system:authenticated, system:authenticated:oauth, system:serviceaccounts, added by the API server |
| How do you stop everyone creating projects? | Clear self-provisioners subjects, set autoupdate false, grant to a group |
| A synced user gets no access. Why? | Username attribute mismatch between sync config and identity provider |

#### A weak answer and a strong one

> Groups are a way to put users together so you can give them roles.

> I bind roles only to groups and keep membership in Active Directory. oc adm groups sync with an LDAPSyncConfig runs hourly, scoped to one OU, and prune removes deleted groups. The user name attribute must match the LDAP provider or members never match logins. At a bank I cut 640 user bindings to about 70 group bindings, and audit questions became one who-can command.

---

## 11. Try This Today

Use OpenShift Local on your laptop for free, logged in as kubeadmin.

- **Create:** `oc adm groups new lab-devs developer` and check with `oc get groups`.
- **Bind:** `oc new-project group-lab`, then `oc adm policy add-role-to-group edit lab-devs -n group-lab`.
- **Test:** log in as `developer` and confirm you can create a deployment in group-lab.
- **Remove:** `oc adm groups remove-users lab-devs developer` and see access disappear without touching the binding.

---

## 12. Key Takeaways

- A Group is a cluster scoped list of usernames that RBAC bindings can name as a subject.
- Bind roles to groups and change membership, not bindings, when people join, move or leave.
- oc adm groups sync keeps OpenShift groups in line with LDAP or Active Directory; prune removes deleted ones.
- Synced member names must match the usernames your identity provider creates.
- Restrict project creation by granting self-provisioner to one group.
- Next up is **OAuth configuration**, which covers the cluster OAuth resource itself: identity providers, token lifetimes and how logins are tuned.
