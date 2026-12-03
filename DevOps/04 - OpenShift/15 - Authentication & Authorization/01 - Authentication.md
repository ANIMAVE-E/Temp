# Authentication

*OpenShift › Authentication & Authorization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-authentication

Harsh was the only SRE at a logistics startup in Gurugram that tracked about 12,000 shipments a day on OpenShift. Sixty developers used the cluster, and to keep things simple in the early days, they all logged in with one shared HTPasswd user called `devteam`. The Jenkins pipeline used a token that Harsh had copied from the web console and pasted into a Jenkins credential.

Two things went wrong in the same month. First, nightly deploys failed nine times at around 2 AM, always about a day after Harsh refreshed the Jenkins credential. Second, someone deleted the `tracking-api` Deployment on a Tuesday afternoon, and live tracking was down for 35 minutes. The audit log showed exactly who did it: `devteam`. That was useless. Harsh needed to understand how OpenShift really knows who is calling it.

![Map of this topic. A black header node, Authentication, points to six parts: the OAuth server, who checks your login. How oc login works, from password to token. Users and identities, the objects behind a login. Token settings, lifetime and idle timeout. Revoking access, logout and deleting tokens. And interview questions, what they really ask.](../images/openshift-authentication/1796024509125-428781007.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Authentication Means in OpenShift

> 💡 **In one line**
> 
> Authentication is how OpenShift proves who is making an API request, a person, a pipeline or a pod, before any rule decides what that caller may do.

Every action in OpenShift is an API call. Clicking in the web console, running `oc get pods`, a Jenkins deploy and an operator reconciling a resource all hit the API server on port 6443. Each call carries a credential, and the API server turns that credential into a **username** and a list of **groups**.

Keep two words apart. **Authentication** answers "who are you?". **Authorization**, which is RBAC, answers "are you allowed to do this?". Harsh's audit log problem was an authentication problem: sixty people shared one name, so no RBAC rule or log could tell them apart.

![Path of one API request in three rows of two. First row: an API request with a bearer token or certificate goes to authentication, which asks who are you, highlighted in yellow. Second row: the result is a user and groups, for example harsh and developers, which goes to authorization, where RBAC asks whether you are allowed. Third row: admission checks SCC, quotas and policies, and the black outcome node shows the object stored in etcd and the request succeeding.](../images/openshift-authentication/1796024511153-896780156.png)

*Authentication always runs first. If it fails, nothing else is even checked.*

---

## 2. The Pieces Behind a Login

OpenShift ships its own OAuth server, which plain Kubernetes does not have. A handful of components work together.

- **OAuth server:** the `oauth-openshift` pods in the `openshift-authentication` namespace. It shows the login page, talks to identity providers and issues access tokens.
- **OAuth API server:** pods in `openshift-oauth-apiserver` that serve User, Identity and token objects and validate tokens for the main API server.
- **Authentication operator:** watches the cluster wide `OAuth` resource named `cluster` and rolls out the OAuth server whenever you change it.
- **Identity providers:** where passwords and accounts actually live, such as HTPasswd, LDAP, GitHub or an OpenID Connect provider like Keycloak or Microsoft Entra ID. The next topic covers them.
- **User and Identity objects:** OpenShift's record of a person and of the provider account they logged in with.

```bash
oc get co authentication
oc get pods -n openshift-authentication
```

*Check that the operator is healthy and the OAuth server pods are running. Output from a three node control plane; your names will differ.*

```plaintext
NAME             VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
authentication   4.18.12   True        False         False      6d2h

NAME                               READY   STATUS    RESTARTS   AGE
oauth-openshift-6f7c9d8b5d-4tqkz   1/1     Running   0          6d2h
oauth-openshift-6f7c9d8b5d-9wmzn   1/1     Running   0          6d2h
oauth-openshift-6f7c9d8b5d-xr7lp   1/1     Running   0          6d2h
```

---

## 3. How oc login Works

When Harsh types `oc login`, a short dance happens between the client, the OAuth server and the identity provider.

![Login flow in three rows of two. First row: oc login -u harsh asks for a password, then the OAuth server, the oauth-openshift pods, highlighted in yellow. Second row: the identity provider checks the password, then a User and Identity are created or matched. Third row: an access token with a sha256 prefix valid for 24 hours, highlighted in yellow, and finally the black outcome node, the token saved in kubeconfig and sent on every request.](../images/openshift-authentication/1796024510180-725600728.png)

*The password goes to the OAuth server once. After that only the token travels.*

```bash
oc login -u harsh https://api.ocp.example.com:6443
```

```plaintext
Authentication required for https://api.ocp.example.com:6443 (openshift)
Username: harsh
Password:
Login successful.

You have access to 14 projects, the list has been suppressed. You can list all projects with 'oc projects'

Using project "tracking".
```

For providers that need a browser, such as GitHub or most single sign on setups, the password prompt does not work. Open the web console, click your name, choose **Copy login command**, and you get a command with a ready token:

```bash
oc login --token=sha256~Xq7wK2mP9rT4vL8nB3cF6hJ1dS5gA0eY2uI7oZ4xW9k --server=https://api.ocp.example.com:6443
```

*The token shown is an example. A real one is a secret, so never paste it into chat or a ticket.*

Behind the scenes, `oc` uses an OAuth client called `openshift-challenging-client` for password prompts, and the console uses `openshift-browser-client` for the copy login flow. Both are built in OAuthClient objects.

---

## 4. Seeing Who You Are

These commands answer the first question in any access problem: who does the cluster think I am?

```bash
oc whoami
oc whoami --show-server
oc auth whoami
```

*`oc auth whoami` also prints your groups, which is what RBAC rules usually match.*

```plaintext
harsh
https://api.ocp.example.com:6443
ATTRIBUTE   VALUE
Username    harsh
Groups      [developers system:authenticated:oauth system:authenticated]
```

Every logged in person gets `system:authenticated`, and people who came through the OAuth server also get `system:authenticated:oauth`. The `developers` group came from the identity provider.

#### Users and identities

```bash
oc get users
oc get identities
```

*These need cluster-admin or a role that can read users.*

```plaintext
NAME     UID                                    FULL NAME       IDENTITIES
harsh    5b0c3e1a-8d2f-4c71-9a6e-1f4b7d2c9e08   Harsh Verma     corp-sso:harsh
nisha    a1e9d4c2-7b3f-4e85-8c1d-6f2a9b0e3d17   Nisha Kapoor    corp-sso:nisha

NAME             IDP NAME   IDP USER NAME   USER NAME   USER UID
corp-sso:harsh   corp-sso   harsh           harsh       5b0c3e1a-8d2f-4c71-9a6e-1f4b7d2c9e08
corp-sso:nisha   corp-sso   nisha           nisha       a1e9d4c2-7b3f-4e85-8c1d-6f2a9b0e3d17
```

A **User** is the person inside OpenShift. An **Identity** is the account at a specific provider, named `provider:username`. One User can be linked to identities from more than one provider, which the next topic explains.

---

## 5. The Credentials OpenShift Accepts

| Credential | Who uses it | Lifetime | Good practice |
|---|---|---|---|
| OAuth access token | People using oc and the web console | 24 hours by default | Log in through a real identity provider |
| Service account token | Pods, pipelines, automation | Short lived bound tokens, or long lived if you create one | One service account per pipeline, narrow RBAC |
| Client certificate in the installer kubeconfig | Break glass admin as system:admin | Long lived | Lock it in a vault, use only in emergencies |
| kubeadmin password | First login after install | Until you delete it | Remove once a real admin exists |

This table explains Harsh's 2 AM failures. The Jenkins credential was a personal OAuth access token, and those expire after 24 hours by default. Automation should never borrow a person's token. It should have its own service account.

```bash
oc create serviceaccount jenkins-deployer -n tracking
oc adm policy add-role-to-user edit -z jenkins-deployer -n tracking
oc create token jenkins-deployer -n tracking --duration=8h
```

*Create a dedicated service account, give it edit only in its own project, and mint a short lived token for it. The pipeline can request a fresh token each run.*

> **Note**
> 
> Since OpenShift 4.16, the cluster no longer creates long lived token secrets for every service account automatically. If a tool truly needs a long lived token, create a Secret of type kubernetes.io/service-account-token on purpose and rotate it.

---

## 6. Token Lifetime and Idle Timeout

Two settings in the cluster OAuth resource control how long people stay logged in. A shorter lifetime limits the damage from a leaked laptop or a token pasted into the wrong Slack channel.

```yaml
apiVersion: config.openshift.io/v1
kind: OAuth
metadata:
  name: cluster
spec:
  tokenConfig:
    accessTokenMaxAgeSeconds: 28800
    accessTokenInactivityTimeout: 1800s
```

*Tokens now last at most 8 hours and expire after 30 minutes without use. The inactivity timeout cannot be lower than 300 seconds.*

Apply it with `oc edit oauth cluster` rather than replacing the whole object, so any identity providers already configured stay in place. The authentication operator then rolls out new OAuth server pods, which you can watch with `oc get pods -n openshift-authentication -w`. New settings apply to tokens issued after the change; existing tokens keep their old expiry.

---

## 7. Logging Out and Revoking Access

`oc logout` deletes your current token on the server, not just on your laptop. To see every token you hold, list your own token objects.

```bash
oc get useroauthaccesstokens
```

```plaintext
NAME                                                 CLIENT NAME                    CREATED                EXPIRES                         REDIRECT URI                                                         SCOPES
sha256~2vQ8mK4rX1tN7pB9cL3fH6jD0sG5aY8eU2iO4zW7xQ1   openshift-browser-client       2026-11-30T04:12:09Z   2026-11-30 12:12:09 +0000 UTC   https://oauth-openshift.apps.ocp.example.com/oauth/token/display   user:full
sha256~9kR3tW6yE0uI8oP2aS5dF7gH1jK4lZ6xC9vB3nM0qL5   openshift-challenging-client   2026-11-30T06:40:51Z   2026-11-30 14:40:51 +0000 UTC   https://oauth-openshift.apps.ocp.example.com/oauth/token/implicit   user:full
```

The object names are hashes, so listing them never exposes the real tokens. You can delete any of them with `oc delete useroauthaccesstokens NAME`. An admin can do the same for anyone through the cluster scoped `oauthaccesstokens` resource.

When someone leaves the company, disable them at the identity provider first, then remove the OpenShift objects so old tokens and group bindings cannot linger.

```bash
oc delete user rohit
oc delete identity corp-sso:rohit
```

*Deleting the User invalidates the person's tokens. Deleting the Identity stops a stale mapping from causing confusion if the name is reused.*

---

## 8. Harsh's Cluster, Fixed Properly

1. **Real identities:** connect the company SSO as an OpenID Connect identity provider so each of the 60 developers logs in as themselves.
2. **Groups from SSO:** map the SSO groups to OpenShift groups and bind roles to groups, not people.
3. **Retire the shared user:** remove `devteam` from the HTPasswd secret and delete its User and Identity.
4. **Pipeline identity:** create `jenkins-deployer` with edit in `tracking` only, and request a short lived token on every run.
5. **Shorter tokens:** set the max age to 8 hours and the idle timeout to 30 minutes.
6. **Verify:** run `oc auth whoami` as a developer and as the pipeline, and read one audit log entry to check the username.

> 💡 **The payoff**
> 
> A month later another Deployment was deleted by mistake. This time the audit log said nisha, from the developers group, at 15:42. Nisha restored it from Git in four minutes, and the team tightened the edit role for production that same day. Nightly deploys have not failed on an expired token since.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One shared login for a whole team | Audit logs cannot tell people apart | Give every person their own identity |
| Pasting a personal token into CI | Deploys break when it expires after 24 hours | Use a service account with a short lived token |
| Replacing the whole OAuth object to change token settings | Identity providers vanish and logins fail | Edit only spec.tokenConfig |
| Mixing up authentication and RBAC | Hours spent on roles when the login itself failed | Run oc whoami and oc auth whoami first |
| Only disabling a leaver at the IdP | Live tokens keep working until they expire | Also delete the User and Identity |

---

## 10. Common Myths

**✅ Pros**

- Reality: OpenShift adds its own OAuth server on top of Kubernetes and issues its own tokens.
- Reality: oc logout deletes the token on the server as well as locally.
- Reality: automation should use service accounts, never a person's token.
- Reality: the password goes to the OAuth server once; later requests carry only the token.

**❌ Cons**

- Myth: OpenShift logins work exactly like plain Kubernetes kubeconfig files.
- Myth: logging out only clears the local kubeconfig.
- Myth: a long lived admin token in CI is fine if the repo is private.
- Myth: oc sends your password with every command.

---

## 11. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Authentication vs authorization? | Who you are vs what you may do; authn runs first, then RBAC, then admission |
| What happens during oc login? | OAuth server, identity provider check, User and Identity mapping, sha256 token in kubeconfig |
| How should a CI pipeline authenticate? | Dedicated service account, narrow role, short lived token from oc create token |
| How do you shorten session length? | accessTokenMaxAgeSeconds and accessTokenInactivityTimeout in the OAuth cluster resource |
| How do you revoke a leaver's access? | Disable at the IdP, delete User and Identity, delete remaining tokens |

#### A weak answer and a strong one

> You log in with oc login and a username and password, and then you can use the cluster.

> OpenShift runs its own OAuth server in openshift-authentication. oc login sends the password once, the identity provider checks it, OpenShift maps it to a User and Identity, and returns a token that lasts 24 hours by default. Every later request carries only that token, and RBAC then decides what is allowed. For CI I use a service account with a short lived token, never a person's login.

The strong answer walks through the real flow, names the components and shows judgment about automation.

---

## 12. Try This Today and Key Takeaways

Use the free Red Hat Developer Sandbox or OpenShift Local. Both are free with a Red Hat developer account. Spend about 30 minutes:

- **Log in two ways:** use Copy login command from the console, then run `oc whoami` and `oc auth whoami`.
- **Inspect your tokens:** run `oc get useroauthaccesstokens`, log out, and run it again from a fresh login.
- **Act as a robot:** create a service account, run `oc create token` for it, and use that token with `oc --token=... get pods`.
- **On OpenShift Local:** as kubeadmin, run `oc get oauth cluster -o yaml` and find where token settings would go.

#### Key Takeaways

- Authentication proves who is calling the API; RBAC decides what they may do afterwards.
- OpenShift runs its own OAuth server, and oc login exchanges a password for a sha256 prefixed token.
- Users and Identities record the person and the provider account they used.
- Automation should use service accounts and short lived tokens, never a person's token.
- Token lifetime and idle timeout live in the OAuth cluster resource under tokenConfig.
- Next up is **Identity providers**, which shows how OpenShift connects to HTPasswd, LDAP, GitHub and OpenID Connect to decide whose password is real.
