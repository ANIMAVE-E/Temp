# oc login

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oc-login

Aadhya joined the claims platform team at a health insurance company in Pune as a junior DevOps engineer. Eleven developers ran 23 microservices on three OpenShift clusters: dev, UAT and prod. In the first week Aadhya was given a simple job: keep the GitLab deploy pipeline for `claims-api` green. The pipeline logged in to OpenShift with a token that the previous engineer had copied from the web console and pasted into a CI variable.

Every morning around 10 AM the pipeline went red with `error: You must be logged in to the server (Unauthorized)`. Aadhya would copy a fresh token from the console, paste it into GitLab, and rerun. Over three weeks that happened 14 times and cost about 40 minutes a day. Then the security team ran a scan on the shared jump box that 30 engineers used, and found Aadhya's real password sitting in `.bash_history`, from a hurried `oc login -u aadhya -p ...` typed on day two.

Both problems came from the same gap. Aadhya used `oc login` every day without knowing what it actually does, where it stores things, or how long a login lasts. This lesson fills that gap.

![Map of this topic. A black header node, oc login, points to six parts: password and token login, two ways in. Where it is saved, kubeconfig and contexts. whoami and logout, check and clean up. Pipeline logins, service account tokens. Aadhya's broken mornings, fixed properly. And interview questions, what they really ask.](../images/openshift-oc-login/1796027121776-537107278.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What oc login Actually Does

> 💡 **In one line**
> 
> `oc login` proves who you are to an OpenShift cluster, gets an access token back, and saves the server, token and current project in your kubeconfig file so every later `oc` command is sent as you.

OpenShift does not keep a session open for your terminal. Every `oc get`, `oc apply` or `oc logs` is a separate HTTPS call to the API server on port 6443, and every call must carry a credential. `oc login` is the step that gets that credential and writes it to disk.

When you log in with a username and password, `oc` does not send the password with each command. It hands the password once to the cluster's built in **OAuth server**, which checks it against an identity provider such as LDAP, HTPasswd or an OIDC provider like Microsoft Entra ID or Keycloak. If the check passes, the OAuth server issues an **access token** that starts with `sha256~`. By default that token is valid for 24 hours.

![The oc login flow in three rows. Row one: oc login with a username and password goes to the OAuth server, the oauth-openshift route, highlighted in yellow. Row two: the identity provider, LDAP, HTPasswd or OIDC, checks the password, and an access token is issued with the sha256~ prefix, valid for 24 hours, highlighted in yellow. Row three: the token is saved in kubeconfig at ~/.kube/config, and every oc command then sends the bearer token, shown in black.](../images/openshift-oc-login/1796027122440-95491612.png)

*Your password is used once. After that, only the token travels with each request.*

That 24 hour token explains Aadhya's red mornings. The token copied from the console on Monday at 10 AM died on Tuesday at 10 AM, right on schedule.

---

## 2. Logging In With a Username and Password

If your cluster uses a password based identity provider, this is the everyday form. Give the API server URL and let `oc` prompt you.

```bash
oc login https://api.uat.ocp.example.com:6443
```

*The API URL always starts with `api.` and uses port 6443. It is not the web console URL.*

On a cluster that uses an LDAP identity provider the session looks like this. The password is not echoed, and your project list will differ.

```plaintext
Authentication required for https://api.uat.ocp.example.com:6443 (openshift)
Username: aadhya
Password:
Login successful.

You have access to the following projects and can switch between them with 'oc project <projectname>':

  * claims-dev
    claims-uat

Using project "claims-dev".
```

Three useful details hide in that output. The word in brackets, `(openshift)`, is the OAuth realm. The star marks the project you landed in. And if you have access to many projects, `oc` hides the list and simply says how many there are.

You can also pass `-u aadhya` to skip the username prompt. What you should not do is pass `-p` with the password on a shared machine. The full command, password included, lands in your shell history and can show up in the process list while it runs. That is exactly what the security scan found on Aadhya's jump box.

> **Note**
> 
> Running plain `oc login` with no URL reuses the server from your current context. It is handy when a token has expired and you just want to log in again to the same cluster.

---

## 3. Logging In With a Token

Many companies switch off passwords and use single sign on through an OIDC provider. Then the command line cannot show a login page, so you borrow a token from the web console instead.

1. Open the web console and click your name in the top right corner.
2. Choose **Copy login command**. A new tab asks you to sign in through your SSO provider.
3. Click **Display Token**. The page shows a ready made `oc login --token=... --server=...` line.
4. Paste that line into your terminal.

```bash
oc login --token=sha256~Xk3vQ9mZ2bR7tLp0aW8yNc5eHj1sUf4dGi6oKqVxE2M --server=https://api.uat.ocp.example.com:6443
```

*The token is a fake example. A real one is just as long and must be treated like a password.*

```plaintext
Logged into "https://api.uat.ocp.example.com:6443" as "aadhya" using the token provided.

You have access to the following projects and can switch between them with 'oc project <projectname>':

  * claims-dev
    claims-uat

Using project "claims-dev".
```

A console token belongs to you, the person. It carries all your permissions and it expires like any other OAuth token. That makes it fine for your own terminal and wrong for a pipeline, which is the mistake Aadhya inherited.

#### oc login flags at a glance

| Flag | What it does | When you use it |
|---|---|---|
| `-u`, `--username` | Sets the username and skips that prompt | Daily login with a password provider |
| `-p`, `--password` | Passes the password on the command line | Almost never; it leaks into history |
| `--token` | Logs in with an existing bearer token | SSO clusters and pipelines |
| `--server`, `-s` | API server URL, usually port 6443 | Whenever you use a token, or switch clusters |
| `--certificate-authority` | Trusts a CA file for the API certificate | Clusters with a private CA |
| `--insecure-skip-tls-verify` | Skips certificate checks entirely | Throwaway lab clusters only |
| `--kubeconfig` | Writes the login to a specific file | Keeping clusters or pipeline jobs apart |

---

## 4. Where the Login Is Saved: kubeconfig and Contexts

A successful login writes three things into `~/.kube/config`, the same file `kubectl` reads: a **cluster** entry with the server URL, a **user** entry with your token, and a **context** that ties a cluster, a user and a project together. `oc` builds the context name as `project/server/user`.

```bash
oc config get-contexts
```

*Lists every context in your kubeconfig. The star is the one every command uses right now.*

After Aadhya logged in to both dev and UAT, the output looked like this:

```plaintext
CURRENT   NAME                                             CLUSTER                        AUTHINFO                              NAMESPACE
          claims-dev/api-dev-ocp-example-com:6443/aadhya   api-dev-ocp-example-com:6443   aadhya/api-dev-ocp-example-com:6443   claims-dev
*         claims-dev/api-uat-ocp-example-com:6443/aadhya   api-uat-ocp-example-com:6443   aadhya/api-uat-ocp-example-com:6443   claims-dev
```

Notice the trap. Both contexts use a project called `claims-dev`, so a quick glance at the project name does not tell you which cluster you are on. The server part of the context name does. Switch back with `oc config use-context` and the full name, or simply log in again to the other server.

Many engineers keep one file per cluster to avoid mixing them up. Point the `KUBECONFIG` variable at a different file and `oc login` writes there instead.

```bash
export KUBECONFIG=~/.kube/uat
oc login https://api.uat.ocp.example.com:6443
```

*Each terminal can now point at a different cluster without touching ~/.kube/config.*

---

## 5. Checking Who You Are, and Logging Out

Before any change that matters, ask the cluster who it thinks you are. `oc whoami` has a few useful flags.

```bash
oc whoami
oc whoami --show-server
oc whoami --show-context
oc whoami --show-console
```

*Your username, the API server, the active context and the web console URL.*

On Aadhya's UAT login the four commands print this:

```plaintext
aadhya
https://api.uat.ocp.example.com:6443
claims-dev/api-uat-ocp-example-com:6443/aadhya
https://console-openshift-console.apps.uat.ocp.example.com
```

`oc whoami -t` prints your current token. It is useful for a quick `curl` against the API, but anyone who sees it can act as you until it expires, so never paste it into a chat or a ticket.

When you are done on a shared machine, log out. `oc logout` deletes the token on the server, so it stops working everywhere, and removes it from your kubeconfig.

```bash
oc logout
```

```plaintext
Logged "aadhya" out on "https://api.uat.ocp.example.com:6443"
```

---

## 6. TLS Certificates and the Insecure Flag

Most company clusters use certificates signed by an internal CA that your laptop does not trust. The first login then stops and asks a question:

```plaintext
The server uses a certificate signed by an unknown authority.
You can bypass the certificate check, but any data you send to the server could be intercepted by others.
Use insecure connections? (y/n):
```

Typing `y` works, and that is the problem. It writes `insecure-skip-tls-verify: true` into your kubeconfig, and from then on `oc` would happily send your token to anything pretending to be the cluster. The right fix is to get the CA certificate from your platform team and trust it explicitly.

```bash
oc login https://api.uat.ocp.example.com:6443 --certificate-authority=./ocp-ca.crt
```

*The CA file is stored in the kubeconfig cluster entry, so you only pass it once.*

Skipping verification is acceptable on a lab you will throw away tonight, such as OpenShift Local on your laptop. Treat it as a red flag anywhere that holds real data.

---

## 7. Logging In From a Pipeline

A pipeline is not a person, so it should not borrow a person's token. It should log in as a **service account**, a robot identity inside a project with only the permissions the job needs.

![A decision tree for choosing a login method. The black header asks who is logging in. One branch is a person at a terminal, which splits into two yellow options: a password provider, where you run oc login and type at the prompt, and SSO only, where you use Copy login command in the console. The other branch is a pipeline or script, which leads to a yellow service account token stored as a CI secret, and then to the black final step, oc login with the token and its own KUBECONFIG file.](../images/openshift-oc-login/1796027123150-616774445.png)

*People log in as themselves. Pipelines log in as service accounts.*

Here is what Aadhya applied in the `claims-dev` project: a service account, a long lived token secret for it, and a RoleBinding to the built in `edit` role in that one project only.

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: deployer-ci
  namespace: claims-dev
---
apiVersion: v1
kind: Secret
metadata:
  name: deployer-ci-token
  namespace: claims-dev
  annotations:
    kubernetes.io/service-account.name: deployer-ci
type: kubernetes.io/service-account-token
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: deployer-ci-edit
  namespace: claims-dev
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: edit
subjects:
  - kind: ServiceAccount
    name: deployer-ci
    namespace: claims-dev
```

*The Secret type tells the cluster to fill in a token for the named service account.*

```bash
oc apply -f deployer-ci.yaml
oc extract secret/deployer-ci-token -n claims-dev --keys=token --to=-
```

*Prints the token so it can be stored as a masked, protected CI variable. It is never committed to Git.*

If your pipeline can mint its own credentials, `oc create token deployer-ci -n claims-dev --duration=8h` gives a short lived token instead, which is even safer. The cluster may cap the duration you ask for.

The deploy script keeps its login in a private kubeconfig inside the job, so it never touches anyone else's file:

```bash
#!/usr/bin/env bash
set -euo pipefail

: "${OCP_SERVER:?OCP_SERVER is not set}"
: "${OCP_TOKEN:?OCP_TOKEN is not set}"
: "${IMAGE:?IMAGE is not set}"

export KUBECONFIG="${PWD}/.kubeconfig"

oc login --token="${OCP_TOKEN}" --server="${OCP_SERVER}" --certificate-authority=./ocp-ca.crt
oc whoami
oc project claims-dev
oc set image deployment/claims-api claims-api="${IMAGE}"
oc rollout status deployment/claims-api --timeout=180s
```

*ci-login.sh: fails fast if a variable is missing, logs in, confirms the identity and rolls out the new image.*

```yaml
deploy-dev:
  stage: deploy
  image: quay.io/openshift/origin-cli:4.16
  variables:
    IMAGE: "quay.io/claimsco/claims-api:${CI_COMMIT_SHORT_SHA}"
  script:
    - ./ci-login.sh
  rules:
    - if: $CI_COMMIT_BRANCH == "main"
```

*The GitLab job. OCP_SERVER and OCP_TOKEN come from protected CI variables.*

In the job log, `oc whoami` now prints the service account's full name, which is also what the audit log records:

```plaintext
Logged into "https://api.dev.ocp.example.com:6443" as "system:serviceaccount:claims-dev:deployer-ci" using the token provided.

You have one project on this server: "claims-dev"

Using project "claims-dev".
system:serviceaccount:claims-dev:deployer-ci
```

---

## 8. Aadhya's Mornings, Fixed Properly

With the pieces understood, Aadhya cleaned up both problems in one afternoon.

1. **Rotate the leaked password:** changed it in LDAP straight away, removed the line from `~/.bash_history` on the jump box, and asked everyone to stop using `-p`.
2. **Trust the CA:** got `ocp-ca.crt` from the platform team and logged in with `--certificate-authority` instead of answering `y`.
3. **One file per cluster:** set `KUBECONFIG` to `~/.kube/dev`, `~/.kube/uat` or `~/.kube/prod` in separate terminal profiles.
4. **Robot identity for CI:** created `deployer-ci` with `edit` on `claims-dev` only.
5. **Store the token safely:** saved it as a masked, protected GitLab variable and deleted the old personal token with `oc logout`.
6. **Verify every run:** kept `oc whoami` in the script so the log always shows who deployed.

> 💡 **What changed**
> 
> The cluster, the pipeline tool and the commands stayed the same. What changed was matching the identity to the job: people log in as themselves with tokens that expire, and pipelines log in as service accounts with only the access they need. The pipeline then ran green for six straight weeks.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: oc sends a token with each request; the password is used only once.
- Reality: tokens expire, 24 hours by default, so pipelines need their own identity.
- Reality: oc logout revokes the token on the server, not just on your laptop.
- Reality: the API URL with port 6443 is what oc needs, not the console URL.

**❌ Cons**

- Myth: oc stores your password and sends it every time.
- Myth: a token copied from the console is fine for CI forever.
- Myth: closing the terminal logs you out.
- Myth: you log in with the same URL you open in the browser.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using `-p` on a shared box | Password lands in shell history | Let oc prompt you, or use a token |
| Answering `y` to insecure connections | Token can be sent to a fake server | Pass the CA with `--certificate-authority` |
| Personal token in CI | Pipeline breaks when it expires | Use a service account token |
| One kubeconfig for every cluster | Commands hit prod when you meant UAT | Separate files with `KUBECONFIG` |
| Giving the CI account cluster-admin | One leaked token owns the cluster | Bind `edit` in one project only |

---

## 10. Interview Questions on This Topic

OpenShift interviews often start here because the answer shows whether you understand tokens and identities or only copy commands.

| Question | What a strong answer includes |
|---|---|
| What happens when you run oc login? | OAuth server, identity provider, sha256~ token, saved in kubeconfig |
| How long is a login valid? | 24 hours by default, set in the cluster OAuth config |
| How do you log in on an SSO cluster? | Copy login command in the console, then oc login --token |
| How should a pipeline log in? | Service account with a scoped RoleBinding, token as a CI secret |
| How do you know which cluster you are on? | oc whoami --show-server and --show-context |

#### A weak answer and a strong one

> You run oc login with your username and password and then you can run commands.

> oc login sends my credentials once to the cluster OAuth server, which checks them against the identity provider and returns an access token, valid 24 hours by default. oc saves the server, token and project as a context in kubeconfig. For pipelines I never use personal tokens; I create a service account with edit on one project and store its token as a protected CI variable. That fixed a daily 10 AM pipeline failure for my team.

The strong answer explains the token, says where it is stored, separates people from robots and ends with a real result.

---

## 11. Try This Today

You can practise all of this for free in about 30 minutes.

- **Get a cluster:** start the free Developer Sandbox for Red Hat OpenShift with a Red Hat account, or run OpenShift Local on a laptop with enough RAM.
- **Log in with a token:** use Copy login command in the console, then run `oc whoami --show-server`.
- **Read your kubeconfig:** run `oc config get-contexts` and `oc config view --minify` and find the server, user and namespace.
- **Try a second file:** set `KUBECONFIG=/tmp/lab`, log in again, and confirm `~/.kube/config` did not change.
- **Clean up:** run `oc logout`, then any `oc get pods` and read the Unauthorized error.

---

## 12. Key Takeaways

- `oc login` trades your password or SSO session for an access token and saves it in kubeconfig.
- Tokens start with `sha256~` and last 24 hours by default, so expired logins are normal.
- Use the API URL on port 6443, trust the cluster CA, and avoid `-p` and insecure connections.
- `oc whoami --show-server` tells you which cluster you are about to change.
- Pipelines log in with service account tokens scoped to one project, never with personal tokens.
- Next up is **oc project**, which shows how to see, switch and create the projects you work in once you are logged in.
