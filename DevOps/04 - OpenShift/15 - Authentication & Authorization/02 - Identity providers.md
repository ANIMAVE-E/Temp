# Identity providers

*OpenShift › Authentication & Authorization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-identity-providers

Meher looked after the OpenShift platform at an insurance company in Mumbai. The cluster served 140 employees and about 25 contractors from two outsourcing firms. When the cluster was built, the team had set up one HTPasswd file as a quick start, and three years later it was still the only way to log in. It held 165 entries, and every new joiner meant a ticket, a password sent over chat and about two days of waiting.

Then an internal audit found that a contractor who had left four months earlier could still log in, because nobody remembered to remove the line from the file. Meanwhile, employees already had accounts in the company's single sign on system, with groups like `claims-dev` and `platform-admins` that HR kept up to date. Meher's task was clear: stop managing passwords inside OpenShift and let the right systems decide who people are.

![Map of this topic. A black header node, Identity providers, points to six parts: what an IdP is, where passwords live. Provider types, from HTPasswd to OIDC. Configuring one, a secret plus the OAuth resource. Mapping methods, claim, add and more. Many providers, for staff and contractors. And interview questions, what they ask.](../images/openshift-identity-providers/1796024679512-980746342.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Identity Provider Is

> 💡 **In one line**
> 
> An identity provider is the system OpenShift trusts to check a person's credentials, such as an HTPasswd file, an LDAP directory, GitHub or an OpenID Connect server, so that OpenShift itself never has to store or verify passwords for real users.

In the previous topic you saw that the OpenShift OAuth server handles `oc login` and the web console login. The OAuth server does not hold passwords itself. It hands the credentials, or the browser, to an identity provider, waits for a yes or no, and then creates or finds the matching User and Identity.

Right after installation, only the temporary `kubeadmin` user exists. Configuring at least one identity provider is one of the first jobs on any new cluster, because without it nobody except kubeadmin can log in.

---

## 2. The Provider Types OpenShift Supports

OpenShift 4 supports these identity provider types in the `OAuth` resource. Each type has its own topic later in this module for the common ones.

| Type | Where accounts live | Password prompt in oc login? | Typical use |
|---|---|---|---|
| HTPasswd | A file stored as a Secret in the cluster | Yes | Labs, small teams, break glass admins |
| LDAP | Active Directory, OpenLDAP, Red Hat Directory Server | Yes | Companies with an existing directory |
| OpenID Connect | Keycloak, Red Hat build of Keycloak, Microsoft Entra ID, Okta | Only if the provider allows password grants | Single sign on with MFA and groups |
| GitHub or GitHub Enterprise | GitHub accounts, limited by organization or team | No, browser only | Open source teams, contractors |
| GitLab | GitLab.com or self managed GitLab | No, browser only | Teams already living in GitLab |
| Google | Google accounts, limited by hosted domain | No, browser only | Companies on Google Workspace |
| Keystone | OpenStack Keystone | Yes | Clusters on OpenStack |
| Basic authentication | Any remote server that accepts basic auth | Yes | Custom in house identity services |
| Request header | An authenticating proxy in front of OpenShift | Depends on the proxy | Existing SSO proxies |

For browser only providers, people use **Copy login command** in the console to get a token for `oc`, as you saw in the Authentication topic.

---

## 3. Where the Configuration Lives

Every identity provider is an entry in the list `spec.identityProviders` inside one cluster scoped object: the `OAuth` resource named `cluster`. Sensitive values such as client secrets and HTPasswd files never go into that object directly. They live as Secrets, and CA certificates as ConfigMaps, in the `openshift-config` namespace, and the OAuth resource refers to them by name.

![Configuration flow in three rows of two. First row: a Secret or ConfigMap in openshift-config, referenced by the OAuth resource named cluster, highlighted in yellow. Second row: the authentication operator sees the change and rolls out new oauth-openshift pods one by one. Third row: the login page lists every provider, highlighted in yellow, and the black outcome node shows users logging in through their own identity provider.](../images/openshift-identity-providers/1796024680490-301757940.png)

*You never edit the OAuth server pods. You edit one resource and the operator does the rest.*

> **Note**
> 
> The Secret or ConfigMap must be in openshift-config, not in openshift-authentication. Putting it in the wrong namespace is the most common reason a new provider silently fails.

---

## 4. Your First Provider: HTPasswd

HTPasswd is the quickest provider to set up and is perfect for a lab or for a couple of break glass admin accounts. The `htpasswd` tool comes from the `httpd-tools` package on RHEL and Fedora, or `apache2-utils` on Ubuntu.

```bash
htpasswd -c -B breakglass.htpasswd ops-admin
htpasswd -B breakglass.htpasswd ops-admin2
oc create secret generic breakglass-htpasswd --from-file=htpasswd=breakglass.htpasswd -n openshift-config
```

*`-c` creates the file, `-B` uses bcrypt hashing, and leaving out `-b` means the password is typed at a prompt instead of landing in shell history. The Secret key must be named `htpasswd`.*

```plaintext
New password:
Re-type new password:
Adding password for user ops-admin
New password:
Re-type new password:
Adding password for user ops-admin2
secret/breakglass-htpasswd created
```

The provider entry for it is short. You will see it inside the full example in the next section.

---

## 5. Staff SSO with OpenID Connect

For employees, Meher used the company's OpenID Connect server. First the provider team registered a client called `openshift` with this redirect URL, which always follows the same pattern:

```plaintext
https://oauth-openshift.apps.ocp.example.com/oauth2callback/corp-sso
```

The last part of that URL is the provider name you choose in the OAuth resource. Then Meher stored the client secret and the CA certificate of the SSO server in `openshift-config`.

```bash
oc create secret generic corp-sso-secret --from-file=clientSecret=./client-secret.txt -n openshift-config
oc create configmap corp-sso-ca --from-file=ca.crt=./sso-ca.crt -n openshift-config
```

*The key names matter: `clientSecret` for the Secret and `ca.crt` for the ConfigMap.*

Here is the full OAuth resource with all three providers Meher needed: SSO for staff, GitHub for contractors and HTPasswd for two break glass admins.

```yaml
apiVersion: config.openshift.io/v1
kind: OAuth
metadata:
  name: cluster
spec:
  identityProviders:
    - name: corp-sso
      mappingMethod: claim
      type: OpenID
      openID:
        clientID: openshift
        clientSecret:
          name: corp-sso-secret
        ca:
          name: corp-sso-ca
        issuer: https://sso.example.com/realms/corp
        claims:
          preferredUsername:
            - preferred_username
          name:
            - name
          email:
            - email
          groups:
            - groups
    - name: contractors-github
      mappingMethod: claim
      type: GitHub
      github:
        clientID: Ov23liExampleClient
        clientSecret:
          name: github-client-secret
        organizations:
          - acme-insure-contractors
    - name: breakglass
      mappingMethod: claim
      type: HTPasswd
      htpasswd:
        fileData:
          name: breakglass-htpasswd
```

*The groups claim lets OpenShift create and update Group objects at login, so RBAC can follow the groups HR already maintains.*

- **name:** shown on the login page and used as the prefix of every Identity, like `corp-sso:meher`. Changing it later breaks existing identity mappings, so choose carefully.
- **issuer:** the OpenID Connect issuer URL. OpenShift reads its discovery document to find the login and token endpoints.
- **claims:** which token fields become the username, display name, email and groups.
- **organizations:** for GitHub, only members of these organizations can log in. Without it, anyone with a GitHub account could.

```bash
oc apply -f oauth.yaml
oc get pods -n openshift-authentication -w
```

```plaintext
Warning: resource oauths/cluster is missing the kubectl.kubernetes.io/last-applied-configuration annotation which is required by oc apply. oc apply should only be used on resources created declaratively by either oc create --save-config or oc apply. The missing annotation will be patched automatically.
oauth.config.openshift.io/cluster configured
NAME                               READY   STATUS              RESTARTS   AGE
oauth-openshift-7b9d5c6f48-2kxnv   1/1     Running             0          41d
oauth-openshift-7b9d5c6f48-h8tqz   1/1     Running             0          41d
oauth-openshift-7b9d5c6f48-wm4rp   1/1     Running             0          41d
oauth-openshift-5c8f7d9b6a-q7zjd   0/1     ContainerCreating   0          3s
oauth-openshift-5c8f7d9b6a-q7zjd   1/1     Running             0          14s
```

The warning is normal the first time you apply to an object the installer created. After a minute or two all three pods are replaced and the login page shows three buttons.

---

## 6. Mapping Methods: When One Person Has Two Accounts

Each provider has a `mappingMethod` that decides how a new Identity is tied to a User. It matters most when the same username arrives from two providers.

![Decision flow for a first login. Identity corp-sso:meher logs in for the first time from this provider. A yellow question asks whether a User named meher already exists. If no, the black outcome creates User meher and links the identity. If yes, a second yellow question asks which mappingMethod is set. With claim, the grey result is login fails because the user is already mapped. With add, the identity is added and the same User now has two providers. With generate, a new User meher2 is created as a separate account.](../images/openshift-identity-providers/1796024681334-292358635.png)

*Most clusters use claim, which keeps one person to one provider and refuses surprises.*

| Method | What happens on first login | When to use it |
|---|---|---|
| claim | Creates the User; fails if that username is already mapped to another identity | The default and safest choice |
| lookup | Only allows login if an admin already created the User, Identity and mapping | Strict environments where accounts are provisioned by a script |
| add | Links the new Identity to an existing User of the same name | One person really does use two providers |
| generate | Creates a new User with a suffix, like meher2, if the name is taken | Rare; useful when names clash across unrelated providers |

When claim blocks a login, the OAuth server logs say why. Read them with `oc logs deployment/oauth-openshift -n openshift-authentication`. A line similar to this tells you the name is already taken by another provider:

```plaintext
Error authenticating "meher" with provider "corp-sso": user "meher" cannot be claimed by identity "corp-sso:meher" because it is already mapped to [htpasswd:meher]
```

---

## 7. Meher's Rollout, Step by Step

1. **Plan names:** fix the three provider names first, since they become identity prefixes forever.
2. **Break glass first:** create the HTPasswd secret with two admin accounts and give one of them cluster-admin before touching anything else.
3. **Register the SSO client:** ask the identity team for an OpenShift client with the oauth2callback redirect URL and a groups claim.
4. **Store secrets:** create the client secret and CA ConfigMap in openshift-config.
5. **Apply the OAuth resource:** add all three providers and watch the pods roll out.
6. **Bind roles to groups:** give `claims-dev` edit in its projects and `platform-admins` cluster-admin.
7. **Migrate without lockouts:** run corp-sso with `add` for one week so each existing User gains the new identity and keeps its role bindings, then switch it to `claim`.
8. **Clean up:** delete the old `htpasswd` identities and the Users of people who have left, then remove the old provider.

> 💡 **The payoff**
> 
> Two weeks later a new developer joined on a Monday, was added to claims-dev by HR at 10 AM and was deploying by lunch with no ticket at all. When a contractor firm ended its contract, removing the GitHub organization membership cut access the same hour. The next audit found nothing to report.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Secret created in the wrong namespace | Provider fails and logins show an error | Always create it in openshift-config |
| GitHub provider without organizations or teams | Any GitHub user can log in | Restrict to an organization or team |
| Renaming a provider after go live | Old identities no longer match and logins fail | Choose stable names up front |
| Removing the only working provider | Nobody can log in except with the installer kubeconfig | Keep a break glass HTPasswd provider |
| Using add everywhere to avoid errors | Two different people with the same name share one User | Use claim unless one person truly has two accounts |

---

## 9. Common Myths

**✅ Pros**

- Reality: OpenShift can use many providers at once, each shown on the login page.
- Reality: OpenShift does not store real user passwords except in an HTPasswd file you supply.
- Reality: HTPasswd is fine for labs and break glass, not for a growing team.
- Reality: groups from OpenID Connect or LDAP can drive RBAC with no manual updates.

**❌ Cons**

- Myth: a cluster can only have one identity provider.
- Myth: OpenShift keeps a copy of every user's password.
- Myth: HTPasswd is the standard way to run production logins.
- Myth: groups must always be created by hand in OpenShift.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Which identity providers does OpenShift support? | HTPasswd, LDAP, OpenID Connect, GitHub, GitLab, Google, Keystone, Basic auth, Request header |
| Where do you configure them? | OAuth resource named cluster, secrets and CA ConfigMaps in openshift-config |
| What does mappingMethod do? | claim, lookup, add, generate and what each does with an existing username |
| How do you avoid lockout when changing providers? | Keep a break glass HTPasswd admin and test it before removing anything |
| How do you restrict a GitHub provider? | organizations or teams in the github block |

#### A weak answer and a strong one

> You can add users with HTPasswd and they can log in to OpenShift.

> Identity providers are configured in the OAuth cluster resource, with secrets in openshift-config. In production I use OpenID Connect with a groups claim so RBAC follows the company directory, keep an HTPasswd provider with two break glass admins, and leave mappingMethod as claim so one username cannot silently merge two people. If a contractor team needs access, a GitHub provider limited to their organization works well.

The strong answer shows where configuration lives, picks providers for clear reasons and thinks about lockout and mapping, which is what interviewers probe.

---

## 11. Try This Today

On OpenShift Local, which is free with a Red Hat developer account, spend about 40 minutes:

- **Create users:** make an HTPasswd file with two users and store it as a Secret in openshift-config.
- **Add the provider:** edit the OAuth resource, add an HTPasswd provider called `lab-users`, and watch the pods roll out.
- **Log in:** use `oc login -u` with one new user, then run `oc get users` and `oc get identities` as kubeadmin.
- **Test mapping:** add a second HTPasswd provider with the same username and see the claim error in the OAuth server logs.

---

## 12. Key Takeaways

- An identity provider checks credentials; OpenShift only maps the result to a User and Identity.
- All providers live in the OAuth resource named cluster, with secrets and CA ConfigMaps in openshift-config.
- OpenID Connect or LDAP suit companies; HTPasswd suits labs and break glass admins.
- mappingMethod claim is the safe default, and provider names become permanent identity prefixes.
- Always keep a working break glass login before changing providers.
- Next up is **LDAP**, which shows how to connect OpenShift to Active Directory or OpenLDAP and keep groups in sync.
