# oc create

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oc-create

Sara was a DevOps engineer at a health tech SaaS company in Chennai. Every hospital that signed up got its own project on the company's OpenShift 4.18 cluster, with 14 objects: a quota, a limit range, two ConfigMaps, three Secrets, a service account, role bindings, a Deployment, a Service and a Route. A shell script built all of them with fourteen `oc create -f` lines. It had worked for 22 hospitals.

Then a hospital chain with 9 branches signed, and the onboarding call was at 11 AM. The script failed at step 8 because of a typo in the quota file. Sara fixed the typo and ran it again, and it stopped at step 1 with `AlreadyExists`. A teammate created the rest by hand, made two more typos, and typed a database password with `--from-literal` on a shared jump host. Onboarding slipped by 3 hours. That evening Sara rewrote the script, and this lesson walks through what changed.

![Map of this topic. A black header node reads oc create and points to six parts. What create does, new objects only. Create from files, the -f flag, folders and AlreadyExists. Handy subcommands, secrets, configmaps and routes. Dry run to YAML, generate then commit. Sara's onboarding, a script that broke on rerun. Interview questions, what they really ask.](../images/openshift-oc-create/1796027263463-537066340.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What oc create Actually Does

> 💡 **In one line**
> 
> `oc create` sends a request to make a brand new object, either from a YAML or JSON file or from a built in subcommand, and fails with AlreadyExists if an object of that kind and name is already there.

`oc create` is an **imperative** command. You are telling the cluster "make this now", not "make sure it looks like this". It works exactly like `kubectl create` and adds subcommands for OpenShift objects, the most useful being `oc create route`.

That one rule, create only, explains both its strength and its weakness. It is safe because it never silently overwrites a teammate's object. It is awkward in scripts because running the same command twice is an error, which is exactly what broke Sara's onboarding.

> oc create says make it. oc apply says make it look like this. That difference decides which one belongs in your scripts.

---

## 2. Creating Objects From Files

The most common form takes a file, a folder or a URL. The outputs below are from an OpenShift 4.18 cluster; object names on yours will differ.

```bash
oc create -f quota.yaml -n apollo-clinic
oc create -f onboarding/ -n apollo-clinic
oc create -f onboarding/ -R -n apollo-clinic
oc create -f quota.yaml --save-config -n apollo-clinic
```

*One file, every file in a folder, a folder and its subfolders, and a create that also records the config for a later `oc apply`.*

```plaintext
resourcequota/tenant-quota created
```

Run the first command a second time and you get this. Nothing on the cluster changes, and the command exits with a non zero code, so a script with `set -e` stops right there.

```plaintext
Error from server (AlreadyExists): error when creating "quota.yaml": resourcequotas "tenant-quota" already exists
```

Here is the quota file from Sara's script. It was checked with yamllint and kubeconform before use.

```yaml
apiVersion: v1
kind: ResourceQuota
metadata:
  name: tenant-quota
  labels:
    tenant: apollo-clinic
spec:
  hard:
    requests.cpu: "4"
    requests.memory: 8Gi
    limits.cpu: "8"
    limits.memory: 16Gi
    pods: "30"
    persistentvolumeclaims: "5"
```

*Caps what one hospital tenant can request. The typo that broke the script was `request.cpu` without the s, which the API server rejected as an invalid resource name.*

- **-f with a folder:** creates every `.yaml`, `.yml` and `.json` file in it. If one object fails, the others in the folder are still attempted, so you can end up half created.
- **--save-config:** stores the object's config in the `kubectl.kubernetes.io/last-applied-configuration` annotation, so a later `oc apply` can compute changes cleanly.
- **-n:** sets the project. If the file has its own `metadata.namespace` that differs, the command fails instead of guessing.

---

## 3. Handy Subcommands

For common objects you do not need a file at all. Each subcommand builds the object from flags.

```bash
oc create configmap app-config --from-literal=LOG_LEVEL=info --from-file=settings.json
oc create secret generic db-creds --from-env-file=db.env
oc create secret tls web-tls --cert=tls.crt --key=tls.key
oc create serviceaccount tenant-bot
oc create deployment web --image=quay.io/acme/clinic-web:1.4.0 --replicas=2 --port=8080
oc create service clusterip web --tcp=8080:8080
oc create route edge web --service=web --insecure-policy=Redirect
oc create job db-migrate --image=quay.io/acme/clinic-migrate:1.4.0
```

*Run inside the tenant project. Each prints one line such as `secret/db-creds created`.*

| Subcommand | Creates | Watch out for |
|---|---|---|
| configmap | ConfigMap from literals, files or env files | Values are plain text, never put passwords here |
| secret generic | Opaque Secret | --from-literal leaves the value in shell history |
| secret docker-registry | Image pull Secret | Usually linked to a service account afterwards |
| secret tls | kubernetes.io/tls Secret from a cert and key | Key and cert must match or Routes fail later |
| route edge, passthrough, reencrypt | OpenShift Route with TLS termination | OpenShift only, not in kubectl |
| deployment, job, cronjob | Workloads from an image | Only a few flags; no probes or resources |
| role, rolebinding, serviceaccount | RBAC pieces | Bindings need the exact subject name |
| token SA_NAME | A short lived token for a service account | It is printed, not stored as an object |

> **Note**
> 
> On OpenShift, normal users usually cannot run `oc create namespace`. Use `oc new-project`, which goes through the project request flow and applies the cluster's project template.

---

## 4. What Happens When You Run It

Every `oc create` ends up as an HTTP POST to the API server. The request passes the same gates as anything else on the cluster.

![How oc create travels, top to bottom. The yellow start node is oc create -f quota.yaml or a subcommand. The oc client builds the object and sends a POST request to the API server. From there the request goes to authentication and RBAC, which check whether you may create it, then admission applies SCC, quota and defaults, and the black final node, saved in etcd, prints created. A dotted branch from admission leads to a grey node: name already taken, 409 AlreadyExists, because the store refuses a second object with the same name.](../images/openshift-oc-create/1796027264823-778415062.png)

*A create either passes every gate and is stored, or it stops with an error and nothing is saved.*

- **Authentication and RBAC:** your user or service account needs the `create` verb on that resource in that project. Otherwise you see `Forbidden`.
- **Admission:** OpenShift admission plugins run here. Security Context Constraints can reject a pod spec, a ResourceQuota can refuse a pod that would exceed limits, and defaults get filled in.
- **etcd:** only if every check passes is the object stored. The command then prints `created`.

---

## 5. The Dry Run Trick: Let oc Write Your YAML

The single most useful habit with `oc create` is not creating anything. Add `--dry-run=client -o yaml` and the command prints the object it would have sent, so you get a correct starting file in seconds.

```bash
oc create deployment web --image=quay.io/acme/clinic-web:1.4.0 --replicas=2 --port=8080 --dry-run=client -o yaml > web-deployment.yaml
```

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  labels:
    app: web
  name: web
spec:
  replicas: 2
  selector:
    matchLabels:
      app: web
  strategy: {}
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
        - image: quay.io/acme/clinic-web:1.4.0
          name: clinic-web
          ports:
            - containerPort: 8080
          resources: {}
status: {}
```

*Trimmed and re indented. Depending on your oc version you may also see `creationTimestamp: null` lines. The container name comes from the image name.*

From here you add probes, resource requests and environment variables, commit the file to Git and let the pipeline apply it. `--dry-run=server` goes one step further: the API server runs RBAC and admission and returns the result, still without saving anything, which catches errors like Sara's quota typo before a real run.

---

## 6. oc create Compared With Similar Commands

| Command | If the object exists | Best for |
|---|---|---|
| oc create | Fails with AlreadyExists | One off objects, generating YAML, refusing to overwrite |
| oc apply | Updates it to match the file | Files in Git, repeatable scripts, pipelines |
| oc replace | Replaces the whole object; fails if missing | Swapping an object fully from a complete file |
| oc new-app | Creates several objects from an image or Git repo | Quick starts and demos |
| oc expose | Creates a Service or Route from an existing object | Exposing a Service as a Route fast |

---

## 7. Sara's Onboarding, Replayed Properly

This is how Sara rebuilt the onboarding so that a rerun is harmless and no secret touches shell history.

1. **Generate once:** build every static object with `oc create ... --dry-run=client -o yaml`, review it and commit it under `tenants/base/` in Git.
2. **Check before running:** `oc apply -f tenants/base/ --dry-run=server -n NEW_PROJECT` catches typos like `request.cpu` without touching the cluster.
3. **Keep secrets out of history:** read them from a file the vault agent writes, using `--from-env-file`, never `--from-literal`.
4. **Make reruns safe:** for objects built from flags, pipe `oc create --dry-run=client -o yaml` into `oc apply -f -`.
5. **Verify:** `oc get all,secrets,configmaps,resourcequota -n NEW_PROJECT` should list all 14 objects.

```bash
#!/usr/bin/env bash
set -euo pipefail

tenant="${1:?usage: $0 <tenant>}"
env_file="/run/secrets/${tenant}/db.env"

oc new-project "$tenant" >/dev/null 2>&1 || oc project "$tenant" >/dev/null

oc apply -f tenants/base/ -n "$tenant"

oc create secret generic db-creds \
  --from-env-file="$env_file" \
  --dry-run=client -o yaml | oc apply -n "$tenant" -f -

oc create configmap tenant-info \
  --from-literal=TENANT_ID="$tenant" \
  --dry-run=client -o yaml | oc apply -n "$tenant" -f -

echo "Tenant $tenant is ready"
```

*The rewritten onboarding script. It passes shellcheck, and running it twice gives the same result as running it once.*

```plaintext
resourcequota/tenant-quota unchanged
limitrange/tenant-limits unchanged
serviceaccount/tenant-bot unchanged
secret/db-creds configured
configmap/tenant-info unchanged
Tenant apollo-clinic is ready
```

That is the output of a second run against an existing tenant, trimmed. The Secret shows `configured` because the password file had been rotated since the first run.

![Choosing how to create an object. The black top node says you need a new object. It branches into three white cases. One off or learning, a quick test object, leads to the yellow node oc create subcommand, done in one line. Lives in Git, reviewed and changed later, leads to --dry-run=client -o yaml, commit, then oc apply. Script that may rerun, such as onboarding or CI jobs, leads to pipe create into apply, safe to run twice.](../images/openshift-oc-create/1796027266092-222966726.png)

*oc create is the right tool for one off objects and for generating YAML; repeatable work goes through apply.*

> 💡 **What changed**
> 
> Sara still uses oc create every day, but now mostly to write YAML, not to change the cluster. The 15th hospital onboarded the next week in 6 minutes, and a rerun after a network blip did nothing harmful.

---

## 8. Common Myths

**✅ Pros**

- Reality: oc create never updates; an existing name gives AlreadyExists.
- Reality: --dry-run=client -o yaml makes oc create a fast YAML generator.
- Reality: --dry-run=server runs RBAC and admission checks without saving.
- Reality: create subcommands cover only common flags; edit the YAML for probes and resources.

**❌ Cons**

- Myth: oc create updates the object if it already exists.
- Myth: you must write every YAML file by hand from the docs.
- Myth: a dry run cannot catch permission or quota problems.
- Myth: oc create deployment gives you a production ready Deployment.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using oc create -f in scripts that rerun | Second run stops at AlreadyExists | Use oc apply, or pipe a dry run into apply |
| Passing passwords with --from-literal | The value stays in shell history and process lists | Use --from-file or --from-env-file |
| Creating objects by hand during incidents | Nothing in Git, the next deploy wipes or conflicts | Generate YAML, commit, then apply |
| Using oc create namespace on OpenShift | Forbidden for normal users, no project template | Use oc new-project |
| Forgetting -n | Objects land in whatever project is current | Always pass -n in scripts |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| oc create vs oc apply? | Imperative create only versus declarative create or update; AlreadyExists on rerun |
| How do you quickly write a Deployment YAML? | oc create deployment with --dry-run=client -o yaml, then add probes and resources |
| How do you create a Secret safely? | --from-file or --from-env-file, not --from-literal; better still a secrets manager |
| Client vs server dry run? | Client builds locally; server runs RBAC and admission without saving |
| Make a create idempotent? | Pipe create --dry-run=client -o yaml into oc apply -f - |

#### A weak answer and a strong one

> oc create is used to create resources in OpenShift from a YAML file.

> oc create is imperative: it makes a new object from a file or a subcommand and fails with AlreadyExists if the name is taken, so it is wrong for scripts that rerun. I mostly use it with --dry-run=client -o yaml to generate YAML that goes into Git, and --dry-run=server to check RBAC and quota first. For secrets I use --from-env-file so nothing lands in shell history, and in scripts I pipe the dry run into oc apply so reruns are safe.

The strong answer explains the failure mode, shows a real workflow and covers security in one breath.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. About 20 minutes.

- **Generate:** run `oc create deployment hello --image=quay.io/openshift/origin-hello-openshift --port=8080 --dry-run=client -o yaml` and save it to a file.
- **Create twice:** `oc create -f` that file twice and read the AlreadyExists error.
- **Server dry run:** set `replicas: -1` in your file. `oc create --dry-run=client` prints it happily, while `--dry-run=server` rejects it with an Invalid value error.
- **Idempotent pattern:** create a ConfigMap with the pipe into `oc apply -f -`, run it twice and compare the outputs.

---

## 12. Key Takeaways

- `oc create` makes new objects only and fails with AlreadyExists when the name is taken.
- Subcommands build ConfigMaps, Secrets, Routes, Deployments and RBAC objects from flags.
- `--dry-run=client -o yaml` turns it into a fast, correct YAML generator.
- `--dry-run=server` runs RBAC and admission checks without saving anything.
- Keep secrets out of shell history with `--from-file` or `--from-env-file`.
- Next up is **oc apply**, which creates or updates objects to match your files and is the command to use for anything you will run more than once.
