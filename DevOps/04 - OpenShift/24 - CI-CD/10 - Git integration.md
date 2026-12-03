# Git integration

*OpenShift › CI/CD*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-git-integration

Yuvan was a platform engineer at a health insurance company in Chennai. The claims API and eight other services ran on OpenShift, and their code lived in GitLab. The Tekton pipelines worked, but only when someone clicked **Start** in the console and pasted a branch name. To clone the private repositories, every pipeline used one secret holding the personal access token of a senior developer.

In March that developer left the company. IT disabled the GitLab account on the last working day, the token died with it, and the next morning all nine pipelines failed with `Authentication failed`. Nothing could be built for most of a day, and a fix for claim settlement emails, waiting on about 4,000 customers, slipped by a day. The same month, two merge requests were merged without anyone running the pipeline at all, because reviewers had no way to see test results on the merge request. Yuvan's job was to connect Git and OpenShift properly.

![Map of this topic. A black header node says Git integration and points to six parts. Three directions: code, events and status. Cloning code with the git-clone task. Private repos, using tokens and SSH keys. Pipelines as Code, with the Repository resource and the .tekton folder. Talking back, with checks and comments. And interview questions, what they really ask.](../images/openshift-git-integration/1796032449148-552378768.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Git Integration Means

> 💡 **In one line**
> 
> Git integration is the wiring between your Git host and OpenShift Pipelines that lets pipelines clone private code with proper credentials, start automatically on Git events like pushes and merge requests, and report their result back onto the commit or merge request.

A pipeline that cannot see Git is a script you run by hand. A pipeline that is properly integrated feels invisible: a developer pushes, the pipeline runs, and the result appears where the developer and reviewer are already looking.

This topic sits after Triggers and EventListeners on purpose. Those are the low level Tekton building blocks. Most teams on OpenShift today use **Pipelines as Code**, which ships with Red Hat OpenShift Pipelines and handles events, credentials and status for you.

---

## 2. Three Directions of Traffic

Git integration is really three separate connections. When something breaks, first work out which one.

| Direction | What travels | How it works on OpenShift | Typical failure |
|---|---|---|---|
| Cluster pulls from Git | Source code | git-clone task with a token or SSH key | Authentication failed, host key verification failed |
| Git pushes to cluster | Events: push, MR, comment | Webhook or GitHub App to the PaC controller route | Webhook returns 4xx or times out |
| Cluster reports to Git | Pass or fail status | PaC uses the provider API with a token | Status never appears on the MR |

![Flow in two rows. First row: the Git host, GitLab or GitHub, sends an event such as a push, merge request or comment to the PaC controller in the openshift-pipelines namespace, highlighted in yellow. Second row: the git-clone task, highlighted in yellow, pulls code with a token, then a black node: status is sent back as the result on the merge request.](../images/openshift-git-integration/1796032449879-631388262.png)

*Events come in, code is pulled, status goes back out. Three connections, three sets of permissions.*

---

## 3. Cloning Code With git-clone

OpenShift Pipelines ships a `git-clone` Task in the `openshift-pipelines` namespace. You reference it with the cluster resolver. It clones into a workspace and returns the exact commit it checked out.

```yaml
apiVersion: tekton.dev/v1
kind: Pipeline
metadata:
  name: clone-only
  namespace: claims-ci
spec:
  params:
    - name: repo-url
      type: string
    - name: revision
      type: string
      default: main
  workspaces:
    - name: source
    - name: git-auth
      optional: true
  tasks:
    - name: clone
      taskRef:
        resolver: cluster
        params:
          - name: kind
            value: task
          - name: name
            value: git-clone
          - name: namespace
            value: openshift-pipelines
      params:
        - name: URL
          value: $(params.repo-url)
        - name: REVISION
          value: $(params.revision)
        - name: DEPTH
          value: "1"
      workspaces:
        - name: output
          workspace: source
        - name: basic-auth
          workspace: git-auth
```

*DEPTH 1 makes a shallow clone, which is faster for large repos. The basic-auth workspace is optional, so the same pipeline works for public repos.*

Parameter names on the shipped tasks can change between versions, so check yours before you write YAML:

```bash
tkn task describe git-clone -n openshift-pipelines
oc get taskrun -n claims-ci -l tekton.dev/pipelineTask=clone \
  --sort-by=.metadata.creationTimestamp -o name | tail -1
```

*The first command lists the task's parameters, workspaces and results. The second prints the newest TaskRun of the clone step.*

After a run, the clone results tell you exactly what was built. On Yuvan's cluster, reading them looked like this; your names and hashes will differ:

```bash
oc get taskrun clone-only-run-7xk2p-clone -n claims-ci -o jsonpath='{.status.results}{"\n"}'
```

```plaintext
[{"name":"COMMIT","type":"string","value":"9e41c7b2d58a0f3c6e17b94a2d0c58f1e3a7b609"},{"name":"URL","type":"string","value":"https://gitlab.com/example-insurer/claims-api"},{"name":"COMMITTER_DATE","type":"string","value":"1764324812"}]
```

COMMIT is the value later tasks use to tag images, so every image can be traced to one commit.

---

## 4. Private Repositories: Tokens and SSH Keys

Yuvan's first rule was simple: no personal tokens. Pipelines use a **bot account** or a **deploy key** that belongs to the team, not to a person.

#### Option 1: a token in a basic-auth workspace

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: git-basic-auth
  namespace: claims-ci
type: Opaque
stringData:
  .gitconfig: |
    [credential "https://gitlab.com"]
      helper = store
  .git-credentials: |
    https://claims-ci-bot:REPLACE_WITH_TOKEN@gitlab.com
```

*The git-clone task copies these two files into the step's home folder. Use a GitLab project or group access token with read_repository scope for cloning.*

#### Option 2: an SSH deploy key

```bash
ssh-keygen -t ed25519 -N "" -C claims-ci -f ./deploy_key
ssh-keyscan gitlab.com > known_hosts
oc create secret generic git-ssh -n claims-ci \
  --from-file=id_ed25519=./deploy_key \
  --from-file=known_hosts=./known_hosts
```

*Add deploy_key.pub to the repo as a read only deploy key, then pass git-ssh to the ssh-directory workspace of git-clone. Delete the local private key once the secret exists.*

#### Option 3: an annotated secret on the service account

Tekton also reads any secret of type `kubernetes.io/basic-auth` or `kubernetes.io/ssh-auth` that carries an annotation like `tekton.dev/git-0: https://gitlab.com` and is linked to the run's service account with `oc secrets link pipeline <secret>`. It works, but workspaces make it clearer which task gets which credential.

| Method | Good for | Watch out for |
|---|---|---|
| Token in basic-auth workspace | HTTPS clones, GitLab and GitHub | Token expiry dates; scope it to read only |
| SSH deploy key | One repo, read only access | One key per repo; known_hosts must be correct |
| Annotated secret on service account | Many tasks needing the same Git access | Every task in the run gets the credential |
| Pipelines as Code git_auth_secret | Runs started by PaC | Created per run and cleaned up for you |

---

## 5. Pipelines as Code: Events Without Clicking Start

Pipelines as Code connects a Git repository to a namespace. On GitHub the easiest path is the GitHub App, set up with `tkn pac bootstrap`. On GitLab and Bitbucket you use a webhook plus a token. Yuvan's company used GitLab, so the Repository resource looked like this:

```yaml
apiVersion: pipelinesascode.tekton.dev/v1alpha1
kind: Repository
metadata:
  name: claims-api
  namespace: claims-ci
spec:
  url: https://gitlab.com/example-insurer/claims-api
  git_provider:
    url: https://gitlab.com
    secret:
      name: gitlab-webhook-config
      key: provider.token
    webhook_secret:
      name: gitlab-webhook-config
      key: webhook.secret
```

*provider.token is a GitLab token with api scope, so PaC can post status. webhook.secret is a random string that GitLab sends with each event.*

```bash
oc create secret generic gitlab-webhook-config -n claims-ci \
  --from-literal=provider.token="$GITLAB_TOKEN" \
  --from-literal=webhook.secret="$(openssl rand -hex 20)"
oc get route pipelines-as-code-controller -n openshift-pipelines -o jsonpath='{.spec.host}{"\n"}'
```

```plaintext
secret/gitlab-webhook-config created
pipelines-as-code-controller-openshift-pipelines.apps.ocp.example.in
```

*Sample output; your cluster domain will differ. This host, with https in front, is the URL you give GitLab.*

In GitLab, add a project webhook pointing at that URL with the same secret token, and tick push events, merge request events and comments. `tkn pac create repository` can do these steps interactively if you prefer.

Then the pipeline itself goes in the app repo at `.tekton/merge-request.yaml`:

```yaml
apiVersion: tekton.dev/v1
kind: PipelineRun
metadata:
  name: claims-api-mr
  annotations:
    pipelinesascode.tekton.dev/on-event: "[pull_request]"
    pipelinesascode.tekton.dev/on-target-branch: "[main]"
    pipelinesascode.tekton.dev/max-keep-runs: "5"
spec:
  pipelineRef:
    name: clone-only
  params:
    - name: repo-url
      value: "{{ repo_url }}"
    - name: revision
      value: "{{ revision }}"
  workspaces:
    - name: source
      volumeClaimTemplate:
        spec:
          accessModes:
            - ReadWriteOnce
          resources:
            requests:
              storage: 1Gi
    - name: git-auth
      secret:
        secretName: "{{ git_auth_secret }}"
```

*On GitLab, pull_request matches merge requests. The double brace values come from the event.*

| Variable | What it holds |
|---|---|
| {{ repo_url }} | The repository URL |
| {{ revision }} | The commit SHA that triggered the run |
| {{ source_branch }} and {{ target_branch }} | The branches of the merge request |
| {{ pull_request_number }} | The MR or PR number |
| {{ git_auth_secret }} | A secret PaC creates for this run to clone private code |
| {{ sender }} | The user who caused the event |

---

## 6. Talking Back: Status and Comments

Once PaC runs a pipeline, it posts the result back to the commit and the merge request, so reviewers see a pass or fail without opening OpenShift. People can also steer runs with comments on the merge request:

- **/retest:** runs the pipelines for this merge request again.
- **/test claims-api-mr:** runs only the named PipelineRun.
- **/ok-to-test:** lets an allowed user approve a run for a contributor who is not trusted yet.
- **/cancel:** stops a running pipeline.

![Decision flow from top to bottom. A merge request is opened by any contributor. A yellow decision asks: is the author allowed, as a project member or listed in the OWNERS file? If no, a grey node says the run waits until someone comments /ok-to-test, which then leads to the run. If yes, the PipelineRun starts from the .tekton folder. Finally a black node: status on the merge request, passed or failed.](../images/openshift-git-integration/1796032450782-524013598.png)

*Untrusted authors cannot run code on your cluster until a trusted person agrees.*

> **Note**
> 
> That permission check matters. A pipeline runs whatever is in the merge request, including changes to the .tekton folder. Without it, anyone who can open a merge request could run code in your namespace with your secrets.

---

## 7. Yuvan's Setup, Replayed Properly

Yuvan rolled the change out over two weeks:

1. **Bot identity:** a GitLab group access token for a service bot replaced the departed developer's token, with an expiry reminder 30 days ahead in the team calendar.
2. **Read only cloning:** each pipeline got its own basic-auth workspace secret with read_repository scope.
3. **Events:** a Repository resource and webhook per service, pointing at the PaC controller route.
4. **Pipelines in Git:** each repo got a `.tekton/merge-request.yaml` and a push pipeline for main.
5. **Gate merges:** GitLab was set so merge requests can only merge when the pipeline succeeds.
6. **Trust rules:** an OWNERS file listed who can approve runs from outside contributors.

Three months later, another senior developer left. Nothing broke, because no pipeline depended on a person. Every merge request showed its pipeline result within about 8 minutes, and untested merges dropped to zero, because GitLab simply refused them.

> 💡 **What changed**
> 
> The pipelines were the same Tekton code as before. What changed was the wiring: credentials owned by the team, events that start runs automatically, and results that land on the merge request where decisions are made.

---

## 8. Common Myths

**✅ Pros**

- Reality: a bot account or deploy key survives people leaving the company.
- Reality: PaC posts status to the MR, so reviewers never need console access.
- Reality: an ssh-keyscan known_hosts file keeps host key checking on and safe.
- Reality: PaC checks who opened the MR before running anything.

**❌ Cons**

- Myth: a senior developer's personal token is fine for pipelines.
- Myth: you must open the OpenShift console to see if a pipeline passed.
- Myth: turning off SSL or host key checks is the quick way to fix clone errors.
- Myth: any merge request should run the pipeline automatically.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using a personal access token | Pipelines break when the person leaves | Use a bot, group token or deploy key |
| Giving the clone token write or api scope | A leak lets attackers change code | read_repository for clones; api only for the PaC status token |
| Setting SSL_VERIFY to false | Clones can be intercepted | Add the internal CA with the ssl-ca-directory workspace |
| Skipping the webhook secret | Anyone can send fake events to start runs | Always set webhook.secret on both sides |
| Committing tokens into .tekton files | Secrets end up in Git history | Use secrets and {{ git_auth_secret }} |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does a Tekton pipeline clone a private repo? | git-clone task with a basic-auth or ssh-directory workspace, or annotated secrets |
| How do Git events start pipelines on OpenShift? | Pipelines as Code with a GitHub App or webhook, or Triggers with an EventListener |
| What does the Repository resource do? | Links a Git repo to the namespace where its pipelines run |
| How do you stop untrusted MRs running code? | PaC permission checks, OWNERS file, /ok-to-test |
| Why use a bot account? | Credentials should not depend on any one person |

#### A weak answer and a strong one

> We put a Git token in a secret and the pipeline uses it to clone the code.

> We use Pipelines as Code. For GitLab there is a Repository resource with a webhook and a token that only posts status. Cloning uses a read only group token through the basic-auth workspace of git-clone, and PaC creates a per run secret for merge requests. Results show on the MR and merges are blocked until the pipeline passes. We moved off a personal token after it broke every build the day its owner left.

The strong answer separates the three directions of traffic, names real resources and explains why the design changed, which shows hands on experience.

---

## 11. Try This Today

Connect a repository to OpenShift Pipelines for free in about 40 minutes.

- **Get a cluster:** use the free Developer Sandbox for Red Hat OpenShift, which includes OpenShift Pipelines.
- **Make a private repo:** on GitHub or GitLab, with a small app and a read only deploy key or fine grained token.
- **Clone it:** create the `git-basic-auth` secret and the `clone-only` Pipeline from this lesson, then start it with `tkn pipeline start clone-only --showlog` and pass the secret as the git-auth workspace.
- **Read the result:** check the COMMIT result with `oc get taskrun` and match it to the commit in Git.
- **Break it:** remove the secret and read the exact error, so you recognise it when it happens for real.

---

## 12. Key Takeaways

- Git integration is three connections: cloning code, receiving events and reporting status.
- The git-clone task from the openshift-pipelines namespace clones a commit and returns its SHA.
- Use bot tokens or deploy keys with the smallest scope, never a person's token.
- Pipelines as Code links a repo to a namespace and runs PipelineRuns from the .tekton folder.
- Status on the MR, plus a merge rule, makes skipping the pipeline impossible.
- Next up is **CI pipelines**, which builds on this wiring to lint, test and build every merge request automatically.
