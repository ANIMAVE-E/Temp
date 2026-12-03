# LDAP

*OpenShift › Authentication & Authorization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-ldap

Agastya was the only platform engineer at a logistics company in Gurugram that ran its shipment tracking and warehouse apps on an OpenShift 4.16 cluster. About 230 developers and testers logged in to that cluster, and every one of them was a line in an HTPasswd file that Agastya edited by hand. A new joiner raised a ticket and waited two days for a login. Nobody raised a ticket when someone left.

Then the yearly security audit compared the HTPasswd file with the HR exit list. Seventeen people who had left the company could still log in, and one of them had left 41 days earlier. The company already had Active Directory with 1,800 staff accounts for laptops and email, and HR disabled an account on a person's last day without fail. The auditor's note was short: use the directory you already trust. That meant connecting OpenShift to Active Directory over LDAP, and that is what this lesson covers.

![Map of this topic. A black header node reads LDAP in OpenShift and points to a dashed box with six parts. Search then bind, how logins are checked. Group sync, AD groups in OpenShift. The LDAP URL, its base DN and attribute. Testing first, with ldapsearch and oc login. The provider, its secret, CA and OAuth YAML. And Agastya's leaver fix, access gone the same day.](../images/openshift-ldap/1796024451722-858697460.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What LDAP Means in OpenShift

> 💡 **In one line**
> 
> The LDAP identity provider lets the OpenShift OAuth server check a username and password against a directory such as Active Directory, Red Hat Identity Management or OpenLDAP, so people log in with the same password they already use at work.

**LDAP**, the Lightweight Directory Access Protocol, is the standard way to read a company directory. The directory stores entries in a tree. Each entry has a unique address called a **distinguished name** or DN, such as `CN=Agastya Rao,OU=Staff,DC=corp,DC=example,DC=in`, and attributes such as `mail`, `cn` and, in Active Directory, `sAMAccountName`.

In OpenShift you add LDAP as one entry under `spec.identityProviders` in the cluster `OAuth` resource. The OAuth server then talks to the directory during every password login. OpenShift never copies passwords. It only asks the directory whether the password is right.

---

## 2. How an LDAP Login Works: Search, Then Bind

An LDAP login is two separate conversations with the directory. First OpenShift finds the person, then it proves the password.

![LDAP login flow in two rows. First row: a user logs in with a name and password, the OAuth server with its LDAP provider receives it, highlighted in yellow, and does a service bind using bindDN and bindPassword. Second row: it searches the base DN where exactly one entry must match, then does a user bind with the found DN and the typed password, highlighted in yellow, and finally the login is done and a token is issued, shown in black.](../images/openshift-ldap/1796024452419-814770089.png)

*Two binds happen on every login: one as the service account to search, one as the person to check the password.*

1. **Bind for search:** if `bindDN` is set, the OAuth server logs in to the directory as that service account. If it is empty, it tries an anonymous search, which Active Directory refuses by default.
2. **Search:** it builds a filter from the URL, for example `(&(objectClass=person)(sAMAccountName=agastya.rao))`, and searches under the base DN.
3. **Exactly one match:** zero entries means the user does not exist. More than one entry means the login fails, because OpenShift cannot guess which person you are.
4. **Bind as the user:** it binds again with the DN it found and the password the user typed. Success here is the real password check.
5. **Map the user:** it reads the `id`, `preferredUsername`, `name` and `email` attributes and creates or updates the OpenShift User and Identity.

A disabled or locked Active Directory account fails at step 4. That one fact is what fixes Agastya's leaver problem.

---

## 3. The LDAP URL, Piece by Piece

The `url` field follows RFC 2255 and carries four things in one string: `ldap://host:port/basedn?attribute?scope?filter`.

| Part | Agastya's value | What it does | Default if left out |
|---|---|---|---|
| Scheme and host | ldaps://ad.corp.example.in:636 | ldaps is TLS from the first byte; ldap on 389 uses StartTLS unless insecure is true | Port 389 for ldap, 636 for ldaps |
| Base DN | OU=Staff,DC=corp,DC=example,DC=in | Where in the tree the search starts | The root of the directory |
| Attribute | sAMAccountName | Which attribute must equal the typed username | uid |
| Scope | sub | sub searches the whole subtree, one only direct children | sub |
| Filter | (objectClass=person) | Extra condition added to every search | (objectClass=*) |

The attribute is the part people get wrong most often. Active Directory users log in with `sAMAccountName` like `agastya.rao`, while OpenLDAP and Red Hat Identity Management usually use `uid`. If you leave the default `uid` on Active Directory, every search returns nothing and every login fails.

---

## 4. Configuring the LDAP Identity Provider

You need three things: the service account password in a secret, the directory's CA certificate in a config map, and the identity provider entry. The secret and config map must both live in the `openshift-config` namespace, and the secret key must be named `bindPassword`.

```bash
oc create secret generic ldap-bind-secret \
  --from-literal=bindPassword='use-the-real-service-password' \
  -n openshift-config

oc create configmap ad-ca-bundle \
  --from-file=ca.crt=./ad-root-ca.crt \
  -n openshift-config
```

*Store the bind password and the Active Directory root CA where the OAuth server can find them.*

Now the OAuth resource. Agastya kept a tiny HTPasswd provider called *break-glass* with two admin accounts, so the cluster stays reachable if Active Directory is ever down.

```yaml
apiVersion: config.openshift.io/v1
kind: OAuth
metadata:
  name: cluster
spec:
  identityProviders:
    - name: corp-ad
      mappingMethod: claim
      type: LDAP
      ldap:
        url: "ldaps://ad.corp.example.in:636/OU=Staff,DC=corp,DC=example,DC=in?sAMAccountName?sub?(objectClass=person)"
        bindDN: "CN=svc-openshift,OU=Service Accounts,DC=corp,DC=example,DC=in"
        bindPassword:
          name: ldap-bind-secret
        ca:
          name: ad-ca-bundle
        insecure: false
        attributes:
          id:
            - dn
          preferredUsername:
            - sAMAccountName
          name:
            - cn
          email:
            - mail
    - name: break-glass
      mappingMethod: claim
      type: HTPasswd
      htpasswd:
        fileData:
          name: htpass-secret
```

*oauth-cluster.yaml: Active Directory for everyone, HTPasswd only for emergencies.*

- **attributes.id:** the value that uniquely identifies the person. The DN is the usual choice.
- **attributes.preferredUsername:** becomes the OpenShift username. Here `sAMAccountName`, so the user is `agastya.rao`.
- **attributes.name and email:** fill the display name and email on the User object.
- **insecure: false:** always use TLS. Setting it to true is only allowed with `ldap://` and sends passwords in clear text.
- **mappingMethod: claim:** creates the user on first login and fails if another provider already claimed that username.

```bash
oc apply -f oauth-cluster.yaml
oc get clusteroperator authentication
oc get pods -n openshift-authentication
```

*Apply, then watch the authentication operator roll out new OAuth server pods.*

On an OpenShift 4.16 cluster the rollout takes two or three minutes. While it runs the output looks like this; your names will differ.

```plaintext
oauth.config.openshift.io/cluster configured
NAME             VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
authentication   4.16.21   True        True          False      9s      OAuthServerDeploymentProgressing: deployment/oauth-openshift.openshift-authentication: 1/3 pods have been updated to the latest generation
NAME                               READY   STATUS              RESTARTS   AGE
oauth-openshift-7b8d6f9c4f-2xkqp   1/1     Running             0          41s
oauth-openshift-5f6c9d7b8b-h7tqz   1/1     Running             0          6d2h
oauth-openshift-5f6c9d7b8b-p4nvw   1/1     Running             0          6d2h
```

---

## 5. Testing Before You Switch Everyone Over

Before touching the cluster, Agastya tested the exact search from a Linux jump host with `ldapsearch`, from the openldap-clients package on RHEL or ldap-utils on Ubuntu. If this fails, OpenShift will fail the same way.

```bash
LDAPTLS_CACERT=./ad-root-ca.crt ldapsearch -x -H ldaps://ad.corp.example.in:636 \
  -D "CN=svc-openshift,OU=Service Accounts,DC=corp,DC=example,DC=in" -W \
  -b "OU=Staff,DC=corp,DC=example,DC=in" \
  "(&(objectClass=person)(sAMAccountName=agastya.rao))" cn mail sAMAccountName
```

*-x uses a simple bind, -W prompts for the service account password, and the filter is the same one OpenShift will build.*

```plaintext
Enter LDAP Password:
# extended LDIF
#
# LDAPv3
# base <OU=Staff,DC=corp,DC=example,DC=in> with scope subtree
# filter: (&(objectClass=person)(sAMAccountName=agastya.rao))
# requesting: cn mail sAMAccountName
#

# Agastya Rao, Staff, corp.example.in
dn: CN=Agastya Rao,OU=Staff,DC=corp,DC=example,DC=in
cn: Agastya Rao
mail: agastya.rao@example.in
sAMAccountName: agastya.rao

# search result
search: 2
result: 0 Success

# numResponses: 2
# numEntries: 1
```

`numEntries: 1` is exactly what you want. Then log in for real and look at what OpenShift created.

```bash
oc login https://api.prod.example.in:6443 -u agastya.rao
oc get identity
oc get user agastya.rao
```

```plaintext
Login successful.

You don't have any projects. You can try to create a new project, by running

    oc new-project <projectname>

NAME                                                                       IDP NAME   IDP USER NAME                                                      USER NAME     USER UID
corp-ad:Q049QWdhc3R5YSBSYW8sT1U9U3RhZmYsREM9Y29ycCxEQz1leGFtcGxlLERDPWlu   corp-ad    Q049QWdhc3R5YSBSYW8sT1U9U3RhZmYsREM9Y29ycCxEQz1leGFtcGxlLERDPWlu   agastya.rao   7d1f0c2a-5b3e-4a8e-9f61-2c4d8e0b7a93
NAME          UID                                    FULL NAME     IDENTITIES
agastya.rao   7d1f0c2a-5b3e-4a8e-9f61-2c4d8e0b7a93   Agastya Rao   corp-ad:Q049QWdhc3R5YSBSYW8sT1U9U3RhZmYsREM9Y29ycCxEQz1leGFtcGxlLERDPWlu
```

The identity name is the provider name plus an encoded form of the DN, because a raw DN has commas and equals signs that are not allowed in resource names. If a login fails, the reason is in the OAuth server logs: `oc logs deployment/oauth-openshift -n openshift-authentication`. An Active Directory error like `LDAP Result Code 49 "Invalid Credentials"` with `data 52e` means a wrong password, `data 533` a disabled account and `data 775` a locked one.

---

## 6. Syncing LDAP Groups Into OpenShift

The identity provider only handles logins. It does not bring Active Directory groups with it. For that, OpenShift has `oc adm groups sync`, which reads groups from the directory and creates matching OpenShift groups you can use in RoleBindings.

```yaml
kind: LDAPSyncConfig
apiVersion: v1
url: ldaps://ad.corp.example.in:636
bindDN: CN=svc-openshift,OU=Service Accounts,DC=corp,DC=example,DC=in
bindPassword:
  file: /etc/ldap-secret/bindPassword
ca: /etc/ldap-ca/ca.crt
rfc2307:
  groupsQuery:
    baseDN: OU=OpenShift,OU=Groups,DC=corp,DC=example,DC=in
    scope: sub
    derefAliases: never
    filter: (objectClass=group)
    pageSize: 1000
  groupUIDAttribute: dn
  groupNameAttributes:
    - cn
  groupMembershipAttributes:
    - member
  usersQuery:
    baseDN: OU=Staff,DC=corp,DC=example,DC=in
    scope: sub
    derefAliases: never
    pageSize: 1000
  userUIDAttribute: dn
  userNameAttributes:
    - sAMAccountName
  tolerateMemberNotFoundErrors: true
  tolerateMemberOutOfScopeErrors: true
```

*ldap-sync.yaml: only groups under OU=OpenShift are synced, so the 400 other AD groups stay out of the cluster.*

- **rfc2307:** the schema where each group lists its members in an attribute, here `member`. Active Directory groups work this way too. The other schemas, activeDirectory and augmentedActiveDirectory, read `memberOf` from users instead.
- **groupNameAttributes: cn:** the OpenShift group gets the short name, such as `ocp-developers`, not the full DN.
- **userNameAttributes: sAMAccountName:** must produce the same name as `preferredUsername` in the identity provider, or group members will not match real users.
- **tolerate flags:** skip members that are missing or outside the users base DN instead of failing the whole run.

```bash
oc adm groups sync --sync-config=ldap-sync.yaml
oc adm groups sync --sync-config=ldap-sync.yaml --confirm
oc get groups
```

*Without --confirm the command is a dry run that only prints what it would do. Run it from a machine that can reach the directory.*

```plaintext
group/ocp-developers
group/ocp-platform-admins
group/ocp-readonly
NAME                 USERS
ocp-developers       agastya.rao, meera.k, rohit.s, tanvi.g
ocp-platform-admins  agastya.rao
ocp-readonly         auditor.one, nikhil.p
```

The dry run prints the Group objects it would write as YAML. With `--confirm` it prints one line per group it created or updated, as above, and `oc get groups` shows the members. Synced groups carry annotations such as `openshift.io/ldap.uid` and `openshift.io/ldap.sync-time`, so you can always tell which groups came from the directory. Groups deleted in Active Directory are not removed automatically; `oc adm prune groups --sync-config=ldap-sync.yaml --confirm` cleans them up.

A one time sync is not enough. Agastya ran it every hour as a CronJob inside the cluster, with a service account allowed to get, list, create and update groups.

![Group sync flow from top to bottom. An hourly CronJob runs oc adm groups sync, highlighted in yellow. It reads AD groups, only from the OpenShift organisational unit. OpenShift groups get members added or removed. Then two outcomes: RoleBindings apply so access follows AD, shown in black, and a leaver is removed with access gone in an hour, shown in grey.](../images/openshift-ldap/1796024453118-444594440.png)

*Once groups sync on a schedule, Active Directory decides who can do what.*

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: ldap-group-sync
  namespace: ldap-sync
spec:
  schedule: "0 * * * *"
  concurrencyPolicy: Forbid
  successfulJobsHistoryLimit: 3
  failedJobsHistoryLimit: 5
  jobTemplate:
    spec:
      backoffLimit: 0
      template:
        spec:
          serviceAccountName: ldap-group-syncer
          restartPolicy: Never
          containers:
            - name: sync
              image: registry.redhat.io/openshift4/ose-cli:latest
              command:
                - /bin/bash
                - -c
                - oc adm groups sync --sync-config=/etc/config/sync.yaml --confirm
              volumeMounts:
                - name: config
                  mountPath: /etc/config
                  readOnly: true
                - name: secret
                  mountPath: /etc/ldap-secret
                  readOnly: true
                - name: ca
                  mountPath: /etc/ldap-ca
                  readOnly: true
          volumes:
            - name: config
              configMap:
                name: ldap-sync-config
            - name: secret
              secret:
                secretName: ldap-bind-secret
            - name: ca
              configMap:
                name: ad-ca-bundle
```

*ldap-group-sync-cronjob.yaml. The bind secret and CA config map are copied into the ldap-sync namespace too; volumes cannot read from openshift-config.*

> 💡 **Logins and permissions are separate checks**
> 
> Disabling an AD account stops new logins at once, but an existing token stays valid until it expires. Group sync closes that gap: when HR removes a leaver from ocp-developers, the next hourly run removes them from the OpenShift group, and RoleBindings are checked on every request, so even a live token loses access.

---

## 7. Agastya's Rollout, Step by Step

1. Asked the AD team for a read only service account and three groups under `OU=OpenShift`: ocp-developers, ocp-platform-admins and ocp-readonly.
2. Tested the search and group lookups with `ldapsearch` from the jump host.
3. Created the bind secret and CA config map, then added *corp-ad* next to the existing HTPasswd provider.
4. Logged in as a test user, checked `oc get identity`, and ran the group sync as a dry run.
5. Bound groups to roles, for example `oc adm policy add-cluster-role-to-group view ocp-readonly`.
6. Deployed the hourly CronJob, then removed everyone from the HTPasswd file except two break glass admins.

Two weeks later a tester left on a Friday. HR disabled the account at 6 PM, and by 7 PM the sync had removed the tester from ocp-developers. A login attempt on Monday failed with `data 533`. New joiners now get access the hour their AD group is set, instead of two days later. The next audit found zero stale accounts, and Agastya deleted the joiner ticket template.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenShift never stores LDAP passwords; it binds to the directory on every login.
- Reality: the identity provider does logins only; groups need oc adm groups sync.
- Reality: disabling an account blocks new logins, and group sync removes access from live tokens.
- Reality: ldaps on 636 or StartTLS on 389 keep passwords encrypted on the wire.

**❌ Cons**

- Myth: OpenShift copies user passwords from Active Directory.
- Myth: adding the LDAP provider automatically brings AD groups and permissions.
- Myth: a disabled AD user is kicked out of every open session instantly.
- Myth: LDAP always sends passwords in plain text, so it is unsafe.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving the default uid attribute on Active Directory | Every search finds nobody and every login fails | Put sAMAccountName in the URL and in preferredUsername |
| Secret or CA config map outside openshift-config | The authentication operator goes degraded | Create both in openshift-config, secret key bindPassword |
| Base DN at the domain root with a loose filter | Two entries match one username and the login fails | Narrow the base DN and add a filter such as objectClass=person |
| Different name attributes for login and sync | Groups list users who never match real OpenShift users | Use the same attribute in preferredUsername and userNameAttributes |
| Removing HTPasswd before testing LDAP | A typo locks every admin out of the cluster | Keep a small break glass provider until LDAP is proven |
| Using a personal AD account as bindDN | Logins break the day that person changes a password or leaves | Ask for a dedicated read only service account |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does OpenShift authenticate against LDAP? | Service account bind, search with the URL attribute and filter, exactly one match, bind as the user |
| What does the LDAP URL contain? | Host, base DN, attribute, scope and filter, with uid and sub as defaults |
| How do AD groups reach OpenShift? | oc adm groups sync with an LDAPSyncConfig, scheduled as a CronJob, pruning deleted groups |
| A user is disabled in AD. Are they locked out? | New logins fail at once; existing tokens live until expiry unless group sync removes access |
| Logins fail after enabling LDAP. Where do you look? | ldapsearch from a jump host, OAuth server logs, AD result codes, CA and secret namespaces |

#### A weak answer and a strong one

> We connect OpenShift to LDAP so users can log in with their company password.

> The LDAP identity provider binds as a read only service account, searches the base DN for one entry whose sAMAccountName matches, then binds as that DN to check the password, so OpenShift never stores it. Groups come separately through oc adm groups sync, which I run hourly as a CronJob. That way a leaver fails new logins immediately and loses RBAC access within the hour even with a live token.

The strong answer explains the mechanism, separates logins from groups and covers leavers.

---

## 11. Try This Today

- **Run a directory:** start OpenLDAP with `docker run -d -p 389:389 --name ldap osixia/openldap:1.5.0`. Its default admin is `cn=admin,dc=example,dc=org` with password `admin`.
- **Search it:** run `ldapsearch -x -H ldap://localhost:389 -D cn=admin,dc=example,dc=org -w admin -b dc=example,dc=org` and read the LDIF.
- **Add a user:** write a small LDIF with an `inetOrgPerson` entry and a password, load it with `ldapadd`, then search for it by `uid`.
- **Wire it to OpenShift:** on OpenShift Local (`crc start`, free with a Red Hat developer account) add an LDAP provider pointing at `ldap://host.crc.testing:389/dc=example,dc=org?uid`, then log in as your new user.

> **Note**
> 
> For the lab only, OpenShift Local with plain ldap needs `insecure: true`. Never carry that setting into a real cluster.

---

## 12. Key Takeaways

- The LDAP identity provider lets people log in to OpenShift with their directory password, and OpenShift never stores it.
- Every login is a service account bind, a search that must find exactly one entry, and a bind as that user.
- The URL carries host, base DN, attribute, scope and filter; Active Directory needs sAMAccountName, not the default uid.
- Bind secrets and CA config maps live in openshift-config, and a break glass HTPasswd provider protects you from lockouts.
- Groups come from oc adm groups sync on a schedule, which makes RBAC follow directory membership and removes leavers quickly.
- Next up is **GitHub OAuth**, which shows how to let developers log in to OpenShift with their GitHub accounts and limit access to your organisation and teams.
