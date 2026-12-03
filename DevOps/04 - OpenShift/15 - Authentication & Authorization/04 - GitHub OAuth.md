# GitHub OAuth

*OpenShift › Authentication & Authorization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-github-oauth

Inaya was the DevOps engineer at an edtech startup in Hyderabad with about 45 engineers and 12 contractors. The startup ran its learning app and payment APIs on a small OpenShift 4.16 cluster. Everyone below the platform team logged in with one HTPasswd account called `dev`, and its password sat in a pinned Slack message that 57 people could read.

One Thursday at 3:10 PM the `payments` deployment vanished from the cluster and checkouts failed for 22 minutes. Inaya restored it from Git, then opened the API audit log to see who deleted it. The answer was `dev`. That told Inaya nothing. The CTO asked for two things by Monday: every person logs in as themselves, and a contractor who leaves loses access without anyone editing files on the cluster. Every engineer and contractor was already in the company's GitHub organisation, *padhai-labs*. That made the choice easy.

![Map of this topic. A black header node reads GitHub OAuth and points to a dashed box with six parts. The login flow, redirect, approve and callback. Orgs and teams, who may log in. The OAuth App, its callback URL and secret. Groups and RBAC, access after login. The provider YAML, type GitHub. And Inaya's shared login, one shared dev account.](../images/openshift-github-oauth/1796024647301-862705589.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What GitHub OAuth Means in OpenShift

> 💡 **In one line**
> 
> The GitHub identity provider lets people log in to OpenShift with their GitHub account, and lets you limit logins to members of chosen GitHub organisations or teams.

It is one of the identity provider types you add under `spec.identityProviders` in the cluster `OAuth` resource, with `type: GitHub`. It works with github.com and with GitHub Enterprise Server that your company hosts itself.

Unlike LDAP, OpenShift never sees a password here. The user signs in on GitHub's own page, GitHub tells OpenShift who they are, and OpenShift issues its own access token. That makes it a good fit for teams that already live in GitHub, such as startups and open source projects.

---

## 2. How the Login Flow Works

GitHub login uses the standard OAuth 2.0 authorization code flow. The browser bounces between OpenShift and GitHub a few times, which takes about two seconds.

![GitHub login flow in two rows. First row: the user clicks Log in with github, the OpenShift OAuth server redirects the browser, highlighted in yellow, and on github.com the user signs in and authorizes the app. Second row: GitHub sends the browser back to the callback path oauth2callback slash github, OpenShift runs a membership check of orgs or teams through the GitHub API, highlighted in yellow, and finally a token is issued for a user whose identity is github colon the numeric ID, shown in black.](../images/openshift-github-oauth/1796024648191-751792090.png)

*OpenShift never sees the GitHub password. It only receives a short lived code and swaps it for user details.*

1. The user picks **github** on the OpenShift login page, and the OAuth server redirects the browser to GitHub with the app's client ID.
2. The user signs in to GitHub and approves the app the first time. If you set orgs or teams, the app also asks for the `read:org` scope.
3. GitHub redirects back to `/oauth2callback/github` on the OAuth server with a one time code.
4. The OAuth server swaps the code for a GitHub token using the client secret, then reads the user's ID, login, name and email.
5. If orgs or teams are configured, it checks membership. A member gets an OpenShift access token; anyone else is refused.

---

## 3. Registering the GitHub OAuth App

First you register an **OAuth App** on GitHub. Create it inside the organisation, under *Organization settings, Developer settings, OAuth Apps*, so it belongs to the company instead of one person's account. You need the OAuth server hostname first.

```bash
oc get route oauth-openshift -n openshift-authentication -o jsonpath='{.spec.host}{"\n"}'
oc whoami --show-console
```

```plaintext
oauth-openshift.apps.prod.padhai.example.in
https://console-openshift-console.apps.prod.padhai.example.in
```

| GitHub field | What Inaya entered | Why it matters |
|---|---|---|
| Application name | OpenShift prod | Users see it on the approval screen |
| Homepage URL | https://console-openshift-console.apps.prod.padhai.example.in | Only informational, the console is a sensible choice |
| Authorization callback URL | https://oauth-openshift.apps.prod.padhai.example.in/oauth2callback/github | Must end with the exact provider name from the YAML |
| Client ID | Shown after creating the app | Goes into clientID in the OAuth resource |
| Client secret | Generate a new client secret | Shown once, goes into a secret in openshift-config |

> **Note**
> 
> An OAuth App has one callback URL, and the last part of the path is the identity provider name. If the provider is called `github` in YAML, the URL must end in `/oauth2callback/github`. Rename the provider later and logins break with a redirect URI error on GitHub's side.

---

## 4. Configuring the Provider

Store the client secret under the key `clientSecret` in the `openshift-config` namespace.

```bash
oc create secret generic github-client-secret \
  --from-literal=clientSecret='paste-the-client-secret-here' \
  -n openshift-config
```

*Paste the real secret only in your terminal. Never commit it to Git.*

```yaml
apiVersion: config.openshift.io/v1
kind: OAuth
metadata:
  name: cluster
spec:
  identityProviders:
    - name: github
      mappingMethod: claim
      type: GitHub
      github:
        clientID: Ov23liK7pQx2mZr9TfBn
        clientSecret:
          name: github-client-secret
        teams:
          - padhai-labs/platform
          - padhai-labs/backend
          - padhai-labs/contractors
    - name: break-glass
      mappingMethod: claim
      type: HTPasswd
      htpasswd:
        fileData:
          name: htpass-secret
```

*oauth-cluster.yaml: GitHub for people in three teams, HTPasswd kept only for emergencies.*

- **name: github:** shown on the login page and used in the callback path and in identity names.
- **clientID:** the public ID from the OAuth App page. It is not a secret.
- **clientSecret.name:** the secret you just created in openshift-config.
- **teams:** a list in `org/team-slug` form. Only members of at least one listed team can log in.
- **mappingMethod: claim:** the GitHub login, such as `inaya-k`, becomes the OpenShift username.

```bash
oc apply -f oauth-cluster.yaml
oc get clusteroperator authentication
```

*The authentication operator rolls out new OAuth server pods, which takes two or three minutes.*

```plaintext
oauth.config.openshift.io/cluster configured
NAME             VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
authentication   4.16.21   True        True          False      12s     OAuthServerDeploymentProgressing: deployment/oauth-openshift.openshift-authentication: 1/3 pods have been updated to the latest generation
```

For **GitHub Enterprise Server** you add `hostname` and, if it uses an internal certificate authority, a `ca` config map with the key `ca.crt`. The rest is the same.

```yaml
apiVersion: config.openshift.io/v1
kind: OAuth
metadata:
  name: cluster
spec:
  identityProviders:
    - name: github-enterprise
      mappingMethod: claim
      type: GitHub
      github:
        hostname: github.corp.example.in
        ca:
          name: ghe-ca-bundle
        clientID: Ov23liR4sWm8bNc2HdYe
        clientSecret:
          name: ghe-client-secret
        organizations:
          - engineering
```

*oauth-ghe.yaml: the same provider type pointed at a self hosted GitHub.*

---

## 5. Organizations or Teams: Who May Log In

This is the most important decision in the whole setup, because the default is wide open.

![Decision flow from top to bottom. The GitHub login works because the user approved the app. Then a yellow question: are orgs or teams set in the provider YAML? If no, any GitHub user can log in, shown in grey. If yes, OpenShift asks whether the user is a member, checked on GitHub. If yes, the user is logged in and a token is issued, shown in black. If no, the login is refused and no user is created, shown in grey.](../images/openshift-github-oauth/1796024649450-928155296.png)

*Without organizations or teams, anyone with a GitHub account gets a user on your cluster.*

| Setting | Who can log in | When to use it |
|---|---|---|
| Neither organizations nor teams | Anyone with a GitHub account | Almost never, only a throwaway lab |
| organizations: [padhai-labs] | Every member of the organisation | Small companies where all members need the cluster |
| teams: [padhai-labs/platform] | Only members of the listed teams | Most real setups, access tied to team membership |

You can set `organizations` or `teams`, never both in one provider. The organisation also has to allow the app. GitHub restricts third party OAuth App access for organisations by default, which is one more reason to create the app inside the organisation itself, so it is trusted from day one.

---

## 6. Logging In and Giving People Access

In the browser, users click **github** on the login page. The CLI cannot type a GitHub password, so `oc login -u` fails with a pointer to the token page.

```bash
oc login https://api.prod.padhai.example.in:6443 -u inaya-k
```

```plaintext
error: You must obtain an API token by visiting https://oauth-openshift.apps.prod.padhai.example.in/oauth/token/request
```

That page, also reachable from *Copy login command* in the web console, logs the user in through GitHub and shows a ready `oc login --token=sha256~... --server=...` command. After a few people logged in, Inaya checked the users and identities. The output is from Inaya's cluster; IDs will differ.

```bash
oc get identity
oc get users
```

```plaintext
NAME              IDP NAME   IDP USER NAME   USER NAME   USER UID
github:58214793   github     58214793        inaya-k     3f6e9a1c-27b4-4d0e-8c55-91a7d2e4b6f0
github:71093382   github     71093382        ravi-m      b84c2d17-6e3a-4f91-a0d5-5c2e8f7b1d49
NAME      UID                                    FULL NAME     IDENTITIES
inaya-k   3f6e9a1c-27b4-4d0e-8c55-91a7d2e4b6f0   Inaya Khan    github:58214793
ravi-m    b84c2d17-6e3a-4f91-a0d5-5c2e8f7b1d49   Ravi Menon    github:71093382
```

The identity uses GitHub's numeric user ID, which never changes, while the username is the GitHub login. Logging in only proves who someone is. A fresh user has no access to any project. GitHub teams are not copied into OpenShift groups, so Inaya created matching groups and bound roles to them.

```bash
oc adm groups new backend inaya-k ravi-m
oc adm policy add-role-to-group edit backend -n payments
oc adm policy add-role-to-group view backend -n learning-app
```

```plaintext
group.user.openshift.io/backend created
clusterrole.rbac.authorization.k8s.io/edit added: "backend"
clusterrole.rbac.authorization.k8s.io/view added: "backend"
```

> 💡 **GitHub decides who gets in, OpenShift decides what they can do**
> 
> Team membership on GitHub is checked at login time only. Permissions come from OpenShift RBAC on every request. Keep both in step: remove someone from the GitHub team to block new logins, and remove them from the OpenShift group to cut their access right away.

---

## 7. Inaya's Rollout, Step by Step

1. Created the OAuth App inside *padhai-labs* with the callback ending in `/oauth2callback/github`.
2. Stored the client secret in `openshift-config` and added the GitHub provider next to HTPasswd.
3. Logged in through GitHub as a test, then checked `oc get identity`.
4. Created OpenShift groups for platform, backend and contractors, and bound roles per project.
5. Removed the shared `dev` user from the HTPasswd secret and deleted its tokens.
6. Wrote a one page offboarding note: remove from the GitHub team, remove from the OpenShift group, delete the user's tokens.

A month later a contractor's engagement ended. The lead removed them from *padhai-labs/contractors* and Inaya ran `oc adm groups remove-users contractors arjun-dev`, which took under two minutes. When a ConfigMap changed unexpectedly the following week, the audit log showed the real GitHub username straight away, and the question was answered in one Slack message instead of an afternoon of guessing.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenShift never receives the GitHub password, only user details after GitHub signs the user in.
- Reality: without organizations or teams, any GitHub account can log in, so always set one.
- Reality: teams only gate login; roles still come from OpenShift groups and RoleBindings.
- Reality: the CLI works fine through the token request page or Copy login command.

**❌ Cons**

- Myth: GitHub login means OpenShift stores GitHub passwords.
- Myth: a GitHub provider is private to your company by default.
- Myth: GitHub teams automatically become OpenShift groups with permissions.
- Myth: GitHub login makes oc unusable for developers.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No organizations or teams in the YAML | Any GitHub user on the internet can create a user on your cluster | Always list an organisation or teams |
| Callback URL does not match the provider name | GitHub shows a redirect URI mismatch and login stops | End the URL with /oauth2callback/ plus the exact name |
| OAuth App owned by one person | Access breaks when that person leaves or loses admin rights | Create the app inside the organisation |
| Setting both organizations and teams | The provider is invalid and logins through it fail | Pick one; teams for fine control |
| Expecting team removal to end live sessions | The person keeps access until their token expires | Also remove them from OpenShift groups and delete tokens |
| Same username in HTPasswd and GitHub | claim mapping refuses the second login | Remove the old HTPasswd user or rename it first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does GitHub login to OpenShift work? | Authorization code flow, callback at /oauth2callback/name, client secret swap, OpenShift token |
| How do you stop random GitHub users logging in? | organizations or teams in the provider, never both, app owned by the org |
| Do GitHub teams give permissions? | No, they only gate login; RBAC comes from OpenShift groups and bindings |
| Why does oc login -u fail with GitHub? | No password challenge; use the token request page or Copy login command |
| Someone leaves. What do you do? | Remove from GitHub team, remove from OpenShift groups, delete tokens and user |

#### A weak answer and a strong one

> We add GitHub as an identity provider so developers can log in with GitHub.

> I register an OAuth App inside our GitHub organisation with the callback at /oauth2callback/github, store the client secret in openshift-config, and add a GitHub provider limited to specific teams, because without that any GitHub user could log in. Teams only control login, so I map each team to an OpenShift group with RoleBindings. For offboarding we remove the person from both and delete their tokens.

The strong answer shows the security default, separates login from permissions and covers offboarding.

---

## 11. Try This Today

- **Make a free organisation:** on GitHub, create a free organisation and a team called `lab` with yourself in it.
- **Run a cluster:** start OpenShift Local with `crc start`, free with a Red Hat developer account.
- **Register the app:** create an OAuth App in the organisation with callback `https://oauth-openshift.apps-crc.testing/oauth2callback/github`. Your browser reaches it locally, so this works on a laptop.
- **Wire it up:** create the secret, add a GitHub provider with `teams: [your-org/lab]`, log in through the console, and run `oc get identity`.
- **Prove the gate:** remove yourself from the team, log out, and confirm the next login is refused.

---

## 12. Key Takeaways

- The GitHub identity provider lets people log in with GitHub through the OAuth 2.0 code flow, and OpenShift never sees their password.
- The OAuth App callback must end with /oauth2callback/ plus the exact provider name.
- Always set organizations or teams, never both, or any GitHub user can log in.
- Identities use GitHub's numeric user ID; usernames are GitHub logins.
- GitHub decides who can log in, while OpenShift groups and RoleBindings decide what they can do.
- Next up is **OpenID Connect**, which connects OpenShift to providers like Keycloak, Microsoft Entra ID and Okta and can bring group claims along with the login.
