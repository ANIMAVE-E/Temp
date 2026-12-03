# Deployment manifests

*OpenShift › Configuration & Deployment Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-deployment-manifests

Aadhya was a platform engineer at a health insurance company in Hyderabad. The claims team ran their claims processing API on OpenShift, and it handled about 18,000 claim uploads a day from hospitals across Telangana and Andhra Pradesh. The app had been set up two years earlier by a contractor who used `oc new-app`, a few clicks in the web console and a long list of `oc set env` commands. It worked, so nobody touched it.

Then the security team asked for a disaster recovery drill: rebuild the claims app on the standby cluster in Chennai within one hour. Aadhya opened the Git repo and found only source code. There was no YAML anywhere. It took 6 hours of copying settings out of the live cluster, guessing which environment variables mattered and fixing a missing health check before the standby copy served a single request. The drill was marked failed, and the audit report said one line: *"Application state exists only inside the cluster."*

This lesson is about the fix: writing the app's full desired state as deployment manifests, keeping them in Git, and checking them before they ever touch a cluster.

![Map of this topic. A black header node, Deployment manifests, points to six parts. What a manifest is, desired state in YAML. The full set, one app needs many objects. Folders in Git, base and overlays. Check before apply, schema check, dry run and diff. Export cleanly, strip server fields. And interview questions, what they really ask.](../images/openshift-deployment-manifests/1796030488366-794607840.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Deployment Manifest Is

> 💡 **In one line**
> 
> A deployment manifest is a YAML (or JSON) file that describes the desired state of an application's objects on the cluster, such as a Deployment, Service and Route, so that `oc apply` can create or update them the same way every time.

A manifest does not say *how* to build the app. It says *what should exist*: three replicas of this image, listening on this port, reachable at this URL, reading this config. The OpenShift API server stores that object, and controllers keep working until the real state matches it.

That is why manifests matter so much for operations. A command like `oc scale --replicas=3` changes the cluster and leaves no record. A manifest with `replicas: 3` in Git is reviewable, repeatable and recoverable. The phrase you will hear for this is **declarative** configuration.

> If it is not in a manifest in Git, it does not exist after the next cluster rebuild.

---

## 2. The Full Set One App Needs

A single web API on OpenShift is rarely one file. Here is the usual set and what each object does.

| Kind | apiVersion | What it does | Required? |
|---|---|---|---|
| Deployment | apps/v1 | Runs and updates the pods through ReplicaSets | Yes |
| Service | v1 | Gives the pods one stable internal name and port | Yes, if anything calls the app |
| Route | route.openshift.io/v1 | Exposes the Service outside the cluster through the router | Only for external traffic |
| ConfigMap | v1 | Non secret settings such as log level | Usually |
| Secret | v1 | Passwords and keys, kept out of plain Git | Usually, managed separately |
| HorizontalPodAutoscaler | autoscaling/v2 | Scales replicas on CPU or memory | Optional |
| PodDisruptionBudget | policy/v1 | Keeps enough pods up during node drains | Recommended in production |

New work on OpenShift 4 should use the standard Kubernetes `Deployment`. The older `DeploymentConfig` has been deprecated since OpenShift 4.14, so do not write new manifests with it.

---

## 3. Writing the Core Manifests

These are the manifests Aadhya wrote for the claims API. Every field earns its place.

#### The Deployment

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-api
  labels:
    app.kubernetes.io/name: claims-api
    app.kubernetes.io/part-of: claims
spec:
  replicas: 2
  selector:
    matchLabels:
      app.kubernetes.io/name: claims-api
  template:
    metadata:
      labels:
        app.kubernetes.io/name: claims-api
        app.kubernetes.io/part-of: claims
    spec:
      containers:
        - name: claims-api
          image: quay.io/acme-insure/claims-api:2.7.1
          ports:
            - containerPort: 8080
              name: http
          envFrom:
            - configMapRef:
                name: claims-api-config
            - secretRef:
                name: claims-api-db
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
            limits:
              memory: 768Mi
          readinessProbe:
            httpGet:
              path: /health/ready
              port: http
            periodSeconds: 10
          livenessProbe:
            httpGet:
              path: /health/live
              port: http
            initialDelaySeconds: 30
            periodSeconds: 15
          securityContext:
            allowPrivilegeEscalation: false
            runAsNonRoot: true
            capabilities:
              drop: ["ALL"]
            seccompProfile:
              type: RuntimeDefault
```

*base/deployment.yaml. A pinned image tag, probes, requests and a security context that fits the restricted-v2 SCC.*

- **selector and template labels:** must match. The selector is immutable after creation, so pick stable labels such as `app.kubernetes.io/name` on day one.
- **image:** uses a fixed tag, `2.7.1`, never `latest`, so the manifest says exactly what runs.
- **envFrom:** loads every key from the ConfigMap and the Secret as environment variables.
- **securityContext:** does not set `runAsUser`. OpenShift assigns a random UID from the project's range, and the restricted-v2 SCC accepts this block as it is.

#### The Service and the Route

```yaml
apiVersion: v1
kind: Service
metadata:
  name: claims-api
  labels:
    app.kubernetes.io/name: claims-api
spec:
  selector:
    app.kubernetes.io/name: claims-api
  ports:
    - name: http
      port: 8080
      targetPort: http
---
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: claims-api
  labels:
    app.kubernetes.io/name: claims-api
spec:
  to:
    kind: Service
    name: claims-api
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

*base/service.yaml and base/route.yaml shown together. The Route has no host, so OpenShift generates one from the route name, project and cluster domain.*

The Service selector matches the pod labels, and `targetPort: http` points at the named container port, so a port change later touches only the Deployment. The Route terminates TLS at the router (`edge`) and redirects plain HTTP to HTTPS.

---

## 4. Organising Manifests in Git

Manifests live next to the app or in a separate config repo. The common layout keeps one base and a small overlay per environment, which you met in the Kustomize and Overlays topics.

```plaintext
claims-deploy/
  base/
    kustomization.yaml
    configmap.yaml
    deployment.yaml
    service.yaml
    route.yaml
  overlays/
    dev/
      kustomization.yaml
    prod/
      kustomization.yaml
```

*One folder per environment. Only the differences live in the overlays.*

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
  - configmap.yaml
  - deployment.yaml
  - service.yaml
  - route.yaml
```

*base/kustomization.yaml lists every manifest in the base.*

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: claims-prod
resources:
  - ../../base
replicas:
  - name: claims-api
    count: 3
```

*overlays/prod/kustomization.yaml sets the namespace and the production replica count.*

Notice what is *not* in Git: the Secret. Its YAML would contain the database password in base64, which is encoding, not encryption. Teams create it separately, or use Sealed Secrets or the External Secrets Operator, covered in the Secrets topic.

---

## 5. Checking Manifests Before You Apply

A typo in a manifest can take down production as easily as a bug in code. Aadhya set up three checks, from cheapest to most realistic.

![Pipeline in two rows. First row: Git repo, where manifests are reviewed in a PR. Then kubeconform, a schema check. Then server dry run, highlighted, running admission checks. Second row: oc diff, highlighted, to see the change. Then oc apply -k, to apply the YAML. Finally rollout status, the black outcome node, where new pods become Ready.](../images/openshift-deployment-manifests/1796030490206-307581179.png)

*Each check catches a different kind of mistake before real pods change.*

#### 1. Schema check with no cluster

```bash
kubectl kustomize overlays/prod | kubeconform -strict -ignore-missing-schemas -summary -
```

*Render the overlay and validate each object against the Kubernetes JSON schemas. -strict rejects unknown fields such as a misspelt readinessprobe.*

```plaintext
Summary: 4 resources found parsing stdin - Valid: 3, Invalid: 0, Errors: 0, Skipped: 1
```

*Run on a laptop against the claims overlay. The Route is skipped because it is an OpenShift type with no schema in the default Kubernetes set.*

#### 2. Server side dry run

```bash
oc apply -k overlays/prod --dry-run=server
```

*The API server runs full validation and admission, including SCC checks, quotas and defaults, but stores nothing.*

```plaintext
configmap/claims-api-config created (server dry run)
service/claims-api unchanged (server dry run)
deployment.apps/claims-api configured (server dry run)
route.route.openshift.io/claims-api unchanged (server dry run)
```

*From an OpenShift 4.18 cluster where the app already existed. Your objects will differ.*

#### 3. See the exact change

```bash
oc diff -k overlays/prod
```

*Shows a unified diff between the live objects and what they would become after apply. It exits with code 1 when there are differences.*

```plaintext
diff -u -N /tmp/LIVE-2771583329/apps.v1.Deployment.claims-prod.claims-api /tmp/MERGED-1293340111/apps.v1.Deployment.claims-prod.claims-api
--- /tmp/LIVE-2771583329/apps.v1.Deployment.claims-prod.claims-api
+++ /tmp/MERGED-1293340111/apps.v1.Deployment.claims-prod.claims-api
@@ -6,7 +6,7 @@
-  generation: 4
+  generation: 5
@@ -14,7 +14,7 @@
-  replicas: 2
+  replicas: 3
```

*Shortened output. The generation bump is expected; the replicas line is the real change.*

Only after these three checks does the real `oc apply -k overlays/prod` run, followed by `oc rollout status deployment/claims-api -n claims-prod`.

```plaintext
Waiting for deployment "claims-api" rollout to finish: 2 of 3 updated replicas are available...
deployment "claims-api" successfully rolled out
```

---

## 6. Exporting From a Live Cluster Without the Noise

When an app already runs, like Aadhya's, the fastest start is to export what exists. But `oc get -o yaml` returns the object as the server sees it, with many fields you must never commit.

![Top to bottom flow. A live object, read with oc get deployment -o json. Then drop server fields such as status, uid and resourceVersion. Then drop generated values such as clusterIP, the route host and the revision annotation. The result is a clean manifest, committed to Git, shown as the black outcome node.](../images/openshift-deployment-manifests/1796030493404-746940401.png)

*Exported YAML is a starting point. It needs cleaning before it becomes a manifest.*

```bash
oc get deployment claims-api -n claims -o json \
  | jq 'del(.status, .metadata.uid, .metadata.resourceVersion, .metadata.creationTimestamp, .metadata.generation, .metadata.managedFields, .metadata.annotations)' \
  > claims-api-export.json
```

*Strip the fields the server owns. Check the remaining labels and spec by hand before converting to YAML.*

| Field | Why it must go | Where it appears |
|---|---|---|
| status | Written by controllers, never by you | Every object |
| metadata.uid, resourceVersion, creationTimestamp | Unique to that one cluster | Every object |
| deployment.kubernetes.io/revision annotation | A counter the Deployment controller keeps | Deployment |
| spec.clusterIP and clusterIPs | Assigned by the cluster; another cluster will reject or conflict | Service |
| spec.host (when generated) | Contains the old cluster's domain | Route |
| openshift.io/generated-by annotation | Leftover from oc new-app | Objects created by new-app |

> **Note**
> 
> Never commit the output of `oc get secret -o yaml`. Export the key names only, and recreate the Secret on the new cluster from your vault.

---

## 7. Aadhya's Drill, Replayed Properly

Three weeks later the security team ran the drill again. This time the claims app had a `claims-deploy` repo and a pipeline. Here is how the hour went.

1. **Log in to the standby:** `oc login https://api.dr-chennai.example.in:6443` with a service account token.
2. **Create the project:** `oc new-project claims-prod`.
3. **Restore the Secret:** the External Secrets Operator pulled `claims-api-db` from the vault in about 20 seconds.
4. **Check:** `oc apply -k overlays/prod --dry-run=server` returned four *created (server dry run)* lines.
5. **Apply:** `oc apply -k overlays/prod`.
6. **Verify:** `oc rollout status` finished, and `curl -s https://claims-api-claims-prod.apps.dr-chennai.example.in/health/ready` returned `{"status":"UP"}`.

The whole rebuild took 11 minutes instead of 6 hours. The audit line was closed with a link to the repo.

> 💡 **What changed**
> 
> The cluster, the image and the team were the same. What changed was that the app's full desired state now lived in reviewed files instead of in someone's command history. A cluster became something you can replace, not something you are scared to lose.

---

## 8. Common Myths

**✅ Pros**

- Reality: manifests are the only record of desired state that survives a cluster rebuild.
- Reality: oc get -o yaml output needs cleaning before it can be applied elsewhere.
- Reality: a server dry run catches SCC, quota and admission errors that schema checks cannot see.
- Reality: Secrets should be created from a vault or encrypted, not stored as plain YAML in Git.

**❌ Cons**

- Myth: if the app runs fine, the cluster itself is good enough as the source of truth.
- Myth: exporting live objects gives you ready to use manifests.
- Myth: kubeconform passing means the cluster will accept the manifest.
- Myth: base64 in a Secret manifest makes it safe to commit.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using image tag latest | Two pods can run different code and rollbacks are guesswork | Pin a version tag or an image digest |
| Setting runAsUser: 1000 | Pods are rejected by the restricted-v2 SCC | Leave the UID to OpenShift and set runAsNonRoot |
| Changing selector labels later | The apply fails because the selector is immutable | Choose stable labels at the start |
| Committing exported YAML as is | Old clusterIP, uid and host values break the new cluster | Strip server owned and generated fields |
| Editing live objects with oc edit | The next apply silently undoes the change | Change the manifest, review it, then apply |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a deployment manifest? | Declarative YAML of desired state, applied with oc apply, stored in Git |
| Which objects does a typical OpenShift app need? | Deployment, Service, Route, ConfigMap, Secret, and PDB or HPA in production |
| How do you validate manifests before apply? | Schema check, server dry run, oc diff, then apply and watch the rollout |
| Deployment or DeploymentConfig for new apps? | Deployment; DeploymentConfig is deprecated since 4.14 |
| Why not commit oc get -o yaml output? | Status, uid, resourceVersion, clusterIP and generated hosts belong to one cluster |

#### A weak answer and a strong one

> A manifest is a YAML file. I write it and run oc apply.

> A manifest is the declarative desired state of the app: a Deployment with pinned images and probes, a Service, a Route and its config. We keep them in Git with a Kustomize base and overlays, run kubeconform and a server dry run in the pipeline, review oc diff, and only then apply. When we rebuilt our claims app on a DR cluster it took 11 minutes because nothing lived only in the cluster.

The strong answer shows the full set of objects, a validation habit and a real result. Interviewers can follow up on any part of it.

---

## 11. Try This Today

You can do this free with the Developer Sandbox for Red Hat OpenShift, or locally with OpenShift Local.

- **Write:** a Deployment, Service and Route for the image `quay.io/openshift/origin-hello-openshift`, with a Kustomize base listing all three.
- **Validate:** with `kubectl kustomize . | kubeconform -strict -ignore-missing-schemas -summary -` on your laptop.
- **Dry run:** with `oc apply -k . --dry-run=server`, then apply for real.
- **Change:** the replicas from 1 to 2 in the file and read `oc diff -k .` before applying.
- **Export:** the live Deployment with `oc get -o json` and list every field you would delete before committing it.

---

## 12. Key Takeaways

- A deployment manifest is the declarative desired state of an app, applied with oc apply and stored in Git.
- A typical OpenShift app needs a Deployment, Service, Route and config, plus a PDB or HPA in production.
- Use Deployment for new work, pin image tags, add probes and leave the UID to OpenShift.
- Check in layers: kubeconform, server dry run, oc diff, then apply and watch the rollout.
- Exported YAML must be stripped of status, uid, clusterIP, generated hosts and Secret values.
- Next up is **Parameterization**, which shows how one set of manifests takes different values per environment without copying files.
