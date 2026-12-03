# Git triggers

*OpenShift › OpenShift Builds*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-git-triggers

Esha was a DevOps engineer at a logistics company in Hyderabad that tracks around 80,000 parcels a day. The tracking platform had 11 services on OpenShift, built with BuildConfigs. Builds were started by an old Jenkins job that polled the company's self hosted GitLab every 10 minutes and ran `oc start-build` when it saw a new commit.

The poller had three problems. A fix pushed at 10:01 might not start building until 10:10, so hotfixes routinely waited 7 to 9 minutes before anything happened. The Jenkins server existed only for this job and cost about ₹14,000 a month on EC2. And twice a month the poller silently died, so nothing built at all until a developer complained. Esha's plan was simple: let GitLab call OpenShift directly on every push. The first attempt failed with a 403, and this lesson walks through getting it right.

![Map of this topic. A black header node says Git triggers and points to six parts. How it works: push, POST, build. URLs and secrets, using the WebHookSecretKey. Wiring the Git host, GitHub and GitLab. Generic webhooks with curl and CI jobs. Fixing failures: 403, branch and network. And interview questions, what they really ask.](../images/openshift-git-triggers/1796026072828-939579441.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Git Trigger Is

> 💡 **In one line**
> 
> A Git trigger is a webhook trigger on an OpenShift BuildConfig: your Git host sends an HTTP POST to a secret URL on the OpenShift API server whenever code is pushed, and OpenShift starts a build of the exact commit that was pushed.

Instead of OpenShift asking Git "anything new?" every few minutes, Git tells OpenShift the moment something changes. That push model is faster and cheaper than polling, and it carries details like the commit ID, the author and the commit message, which end up recorded on the Build.

OpenShift supports four webhook trigger types:

- **GitHub:** understands GitHub push event payloads.
- **GitLab:** understands GitLab push event payloads.
- **Bitbucket:** understands Bitbucket push payloads.
- **Generic:** accepts a simple JSON payload, or none at all, from any caller: a CI job, a script or an internal tool.

---

## 2. How a Push Becomes a Build

![Flow from a push to a build in two rows. First row: git push to the main branch, then the Git host POSTs a JSON payload, then the webhook endpoint on the API server, highlighted in yellow. Second row: checks for access, secret and branch, highlighted in yellow, then a new Build called tracking-api-42, shown in black.](../images/openshift-git-triggers/1796026073590-837486717.png)

*The Git host does the calling. OpenShift only listens on a URL and checks every call.*

Each BuildConfig gets its own webhook URL per trigger type. The URL has a fixed shape:

```plaintext
https://<api-server>:6443/apis/build.openshift.io/v1/namespaces/<project>/buildconfigs/<name>/webhooks/<secret>/<type>
```

*The type at the end is github, gitlab, bitbucket or generic.*

Notice where the secret sits: inside the URL path. Anyone who knows the full URL can start builds of that BuildConfig, so treat the whole URL like a password. It goes into the Git host's webhook settings and nowhere else.

---

## 3. Secrets and the BuildConfig YAML

Esha kept the webhook secret in a Kubernetes Secret instead of writing it inline. First the Secret, with a random value:

```bash
oc create secret generic tracking-api-webhook \
  --from-literal=WebHookSecretKey="$(openssl rand -hex 20)" -n logistics-dev
```

*The key name WebHookSecretKey is required. OpenShift reads the value from that key.*

Then the BuildConfig, with a GitLab trigger and a generic trigger that both use it:

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: tracking-api
  namespace: logistics-dev
spec:
  runPolicy: SerialLatestOnly
  source:
    type: Git
    git:
      uri: https://gitlab.example.in/shipfast/tracking-api.git
      ref: main
    sourceSecret:
      name: gitlab-deploy-token
  strategy:
    type: Docker
    dockerStrategy:
      dockerfilePath: Dockerfile
  output:
    to:
      kind: ImageStreamTag
      name: tracking-api:latest
  triggers:
    - type: GitLab
      gitlab:
        secretReference:
          name: tracking-api-webhook
    - type: Generic
      generic:
        secretReference:
          name: tracking-api-webhook
        allowEnv: true
```

- **git.ref: main:** the branch this BuildConfig builds. Webhook pushes to any other branch are ignored.
- **sourceSecret:** the credentials OpenShift uses to *clone* the private repo. This is a different secret from the webhook secret, which only protects the trigger URL.
- **gitlab.secretReference:** the webhook secret for the GitLab trigger.
- **allowEnv: true:** lets a generic webhook caller pass environment variables into the build. Leave it off unless you need it.

> **Note**
> 
> Mixing up the two secrets is the most common confusion with Git triggers. The **webhook secret** lets Git call OpenShift. The **source secret** lets OpenShift call Git. A working webhook with a missing source secret still gives you a failed build at the clone step.

---

## 4. Wiring the Webhook into GitLab and GitHub

Get the real URL. `oc describe bc` prints it with `<secret>` as a placeholder, so build the full URL yourself:

```bash
SECRET=$(oc get secret tracking-api-webhook -n logistics-dev \
  -o jsonpath='{.data.WebHookSecretKey}' | base64 -d)
API=$(oc whoami --show-server)
echo "${API}/apis/build.openshift.io/v1/namespaces/logistics-dev/buildconfigs/tracking-api/webhooks/${SECRET}/gitlab"
```

#### In GitLab

1. Open the project, then **Settings**, then **Webhooks**, and add a new webhook.
2. Paste the URL ending in `/gitlab`.
3. Under Trigger, tick **Push events**. You can also set a branch filter for main.
4. Keep **SSL verification** on if the API certificate is trusted. Turn it off only for a lab cluster with a self signed certificate.
5. Save, then use **Test** with a push event and check the result under Recent events.

#### In GitHub

Under the repository **Settings**, then **Webhooks**, add a webhook with the URL ending in `/github`, content type `application/json`, and "Just the push event". The secret is already in the URL, so the separate secret field on the form is not what OpenShift checks.

| Git host | URL suffix | Event to send | BuildConfig trigger type |
|---|---|---|---|
| GitHub | /github | Push | GitHub |
| GitLab | /gitlab | Push events | GitLab |
| Bitbucket | /bitbucket | Repository push | Bitbucket |
| Anything else | /generic | Any HTTP POST | Generic |

---

## 5. Esha's 403 and How It Was Fixed

The first test push from GitLab came back red. Recent events showed HTTP 403, and the response body explained why:

```plaintext
{
  "kind": "Status",
  "apiVersion": "v1",
  "status": "Failure",
  "message": "buildconfigs.build.openshift.io \"tracking-api\" is forbidden: User \"system:anonymous\" cannot create resource \"buildconfigs/webhooks\" in API group \"build.openshift.io\" in the namespace \"logistics-dev\"",
  "reason": "Forbidden",
  "code": 403
}
```

GitLab calls the URL without logging in, so OpenShift sees it as `system:anonymous`. Recent OpenShift 4 releases no longer let unauthenticated callers reach build webhooks by default on new clusters. An admin can allow it for one project with a RoleBinding to the `system:webhook` cluster role:

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: webhook-access-unauthenticated
  namespace: logistics-dev
  annotations:
    rbac.authorization.kubernetes.io/autoupdate: "true"
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: system:webhook
subjects:
  - apiGroup: rbac.authorization.k8s.io
    kind: Group
    name: system:unauthenticated
```

*Scoped to one namespace. The secret in the URL is still checked on every call.*

After `oc apply -f` on that file, the next test returned 200 and a build appeared within seconds.

![Decision flow for a webhook call, top to bottom. A webhook call arrives as a POST to the buildconfigs URL. First check, highlighted in yellow: is the caller allowed through the system:webhook role? If no, 403 Forbidden for system:anonymous, in grey. If yes, second check: does the secret match the WebHookSecretKey? If no, rejected and no build created. If yes, third check: does the branch match the ref, for example refs/heads/main? If no, skipped, the call is OK but there is no build. If yes, the build starts at the pushed commit, shown in black.](../images/openshift-git-triggers/1796026074269-824861044.png)

*Three gates in order. Only a call that passes all three creates a build.*

---

## 6. Generic Webhooks for Everything Else

A generic webhook accepts a POST from anything. With no body, it builds the latest commit on the configured ref. With a JSON body, it can name a specific commit, which then shows on the Build.

```json
{
  "git": {
    "uri": "https://gitlab.example.in/shipfast/tracking-api.git",
    "ref": "main",
    "commit": "c4e9b21",
    "author": {
      "name": "Esha Reddy",
      "email": "esha@example.in"
    },
    "message": "Add retry to courier callback"
  },
  "env": [
    {
      "name": "BUILD_REASON",
      "value": "release-cut"
    }
  ]
}
```

*payload.json. The env list is honoured only when allowEnv is true on the trigger.*

```bash
curl -sk -X POST -H "Content-Type: application/json" --data @payload.json \
  "${API}/apis/build.openshift.io/v1/namespaces/logistics-dev/buildconfigs/tracking-api/webhooks/${SECRET}/generic"
oc get builds -n logistics-dev -w
```

*Call the generic webhook and watch the build appear. Drop -k once the API certificate is trusted on the machine.*

On Esha's cluster the watch printed this; your build numbers will differ:

```plaintext
NAME              TYPE     FROM          STATUS    STARTED         DURATION
tracking-api-41   Docker   Git@9a0f7d2   Complete  2 hours ago     1m48s
tracking-api-42   Docker   Git@c4e9b21   Running   3 seconds ago
```

> 💡 **Where generic webhooks shine**
> 
> If GitHub.com cannot reach your API server because the cluster sits on a private network, a CI job running inside the network can call the generic URL instead. The same pattern works for a release portal button or a nightly rebuild script.

---

## 7. Common Myths

**✅ Pros**

- Reality: the secret in the URL path is what OpenShift checks, so the URL itself is the credential.
- Reality: pushes to branches other than the BuildConfig ref are accepted but build nothing.
- Reality: the webhook secret and the source clone secret are two separate things.
- Reality: the Git host must be able to reach the API server over the network.

**❌ Cons**

- Myth: the secret field in the GitHub webhook form is what protects the build.
- Myth: every push to any branch starts a build.
- Myth: once the webhook works, private repos clone automatically.
- Myth: GitHub.com can call any cluster, even one on a private network.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pasting the URL with the secret placeholder still in it | Every call fails and no build starts | Read WebHookSecretKey from the Secret and build the real URL |
| Using the /github URL in GitLab | The payload is not understood and nothing builds | Match the URL suffix to the Git host |
| Leaving git.ref empty or on the wrong branch | Pushes to the intended branch are skipped | Set git.ref explicitly, for example main |
| Sharing the webhook URL in chat or tickets | Anyone can trigger builds and burn cluster CPU | Treat it like a password and rotate the Secret if leaked |
| Granting system:webhook to unauthenticated users cluster wide | Every project's webhooks become reachable | Bind it per namespace only where needed |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Which webhook triggers does OpenShift support? | GitHub, GitLab, Bitbucket and Generic, each with its own URL suffix |
| How is a webhook call authenticated? | The secret in the URL path, read from WebHookSecretKey, plus RBAC on the webhooks subresource |
| Why did a push not start a build? | Branch mismatch with git.ref, wrong suffix, 403 for system:anonymous, network reachability |
| Webhook secret vs source secret? | One lets Git call OpenShift, the other lets OpenShift clone Git |
| When would you use a generic webhook? | CI inside a private network, scripts, portals, or passing a commit and env vars |

#### A weak answer and a strong one

> You add the webhook URL to GitHub and then builds happen automatically.

> I add a GitHub or GitLab trigger with a secretReference to a Secret holding WebHookSecretKey, take the URL from oc describe bc with the real secret filled in, and register it for push events. OpenShift checks RBAC on buildconfigs/webhooks, the secret and the branch against git.ref. When a GitLab hook returned 403 for system:anonymous on a newer cluster, I added a namespace scoped RoleBinding to system:webhook, and for repos that cannot reach the API we call the generic webhook from CI.

The strong answer shows the full path of a call and a real failure the candidate debugged.

---

## 10. Esha's Rollout

With one service working, Esha moved the other ten in a single morning.

1. Create one webhook Secret per BuildConfig with a fresh random value.
2. Add GitLab and Generic triggers with secretReference in YAML and apply them.
3. Apply the namespace scoped RoleBinding for system:webhook in each project that needs it.
4. Register each URL in GitLab with Push events and a main branch filter.
5. Push an empty commit with `git commit --allow-empty -m "test hook"` and watch `oc get builds -w`.
6. Switch off the Jenkins poller once all 11 services built from hooks for a week.

Builds now start about three seconds after a push instead of up to ten minutes later. The Jenkins server was shut down, saving roughly ₹14,000 a month, and there is no poller left to die quietly.

---

## 11. Try This Today

On the free Developer Sandbox for Red Hat OpenShift, whose API is reachable from the internet, this takes about 30 minutes.

- **Fork a sample:** fork `https://github.com/sclorg/nodejs-ex` to your own GitHub account.
- **Create the app:** `oc new-app nodejs~https://github.com/<you>/nodejs-ex.git --name=hooks`.
- **Get the URL:** run `oc describe bc/hooks`, then read the secret from the BuildConfig or its Secret and build the full GitHub URL.
- **Register it:** add the webhook in your fork with content type application/json and push events only.
- **Test:** push a commit to the default branch, then to a new branch, and compare `oc get builds` after each.

---

## 12. Key Takeaways

- Git triggers are webhook triggers: the Git host POSTs to a secret URL and OpenShift builds the pushed commit.
- Use secretReference to a Secret with the key WebHookSecretKey, and treat the whole URL as a password.
- A call must pass RBAC, the secret check and the branch check before a build starts.
- A 403 for system:anonymous means webhook access is not granted in that namespace.
- Generic webhooks cover CI jobs, scripts and clusters that the Git host cannot reach.
- Next up is **Image change triggers**, which rebuild your images automatically when a builder or base image gets a security fix.
