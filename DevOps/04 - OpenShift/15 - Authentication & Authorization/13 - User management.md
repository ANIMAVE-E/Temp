# User management

*OpenShift › Authentication & Authorization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-user-management

Ruhi was the only SRE at an edtech company in Hyderabad that ran its exam portal on OpenShift. About 45 engineers logged in to the cluster with usernames from an HTPasswd file, and roughly 2 lakh students wrote mock tests on the portal every weekend. In March a contractor called Amit finished a project and left. Ruhi deleted Amit's line from the HTPasswd file, saw that the login failed, and closed the ticket.

In August the company hired a new developer, also called Amit, and gave them the username `amit`. On day one the new Amit ran `oc get projects` and saw 14 projects, including `exam-portal-prod` with admin rights. Nobody had granted any of that. The old User object, its Identity and every role binding for `amit` were still sitting in the cluster, and OpenShift had simply mapped the new login onto them. The new Amit reported it within the hour, and Ruhi spent the evening learning how OpenShift really manages users.

![Map of this topic. A black header node reading User management points to six parts. Users and identities, the objects behind a login. First login, how mapping works. Seeing who exists, oc get users and identities. Adding users, HTPasswd, roles and kubeadmin. Removing users, Ruhi's offboarding fix. Interview questions, what they really ask.](../images/openshift-user-management/1796024200769-444602079.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What User Management Means in OpenShift

> 💡 **In one line**
> 
> User management in OpenShift is the work of controlling the cluster scoped User and Identity objects that the built in OAuth server creates when people log in, granting them roles, and cleaning them up completely when they leave.

OpenShift does not store passwords for normal users. Passwords live in an **identity provider** such as HTPasswd, LDAP, GitHub or an OpenID Connect server. When someone logs in successfully, OpenShift records who they are with its own objects and hands out a token. Permissions then come from role bindings that point at the *username*.

That last point is the trap Ruhi fell into. Removing someone from the identity provider stops new logins, but it does not touch the User object or the role bindings. User management means handling all three.

---

## 2. The Objects Behind a User

| Object | API group | What it stores | Example name |
|---|---|---|---|
| User | user.openshift.io/v1 | A person in the cluster, with a list of identities | ruhi |
| Identity | user.openshift.io/v1 | One account in one identity provider | htpasswd_provider:ruhi |
| UserIdentityMapping | user.openshift.io/v1 | The link between an Identity and a User | htpasswd_provider:ruhi |
| OAuthAccessToken | oauth.openshift.io/v1 | A token issued after login, with an expiry | sha256~ followed by a hash |
| Group | user.openshift.io/v1 | A named set of users for granting roles together | exam-devs |

All of these are cluster scoped, so they do not belong to a project. An Identity name is always `<provider name>:<user id in that provider>`, where the provider name is the one you set in the OAuth cluster configuration. Groups get their own topic next.

---

## 3. What Happens at First Login

Users are normally created automatically. The first time someone logs in, the OAuth server creates the Identity, decides which User it belongs to, and issues a token.

![Login flow in three rows of two steps. First row: oc login or the web console sends a username and password, then the OAuth server in the openshift-authentication project receives it. Second row: the identity provider checks the password, then the Identity object, for example htpasswd_provider:ruhi, is found or created, highlighted in yellow. Third row: the User object is made or found according to mappingMethod, highlighted in yellow, and finally an OAuth access token is issued, a sha256 prefixed token valid for 24 hours by default, shown in black.](../images/openshift-user-management/1796024201783-205705491.png)

*The identity provider proves who you are. OpenShift's own objects decide which User you become.*

Which User an Identity maps to depends on `mappingMethod`, set per identity provider in the `OAuth` resource named `cluster`.

| mappingMethod | What it does | When to use it |
|---|---|---|
| claim (default) | Creates a User with the preferred username; fails if that name is already linked to another identity | Most clusters with one identity provider |
| lookup | Never creates anything; the admin must create the User, Identity and mapping first | Strict environments where every account is pre approved |
| generate | Creates the User, and picks a new name such as amit2 if the name is taken | Rarely; names become confusing |
| add | Adds the new Identity to an existing User with the same name | Letting one person log in through two providers |

With `claim`, the old Identity `htpasswd_provider:amit` already existed and already pointed at User `amit`. So when the new Amit logged in with the same provider and the same username, the OAuth server found that Identity and treated the login as the old person returning.

---

## 4. Seeing Who Exists

Start every audit with three read only commands. The outputs below are from an OpenShift 4.18 cluster logged in as a cluster admin; your UIDs will differ.

```bash
oc whoami
oc get users
oc get identities
```

*Who am I, which users exist, and which identity each one came from.*

```plaintext
ruhi
NAME    UID                                    FULL NAME   IDENTITIES
amit    3c1f6a52-8e0b-4d7e-9f61-2b7d4f0c9a11               htpasswd_provider:amit
neha    9a77d0e4-51c2-4b0f-8a3e-6c2e1d5b7f20               htpasswd_provider:neha
ruhi    5f2c8b19-0d4e-4a6b-b1c7-8e3f2a9d6c04               htpasswd_provider:ruhi
NAME                     IDP NAME            IDP USER NAME   USER NAME   USER UID
htpasswd_provider:amit   htpasswd_provider   amit            amit        3c1f6a52-8e0b-4d7e-9f61-2b7d4f0c9a11
htpasswd_provider:neha   htpasswd_provider   neha            neha        9a77d0e4-51c2-4b0f-8a3e-6c2e1d5b7f20
htpasswd_provider:ruhi   htpasswd_provider   ruhi            ruhi        5f2c8b19-0d4e-4a6b-b1c7-8e3f2a9d6c04
```

Here `amit` still has a User and an Identity months after leaving. To see what such a user can still do, ask the cluster directly.

```bash
oc adm policy who-can delete deployments -n exam-portal-prod
```

*`who-can` lists every user and group that holds a permission in a project.*

```plaintext
resourceaccessreviewresponse.authorization.openshift.io/<unknown>

Namespace: exam-portal-prod
Verb:      delete
Resource:  deployments.apps

Users:  amit
        ruhi
        system:admin
        system:serviceaccount:openshift-gitops:openshift-gitops-argocd-application-controller

Groups: system:cluster-admins
        system:masters
```

*Output shortened. A user who left months ago can still delete production deployments.*

> **Note**
> 
> To see everything one user can do, run `oc auth can-i --list --as=amit -n exam-portal-prod`. Impersonation with `--as` needs the `impersonate` permission, which cluster admins have.

---

## 5. Adding Users and Granting Access

#### With HTPasswd

You add a user by updating the identity provider, not by creating a User object. For HTPasswd that means editing the file stored in a Secret in `openshift-config`. Always extract the current file first so you do not wipe the other 44 users.

```bash
oc extract secret/htpass-secret -n openshift-config --to=. --confirm
htpasswd -B -b htpasswd kavya 'Change.Me.0n.First.Login'
oc set data secret/htpass-secret -n openshift-config --from-file=htpasswd=htpasswd
oc adm policy add-role-to-user edit kavya -n exam-portal-dev
```

*Extract the file, add a bcrypt hashed entry, write it back, then grant a role to the username.*

```plaintext
htpasswd
Adding password for user kavya
secret/htpass-secret data updated
clusterrole.rbac.authorization.k8s.io/edit added: "kavya"
```

The authentication operator notices the changed Secret and rolls out new OAuth server pods, which takes a minute or two. You can grant roles to `kavya` before the first login, because role bindings only store the name. The User object appears when Kavya logs in.

#### Pre creating users for lookup

```bash
oc create user kavya --full-name="Kavya Iyer"
oc create identity corp_oidc:7f3a9c21
oc create useridentitymapping corp_oidc:7f3a9c21 kavya
```

*With mappingMethod lookup, an admin creates the User, the Identity and the link before the person can log in.*

#### The kubeadmin user

A fresh cluster has a temporary `kubeadmin` user. Once a real user from your identity provider has the `cluster-admin` role and you have tested that login, remove it with `oc delete secrets kubeadmin -n kube-system`. This cannot be undone without reinstalling, so test the replacement admin first.

---

## 6. Removing a User Properly

Ruhi wrote down the full offboarding order and turned it into a script.

![Offboarding flow in two rows. Top row from left to right: remove the person from the identity provider so no new logins work. Remove role bindings in every project, highlighted in yellow. Delete the User and its Identity, highlighted in yellow. Bottom row: old tokens are rejected because the user no longer exists, and finally verify that oc get user returns NotFound, shown in black.](../images/openshift-user-management/1796024202715-651576863.png)

*Removing someone from the identity provider is only the first of five steps.*

1. **Identity provider:** `htpasswd -D htpasswd amit`, then write the Secret back. For LDAP or SSO, disable the account there.
2. **Role bindings:** find every project where `amit` appears as a subject and remove it with `oc adm policy remove-user`.
3. **Cluster role bindings:** list them and remove any by hand after checking each one.
4. **Objects:** delete the Identity and the User.
5. **Verify:** confirm the user is gone and no binding mentions the name.

```bash
#!/usr/bin/env bash
set -euo pipefail

USER_NAME="${1:?usage: offboard.sh <username>}"
IDP="htpasswd_provider"

oc get rolebindings -A -o json \
  | jq -r --arg u "$USER_NAME" '.items[] | select(any(.subjects[]?; .kind == "User" and .name == $u)) | .metadata.namespace' \
  | sort -u \
  | while read -r ns; do
      oc adm policy remove-user "$USER_NAME" -n "$ns"
    done

oc get clusterrolebindings -o json \
  | jq -r --arg u "$USER_NAME" '.items[] | select(any(.subjects[]?; .kind == "User" and .name == $u)) | .metadata.name'

oc delete identity "$IDP:$USER_NAME" --ignore-not-found
oc delete user "$USER_NAME" --ignore-not-found
```

*Ruhi's offboarding script. It cleans project bindings automatically and only prints cluster bindings, so a human reviews those.*

```bash
oc get user amit
oc get rolebindings -A -o wide | grep -cw amit
```

*The checks Ruhi now runs after every exit.*

```plaintext
Error from server (NotFound): users.user.openshift.io "amit" not found
0
```

> 💡 **Why the order matters**
> 
> Delete the User first and leave the bindings, and the next person who gets the same username inherits them, exactly as happened at Ruhi's company. Clean the bindings first, then delete the objects. Deleting the User also makes its existing OAuth tokens fail, because each token points to a User that no longer exists.

Ruhi ran the script for the old `amit`, then for five other ex staff found in `oc get users`. The new Amit logged in again and saw only the two development projects that had actually been granted. Ruhi also added `oc get users` to the quarterly access audit.

---

## 7. Common Myths

**✅ Pros**

- Reality: removing someone from the identity provider only blocks new logins; the User, Identity and bindings stay.
- Reality: role bindings store a username, so a reused name inherits old access.
- Reality: users are created by the OAuth server at first login; you manage the provider, not passwords in OpenShift.
- Reality: kubeadmin is meant to be temporary and removed once a real admin works.

**❌ Cons**

- Myth: deleting a line from HTPasswd fully removes the user.
- Myth: a new person with an old username starts with no access.
- Myth: you create users and passwords with oc create user.
- Myth: kubeadmin is the normal admin account for daily work.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Only removing the IdP entry | Bindings and objects linger for a future user with that name | Follow the full five step offboarding |
| Overwriting the HTPasswd Secret with a new file | Every other user is locked out at once | Extract the current file, edit it, write it back |
| Deleting the User but not the Identity | The next login fails with an identity mapping error | Delete both, Identity first |
| Deleting kubeadmin before testing a new admin | Nobody can administer the cluster | Grant cluster-admin to a real user and log in first |
| Reusing usernames of people who left | New staff may inherit forgotten access | Audit bindings before reusing a name |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the difference between a User and an Identity? | Identity is one IdP account; User is the cluster person; a mapping links them |
| When is a User object created? | At first login by the OAuth server, depending on mappingMethod |
| What does mappingMethod lookup change? | Nothing is auto created; admins pre create user, identity and mapping |
| How do you fully remove a user? | IdP, role bindings, cluster role bindings, Identity, User, then verify |
| What do you do with kubeadmin? | Give a real user cluster-admin, test it, then delete the kubeadmin secret |

#### A weak answer and a strong one

> To remove a user I delete them from the HTPasswd file and the login stops working.

> Removing the IdP entry only blocks new logins. OpenShift keeps the User, the Identity and every role binding, and bindings are by username, so a reused name inherits them. I remove the person from the IdP, strip their role bindings in every project, review cluster role bindings, delete the Identity and User, and confirm with oc get user. I once found an ex contractor's admin binding this way when a new hire got the same username.

---

## 10. Try This Today

Use OpenShift Local on your laptop, which is free and gives you cluster admin. The Developer Sandbox will not let you manage users.

- **Look:** log in as kubeadmin and run `oc get users` and `oc get identities`.
- **Add:** add a test user to the HTPasswd provider OpenShift Local sets up, log in once as that user, then check that a User and an Identity appeared.
- **Grant:** `oc adm policy add-role-to-user view testuser -n default` and check with `oc auth can-i --list --as=testuser -n default`.
- **Remove properly:** run the five offboarding steps and confirm `oc get user testuser` returns NotFound.

---

## 11. Key Takeaways

- OpenShift users are cluster scoped User objects linked to Identity objects from an identity provider.
- Users are created at first login, and mappingMethod decides how an Identity maps to a User.
- Role bindings point at usernames, so leftovers are inherited by anyone who later gets the same name.
- Full offboarding means IdP, role bindings, cluster role bindings, Identity and User, then a check.
- Replace kubeadmin with a tested real admin, then delete the kubeadmin secret.
- Next up is **Group management**, which shows how to grant access to teams instead of one user at a time, and how to sync groups from LDAP.
