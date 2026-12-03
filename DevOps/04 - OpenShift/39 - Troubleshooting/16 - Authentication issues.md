# Authentication issues

*OpenShift › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-authentication-issues

Vanya runs the OpenShift platform team at a general insurance company in Pune. About 420 developers and testers log in to two OpenShift 4.18 clusters every day through the company Active Directory. On a Monday at 9:05 AM the team chat exploded. Nobody could log in. The web console said *Invalid login or password*, and `oc login` said *Login failed (401 Unauthorized)*. Three production releases were planned for 10 AM.

Vanya did what most people do first. The `oauth-openshift` pods were restarted, twice. The AD team confirmed the domain controllers were fine. After 1 hour 50 minutes someone from the AD team mentioned, almost casually, that service account passwords had been rotated over the weekend under a new 90 day policy. The bind account OpenShift used to search AD was one of them.

The fix took two commands. Finding it took nearly two hours because Vanya did not know where OpenShift writes the real reason a login fails. This lesson fixes that.

![Map of this topic. A black header node reads Authentication issues and points to six parts. The login flow, oc, OAuth server and identity provider. Users and identities, claim, lookup and add. First checks, operator, pods and logs. Tokens and certificates, 401, 403 and x509. Identity provider errors, LDAP, OIDC and htpasswd. Interview questions, what they really ask.](../images/openshift-authentication-issues/1796028590789-382653159.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Authentication Issue Really Is

> 💡 **In one line**
> 
> An authentication issue is any failure in the chain that proves who you are to OpenShift: the client reaching the built in OAuth server, the OAuth server checking your password or token with an identity provider, mapping you to a User object, and the API server accepting the token it issued.

OpenShift does not store passwords for normal users. It ships its own **OAuth server**, which runs as the `oauth-openshift` pods in the `openshift-authentication` namespace. The OAuth server asks an **identity provider** (IdP) such as LDAP, Active Directory, an OpenID Connect provider like Keycloak or Microsoft Entra ID, or an htpasswd file whether the credentials are good. If they are, it creates or finds a `User`, issues an access token, and the API server trusts that token on every request.

Keep one distinction in mind. **Authentication** answers "who are you" and fails with `401 Unauthorized`. **Authorization** answers "what may you do" and fails with `403 Forbidden`. Many "cannot log in" tickets are really RBAC problems.

---

## 2. How Login Works Under the Hood

Every login, from the console or the CLI, walks the same path. Each arrow below is a place where things can break.

![Login flow in two rows. Top row from left to right: you log in with oc or the console. The OAuth server, oauth-openshift, highlighted in yellow. The identity provider, such as LDAP or OIDC. An arrow drops to the bottom row: user mapping through mappingMethod, highlighted in yellow. Then the access token, valid for 24 hours. Then the API server in black, which checks the token and then RBAC.](../images/openshift-authentication-issues/1796028591574-694234819.png)

*The OAuth server sits in the middle of every login. Its logs are where the real error lives.*

- **Client:** sent to the OAuth route `oauth-openshift.apps.<cluster domain>`, served by the default ingress controller.
- **Identity provider:** set in the `OAuth` resource named `cluster`. Its secrets and CA bundles must live in `openshift-config`.
- **User and Identity:** an `Identity` means "this person from this provider" and points to a `User`.
- **Token:** starts with `sha256~` and lasts 24 hours (86400 seconds) by default.

The **authentication cluster operator** manages all of this. When you edit the `OAuth` resource or a referenced secret, it rolls out new `oauth-openshift` pods. Restarting them by hand just brings back the same config.

---

## 3. First Checks: Operator, Pods and Logs

These commands need an admin login, so keep a break glass path (section 7). Outputs below are from an OpenShift 4.18 cluster; your names and ages will differ.

#### Is the authentication operator healthy?

```bash
oc get clusteroperator authentication
```

*If the operator is Degraded, its MESSAGE column often names the broken secret or config map directly.*

```plaintext
NAME             VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
authentication   4.18.12   True        False         True       14m     OAuthServerConfigObservationDegraded: failed to apply IDP corp-ldap config: configmaps "ldap-ca-config-map" not found
```

In Vanya's case the operator showed `DEGRADED False`. A wrong bind password is not something the operator can see; it only shows up when a real login happens.

#### Are the OAuth server pods running?

```bash
oc get pods -n openshift-authentication
```

```plaintext
NAME                               READY   STATUS    RESTARTS   AGE
oauth-openshift-6d9f8c7b54-2xkqp   1/1     Running   0          3d4h
oauth-openshift-6d9f8c7b54-9tmzl   1/1     Running   0          3d4h
oauth-openshift-6d9f8c7b54-wr7lc   1/1     Running   0          3d4h
```

#### What do the logs say?

```bash
oc logs deployment/oauth-openshift -n openshift-authentication --since=30m | grep -i ldap
```

*`deployment/` picks one pod. If the failing request hit another replica, check each pod or use `-l app=oauth-openshift`.*

```plaintext
E1130 09:41:12.553210       1 login.go:177] Error authenticating "vanya.k" with provider "corp-ldap": LDAP Result Code 49 "Invalid Credentials": 80090308: LdapErr: DSID-0C090447, comment: AcceptSecurityContext error, data 52e, v4563
```

The log wording varies by version, but the LDAP part comes from the directory server. Result code 49 means invalid credentials. On Active Directory the `data` field says why: `52e` bad password, `775` locked account, `532` expired password. When every user gets it at once, the failing credential is almost always the **bind account**.

> **Note**
> 
> If the logs show nothing useful, raise the verbosity with `oc patch authentications.operator.openshift.io cluster --type=merge -p '{"spec":{"logLevel":"Debug"}}'`, reproduce the login, read the logs, then set it back to `Normal`.

#### A small triage script

```bash
#!/usr/bin/env bash
set -euo pipefail

ns=openshift-authentication

echo "== Cluster operator =="
oc get clusteroperator authentication

echo "== OAuth server pods =="
oc get pods -n "$ns" -o wide

echo "== Identity providers =="
oc get oauth cluster -o jsonpath='{range .spec.identityProviders[*]}{.name}{"\t"}{.type}{"\t"}{.mappingMethod}{"\n"}{end}'

echo "== Recent errors =="
oc logs deployment/oauth-openshift -n "$ns" --since=30m | grep -iE 'error|fail' | tail -n 20 || true

echo "== OAuth route health =="
host=$(oc get route oauth-openshift -n "$ns" -o jsonpath='{.spec.host}')
curl -sk -o /dev/null -w '%{http_code}\n' "https://${host}/healthz"

```

*Run it with a cluster admin login. It prints the five things you check first, in order.*

---

## 4. Identity Provider Errors

Most "everyone is locked out" incidents come from IdP configuration. Here is a typical Active Directory setup with a break glass htpasswd provider.

```yaml
apiVersion: config.openshift.io/v1
kind: OAuth
metadata:
  name: cluster
spec:
  identityProviders:
    - name: corp-ldap
      mappingMethod: claim
      type: LDAP
      ldap:
        attributes:
          id:
            - dn
          email:
            - mail
          name:
            - cn
          preferredUsername:
            - sAMAccountName
        bindDN: "CN=ocp-bind,OU=Service Accounts,DC=corp,DC=example,DC=in"
        bindPassword:
          name: ldap-bind-secret
        ca:
          name: ldap-ca-config-map
        insecure: false
        url: "ldaps://ad.corp.example.in:636/DC=corp,DC=example,DC=in?sAMAccountName"
    - name: break-glass
      mappingMethod: claim
      type: HTPasswd
      htpasswd:
        fileData:
          name: htpass-secret

```

*Apply with `oc apply -f oauth.yaml`. Every secret and config map named here must exist in `openshift-config`.*

| Provider | Common failure | What you see | Fix |
|---|---|---|---|
| LDAP or AD | Bind password rotated | Everyone gets 401, LDAP result code 49 | Update the bindPassword key in the secret |
| LDAP or AD | Directory CA renewed or missing | x509 or TLS errors in OAuth logs | Update the ca.crt key in the config map |
| LDAP or AD | Wrong attribute in the URL | Valid users get invalid login | Match ?sAMAccountName or ?uid to the directory |
| OIDC | Client secret expired in Entra ID or Keycloak | Redirect back with an error | Create a new secret and update clientSecret |
| OIDC | Callback URL not registered | Provider shows redirect URI mismatch | Register the OAuth callback URL on the provider |
| htpasswd | File replaced without the old users | Some users suddenly fail | Extract, add users, then replace the secret |

For OIDC, register `https://oauth-openshift.apps.<cluster domain>/oauth2callback/<idp name>` at the provider. The name must match exactly, so renaming a provider silently breaks it.

#### Fixing Vanya's bind password

```bash
oc create secret generic ldap-bind-secret \
  --from-literal=bindPassword='NEW_PASSWORD_FROM_VAULT' \
  -n openshift-config --dry-run=client -o yaml | oc replace -f -

oc get pods -n openshift-authentication -w
```

*The dry run trick builds the new secret and replaces the old one in place. The operator notices the change and rolls out fresh OAuth pods.*

```plaintext
secret/ldap-bind-secret replaced
NAME                               READY   STATUS              RESTARTS   AGE
oauth-openshift-6d9f8c7b54-2xkqp   1/1     Running             0          3d4h
oauth-openshift-7b5c9d8f66-l4h2s   0/1     ContainerCreating   0          3s
oauth-openshift-7b5c9d8f66-l4h2s   1/1     Running             0          21s
```

---

## 5. User and Identity Mapping Problems

Sometimes the password check passes and the login still fails with *Could not create user* on the login page. That message comes from the mapping step, not from the IdP.

- **claim:** the default. Creates the User, but fails if that name is already linked to another provider's identity.
- **lookup:** creates nothing. An admin must pre create User, Identity and mapping, or login fails with *Could not find user*.
- **add:** links the new identity to the existing User of the same name. Handy for migrations, but both providers then act as one person.

The classic case is a migration. User `rohit` once logged in through htpasswd, so it is linked to `break-glass:rohit`. Now the same name arrives from `corp-ldap` with `claim`, and OpenShift refuses.

```bash
oc get user rohit
oc get identity | grep rohit
```

```plaintext
NAME    UID                                    FULL NAME   IDENTITIES
rohit   2f6b1c4e-8a3d-4b7e-9c21-5d0e7a1f9b33               break-glass:rohit
break-glass:rohit   break-glass   rohit   rohit   2f6b1c4e-8a3d-4b7e-9c21-5d0e7a1f9b33
```

If the old identity is no longer wanted, delete it and the user. The next LDAP login recreates the user, and role bindings that name `rohit` keep working.

```bash
oc delete identity break-glass:rohit
oc delete user rohit
```

---

## 6. Tokens, Certificates, 401 and 403

After login, problems move to the token and the TLS connection. Learn to read the error text, because each one points somewhere different.

| Error text | What it means | First command |
|---|---|---|
| Login failed (401 Unauthorized) | OAuth server rejected the credentials | oc logs on oauth-openshift pods |
| You must be logged in to the server (Unauthorized) | Token expired, revoked or from another cluster | oc whoami, then oc login again |
| User "x" cannot list resource "pods" ... (Forbidden) | Login worked, RBAC denies the action | oc auth can-i list pods -n ns --as=x |
| certificate signed by unknown authority | Client does not trust the API or OAuth route CA | oc login with --certificate-authority |
| Could not create user | Identity mapping conflict | oc get identity and oc get user |

```bash
oc whoami
oc whoami --show-server
oc get useroauthaccesstokens
```

*`useroauthaccesstokens` lists your own tokens with their expiry, so you can see whether a CI job is holding a token that is about to die.*

```plaintext
vanya.k
https://api.ocp-prod.corp.example.in:6443
NAME                                                 CLIENT NAME                    CREATED                EXPIRES                         REDIRECT URI                                                                  SCOPES
sha256~Xq3...truncated                               openshift-challenging-client   2026-11-30T03:48:10Z   2026-12-01 03:48:10 +0000 UTC   https://oauth-openshift.apps.ocp-prod.corp.example.in/oauth/token/implicit   user:full
```

Pipelines should never log in as a person. Use a service account token, for example `oc create token deployer -n claims-prod --duration=1h`.

Certificate errors usually follow a renewal to an internal CA. Fix them with `oc login https://api.ocp-prod.corp.example.in:6443 --certificate-authority=corp-ca.crt`, not with `--insecure-skip-tls-verify`, which hides real attacks.

---

## 7. Vanya's Incident, Replayed Properly

Here is the same Monday morning once Vanya knows where to look. The whole fix takes about seven minutes.

1. **Ask who is affected:** everyone, on console and CLI, so it is the IdP path.
2. **Use the break glass path:** the htpasswd admin, or the installer's `auth/kubeconfig` from the vault, which uses a client certificate and skips OAuth.
3. **Check the operator:** healthy, so the config is valid and the credential is the suspect.
4. **Read the logs:** result code 49 with `data 52e` for every user means the bind password is wrong.
5. **Update the secret:** replace `ldap-bind-secret` with the new password from the vault.
6. **Verify:** new pods roll out in under a minute and `oc login -u vanya.k` works.
7. **Prevent it:** the bind account joins the rotation runbook, so the AD team updates the secret in the same change.

> 💡 **What changed**
> 
> No new tool. Vanya now knows the OAuth server logs hold the real reason, "everyone fails" points to shared config, and a break glass login must exist before the day it is needed.

![Decision tree for login problems. A black node at the top says login problem reported, read the exact error first. It points to a yellow question: who is affected? If everyone, check the IdP setup: operator, secrets, CA and logs. If one user, check that user: password and identity mapping. If login works but an action fails, check RBAC with oc auth can-i and role bindings.](../images/openshift-authentication-issues/1796028592246-228556623.png)

*Who is affected tells you which half of the system to debug.*

---

## 8. Common Myths

**✅ Pros**

- Reality: the operator rolls out new OAuth pods with the same config, so restarts fix nothing.
- Reality: a Forbidden error means login worked; the problem is RBAC.
- Reality: a healthy operator only proves the config is valid, not that credentials are correct.
- Reality: a client certificate kubeconfig works even when OAuth is completely broken.

**❌ Cons**

- Myth: restarting the oauth-openshift pods fixes login problems.
- Myth: any error after oc login is an authentication problem.
- Myth: if the authentication operator is not Degraded, login is fine.
- Myth: once the IdP is broken, nobody can get into the cluster.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deleting the kubeadmin secret with no other admin | One IdP failure locks out the whole team | Keep a break glass admin and the installer kubeconfig in a vault |
| Putting IdP secrets in the wrong namespace | Operator goes Degraded, login breaks | Create them in openshift-config |
| Using --insecure-skip-tls-verify everywhere | Real certificate problems stay hidden | Pass the right CA with --certificate-authority |
| Switching mappingMethod to add to fix one user | Two providers can now act as the same person | Delete the stale identity and keep claim |
| Pipelines using a person's token | Builds fail when the token expires or the person leaves | Use a service account with oc create token |

---

## 10. Interview Questions on This Topic

Senior interviews often ask: "Nobody can log in on Monday morning. Walk me through it."

| Question | What a strong answer includes |
|---|---|
| How does login work in OpenShift? | Built in OAuth server, identity providers in the OAuth CR, User and Identity objects, sha256 tokens |
| Where do you look when login fails? | Authentication operator, oauth-openshift pods and logs in openshift-authentication |
| 401 versus 403? | 401 is identity or token; 403 means authenticated but RBAC denies it |
| What is mappingMethod? | claim, lookup, add and the risk of add |
| How do you avoid lockouts? | Break glass htpasswd admin, installer kubeconfig in a vault, service accounts for CI |

#### A weak answer and a strong one

> If users cannot log in I would restart the OAuth pods and check if LDAP is up.

> First I find out who is affected. If everyone fails it is shared config, so I use the break glass account, check the authentication operator and read the oauth-openshift logs. LDAP result code 49 for every user points to the bind password, so I update the secret in openshift-config and the operator rolls new pods. One user failing means identities or mappingMethod, and Forbidden means RBAC. We fixed exactly this after an AD rotation in seven minutes.

The strong answer separates everyone from one user, names the real objects and ends with a real incident.

---

## 11. Try This Today

Break and fix authentication on your own cluster in about 40 minutes. Red Hat OpenShift Local (formerly CodeReady Containers) is free with a Red Hat developer account and runs on a laptop with 16 GB of RAM or more.

- **Create users:** `htpasswd -c -B -b users.htpasswd dev1 Pass@123` and `htpasswd -B -b users.htpasswd dev2 Pass@456`.
- **Load the file:** `oc create secret generic htpass-secret --from-file=htpasswd=users.htpasswd -n openshift-config`, then add an HTPasswd provider to the OAuth resource as in section 4.
- **Break it:** point `fileData.name` at a secret that does not exist and watch `oc get co authentication` go Degraded.
- **Fix and test:** restore the name, wait for new pods, then run `oc login -u dev1` and `oc get pods` to see a Forbidden error until you grant a role.

---

## 12. Key Takeaways

- Login runs through the oauth-openshift pods, an identity provider, User and Identity mapping, and a sha256 token the API server checks.
- The authentication cluster operator and the OAuth server logs in openshift-authentication hold the real error.
- Everyone failing points to shared IdP config such as a bind password, CA or client secret; one user failing points to that user or their identity.
- 401 is about identity or tokens, 403 is RBAC. Debug the right half.
- Keep a break glass admin and use service accounts for pipelines so a password rotation never locks out the team.
- Next up is **Performance issues**, which shows how to find out why pods, nodes and the control plane slow down, and how to prove it with metrics.
