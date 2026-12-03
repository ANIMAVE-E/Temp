# Declarative configuration

*OpenShift › GitOps*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-declarative-configuration

Yuvan was a DevOps engineer at an insurance company in Kochi whose claims portal served about 1,800 field agents. For two years the team had built its OpenShift staging cluster one command at a time: `oc new-app` here, `oc set env` there, an `oc create quota` typed during some forgotten incident. It worked, and nobody worried about it.

Then a failed upgrade left the staging cluster unusable, and the decision was to rebuild it. Rebuilding took four days. Yuvan scrolled through shell history, old Slack threads and screenshots to work out what had been there. Even then the new cluster missed a NetworkPolicy and a memory limit that had been raised from 1 GB to 2 GB. The claims API ran out of memory on the first load test, and a release for a new motor insurance product slipped by a week. The lesson was painful and simple: if a cluster exists only as the result of commands, nobody can rebuild it.

![Map of this topic. A black header node, Declarative configuration, points to a dashed box with six parts in two rows. Top row: desired state as files, what not how, in yellow. Imperative versus declarative, commands versus YAML. How oc apply works, merge and field owners. Bottom row: live objects to files, export and clean, in yellow. Cluster config too, operators and quotas. Interview questions, what they really ask, in grey.](../images/openshift-declarative-configuration/1796032234393-720945844.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Declarative Configuration Means

> 💡 **In one line**
> 
> Declarative configuration means describing the complete desired state of your applications and cluster in files, usually YAML in Git, and letting OpenShift and Argo CD work out the steps needed to make reality match those files.

You say *what* you want: three replicas, this image digest, 512 MiB of memory, a Route with TLS. You do not say *how*: scale up by one, then patch the env, then expose the service. Kubernetes and OpenShift are built around this idea. Every object has a `spec`, the desired state you write, and a `status`, the actual state controllers report.

GitOps depends on it. Argo CD can only sync, prune and self heal because the desired state exists as files it can read and compare. Imperative commands leave nothing to compare against.

> A command changes the cluster once. A file describes it forever.

---

## 2. Imperative Versus Declarative

Both styles reach the same objects. The difference is what remains afterwards.

| Task | Imperative command | Declarative way |
|---|---|---|
| Create an app | oc new-app or oc create deployment | deployment.yaml applied from Git |
| Change an env var | oc set env deploy/claims-api LOG_LEVEL=debug | Edit env in the file, commit, sync |
| Scale | oc scale deploy/claims-api --replicas=4 | replicas: 4 in the file, or an HPA object |
| Expose | oc expose svc/claims-api | route.yaml with TLS settings |
| Record of change | Shell history of one laptop | Git history with author and review |
| Rebuild a cluster | Remember and retype everything | Point Argo CD at the repo |

Imperative commands are still useful for exploring, debugging and generating a first draft. The rule is that nothing permanent should exist only because someone typed a command.

```bash
oc create deployment claims-api --image=quay.io/insurex/claims-api:4.2.0 --dry-run=client -o yaml > deployment.yaml
```

*A good habit: let an imperative command write the starting YAML with `--dry-run=client -o yaml`, then edit and commit the file.*

---

## 3. How oc apply Works Under the Hood

When a file is applied, by you or by Argo CD, the API server compares it with the live object and changes only what differs. Controllers then work to make the real world match the stored spec.

![Path of a declarative change from top to bottom. A YAML file in Git, in yellow, holds the full desired state. oc apply or Argo CD sends the object. The API server merges it and tracks field owners. etcd stores the desired spec. Controllers create pods to match. At the bottom, in black, the live state, where status matches spec.](../images/openshift-declarative-configuration/1796032235249-62304977.png)

*You only write the spec. Controllers do the steps.*

- **Client side apply:** the default for `oc apply`. It stores your last file in the `kubectl.kubernetes.io/last-applied-configuration` annotation and does a three way merge of that, the live object and the new file. That is how it knows a field you deleted should be removed.
- **Server side apply:** `oc apply --server-side`. The API server does the merge and records which manager owns each field in `metadata.managedFields`. If someone else owns a field you change, you get a conflict instead of a silent overwrite.

Always preview before applying. `oc diff` shows what would change on the server.

```bash
oc diff -f claims-app/
oc apply --server-side --field-manager=yuvan -f claims-app/
```

On an OpenShift 4.19 cluster the output looks like this, trimmed; your paths and values will differ.

```plaintext
diff -u -N /tmp/LIVE-2290154/apps.v1.Deployment.claims.claims-api /tmp/MERGED-1736521/apps.v1.Deployment.claims.claims-api
--- /tmp/LIVE-2290154/apps.v1.Deployment.claims.claims-api
+++ /tmp/MERGED-1736521/apps.v1.Deployment.claims.claims-api
@@ -48,7 +48,7 @@
           limits:
-            memory: 1Gi
+            memory: 2Gi

error: Apply failed with 1 conflict: conflict with "kubectl-edit" using apps/v1: .spec.replicas
```

*The diff shows the memory change. The conflict says someone set replicas with `oc edit`, so server side apply refuses to overwrite it without `--force-conflicts`.*

> **Note**
> 
> Server side apply conflicts are a feature. They show you exactly where an imperative change has crept in. Fix it by putting the value in Git and applying with `--force-conflicts` once, on purpose.

---

## 4. Writing a Complete App Declaratively

A declarative app describes everything it needs, not just the Deployment. Here is the claims API as Yuvan finally wrote it.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-api
  namespace: claims
  labels:
    app: claims-api
spec:
  replicas: 3
  selector:
    matchLabels:
      app: claims-api
  template:
    metadata:
      labels:
        app: claims-api
    spec:
      containers:
        - name: claims-api
          image: quay.io/insurex/claims-api@sha256:3b9f0c7d2e1a4b6c8d0e2f4a6b8c0d2e4f6a8b0c2d4e6f8a0b2c4d6e8f0a2b4c
          ports:
            - containerPort: 8080
          env:
            - name: LOG_LEVEL
              value: info
          resources:
            requests:
              cpu: 250m
              memory: 1Gi
            limits:
              memory: 2Gi
          readinessProbe:
            httpGet:
              path: /health/ready
              port: 8080
          livenessProbe:
            httpGet:
              path: /health/live
              port: 8080
---
apiVersion: v1
kind: Service
metadata:
  name: claims-api
  namespace: claims
spec:
  selector:
    app: claims-api
  ports:
    - port: 8080
      targetPort: 8080
---
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: claims-api
  namespace: claims
spec:
  to:
    kind: Service
    name: claims-api
  port:
    targetPort: 8080
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

*Image by digest, requests and limits, probes, Service and an HTTPS Route. The 2 GiB limit that was lost in the rebuild now lives in Git.*

```bash
oc apply -f claims-app/
```

```plaintext
namespace/claims unchanged
deployment.apps/claims-api configured
service/claims-api unchanged
route.route.openshift.io/claims-api created
```

*Applying the same files again is safe. Unchanged objects are left alone, which is what idempotent means.*

---

## 5. Turning Live Objects Into Files

Most teams start with a cluster that already runs things. Export each object and strip the fields the cluster generates, otherwise every apply fights with values like `resourceVersion`.

```bash
#!/usr/bin/env bash
set -euo pipefail
ns="claims"
mkdir -p "export/${ns}"
for kind in deployment service route configmap networkpolicy resourcequota; do
  for name in $(oc get "${kind}" -n "${ns}" -o name); do
    file="export/${ns}/${kind}-${name##*/}.yaml"
    oc get "${name}" -n "${ns}" -o yaml \
      | yq 'del(.metadata.uid, .metadata.resourceVersion, .metadata.creationTimestamp, .metadata.generation, .metadata.managedFields, .metadata.annotations, .status)' \
      > "${file}"
    echo "wrote ${file}"
  done
done
```

*Exports common kinds from one namespace and removes generated fields with yq. Review every file before committing; it may also catch config maps holding things that belong in a Secret.*

```plaintext
wrote export/claims/deployment-claims-api.yaml
wrote export/claims/service-claims-api.yaml
wrote export/claims/route-claims-api.yaml
wrote export/claims/configmap-claims-config.yaml
wrote export/claims/configmap-kube-root-ca.crt.yaml
wrote export/claims/configmap-openshift-service-ca.crt.yaml
wrote export/claims/networkpolicy-allow-from-ingress.yaml
wrote export/claims/resourcequota-claims-quota.yaml
```

*Sample run. The two CA config maps are created by OpenShift in every namespace, so delete those files rather than committing them.*

Once the files exist, Kustomize keeps them tidy without templates. A `kustomization.yaml` lists the files, and `oc apply -k` applies them together.

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: claims
resources:
  - deployment.yaml
  - service.yaml
  - route.yaml
  - networkpolicy.yaml
  - quota.yaml
configMapGenerator:
  - name: claims-config
    literals:
      - CLAIM_LIMIT_INR=500000
      - REGION=south
```

*configMapGenerator adds a hash suffix to the ConfigMap name, so changing a value rolls the pods automatically.*

---

## 6. Cluster Configuration Is Declarative Too

Apps are only half the story. On OpenShift, almost all cluster settings are also API objects: operator Subscriptions, the `OAuth` cluster object for identity providers, ingress controllers, quotas and RBAC. The default `openshift-gitops` Argo CD instance is intended for exactly this kind of cluster configuration, although some resource kinds need extra RBAC granted to it.

![How one GitOps repo describes a whole cluster. A black node, the GitOps repo, the one source of truth, has three folders. cluster-config, in yellow, holds operators, OAuth and quotas. namespaces holds quotas, policies and RBAC. apps holds Deployment, Service and Route. All three feed a yellow node: Argo CD applies all of it, so the cluster can be rebuilt from Git.](../images/openshift-declarative-configuration/1796032235962-402488090.png)

*If it is in the repo, a new cluster gets it. If it is not, it will be forgotten.*

```yaml
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: openshift-pipelines-operator-rh
  namespace: openshift-operators
spec:
  channel: latest
  name: openshift-pipelines-operator-rh
  source: redhat-operators
  sourceNamespace: openshift-marketplace
  installPlanApproval: Manual
---
apiVersion: v1
kind: ResourceQuota
metadata:
  name: claims-quota
  namespace: claims
spec:
  hard:
    requests.cpu: "8"
    requests.memory: 16Gi
    limits.memory: 32Gi
    pods: "40"
```

*Installing an operator is a Subscription object, and a quota is a ResourceQuota object. Both belong in Git like any Deployment. Manual approval keeps operator upgrades under your control.*

> 💡 **The rebuild test**
> 
> Ask one question about any cluster: if it vanished tonight, could you rebuild it from Git alone? Every object that fails this test is a future incident. Declarative configuration is really about passing that test.

---

## 7. Yuvan's Rebuild, Replayed Properly

Over the next month Yuvan's team moved everything into a repository called `claims-platform`.

1. **Export:** they ran the export script for all 11 namespaces and reviewed each file in pull requests.
2. **Clean and organise:** generated objects were dropped, and files went into `cluster-config`, `namespaces` and `apps` folders with a Kustomization in each.
3. **Find drift:** `oc diff` against the files showed four values set by hand, including the 2 GiB limit, which were now written into Git.
4. **Hand over to Argo CD:** one Application per folder, with selfHeal on, so hand edits are reverted.
5. **Prove it:** they built a fresh disaster recovery cluster in another region and pointed Argo CD at the repo.

The new cluster was fully configured in 40 minutes, operators included, compared with four days before. The first load test passed, because the NetworkPolicy and the memory limit came along automatically.

---

## 8. Common Myths

**✅ Pros**

- Reality: oc commands remain great for exploring and debugging; they just should not be the record.
- Reality: declarative files cover operators, OAuth, quotas and RBAC, not only apps.
- Reality: applying the same file twice is safe; unchanged objects stay as they are.
- Reality: secrets are declared as references or ciphertext, never as plain values.

**❌ Cons**

- Myth: declarative means you can never use oc commands again.
- Myth: only application Deployments can be managed as files.
- Myth: running oc apply again will restart or duplicate everything.
- Myth: declarative config forces you to commit passwords to Git.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Committing raw oc get -o yaml | status and resourceVersion cause conflicts and noise | Strip generated fields before committing |
| Using oc create in scripts | Fails with AlreadyExists on the second run | Use oc apply, which is idempotent |
| Fixing prod with oc edit | Git and cluster drift apart | Change the file and let Argo CD sync |
| Exporting OpenShift created objects | CA config maps and default service accounts clash | Commit only what your team owns |
| Mutable image tags in files | The same file can mean different images | Pin image digests |

---

## 10. Interview Questions on This Topic

This topic sits under every GitOps and Kubernetes design question.

| Question | What a strong answer includes |
|---|---|
| Declarative versus imperative? | Describe desired state versus issue steps; files can be diffed, reviewed and reapplied |
| How does oc apply know what to delete? | Last applied annotation and three way merge, or managedFields with server side apply |
| What is server side apply? | API server merges and tracks field owners; conflicts instead of silent overwrites |
| How do you bring an existing cluster into Git? | Export, strip generated fields, review, diff, then hand to Argo CD |
| Is cluster config declarative on OpenShift? | Yes: Subscriptions, OAuth, quotas, RBAC are all API objects |

#### A weak answer and a strong one

> Declarative means we write YAML files instead of running commands.

> Declarative means the full desired state lives in files and the platform reconciles toward it. We keep apps, namespaces and cluster config like operator Subscriptions and quotas in Git, use Kustomize, and preview with oc diff. Server side apply conflicts show us hand edits. We proved it by rebuilding a disaster recovery cluster from Git in 40 minutes.

The strong answer covers what is declared, how changes are checked and a measurable result.

---

## 11. Try This Today

Practise for free with the Red Hat Developer Sandbox for OpenShift or any local cluster such as kind, in about 30 minutes.

- **Generate:** run `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24 --dry-run=client -o yaml > web.yaml`.
- **Complete it:** add resources, a readiness probe and a Service in the same file.
- **Apply twice:** run `oc apply -f web.yaml` two times and note that the second run reports unchanged.
- **Create drift:** run `oc scale deployment web --replicas=3`, then `oc diff -f web.yaml` and read the difference.
- **Try server side apply:** run `oc apply --server-side -f web.yaml` after an `oc edit` and read the conflict message.

---

## 12. Key Takeaways

- Declarative configuration describes what you want in files; controllers work out how.
- oc apply is idempotent, and oc diff previews changes before they happen.
- Server side apply tracks field owners and exposes hand edits as conflicts.
- Export live objects, strip generated fields and review before committing.
- On OpenShift, operators, OAuth, quotas and RBAC are declarative objects too.
- Next up is **Git-based environments**, which shows how to represent dev, staging and production as folders and branches in Git.
