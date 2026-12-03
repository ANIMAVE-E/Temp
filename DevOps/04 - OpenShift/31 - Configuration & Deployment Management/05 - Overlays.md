# Overlays

*OpenShift › Configuration & Deployment Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-overlays

Aarav was a platform engineer at a health insurance company in Pune. The claims API ran on OpenShift in three projects, `claims-dev`, `claims-stage` and `claims-prod`, and the Git repo had three folders of YAML, one per environment, 14 files each. Forty two files that were mostly the same, apart from a few lines nobody could list from memory.

One Tuesday the developers changed the readiness probe path from `/health` to `/health/ready`. Someone updated the dev and stage folders. Nobody touched prod. When the new image reached production at 11 AM, the old probe path returned 404, every new pod stayed out of the Service, and the rollout stalled while hospital desks waited. For 18 minutes about 9,000 cashless claim requests queued up before Aarav found the one line that had not been copied. The post mortem had a simple action item: stop copying YAML. This lesson is how Aarav did it with Kustomize overlays.

![Map of this topic. At the top is a black header node, Overlays, pointing to a dashed box with six parts. Base and overlay, shared YAML plus changes, in yellow. Folder layout, base, dev, stage and prod, in white. The prod overlay, replicas, image and namespace, in yellow. Patches, strategic merge or JSON, in white. Preview and apply, oc kustomize, diff and apply, in yellow. Interview questions, what they really ask, in grey.](../images/openshift-overlays/1796030466929-500911361.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Overlay Is

> 💡 **In one line**
> 
> An overlay is a Kustomize folder that points at a shared base and lists only what is different for one environment, such as the namespace, replica count, image tag or resource limits, so every environment is built from the same YAML with small, visible changes on top.

Kustomize is built into the `oc` and `kubectl` clients, so there is nothing extra to install. A **base** holds the manifests every environment shares. An **overlay** has its own `kustomization.yaml` that pulls in the base and then applies changes: set a namespace, change replicas, swap the image tag, patch a field. The base files are never edited by an overlay. Kustomize reads both, merges them in memory and prints plain YAML that OpenShift understands.

There are no templates and no placeholders. The base is valid YAML you could apply on its own. That is the big difference from OpenShift Templates and Helm, which you met earlier in this module.

> The base answers "what is this app?" The overlay answers "what is different here?"

---

## 2. How a Base and Overlays Fit Together

Here is the layout Aarav moved the claims API to. Fourteen files per environment became one base plus three small overlay folders.

```plaintext
claims-api/
  base/
    kustomization.yaml
    deployment.yaml
    service.yaml
    route.yaml
  overlays/
    dev/
      kustomization.yaml
    stage/
      kustomization.yaml
    prod/
      kustomization.yaml
      resources-patch.yaml
```

*Each overlay folder usually holds one kustomization.yaml and a few patch files, nothing more.*

![A shared base containing the Deployment, Service and Route, in yellow, feeds three overlays in white: the dev overlay with 1 replica and an rc image, the stage overlay with 2 replicas and image 2.7.1, and the prod overlay with 4 replicas and bigger requests. All three overlays produce rendered YAML, one full set per project, shown in black.](../images/openshift-overlays/1796030470489-933510765.png)

*One base, three overlays, three complete outputs. A change to the base reaches every environment at once.*

Overlays can also point at other overlays. A `prod-mumbai` overlay can use `../prod` as its resource and change only the Route host. Keep that chain short; two levels is plenty for most teams.

---

## 3. Writing the Base

The base is ordinary YAML. Here is the base `kustomization.yaml` and the Deployment it lists. The Service and Route are just as plain.

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
  - deployment.yaml
  - service.yaml
  - route.yaml
labels:
  - pairs:
      app: claims-api
    includeSelectors: true
```

*base/kustomization.yaml. `labels` adds app: claims-api to every resource and, with includeSelectors, to selectors too.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-api
spec:
  replicas: 1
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
          image: quay.io/shieldcover/claims-api:1.0.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /health/ready
              port: 8080
          resources:
            requests:
              cpu: 100m
              memory: 256Mi
```

*base/deployment.yaml. The probe path lives here once, so every environment gets it.*

Notice there is no namespace in the base. Leaving it out lets each overlay decide which OpenShift project the app lands in.

---

## 4. Writing the Prod Overlay

The prod overlay pulls in the base and lists four differences: the project, the replica count, the image tag and two patches.

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: claims-prod
resources:
  - ../../base
replicas:
  - name: claims-api
    count: 4
images:
  - name: quay.io/shieldcover/claims-api
    newTag: 2.7.1
patches:
  - path: resources-patch.yaml
  - target:
      kind: Route
      name: claims-api
    patch: |-
      - op: add
        path: /spec/host
        value: claims.shieldcover.in
```

*overlays/prod/kustomization.yaml*

- **namespace:** sets metadata.namespace on every resource, so the same base lands in claims-prod.
- **resources:** points at the base folder. It can also list extra files that exist only in prod.
- **replicas:** changes the replica count of a Deployment by name without writing a patch.
- **images:** rewrites the image wherever the name matches. You can set `newTag`, `newName` or a `digest`.
- **patches:** changes any other field. The first one reads a file, the second is an inline JSON patch.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-api
spec:
  template:
    spec:
      containers:
        - name: claims-api
          resources:
            requests:
              cpu: 500m
              memory: 1Gi
            limits:
              memory: 1Gi
```

*overlays/prod/resources-patch.yaml, a strategic merge patch. It only says what changes; containers are matched by name.*

Dev and stage overlays are even shorter. Dev sets `namespace: claims-dev` and a release candidate tag like `2.8.0-rc1`. Stage sets two replicas and the same tag as prod, so stage tests exactly what prod will run.

---

## 5. Patches: Strategic Merge or JSON Patch

Kustomize gives you two kinds of patch inside an overlay. Both go under the same `patches` field.

|  | Strategic merge patch | JSON patch (RFC 6902) |
|---|---|---|
| Looks like | A partial copy of the resource | A list of op, path, value steps |
| Best for | Changing several fields in one resource | Adding, removing or replacing one exact field |
| Matches lists by | Key such as container name | Index such as /containers/0 |
| Targets | The name and kind inside the file | A target block: kind, name, labelSelector |
| Works on Routes and CRDs | Yes, but lists are replaced, not merged | Yes, predictable on any type |
| Typical use | Resources, env vars, probes | Route host, removing a field |

A JSON patch can also hit many resources at once. A target with `labelSelector: app=claims-api` and `kind: Deployment` patches every matching Deployment, which is handy when one overlay holds several services.

> **Note**
> 
> Kustomize knows the merge keys for built in Kubernetes types. For OpenShift types like Route or DeploymentConfig, or for any custom resource, it does not, so a strategic merge patch on a list field replaces the whole list. Use a JSON patch there and you get exactly the change you wrote.

---

## 6. Preview, Diff and Apply

The habit that would have saved Aarav's Tuesday is to look at the final YAML before anything reaches the cluster.

![Flow in two rows. First row: edit the overlay in Git with a small change, then oc kustomize renders the final YAML, then oc diff -k compares it with the live cluster, highlighted in yellow. Second row: a pull request where the team reviews the diff, then oc apply -k or an Argo CD sync, in yellow, then the result, claims-prod updated, in black.](../images/openshift-overlays/1796030472094-363624954.png)

*Render, diff, review, then apply. Nothing reaches production unseen.*

```bash
oc kustomize overlays/prod
oc diff -k overlays/prod
oc apply -k overlays/prod
```

*`oc kustomize` only prints YAML and never talks to the cluster. `oc diff -k` compares with live objects. `oc apply -k` applies the rendered result.*

Rendering the prod overlay locally prints the merged Deployment. This is an excerpt; the namespace, replicas, image and resources all came from the overlay.

```plaintext
apiVersion: apps/v1
kind: Deployment
metadata:
  labels:
    app: claims-api
  name: claims-api
  namespace: claims-prod
spec:
  replicas: 4
  template:
    spec:
      containers:
      - image: quay.io/shieldcover/claims-api:2.7.1
        name: claims-api
        resources:
          limits:
            memory: 1Gi
          requests:
            cpu: 500m
            memory: 1Gi
```

On an OpenShift 4.x cluster, applying it after a tag bump prints one line per object. Your names will differ.

```plaintext
service/claims-api unchanged
deployment.apps/claims-api configured
route.route.openshift.io/claims-api unchanged
```

With Red Hat OpenShift GitOps, the Argo CD Application simply points `spec.source.path` at `overlays/prod`. Argo CD runs the same Kustomize build and syncs the result, so the folder in Git is the single source of truth.

---

## 7. Aarav's Fix, Step by Step

1. **Pick the base:** take the prod folder as the starting point, since it was the one actually serving users.
2. **Diff the copies:** run `diff -r dev prod` and `diff -r stage prod` to list every real difference. There were only nine.
3. **Move shared YAML into base:** Deployment, Service and Route without namespaces, with the probe path fixed once.
4. **Write three overlays:** each difference becomes a namespace, replicas, images or patches entry.
5. **Prove nothing changed:** run `oc diff -k overlays/prod` against the live cluster. An empty diff means the refactor is safe.
6. **Gate it in CI:** the pipeline runs `oc kustomize` on all three overlays and posts the prod diff on every pull request.

> 💡 **What changed**
> 
> The cluster looked exactly the same after the refactor. What changed was that a probe path, a port or a label now lives in one file. When the next probe change came three weeks later, it was one line in the base, and the pull request showed it landing in dev, stage and prod together.

---

## 8. Common Myths

**✅ Pros**

- Reality: Kustomize ships inside oc and kubectl; oc apply -k works on any OpenShift 4 cluster.
- Reality: an overlay can add, change or remove almost any field through patches.
- Reality: Kustomize and Helm mix well; many teams patch a rendered Helm chart with an overlay.
- Reality: the base stays valid YAML, so you can read and apply it on its own.

**❌ Cons**

- Myth: you need to install a separate tool to use overlays on OpenShift.
- Myth: overlays can only change the namespace and replica count.
- Myth: you must choose either Helm or Kustomize for the whole company.
- Myth: a base is a template full of placeholders.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing the base for a prod only change | The change leaks into dev and stage too | Put environment changes in that overlay only |
| Patch name does not match the base | Build fails with no matches for Id Deployment.v1.apps/... | Copy kind and name exactly from the base |
| Using namePrefix with a Route | The Route still points at the old Service name in spec.to | Patch spec.to.name or avoid namePrefix for Routes |
| Strategic merge on Route or CRD lists | Whole lists are replaced, not merged | Use a JSON patch for OpenShift and custom types |
| Applying without a diff | Surprise changes reach production | Run oc diff -k in CI and review it |
| Hardcoding namespace in base files | Overlays fight the base and objects land wrong | Leave namespace out of the base |

Older guides still show `commonLabels`, `bases` and `patchesStrategicMerge`. They are deprecated in Kustomize v5. Use `labels`, `resources` and `patches` instead.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a Kustomize overlay? | A kustomization that uses a base and adds only per environment changes |
| Base vs overlay? | Base is shared, valid YAML with no namespace; overlays never edit it |
| Strategic merge vs JSON patch? | Partial resource matched by keys vs exact op and path; JSON patch for Routes and CRDs |
| How do you check an overlay before applying? | oc kustomize to render, oc diff -k against live, review in a pull request |
| Overlays vs Helm values? | No templating, plain YAML patches; Helm uses values and Go templates, and the two can be combined |

#### A weak answer and a strong one

> Overlays are folders for each environment where we keep the YAML for that environment.

> An overlay is a kustomization that pulls in a shared base and lists only what differs, like namespace, replicas, image tag and resource patches. On OpenShift I render with oc kustomize and check oc diff -k in CI before oc apply -k or an Argo CD sync. We moved 42 copied files to one base and three overlays after a probe change missed prod, and that class of outage went away.

The first answer describes the copy and paste setup that caused the outage. The second explains the mechanism, the safety checks and a real result.

---

## 11. Try This Today

You need only a laptop with `kubectl` or `oc`; no cluster is required to render.

- **Build a base:** create base/ with a Deployment and Service for nginx and a kustomization.yaml listing them.
- **Add two overlays:** overlays/dev with 1 replica and overlays/prod with 3 replicas, namespace prod and image tag 1.27.
- **Render both:** run `kubectl kustomize overlays/dev` and `kubectl kustomize overlays/prod` and compare the output side by side.
- **Break it on purpose:** rename the Deployment in a patch file and read the error Kustomize prints.
- **Optional:** on the free Developer Sandbox for Red Hat OpenShift, run `oc apply -k overlays/dev` in your own project.

---

## 12. Key Takeaways

- A base holds shared, valid YAML; an overlay lists only what is different for one environment.
- namespace, replicas, images and patches cover most per environment changes.
- Use strategic merge patches for built in types and JSON patches for Routes and custom resources.
- Always render with oc kustomize and check oc diff -k before oc apply -k.
- One change in the base reaches every environment, which removes copy and paste drift.
- Next up is **ConfigMaps**, which shows how to generate and roll out configuration per environment with the same overlays.
