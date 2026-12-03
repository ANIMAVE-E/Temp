# OpenShift CLI (oc)

*OpenShift › OpenShift Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openshift-cli-oc

Aarav worked in the platform support team of a general insurance company in Pune. The claims API ran on OpenShift in three projects: `claims-dev`, `claims-uat` and `claims-prod`. Every Thursday Aarav released a new image tag by clicking through the web console: open the project, find the Deployment, edit the YAML, save, then refresh the Topology view until the pods turned blue. One release across three projects took about 35 minutes.

Then one Thursday the console tab Aarav was using was still pointed at `claims-prod` when the UAT change went in. An untested image reached production, and 1,200 customers saw failed claim uploads for 18 minutes before anyone noticed. The team lead asked a simple question in the review: why was a person clicking through YAML at all? Aarav had `oc` installed but had only ever used it to copy a login command. This lesson is what Aarav learnt in the following two weeks.

![Map of this topic. A black header node reads OpenShift CLI (oc) and points to six parts. What oc is, kubectl plus extras. Daily commands, get, logs and rsh. Install and log in, tokens and kubeconfig. Scripting a release, Aarav's Thursday fix. Projects, know where you are. Interview questions, what they ask.](../images/openshift-openshift-cli-oc/1796033117105-427354666.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the oc CLI Actually Is

> 💡 **In one line**
> 
> `oc` is the official OpenShift command line client: it contains everything `kubectl` can do, and adds OpenShift commands for logging in, projects, builds, routes and cluster administration.

Under the hood, `oc` and the web console do the same thing. Both send HTTPS requests to the OpenShift API server. The console turns your clicks into API calls; `oc` turns your typed commands into API calls. A command is just text, so it can be reviewed, repeated and run by a pipeline.

Red Hat builds `oc` from the same Kubernetes client code that `kubectl` uses, so `oc get`, `oc apply`, `oc describe` and `oc logs` behave exactly like their `kubectl` twins. The difference is the extra commands, which you will meet in section 6.

> The console is great for looking. The CLI is how you change things safely and repeatably.

---

## 2. Installing oc and Checking the Version

`oc` is a single binary with no runtime to install. There are three common ways to get it.

- **From your own cluster:** in the web console, click the question mark icon at the top right and choose *Command Line Tools*. The download matches your cluster version, which is the safest choice.
- **From the Red Hat mirror:** the public mirror at `mirror.openshift.com` has `openshift-client-linux.tar.gz`, plus macOS and Windows builds, under `/pub/openshift-v4/clients/ocp/`.
- **From a package manager:** on a Mac, `brew install openshift-cli`. On a subscribed RHEL machine, `sudo dnf install openshift-clients`.

```bash
curl -sSLO https://mirror.openshift.com/pub/openshift-v4/clients/ocp/stable/openshift-client-linux.tar.gz
tar -xzf openshift-client-linux.tar.gz oc kubectl
sudo mv oc kubectl /usr/local/bin/
oc version --client
```

*Download the latest stable Linux client, extract the oc and kubectl binaries from the archive, and put them on your PATH.*

On a laptop with the 4.20 client the output looks like this; your version numbers will differ. Run `oc version` without `--client` after logging in and it also prints the server and Kubernetes versions.

```plaintext
Client Version: 4.20.4
Kustomize Version: v5.6.0
```

> **Note**
> 
> Keep your client within one minor version of the cluster. A 4.14 client talking to a 4.20 cluster mostly works, but newer fields and commands can behave oddly, and support engineers will ask you to upgrade the client first.

---

## 3. Logging In: Tokens, Contexts and the kubeconfig File

Every `oc` command needs two things: the API server address and proof of who you are. `oc login` gets both and saves them in `~/.kube/config`, the same kubeconfig file `kubectl` reads. If the `KUBECONFIG` environment variable is set, that file is used instead.

Most company clusters log in through single sign on, so a username and password on the command line will not work. Instead, open the console, click your name at the top right, choose *Copy login command*, sign in, and copy the token command it displays.

```bash
oc login --token=sha256~REDACTED --server=https://api.ins-ocp.example.com:6443
oc whoami
oc whoami --show-server
```

*The token starts with sha256~ on OpenShift. Treat it like a password: it works until it expires or you run oc logout.*

The output looks like this when Aarav logs in; projects and names will be your own.

```plaintext
Logged into "https://api.ins-ocp.example.com:6443" as "aarav.k" using the token provided.

You have access to the following projects and can switch between them with 'oc project <projectname>':

  * claims-dev
    claims-prod
    claims-uat

Using project "claims-dev".
aarav.k
https://api.ins-ocp.example.com:6443
```

Here is what really happens behind one simple command.

![Path of one oc command in two rows. Top row: you type oc get pods, then oc reads the kubeconfig file for the server, token and current project, then sends an HTTPS request to the API server on port 6443, highlighted in yellow. Bottom row: authentication checks whether the token is valid, highlighted in yellow, then the RBAC check asks whether this user may list pods, and finally the answer is printed as a table in the terminal.](../images/openshift-openshift-cli-oc/1796033118178-878675372.png)

*oc never talks to nodes or pods directly. Everything goes through the API server, which checks the token and then your permissions.*

Each login creates a **context** in kubeconfig: a named combination of cluster, user and project. If you work with more than one cluster, `oc config get-contexts` lists them and `oc config use-context` switches between them.

---

## 4. Projects: Always Know Where You Are

A **project** is an OpenShift namespace with extra metadata and access rules. Every namespaced command you run lands in the current project unless you say otherwise. That is exactly how Aarav's UAT change reached production.

| Command | What it does | When to use it |
|---|---|---|
| oc project | Prints the current project and server | Before any change, every single time |
| oc projects | Lists every project you can access | After login, or when a name escapes you |
| oc project claims-uat | Switches the current project in kubeconfig | Interactive work at your own terminal |
| oc new-project demo-aarav | Creates a project, if your role allows it | Personal sandboxes and labs |
| oc get pods -n claims-prod | Runs one command in another project without switching | Scripts, runbooks and anything touching prod |

The `-n` flag is the habit that saves careers. A script that says `-n claims-uat` on every line cannot accidentally hit production because someone switched project in another terminal. Remember that every terminal on your laptop shares the same kubeconfig, so `oc project` in one window changes the current project in all of them.

---

## 5. Everyday Commands You Will Run Daily

These come straight from Kubernetes and work the same as with `kubectl`. The outputs are from an OpenShift 4.20 cluster; pod names will differ on yours.

#### What is running?

```bash
oc get pods -n claims-uat
oc get deploy,svc,route -n claims-uat
```

```plaintext
NAME                          READY   STATUS    RESTARTS   AGE
claims-api-6d9f7c8b5d-4xk2p   1/1     Running   0          2m11s
claims-api-6d9f7c8b5d-9tq7w   1/1     Running   0          2m03s
```

#### Why is a pod unhappy?

```bash
oc describe pod claims-api-6d9f7c8b5d-4xk2p -n claims-uat
oc logs deployment/claims-api -n claims-uat --tail=50
oc logs claims-api-6d9f7c8b5d-4xk2p -n claims-uat --previous
```

*describe shows events such as failed image pulls or failed probes. logs --previous shows the log of the crashed container before its restart.*

#### Get inside a running container

```bash
oc rsh -n claims-uat deployment/claims-api
oc exec -n claims-uat deployment/claims-api -- env
```

*oc rsh opens a remote shell in the first container of a pod picked from the Deployment. oc exec runs one command and exits.*

#### Roll out and roll back

```bash
oc rollout status deployment/claims-api -n claims-uat --timeout=180s
oc rollout history deployment/claims-api -n claims-uat
oc rollout undo deployment/claims-api -n claims-uat
```

```plaintext
Waiting for deployment "claims-api" rollout to finish: 1 of 2 updated replicas are available...
deployment "claims-api" successfully rolled out
```

---

## 6. Commands Only oc Has

This is where `oc` earns its place on top of `kubectl`. These commands understand OpenShift objects like Routes, BuildConfigs and ImageStreams.

| oc command | What it does | Nearest kubectl way |
|---|---|---|
| oc login / oc logout | Gets or revokes an OAuth token for the cluster | Edit kubeconfig by hand or use a plugin |
| oc new-app  | Creates a build, image stream, Deployment and Service in one go | Write and apply several YAML files |
| oc expose svc/claims-api | Creates a Route so the app gets a public hostname | Write an Ingress YAML |
| oc start-build claims-api --follow | Starts a build and streams its log | None, builds are OpenShift objects |
| oc debug node/worker-1 | Starts a debug pod on a node with the host filesystem at /host | kubectl debug node/worker-1 |
| oc adm top pods | Shows CPU and memory use of pods | kubectl top pods |
| oc adm must-gather | Collects cluster data for a Red Hat support case | None |
| oc policy add-role-to-user edit priya -n claims-dev | Grants a role in one project | kubectl create rolebinding |

Two quick ones save time every day: `oc status` prints a short human summary of the current project, and `oc explain route.spec.tls` explains any field of any object straight from the cluster's API schema, so you do not need to search the web for YAML field names.

---

## 7. Scripting a Release With oc

Aarav's fix was not a smarter person clicking faster. It was a small script that does the same five steps every time, in whichever project is named on the command line, and refuses to guess.

```bash
#!/usr/bin/env bash
set -euo pipefail

PROJECT="${1:?usage: release.sh <project> <tag>}"
TAG="${2:?usage: release.sh <project> <tag>}"
APP="claims-api"
IMAGE="quay.io/acme-insure/${APP}:${TAG}"

oc whoami >/dev/null
echo "Releasing ${IMAGE} to ${PROJECT} on $(oc whoami --show-server)"

oc set image "deployment/${APP}" "${APP}=${IMAGE}" -n "${PROJECT}"

if ! oc rollout status "deployment/${APP}" -n "${PROJECT}" --timeout=180s; then
  echo "Rollout failed, rolling back"
  oc rollout undo "deployment/${APP}" -n "${PROJECT}"
  exit 1
fi

HOST="$(oc get route "${APP}" -n "${PROJECT}" -o jsonpath='{.spec.host}')"
curl -fsS "https://${HOST}/healthz"
echo "Release of ${TAG} to ${PROJECT} is healthy"
```

*release.sh: passes -n on every command, waits for the rollout, rolls back on timeout and smoke tests the Route. It passes shellcheck cleanly.*

![Flow of the release script from top to bottom. oc whoami fails fast if the session is logged out. oc set image puts the new tag on the Deployment. oc rollout status waits up to 180 seconds, highlighted in yellow. If the pods become ready, a smoke test curls the Route host and the flow ends at release done, same steps in every project, shown in black. If the rollout times out, oc rollout undo goes back to the old ReplicaSet, shown in grey.](../images/openshift-openshift-cli-oc/1796033119134-362642862.png)

*The script never depends on which project happens to be current, and it undoes a bad rollout by itself.*

In a CI pipeline, a person's SSO token is the wrong identity. Create a service account with only the `edit` role in the target project and mint a short lived token for each run.

```bash
oc create serviceaccount claims-deployer -n claims-uat
oc policy add-role-to-user edit -z claims-deployer -n claims-uat
oc create token claims-deployer -n claims-uat --duration=1h
```

*-z means a service account in the given project. The pipeline stores nothing permanent; it runs oc login --token with the fresh token.*

#### Aarav's Thursday release, replayed properly

1. **Check identity:** `oc whoami --show-context` confirms the cluster and user.
2. **Release to UAT:** `./release.sh claims-uat 2.14.0` sets the image, waits and smoke tests.
3. **Let QA test:** the UAT Route serves version 2.14.0 for the testing window.
4. **Release to prod:** `./release.sh claims-prod 2.14.0`, run by the pipeline after an approval.
5. **Record it:** `oc rollout history deployment/claims-api -n claims-prod` shows the new revision for the change ticket.

> 💡 **What changed**
> 
> The release went from 35 minutes of clicking to about 3 minutes per project, and the wrong project problem disappeared because no step relies on the current project. In the next six months the team had zero releases land in the wrong place.

---

## 8. Common Myths

**✅ Pros**

- Reality: oc includes the kubectl commands, so Kubernetes skills transfer directly.
- Reality: the CLI is the safer way to change things because commands can be reviewed and repeated.
- Reality: developers use oc daily for logs, rsh, port forwarding and builds.
- Reality: a token in kubeconfig is a credential and expires; it must be protected like a password.

**❌ Cons**

- Myth: oc is a completely different tool that you must learn from zero.
- Myth: the web console is safer because you can see what you click.
- Myth: oc is only for cluster administrators.
- Myth: once you log in, you stay logged in forever and nothing is stored.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Relying on the current project in scripts | A switch in another terminal sends changes to the wrong project | Pass -n on every command |
| Using a personal token in CI | Pipeline breaks when the token expires or the person leaves | Use a service account and oc create token |
| Pasting the login command into a shared chat | Anyone in the chat can act as you | Paste it only into your own terminal, then oc logout when done |
| Very old client on a new cluster | Missing flags and confusing errors | Download oc from the cluster's Command Line Tools page |
| Using oc delete with a broad label | Deletes more objects than intended | Run the same selector with oc get first |

---

## 10. Interview Questions on This Topic

Interviewers for OpenShift roles ask these early to check that you have really used a cluster.

| Question | What a strong answer includes |
|---|---|
| How is oc different from kubectl? | Same Kubernetes commands plus login, projects, new-app, expose, start-build, adm |
| How do you log in to a cluster with SSO? | Copy login command from the console, token based oc login, kubeconfig |
| Where are credentials stored? | ~/.kube/config or the file in KUBECONFIG, as contexts |
| How should a pipeline authenticate? | Service account with a narrow role and a short lived token |
| A pod keeps restarting. Which commands first? | oc get pods, oc describe pod, oc logs --previous, then events |

#### A weak answer and a strong one

> oc is like kubectl but for OpenShift. I use it to deploy things.

> oc contains the kubectl commands and adds OpenShift ones like login, new-app, expose, start-build and adm. It stores the server, token and project as contexts in kubeconfig. In my last team we replaced console clicking with a release script that passes -n on every command, waits on oc rollout status and runs oc rollout undo on timeout, and the pipeline logs in with a service account token.

The strong answer shows how the tool works, names commands only `oc` has, and finishes with a real habit that prevents incidents.

---

## 11. Try This Today

You can practise every command in this lesson for free in about 30 minutes.

- **Get a cluster:** sign up for the free Red Hat Developer Sandbox, or install OpenShift Local on a laptop with enough RAM.
- **Install oc:** download it from the sandbox console's Command Line Tools page and run `oc version`.
- **Log in:** use *Copy login command*, then run `oc whoami`, `oc project` and `oc config get-contexts`.
- **Deploy and expose:** run `oc new-app --image=registry.access.redhat.com/ubi9/httpd-24 --name=hello` then `oc expose svc/hello` and open the host from `oc get route hello`.
- **Break and fix:** set a wrong image tag with `oc set image`, watch `oc rollout status` hang, then run `oc rollout undo`.

---

## 12. Key Takeaways

- oc is the OpenShift CLI: all of kubectl plus login, projects, builds, routes and admin commands.
- oc login stores the server, token and project as contexts in kubeconfig.
- Every command goes to the API server, which checks your token and then RBAC.
- Pass -n in scripts so a release can never land in the wrong project.
- Pipelines should use service account tokens, never a person's SSO token.
- Next up is **OpenShift Console**, which shows the web view of everything you just did on the command line and when it is the better tool.
