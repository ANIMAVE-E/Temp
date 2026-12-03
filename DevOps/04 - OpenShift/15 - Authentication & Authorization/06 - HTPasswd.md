# HTPasswd

*OpenShift › Authentication & Authorization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-htpasswd

Aanya was the only DevOps engineer at a 30 person healthtech startup in Hyderabad. The team had just moved its appointment booking app onto a fresh OpenShift 4.18 cluster with three control plane nodes and four workers. The installer printed one login, `kubeadmin`. To keep things moving, Aanya pasted that password into the team's chat group, and eight engineers started using it every day.

Three weeks later the `staging-payments` namespace vanished on a Tuesday evening, taking 6 GB of test data and two days of QA work with it. Aanya opened the audit logs and found the delete request. The user on it was `kube:admin`. So was every other request that week. Nobody could tell which of the eight people had run the command. The cluster needed real named users, quickly, without waiting for the company's Azure AD integration that IT kept promising "next quarter". The tool for that job is the HTPasswd identity provider.

![Map of this topic. A black header node, HTPasswd, points to a dashed box with six parts in two rows. Top row: what HTPasswd is, users and bcrypt hashes, in yellow. The htpasswd file, one line per user. Wiring it up, a Secret plus OAuth. Bottom row: managing users, add, change and remove, in yellow. Removing kubeadmin, Aanya's real fix. Interview questions, what they really ask, in grey.](../images/openshift-htpasswd/1796024322999-155036030.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the HTPasswd Identity Provider Is

> 💡 **In one line**
> 
> HTPasswd is an OpenShift identity provider that checks usernames and passwords against a flat file of bcrypt hashes stored in a Secret, which makes it the fastest way to give a small cluster real, named users.

OpenShift does not store passwords itself. Its built in OAuth server hands out tokens, but it asks an **identity provider** whether a username and password are valid. OpenShift supports several providers: LDAP, GitHub, GitLab, Google, OpenID Connect, Keystone, request header and HTPasswd. HTPasswd is the simplest of them because it needs nothing outside the cluster.

The name comes from the Apache web server. Apache used `.htpasswd` files to password protect folders, and OpenShift reuses the same format. You create the file on your laptop, put it in a Secret in the `openshift-config` namespace, and point the cluster OAuth configuration at that Secret.

> HTPasswd does not make your cluster less secure than LDAP. A shared kubeadmin password does.

---

## 2. Where HTPasswd Fits Among Identity Providers

HTPasswd is perfect for some clusters and a poor fit for others. This table helps you decide quickly.

|  | HTPasswd | LDAP | OpenID Connect |
|---|---|---|---|
| External system needed | None | An LDAP or Active Directory server | An IdP such as Microsoft Entra ID, Keycloak or Okta |
| Where passwords live | bcrypt hashes in a Secret | In the directory | In the IdP |
| Groups synced automatically | No, you create groups by hand | Yes, with oc adm groups sync | Yes, through a groups claim |
| Multi factor login | No | Depends on the directory | Yes, handled by the IdP |
| Leaver removed automatically | No, you edit the file | Yes, when disabled in the directory | Yes, when disabled in the IdP |
| Best for | Labs, small teams, break glass admins | Enterprises with existing AD | Most production clusters today |

Many production clusters keep HTPasswd even after moving to OIDC. They add one or two HTPasswd admin users as a **break glass** path. If the corporate IdP goes down, someone can still log in and fix the cluster. You can configure several identity providers at once, and the login page shows a button for each.

---

## 3. The htpasswd File Itself

Each line in the file is a username, a colon and a password hash. You create it with the `htpasswd` tool, which comes in the `httpd-tools` package on RHEL and Fedora, `apache2-utils` on Ubuntu and Debian, and is already installed on macOS.

```bash
htpasswd -c -B -b users.htpasswd aanya 'Str0ng!Pass1'
htpasswd -B -b users.htpasswd ravi 'An0ther!Pass2'
cat users.htpasswd
```

*`-c` creates a new file, `-B` uses bcrypt and `-b` takes the password from the command line. Use `-c` only for the very first user, or it wipes the file.*

Running these commands on a Mac produced the output below. Your hashes will be different every time, because bcrypt adds a random salt.

```plaintext
Adding password for user aanya
Adding password for user ravi
aanya:$2y$05$kCaNp54zkRvIRTyozLqg6.jrimkXJM5oDkKbdxrVXcfZEIp3BFH9m
ravi:$2y$05$WNuTcE6Utl6HeXZWiT6OBOMmsMp3mjAgNX3at7OU9xaxxofTGUfqG
```

- **$2y$:** marks a bcrypt hash. Red Hat's documentation uses bcrypt, and it is the only choice you should make.
- **05:** is the cost factor, the default for the htpasswd tool. Add `-C 10` for a slower, harder to crack hash.
- **The rest:** holds the salt and the hash. The real password is never stored.

The `-b` flag is handy in a lab, but it leaves the password in your shell history. In real use, drop `-b` and let the tool prompt for the password twice.

---

## 4. Wiring HTPasswd Into the Cluster

There are two steps. First the file goes into a Secret in the `openshift-config` namespace. The key inside the Secret must be called `htpasswd`, because that is the key the OAuth server reads.

```bash
oc create secret generic htpass-secret \
  --from-file=htpasswd=users.htpasswd \
  -n openshift-config
```

*You need cluster-admin rights for this, which at the start means logging in as kubeadmin one last time.*

```plaintext
secret/htpass-secret created
```

Second, you tell the cluster wide `OAuth` resource, always named `cluster`, to use that Secret.

```yaml
apiVersion: config.openshift.io/v1
kind: OAuth
metadata:
  name: cluster
spec:
  identityProviders:
    - name: htpasswd_provider
      mappingMethod: claim
      type: HTPasswd
      htpasswd:
        fileData:
          name: htpass-secret
```

*oauth.yaml. Save it and run `oc apply -f oauth.yaml`. If other identity providers already exist, add this entry to the list with `oc edit oauth cluster` instead of replacing them.*

- **name:** the provider name. It appears on the login page and becomes the prefix of every Identity, such as `htpasswd_provider:aanya`. Pick it once and never rename it.
- **mappingMethod: claim:** the default. A new login creates a User with the same name. If that name already belongs to a user from another provider, the login fails instead of silently merging accounts.
- **type: HTPasswd:** tells OpenShift which kind of provider this is.
- **fileData.name:** the Secret name in openshift-config.

The authentication operator notices the change and replaces the `oauth-openshift` pods. On a three node control plane this takes about two minutes. You can watch it happen.

```bash
oc get clusteroperator authentication
oc get pods -n openshift-authentication
```

```plaintext
NAME             VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
authentication   4.18.9    True        True          False      38s     OAuthServerDeploymentProgressing: deployment/oauth-openshift.openshift-authentication: 2/3 pods have been updated to the latest generation
NAME                               READY   STATUS        RESTARTS   AGE
oauth-openshift-6c9d7b8f5d-4hxkq   1/1     Running       0          41s
oauth-openshift-6c9d7b8f5d-p8wzn   1/1     Running       0          17s
oauth-openshift-7f4b9c6d88-lm2rt   1/1     Terminating   0          21d
```

That is an OpenShift 4.18 cluster mid rollout; your names and version will differ. When PROGRESSING turns back to False, log in as the new user.

```bash
oc login -u aanya https://api.prod.example.in:6443
oc whoami
```

```plaintext
Authentication required for https://api.prod.example.in:6443 (openshift)
Username: aanya
Password:
Login successful.

You don't have any projects. You can try to create a new project, by running

    oc new-project <projectname>

aanya
```

![Login flow from top to bottom. oc login -u aanya sends a username and password. The oauth-openshift pods in the openshift-authentication namespace receive it, highlighted in yellow. They read the Secret htpass-secret, stored in openshift-config. A bcrypt check confirms the password matches the hash, highlighted in yellow. On first login a User and an Identity are created. Finally an access token is issued, shown in black, and oc whoami shows aanya.](../images/openshift-htpasswd/1796024324044-167565295.png)

*The OAuth server checks the password against the Secret and gives back a token. The password is never sent to the API server again.*

---

## 5. Users, Identities and Giving Them Rights

A successful first login creates two objects. The **User** is the person OpenShift grants rights to. The **Identity** links that User to the provider that vouched for them.

```bash
oc get users
oc get identities
```

```plaintext
NAME    UID                                    FULL NAME   IDENTITIES
aanya   3f6a1c2e-8b7d-4e19-9a52-0c1d7e4b6f21               htpasswd_provider:aanya
ravi    b82e0d47-15c9-4f3a-8e6b-7a9d2c40e5f8               htpasswd_provider:ravi

NAME                      IDP NAME            IDP USER NAME   USER NAME   USER UID
htpasswd_provider:aanya   htpasswd_provider   aanya           aanya       3f6a1c2e-8b7d-4e19-9a52-0c1d7e4b6f21
htpasswd_provider:ravi    htpasswd_provider   ravi            ravi        b82e0d47-15c9-4f3a-8e6b-7a9d2c40e5f8
```

Logging in proves who someone is. It grants almost nothing else. A new user can create their own projects, because of the default self provisioner role, but cannot see anyone else's work. You hand out rights with RBAC.

```bash
oc adm policy add-cluster-role-to-user cluster-admin aanya
oc adm groups new platform aanya ravi
oc adm policy add-role-to-group edit platform -n booking-app
```

*Give Aanya cluster-admin, create a `platform` group by hand, and let that group edit one project.*

```plaintext
clusterrole.rbac.authorization.k8s.io/cluster-admin added: "aanya"
group.user.openshift.io/platform created
clusterrole.rbac.authorization.k8s.io/edit added: "platform"
```

> **Note**
> 
> HTPasswd has no idea about groups. Every group is something you create and maintain with oc adm groups. Fine for 8 people, painful for 300.

---

## 6. Adding, Changing and Removing Users

The cluster only knows what is in the Secret, so every change follows the same loop: pull the file out, edit it locally, push it back. The operator then rolls the OAuth pods again.

![User update loop in two rows. Top row, left to right: extract the secret to users.htpasswd. Edit locally with htpasswd -B to add or change, or -D to delete, highlighted in yellow. Push back with oc set data secret. Bottom row: the operator notices and rolls the oauth-openshift pods, highlighted in yellow. The new password works in about two minutes, shown in black.](../images/openshift-htpasswd/1796024324781-148786207.png)

*Never edit the Secret by hand in the console. Always round trip the whole file.*

Aanya wrapped the loop in a small script so nobody would forget a step. It uses a temporary file, prompts for the password instead of taking it on the command line, and deletes the file on exit.

```bash
#!/usr/bin/env bash
set -euo pipefail

NEW_USER="$1"
WORKFILE="$(mktemp)"
trap 'rm -f "$WORKFILE"' EXIT

oc get secret htpass-secret -n openshift-config \
  -o jsonpath='{.data.htpasswd}' | base64 --decode > "$WORKFILE"

htpasswd -B "$WORKFILE" "$NEW_USER"

oc set data secret/htpass-secret -n openshift-config \
  --from-file=htpasswd="$WORKFILE"

echo "Updated htpass-secret with user $NEW_USER"
```

*add-user.sh. Run it as `./add-user.sh meera`. The same script changes a password if the user already exists.*

Removing someone needs three commands, not one. Deleting the line from the file stops new logins, but the User and Identity objects stay behind, and any token the person already holds keeps working until it expires.

```bash
htpasswd -D users.htpasswd ravi
oc set data secret/htpass-secret -n openshift-config --from-file=htpasswd=users.htpasswd
oc delete user ravi
oc delete identity htpasswd_provider:ravi
```

*Tokens issued earlier can live until they expire, 24 hours by default. For an urgent exit, list them with `oc get oauthaccesstokens` and delete the ones for that user.*

```plaintext
Deleting password for user ravi
secret/htpass-secret data updated
user.user.openshift.io "ravi" deleted
identity.user.openshift.io "htpasswd_provider:ravi" deleted
```

---

## 7. Aanya's Fix, Step by Step

Here is how Aanya replaced the shared kubeadmin password in one evening, without locking anyone out.

1. **Create the file:** one bcrypt line per engineer, each person typing their own password at the prompt during a short call.
2. **Create the Secret:** `oc create secret generic htpass-secret --from-file=htpasswd=users.htpasswd -n openshift-config`.
3. **Apply the OAuth config:** `oc apply -f oauth.yaml`, then wait for the authentication operator to finish progressing.
4. **Grant rights:** cluster-admin for Aanya and one backup engineer, a `developers` group with `edit` on the app projects, `view` for QA.
5. **Test:** both admins log in from a fresh terminal and run `oc auth can-i '*' '*' --all-namespaces`, which prints *yes*.
6. **Remove kubeadmin:** `oc delete secrets kubeadmin -n kube-system`. The installer's kubeconfig file goes into the company password vault as the last resort.

The next week a developer deleted the wrong deployment in staging. This time the audit log said `rahul`, the deployment was back in four minutes, and nobody spent an evening guessing.

> 💡 **Why the order matters**
> 
> Removing kubeadmin before a second user has cluster-admin and has tested it is the classic way to lock yourself out of the web console. Always prove the new admin works from a fresh login first, then delete the kubeadmin secret.

---

## 8. Common Myths

**✅ Pros**

- Reality: with bcrypt hashes and strong passwords, HTPasswd is a sound choice for small teams and break glass admins.
- Reality: you can run HTPasswd alongside LDAP or OIDC, and the login page shows each provider.
- Reality: removing a line from the file only blocks new logins; delete the User and Identity too.
- Reality: the Secret is the single source of truth, so the file on your laptop can be thrown away.

**❌ Cons**

- Myth: HTPasswd is a toy and has no place on a real cluster.
- Myth: once you add HTPasswd you can never add another identity provider.
- Myth: deleting the htpasswd line removes all of a user's access instantly.
- Myth: you must keep the original users.htpasswd file safe forever.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using -c when adding a second user | The file is recreated and every other user is gone | Use -c only once, for the first user |
| Naming the Secret key something other than htpasswd | The authentication operator reports Degraded and nobody can log in | Always use --from-file=htpasswd=yourfile |
| Putting the Secret in the wrong namespace | OAuth cannot find it | Create it in openshift-config |
| Deleting kubeadmin before testing a new admin | Console lockout, only the installer kubeconfig is left | Grant and test cluster-admin first |
| Renaming the identity provider later | Existing Identities no longer match and logins fail | Choose the provider name once |
| Using -b on a shared machine | Passwords sit in shell history | Let htpasswd prompt for the password |

---

## 10. Interview Questions on This Topic

HTPasswd questions are common in OpenShift admin interviews and in the Red Hat EX280 exam style tasks.

| Question | What a strong answer includes |
|---|---|
| How do you add an HTPasswd provider? | htpasswd -c -B, Secret with key htpasswd in openshift-config, OAuth cluster resource, operator rollout |
| How do you add a user later? | Extract the Secret, htpasswd -B, push back with oc set data or oc replace |
| How do you fully remove a user? | Remove the line, update the Secret, delete the User and the Identity |
| What is mappingMethod claim? | Creates a User per identity and refuses to map to a user already claimed by another provider |
| When would you not use HTPasswd? | Large teams, MFA needs, automatic leaver removal, group sync |

#### A weak answer and a strong one

> You create users with htpasswd and then they can log in to OpenShift.

> I generate a bcrypt file with htpasswd -c -B, store it in a Secret under the key htpasswd in openshift-config, and add an HTPasswd entry to the OAuth cluster resource. The authentication operator rolls the oauth-openshift pods. To offboard someone I remove the line, update the Secret, and delete the User and Identity. I keep HTPasswd as a break glass provider next to OIDC, and I removed the kubeadmin secret only after testing a second cluster-admin.

The strong answer names the exact namespace and key, covers the full user lifecycle and shows judgement about when HTPasswd belongs in production.

---

## 11. Try This Today

You can practise all of this for free in about 30 minutes.

- **Get a cluster:** use the free Developer Sandbox for Red Hat OpenShift to explore logins, or install OpenShift Local (formerly CodeReady Containers) on a laptop with at least 16 GB of RAM, where you have cluster-admin.
- **Build the file:** create users.htpasswd with two users using `htpasswd -c -B` and then `htpasswd -B`.
- **Wire it up:** create the Secret in openshift-config and apply the OAuth YAML from section 4. Watch `oc get co authentication`.
- **Prove it:** log in as each user, run `oc get users` and `oc get identities`, then remove one user completely with the three step method.

---

## 12. Key Takeaways

- HTPasswd checks logins against a file of bcrypt hashes kept in a Secret, with no external system needed.
- The Secret lives in openshift-config and its key must be htpasswd; the OAuth resource named cluster points to it.
- Every change is a round trip: extract, edit with htpasswd, push back, and wait for the OAuth pods to roll.
- Removing a user means removing the line and deleting both the User and the Identity.
- Grant and test a real cluster-admin before deleting the kubeadmin secret.
- Next up is **RBAC**, which explains how OpenShift decides what each of these named users is allowed to do once they are logged in.
