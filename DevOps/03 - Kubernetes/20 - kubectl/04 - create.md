# create

*Kubernetes › kubectl*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-create

Vanya was the only platform engineer at a logistics startup in Pune, looking after a staging cluster on Amazon EKS for nine microservices. The developers wanted a preview environment for every pull request, so Vanya wrote a quick pipeline step: `kubectl create namespace pr-$PR`, then `kubectl create -f k8s/`. The first run on each pull request went green, and the team was thrilled.

Then people started pushing fixes to the same pull requests. Every second push failed with `AlreadyExists`, because the namespace and the Deployments were already there. In one afternoon 31 pipelines went red, 14 developers were blocked, and Vanya spent four hours rerunning jobs by hand. On top of that, Vanya had typed every manifest from memory, and two of them had a wrong `apiVersion`. This lesson is about the command that caused the pain, and how to use it properly.

![Map of this topic. A black header node reads kubectl create and points to six parts. What create does, one shot and fails if the object exists. Generators for deployment, secret and job. create -f with manifests and the AlreadyExists error. Dry run scaffolding, clean YAML in seconds. create versus apply, which one and when. Interview questions, what they really ask.](../images/kubernetes-create/1796029225243-907244528.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kubectl create Actually Does

> 💡 **In one line**
> 
> `kubectl create` asks the API server to make a brand new object, either from a manifest file or from command line flags, and it fails with an AlreadyExists error if an object of that kind and name is already in the namespace.

Kubernetes gives you two styles of working. The **imperative** style tells the cluster exactly what action to take right now: create this, delete that. The **declarative** style hands the cluster a file describing the end state and lets `kubectl apply` work out the difference. `kubectl create` belongs to the imperative family.

That makes it simple and predictable. It never merges, never updates and never guesses. It sends one create request, and the object either appears or the command fails. That is perfect for one time setup, and a trap for anything that runs again and again, which is exactly what Vanya found out.

---

## 2. create -f: Creating From a Manifest

The most common form reads a YAML or JSON file. The `-f` flag also accepts a folder, a URL or `-` for standard input. Add `-R` to walk sub folders.

```bash
kubectl create -f k8s/deployment.yaml
kubectl create -f k8s/ -R
cat service.yaml | kubectl create -f -
```

*Create from one file, from every manifest under a folder, and from standard input.*

Here is what a first run and a second run look like on a real cluster. The output below is from an EKS 1.33 cluster; names will match your files.

```bash
kubectl create -f k8s/deployment.yaml -n payments
kubectl create -f k8s/deployment.yaml -n payments
```

```plaintext
deployment.apps/payments-api created
Error from server (AlreadyExists): error when creating "k8s/deployment.yaml": deployments.apps "payments-api" already exists
```

The second line is the error that turned Vanya's afternoon red. Notice that it comes *from the server*. kubectl did not check anything locally. It sent the request, and the API server refused it.

> **Note**
> 
> If a folder has ten manifests and one already exists, create still makes the other nine and returns a non zero exit code for the one that failed. In a pipeline with `set -e`, that one failure stops the whole job.

---

## 3. The Built In Generators

You do not always need a file. `kubectl create` has sub commands, often called generators, that build common objects straight from flags.

| Command | What it builds | Typical use |
|---|---|---|
| kubectl create namespace pr-482 | Namespace | A throwaway space for one test run |
| kubectl create deployment web --image=nginx:1.27 --replicas=2 | Deployment with matching labels | Quick test app, or a YAML starting point |
| kubectl create service clusterip web --tcp=80:8080 | ClusterIP Service | Expose pods inside the cluster |
| kubectl create configmap app-config --from-env-file=app.env | ConfigMap | Load settings from a file |
| kubectl create secret generic db-creds --from-literal=password=... | Opaque Secret, values base64 encoded | Credentials without hand encoding |
| kubectl create secret docker-registry regcred ... | Image pull Secret | Pull from a private registry |
| kubectl create job manual-run --from=cronjob/nightly-report | Job copied from a CronJob | Run a scheduled task right now |
| kubectl create token deployer | A short lived ServiceAccount token | Hand a CI job a temporary token |

The `--from=cronjob/...` trick is a favourite on call tool. When the nightly report fails at 2 AM, you rerun it in seconds with exactly the same pod template instead of editing the schedule.

```bash
kubectl create secret generic db-creds \
  --from-literal=username=app \
  --from-literal=password='S3cret!' \
  -n payments
kubectl create job report-rerun --from=cronjob/nightly-report -n payments
```

*Single quotes stop the shell from expanding the exclamation mark in the password.*

```plaintext
secret/db-creds created
job.batch/report-rerun created
```

---

## 4. Scaffolding YAML With a Dry Run

This is where `create` earns its keep in daily work. Add `--dry-run=client -o yaml` and kubectl prints the object it *would* send, without contacting the cluster at all. You get a correct manifest with the right `apiVersion`, labels and selector in one line.

```bash
kubectl create deployment payments-api \
  --image=ghcr.io/acme/payments-api:1.4.2 \
  --replicas=3 --port=8080 -n payments \
  --dry-run=client -o yaml > k8s/deployment.yaml
```

The file it writes, generated by kubectl 1.36, looks like this:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  labels:
    app: payments-api
  name: payments-api
  namespace: payments
spec:
  replicas: 3
  selector:
    matchLabels:
      app: payments-api
  strategy: {}
  template:
    metadata:
      labels:
        app: payments-api
    spec:
      containers:
      - image: ghcr.io/acme/payments-api:1.4.2
        name: payments-api
        ports:
        - containerPort: 8080
        resources: {}
status: {}
```

*The selector and the pod labels already match, which is the part people most often get wrong by hand.*

From here you add resource requests, probes and environment variables, then commit the file. The empty `strategy: {}`, `resources: {}` and `status: {}` lines are harmless, but most teams delete them to keep the file clean.

- **--dry-run=client:** builds the object locally. Fast, works offline, but skips server checks.
- **--dry-run=server:** sends the request through authentication, RBAC and admission webhooks, then throws it away. Use it to test whether a policy would block you.
- **-o yaml or -o json:** prints the object. Without it, a dry run just prints a line like `deployment.apps/payments-api created (dry run)`.

![Two row flow for scaffolding manifests. Top row, left to right: create deployment with dry run client and output yaml, then YAML printed on stdout with nothing sent to the cluster, highlighted in yellow, then save to a file, edit and commit to Git. Bottom row: kubectl apply -f, safe to run again, highlighted in yellow, then the final black node, the cluster matches Git on every pipeline run.](../images/kubernetes-create/1796029227191-894530116.png)

*Use create to write the YAML once, and apply to keep the cluster in line with it.*

---

## 5. What Happens Inside the Cluster

Every create, whether from a file or a generator, becomes one HTTP POST to the API server, for example to `/apis/apps/v1/namespaces/payments/deployments`. The request then walks through the same gates as any other write.

![Flow of one kubectl create request from top to bottom. kubectl create -f reads deploy.yaml. It sends an HTTP POST to the API server. Authentication and RBAC check that the user has the create verb. Admission control mutates, then validates the object. A yellow check asks whether the name is already taken in this namespace. If no, the black node shows the object saved in etcd with 201 Created. If yes, the grey node shows 409 Conflict and the AlreadyExists error.](../images/kubernetes-create/1796029226266-441546125.png)

*One request, four gates, and only two possible endings.*

This explains several real errors. `Forbidden` means RBAC denied the `create` verb. `admission webhook ... denied the request` means a policy tool such as Kyverno or OPA Gatekeeper rejected it. `AlreadyExists` is a 409 Conflict. You can check RBAC before you even try:

```bash
kubectl auth can-i create deployments -n payments
```

```plaintext
yes
```

---

## 6. create vs apply vs run

|  | kubectl create | kubectl apply | kubectl run |
|---|---|---|---|
| Style | Imperative, one action | Declarative, desired state | Imperative, one action |
| If the object exists | Fails with AlreadyExists | Updates it with a merge | Fails with AlreadyExists |
| Safe to rerun in CI | No | Yes | No |
| Builds from flags | Many generators | No, needs a file | Only a single Pod |
| Records last applied config | Only with --save-config | Yes, in an annotation | No |
| Best for | One time setup, scaffolding YAML | Everything kept in Git | Quick debug pods |

If you create an object and later switch to apply, kubectl warns that the `kubectl.kubernetes.io/last-applied-configuration` annotation is missing and patches it in. Passing `--save-config` to create writes that annotation up front, so the first apply merges cleanly.

---

## 7. The Pattern That Fixed Vanya's Pipeline

Vanya kept the generators but stopped sending them straight to the cluster. The trick is to let create build the YAML and pipe it into apply. Now every step is safe to run as many times as needed.

```bash
#!/usr/bin/env bash
set -euo pipefail

PR_NUMBER="${1:?usage: preview.sh <pr-number>}"
NS="pr-${PR_NUMBER}"

kubectl create namespace "${NS}" --dry-run=client -o yaml | kubectl apply -f -

kubectl create configmap app-config \
  --from-env-file=config/preview.env \
  -n "${NS}" --dry-run=client -o yaml | kubectl apply -f -

kubectl apply -f k8s/ -n "${NS}"
kubectl rollout status deployment/payments-api -n "${NS}" --timeout=120s
```

*preview.sh, passed through shellcheck with no warnings. Each step works on the first push and on the fiftieth.*

1. **Generate, do not create:** every generator gets `--dry-run=client -o yaml`.
2. **Pipe into apply:** `| kubectl apply -f -` creates on the first run and updates afterwards.
3. **Keep real manifests in Git:** the Deployments in `k8s/` were scaffolded once with create, cleaned up and committed.
4. **Wait for the rollout:** `kubectl rollout status` fails the job if pods never become ready.
5. **Clean up on merge:** a separate job deletes the `pr-` namespace when the pull request closes.

```plaintext
namespace/pr-482 unchanged
configmap/app-config configured
deployment.apps/payments-api configured
service/payments-api unchanged
Waiting for deployment "payments-api" rollout to finish: 1 of 3 updated replicas are available...
deployment "payments-api" successfully rolled out
```

> 💡 **What changed**
> 
> The commands barely changed. Vanya still uses kubectl create every day, but only to produce YAML. apply does the talking to the cluster. Red pipelines on re pushes dropped from 31 in an afternoon to zero, and the fix took nine minutes to write.

---

## 8. Common Myths

**✅ Pros**

- Reality: create is still the fastest way to scaffold correct YAML and run one off tasks.
- Reality: create -f never updates anything; a second run fails with AlreadyExists.
- Reality: a client dry run never contacts the cluster, so it cannot catch RBAC or webhook problems.
- Reality: a Secret made with create is only base64 encoded, not encrypted, unless etcd encryption is on.

**❌ Cons**

- Myth: create is an old command that nobody uses once they learn apply.
- Myth: create -f and apply -f do the same thing with a different name.
- Myth: a successful --dry-run=client means the real create will succeed.
- Myth: kubectl create secret encrypts your password.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using create in a pipeline that reruns | Second run fails with AlreadyExists | Pipe a dry run into kubectl apply -f - |
| Typing manifests from memory | Wrong apiVersion or labels that do not match the selector | Scaffold with --dry-run=client -o yaml |
| Putting real passwords in --from-literal | They land in shell history and CI logs | Use --from-file or a secrets manager |
| Forgetting -n | Objects land in the default namespace | Always pass -n or set the context namespace |
| Mixing create and apply on one object | Warnings and surprise field overwrites | Pick apply for anything kept in Git, or use --save-config |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the difference between create and apply? | Imperative versus declarative, AlreadyExists versus merge, which is safe to rerun |
| How do you write a Deployment manifest fast? | kubectl create deployment with --dry-run=client -o yaml, then edit |
| Client vs server dry run? | Client builds locally; server runs auth, RBAC and admission without saving |
| How do you rerun a CronJob right now? | kubectl create job name --from=cronjob/name |
| Your pipeline fails with AlreadyExists. Why and how to fix it? | create is not idempotent; switch to apply or pipe a dry run into apply |

#### A weak answer and a strong one

> create makes resources and apply also makes resources, so they are basically the same.

> create is imperative. It sends one POST and fails with a 409 AlreadyExists if the object is there, so it is not safe to rerun. apply is declarative and merges changes, so it belongs in pipelines. I still use create daily with --dry-run=client -o yaml to scaffold manifests, and with --from=cronjob to rerun a failed job. On one project I fixed red preview pipelines by piping create into apply.

The strong answer names the HTTP behaviour, explains when each command fits, and ends with a real fix the candidate made.

---

## 11. Try This Today

You need about 20 minutes and a free local cluster such as kind, minikube or Docker Desktop's built in Kubernetes.

- **Create twice:** run `kubectl create namespace lab` two times and read the second error.
- **Scaffold:** run `kubectl create deployment web --image=nginx:1.27 --replicas=2 -n lab --dry-run=client -o yaml > web.yaml` and open the file.
- **Apply twice:** run `kubectl apply -f web.yaml` two times and compare *created* with *unchanged*.
- **Server dry run:** run the create command with `--dry-run=server` and note what the API server says.
- **Clean up:** `kubectl delete namespace lab`.

---

## 12. Key Takeaways

- kubectl create is imperative: one POST, and a 409 AlreadyExists if the object already exists.
- Generators build namespaces, Deployments, Services, ConfigMaps, Secrets, Jobs and tokens from flags.
- --dry-run=client -o yaml turns create into the fastest way to write correct manifests.
- In pipelines, pipe a dry run into kubectl apply -f - so every step is safe to rerun.
- Next up is **delete**, which shows how to remove objects safely, what happens to their pods, and how to avoid deleting the wrong thing.
