# Kustomize

*OpenShift › Configuration & Deployment Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-kustomize

Kartik ran the platform team at an edtech company in Hyderabad that streamed live classes to about 40,000 students every evening. A small service called `class-notifier` sent the "your class starts in 5 minutes" SMS and app alerts. Its Jenkins pipeline deployed to OpenShift by running `sed` on the YAML: one line to swap the image tag, one to change replicas, one to switch the SMS provider from sandbox to live.

One Monday a developer made the image regex a little more general so it would also work for a new service. It matched every `image:` line in the file, including the log shipper sidecar. Both containers in the pod became copies of the notifier, both tried to listen on port 8080, and every new pod went into CrashLoopBackOff. For 22 minutes no class reminders went out, and around 4,000 students joined their 7 PM class late.

Kartik did not want to replace three sed lines with a full Helm chart for a service the team already kept as plain YAML. The answer was Kustomize, which is built into `oc` and changes YAML by understanding its structure instead of matching text. This lesson follows that switch.

![Map of this topic. A black header node labelled Kustomize points to six parts. Template free YAML, plain files plus changes. Patches, strategic merge and JSON. kustomization.yaml, with resources, labels and images. Using it on OpenShift, oc apply -k and Argo CD. Generators, ConfigMaps with hashes. Interview questions, what they really ask.](../images/openshift-kustomize/1796030493389-62748502.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Kustomize Is

> 💡 **In one line**
> 
> Kustomize customises plain Kubernetes YAML without templates: you keep normal manifests, describe the changes you want in a kustomization.yaml file, and Kustomize produces new YAML with those changes applied.

Kustomize started as a separate project and was built into `kubectl` in version 1.14. Because `oc` is built on `kubectl`, every OpenShift CLI has it too. Two commands do most of the work:

- **oc kustomize DIR:** prints the final YAML for a folder. Nothing touches the cluster.
- **oc apply -k DIR:** builds the same YAML and applies it to the current project or to the namespace set in the files.

The standalone `kustomize` binary is usually a little newer than the copy inside `oc`, and it adds handy commands such as `kustomize edit set image` for pipelines. The files you write are the same for both.

---

## 2. Why Template Free Matters

With Kustomize, every YAML file in Git is valid YAML that you could apply on its own. There are no `{{ }}` placeholders to read around and no text matching that can hit the wrong line.

|  | sed in a pipeline | Helm | Kustomize |
|---|---|---|---|
| Understands YAML structure | No, it edits text | Partly, it renders text from templates | Yes, it edits objects by kind and name |
| Source files valid on their own | Yes | No, they contain placeholders | Yes |
| Extra tool on OpenShift | No | Yes, the helm binary | No, it is inside oc |
| Release history and rollback | No | Yes | No, Git history is the record |
| Typical use | Quick hacks that age badly | Packaging apps for many users | Your own apps and tweaking other people's YAML |

Kustomize and Helm are not rivals. Many teams render a vendor's Helm chart once, commit the output and then keep their own changes as Kustomize patches. OpenShift GitOps (Argo CD) understands both.

---

## 3. The kustomization.yaml File

Every Kustomize folder has one `kustomization.yaml`. Kartik's first step was to put the existing, untouched YAML into a folder called `base`.

```plaintext
class-notifier/
  base/
    deployment.yaml
    service.yaml
    kustomization.yaml
  overlays/
    prod/
      kustomization.yaml
      resources-patch.yaml
```

*A base with the shared YAML and one folder per environment. The next lessons in this module go deeper into overlays.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: class-notifier
spec:
  replicas: 2
  selector:
    matchLabels:
      app: class-notifier
  template:
    metadata:
      labels:
        app: class-notifier
    spec:
      containers:
        - name: notifier
          image: quay.io/learnhub/class-notifier:1.8.0
          ports:
            - containerPort: 8080
          envFrom:
            - configMapRef:
                name: notifier-config
          resources:
            requests:
              cpu: 100m
              memory: 128Mi
        - name: log-shipper
          image: quay.io/learnhub/log-shipper:3.1.0
```

*base/deployment.yaml, plain YAML with no placeholders. Notice the second container, the one sed used to break.*

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
  - deployment.yaml
  - service.yaml
labels:
  - pairs:
      team: classroom
    includeSelectors: false
configMapGenerator:
  - name: notifier-config
    literals:
      - LOG_LEVEL=info
      - SMS_PROVIDER=sandbox
```

*base/kustomization.yaml*

- **resources:** the files or folders to include. A folder entry pulls in that folder's own kustomization.
- **labels:** adds labels to every object. `includeSelectors: false` keeps selectors untouched, which matters because a Deployment's selector cannot change after creation.
- **configMapGenerator:** builds a ConfigMap from literals, files or env files, so you never hand write the ConfigMap YAML.

![How Kustomize builds output, top to bottom. kustomization.yaml, the recipe for one folder. Load resources, plain YAML and other folders. Run generators, highlighted in yellow, which create ConfigMaps and Secrets. Run transformers and patches, also yellow, which set the namespace, labels and images and apply patches. Final YAML, shown in black, is printed or sent to the cluster.](../images/openshift-kustomize/1796030495953-222798620.png)

*Kustomize loads, generates, then transforms. The order is fixed, so the result is predictable.*

---

## 4. Generators and the Hash Suffix

Build the base and look closely at the ConfigMap name. The output below comes from `oc kustomize base` on Kartik's laptop, trimmed for space.

```bash
oc kustomize base
```

```plaintext
apiVersion: v1
data:
  LOG_LEVEL: info
  SMS_PROVIDER: sandbox
kind: ConfigMap
metadata:
  labels:
    team: classroom
  name: notifier-config-5mm68mb9h7
---
apiVersion: v1
kind: Service
metadata:
  labels:
    team: classroom
  name: class-notifier
...
---
apiVersion: apps/v1
kind: Deployment
...
        - configMapRef:
            name: notifier-config-5mm68mb9h7
        image: quay.io/learnhub/class-notifier:1.8.0
```

Kustomize added a hash of the data to the name, `notifier-config-5mm68mb9h7`, and updated the reference inside the Deployment to match. When the data changes, the hash changes, the Deployment's pod template changes, and OpenShift rolls out new pods automatically. Without the hash, pods keep running with the old values until someone restarts them.

> **Note**
> 
> Old hashed ConfigMaps stay in the project after each change. They are harmless and small, but clean them up from time to time or let Argo CD prune them.

---

## 5. Changing Things Per Environment

The prod folder points at the base and lists only what is different. This is the file that replaced the three sed lines.

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: classroom-prod
resources:
  - ../../base
images:
  - name: quay.io/learnhub/class-notifier
    newTag: 1.9.2
replicas:
  - name: class-notifier
    count: 6
configMapGenerator:
  - name: notifier-config
    behavior: merge
    literals:
      - SMS_PROVIDER=live
patches:
  - path: resources-patch.yaml
  - target:
      kind: Deployment
      name: class-notifier
    patch: |-
      - op: add
        path: /spec/template/spec/containers/0/env
        value:
          - name: REGION
            value: ap-south-1
```

*overlays/prod/kustomization.yaml*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: class-notifier
spec:
  template:
    spec:
      containers:
        - name: notifier
          resources:
            requests:
              cpu: 500m
              memory: 512Mi
            limits:
              memory: 1Gi
```

*overlays/prod/resources-patch.yaml, a strategic merge patch. It looks like a cut down Deployment and is merged into the real one by container name.*

- **namespace:** puts every object into `classroom-prod`.
- **images:** changes the tag only for containers whose image name is `quay.io/learnhub/class-notifier`. The log shipper is left alone because its name does not match.
- **replicas:** sets the replica count for the named Deployment.
- **behavior: merge:** changes one key in the base ConfigMap and keeps the rest.
- **patches:** takes strategic merge patches from files and JSON 6902 patches inline. The JSON patch here adds an env list at an exact path. Because that path says `containers/0`, it depends on the notifier staying the first container.

```bash
oc kustomize overlays/prod | grep -E 'image:|replicas:'
```

*A quick check that only the right container changed.*

```plaintext
  replicas: 6
        image: quay.io/learnhub/class-notifier:1.9.2
      - image: quay.io/learnhub/log-shipper:3.1.0
```

The fields `patchesStrategicMerge`, `patchesJson6902` and `commonLabels` still appear in older blog posts. They are deprecated in Kustomize v5; use `patches` and `labels` in new files.

---

## 6. Running Kustomize on OpenShift

```bash
oc diff -k overlays/prod
oc apply -k overlays/prod
```

*`oc diff -k` shows what would change against the live objects. `oc apply -k` applies it.*

On the first apply against an existing project the output looks like this; object names will match your own files.

```plaintext
configmap/notifier-config-585g868fgf created
service/class-notifier configured
deployment.apps/class-notifier configured
```

![From Git to the cluster, in two rows. First row: the base, with the deployment, service and config, feeds the prod overlay, highlighted in yellow, which changes the image, replicas and patches. Second row: render, also yellow, done by oc apply -k or Argo CD, then the classroom-prod project, shown in black, where objects are created or updated.](../images/openshift-kustomize/1796030497283-699110461.png)

*The base never changes per environment. Only the overlay does, and something renders the two together.*

In OpenShift GitOps, an Argo CD Application whose path contains a `kustomization.yaml` is rendered with Kustomize automatically, so the same folder works from a laptop and from GitOps without any change.

---

## 7. Kartik's Fix, Step by Step

1. **Freeze the YAML:** copy the live, working YAML into `base/` without placeholders.
2. **Move the sed lines:** turn each sed command into a Kustomize field: `images`, `replicas` and a ConfigMap merge.
3. **Compare:** run `oc kustomize overlays/prod` and `oc diff -k overlays/prod` until the only differences are the intended ones.
4. **Change the pipeline:** replace sed with `kustomize edit set image quay.io/learnhub/class-notifier:$TAG` in the overlay, commit, and run `oc apply -k`.
5. **Guard it:** add a CI step that runs `oc kustomize` for every overlay, so a broken patch fails the build instead of the deploy.

> 💡 **What changed**
> 
> The YAML, the cluster and the service were the same. What changed was that edits now target an object by kind, name and field, so a new image tag can only reach the container it was meant for. The next release went out in four minutes, and the log shipper never noticed.

---

## 8. Common Myths

**✅ Pros**

- Reality: Kustomize is built into oc and kubectl, so there is nothing extra to install.
- Reality: Kustomize handles images, replicas, namespaces, ConfigMaps and any field through patches.
- Reality: many teams use Helm for third party charts and Kustomize for their own changes on top.
- Reality: strategic merge patches match containers by name, so reordering the base does not break them.

**❌ Cons**

- Myth: Kustomize is a separate tool you must install on every runner.
- Myth: Kustomize can only add labels and change the namespace.
- Myth: you must choose either Helm or Kustomize for the whole company.
- Myth: every patch breaks as soon as someone reorders the base YAML.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using commonLabels on an existing Deployment | Selectors change and the apply fails as immutable | Use labels with includeSelectors: false |
| Writing ConfigMap YAML by hand | Pods keep old values until restarted | Use configMapGenerator for the hash suffix |
| Patching a container by list index without checking | The patch hits the wrong container after a reorder | Prefer strategic merge patches matched by name |
| Copying the base into every environment | Fixes must be made in many places again | Point overlays at ../../base |
| Skipping oc diff -k before apply | Surprise changes reach prod | Diff first, then apply |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Kustomize? | Template free customisation of plain YAML through kustomization.yaml, built into kubectl and oc |
| Strategic merge patch vs JSON 6902 patch? | Strategic merge looks like partial YAML and merges by name; JSON patch uses exact paths and operations |
| Why does configMapGenerator add a hash? | A data change renames the ConfigMap, updates references and triggers a rollout |
| How do you change an image tag safely? | The images field or kustomize edit set image, never sed |
| Helm or Kustomize? | Helm for packaging and rollback; Kustomize for your own YAML and overlays; they combine well |

#### A weak answer and a strong one

> Kustomize is like Helm but simpler. You use it to change YAML files.

> Kustomize keeps plain manifests in a base and applies changes from a kustomization.yaml: namespace, labels, images, replicas, generated ConfigMaps with hash suffixes and patches. It is built into oc, so I use oc diff -k and oc apply -k, and Argo CD renders the same folders. We replaced sed based tag changes with the images field after a regex hit a sidecar, and that class of bug went away.

The second answer names the real fields, explains why the hash matters and ends with a real problem it solved. Interviewers then ask about patches or overlays, which the candidate is ready for.

---

## 11. Try This Today

All of this works on a laptop with no cluster, and the last step works on the free Developer Sandbox for Red Hat OpenShift.

- **Make a base:** create a folder with a small Deployment and Service and a kustomization.yaml that lists them.
- **Add a generator:** add a configMapGenerator, run `kubectl kustomize base` and note the hash; change a value and watch the hash change.
- **Add a prod folder:** point it at `../../base`, set `images`, `replicas` and one strategic merge patch, and render it.
- **Apply for real:** log in to the Developer Sandbox with `oc login`, then run `oc diff -k` and `oc apply -k`.

---

## 12. Key Takeaways

- Kustomize customises plain YAML without templates and is built into oc and kubectl.
- A kustomization.yaml lists resources and the changes to make: namespace, labels, images, replicas, generators and patches.
- configMapGenerator adds a hash suffix so config changes trigger rollouts automatically.
- Use patches and labels in new files; patchesStrategicMerge and commonLabels are deprecated.
- Always run oc kustomize or oc diff -k before oc apply -k.
- Next up is **Environment-specific configurations**, which shows how to keep dev, staging and prod different in a clean, reviewable way.
