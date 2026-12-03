# ConfigMaps

*OpenShift › Configuration & Deployment Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-configmaps-3

Saanvi was an SRE at a cloud kitchen startup in Hyderabad. Every lunch rush, about 6,000 orders an hour went through the checkout service on OpenShift, and the payment gateway had been slow all week. The fix looked tiny: raise `PAYMENT_TIMEOUT_MS` from 3000 to 8000 in the `checkout-config` ConfigMap. Saanvi ran `oc apply` at 12:05 PM, saw `configmap/checkout-config configured` and went back to the dashboard.

Nothing improved. UPI payments kept timing out at three seconds and customers kept seeing "Payment failed". For 40 minutes the team blamed the gateway, while roughly 2,300 orders failed. Then a developer asked a simple question: "Did the pods restart?" They had not. The app read the timeout from an environment variable once, at startup, and the old pods were still holding 3000. One `oc rollout restart` fixed it. The real fix, the one in this lesson, made sure a config change can never again sit unused.

![Map of this topic. At the top is a black header node, ConfigMaps, pointing to a dashed box with six parts. Config as a deploy input, versioned with the app, in yellow. Why pods miss changes, env, volume and subPath, in white. configMapGenerator, base and overlay values, in white. Hash suffix rollouts, new data and new pods, in yellow. Rollout triggers, hash, checksum and restart, in white. Interview questions, what they really ask, in grey.](../images/openshift-configmaps-3/1796030515207-975283704.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. ConfigMaps as Part of the Deployment

> 💡 **In one line**
> 
> A ConfigMap stores non secret settings as key value pairs or whole files, and in a managed deployment it should be generated, versioned and rolled out together with the Deployment that uses it, so a config change reaches running pods as reliably as a new image.

You met ConfigMaps earlier in the course: create one, use it as environment variables, mount it as files. This module is about **configuration and deployment management**, so the question here is different. How do you keep ConfigMaps in Git, give each environment its own values, and make sure every change actually reaches the pods?

The honest answer is that a ConfigMap and the Deployment that reads it are one unit. If you change one without the other, you get Saanvi's lunch rush.

> A config change that does not restart anything is a change you have not shipped yet.

---

## 2. Why Pods Miss ConfigMap Changes

When you update a ConfigMap in place, OpenShift stores the new data straight away. What the running containers see depends on how they consume it.

![A ConfigMap edited in place with oc apply under the same name, in yellow, fans out to three ways pods consume it. Environment variables, read once at container start, in white. A volume mount, where the file is refreshed later, in white. A subPath mount, never refreshed, in grey. All three lead to the same black outcome: new pods are needed to be sure of the new values.](../images/openshift-configmaps-3/1796030523080-548504549.png)

*Only a fresh pod is guaranteed to see new ConfigMap data.*

| How the pod uses it | What happens on an in place edit | App needs |
|---|---|---|
| env or envFrom | Nothing. Values were copied in at container start | A new pod |
| Volume mount | The kubelet updates the file, usually within a minute or so | Code that reloads the file |
| Volume with subPath | Never updated for that container | A new pod |
| Read through the API | App sees it on the next read or watch event | Code and RBAC to read ConfigMaps |

Most Java, Node and Python services read settings once at startup. So in practice, a new pod is the only dependable way to apply a change.

---

## 3. Generating ConfigMaps with Kustomize

Instead of writing a ConfigMap by hand, you let Kustomize generate it from literals and files kept next to the app manifests. This is the base for Saanvi's checkout service.

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
  - deployment.yaml
configMapGenerator:
  - name: checkout-env
    literals:
      - PAYMENT_TIMEOUT_MS=3000
      - LOG_LEVEL=INFO
  - name: checkout-files
    files:
      - application.properties
```

*base/kustomization.yaml. One ConfigMap for environment variables, one for a properties file.*

```plaintext
server.port=8080
retry.max-attempts=3
cache.ttl-seconds=60
```

*base/application.properties, a plain file kept in Git and reviewed like code.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
spec:
  replicas: 2
  selector:
    matchLabels:
      app: checkout
  template:
    metadata:
      labels:
        app: checkout
    spec:
      containers:
        - name: checkout
          image: quay.io/tiffinbox/checkout:4.2.0
          envFrom:
            - configMapRef:
                name: checkout-env
          volumeMounts:
            - name: config
              mountPath: /config
              readOnly: true
      volumes:
        - name: config
          configMap:
            name: checkout-files
```

*base/deployment.yaml refers to the plain names checkout-env and checkout-files.*

- **literals:** key=value pairs that become data keys, good for a handful of environment variables.
- **files:** each file becomes one key named after the file, good for properties, YAML or nginx config.
- **envs:** reads a .env style file of KEY=value lines into separate keys.

---

## 4. Per Environment Values with Overlays

The prod overlay changes only the values that differ. `behavior: merge` tells Kustomize to update the base ConfigMap instead of creating a second one.

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: checkout-prod
resources:
  - ../../base
configMapGenerator:
  - name: checkout-env
    behavior: merge
    literals:
      - PAYMENT_TIMEOUT_MS=8000
      - LOG_LEVEL=WARN
```

*overlays/prod/kustomization.yaml*

| behavior | What it does | Use it when |
|---|---|---|
| create (default) | Makes a new ConfigMap; fails if the name already exists | The ConfigMap is defined in this kustomization |
| merge | Adds or overwrites keys in the base ConfigMap | An overlay changes a few values |
| replace | Throws away base keys and uses only the overlay's | An environment needs a completely different set |

---

## 5. The Hash Suffix and Automatic Rollouts

Here is the part that fixes Saanvi's problem. Kustomize adds a short hash of the data to every generated name, and rewrites every reference to it in the same build. Rendering the prod overlay locally gives this; the hashes are real for exactly these values.

```bash
oc kustomize overlays/prod
```

```plaintext
apiVersion: v1
data:
  LOG_LEVEL: WARN
  PAYMENT_TIMEOUT_MS: "8000"
kind: ConfigMap
metadata:
  name: checkout-env-672t9b29d7
  namespace: checkout-prod
...
      containers:
      - envFrom:
        - configMapRef:
            name: checkout-env-672t9b29d7
...
      volumes:
      - configMap:
          name: checkout-files-45462d5b9b
        name: config
```

Change any value and the hash changes. The new name lands in the Deployment's pod template, the template is now different, and OpenShift starts a normal rolling update. No one has to remember a restart.

![Flow in two rows. First row: edit the overlay to set the timeout to 8000, then the Kustomize hash gives a new ConfigMap name, in yellow, then the template is updated and points at the new name. Second row: the change is seen because the pod template differs, then a rolling update starts new pods, in yellow, then the black outcome, pods use 8000 ms with no manual restart.](../images/openshift-configmaps-3/1796030524362-895241328.png)

*A new hash means a new pod template, and a new pod template means a rollout.*

On an OpenShift 4.x cluster, applying the overlay and watching the rollout looks like this. Your hashes and timings will differ.

```bash
oc apply -k overlays/prod
oc rollout status deployment/checkout -n checkout-prod
oc get configmaps -n checkout-prod
```

```plaintext
configmap/checkout-env-672t9b29d7 created
configmap/checkout-files-45462d5b9b unchanged
deployment.apps/checkout configured
Waiting for deployment "checkout" rollout to finish: 1 out of 2 new replicas have been updated...
Waiting for deployment "checkout" rollout to finish: 1 old replicas are pending termination...
deployment "checkout" successfully rolled out
NAME                        DATA   AGE
checkout-env-672t9b29d7     2      38s
checkout-env-hfgtdgcm54     2      19d
checkout-files-45462d5b9b   1      19d
kube-root-ca.crt            1      62d
openshift-service-ca.crt    1      62d
```

> **Note**
> 
> The old checkout-env-hfgtdgcm54 is still there. That is useful, because oc rollout undo can return to the previous ReplicaSet and its ConfigMap still exists. Clean old ones up with pruning in Argo CD or a scheduled job, not by hand during an incident.

---

## 6. Other Ways to Trigger a Rollout

| Method | How it works | Good for | Watch out for |
|---|---|---|---|
| Kustomize hash suffix | New name in pod template on every data change | Kustomize and GitOps repos | Old ConfigMaps pile up until pruned |
| Helm checksum annotation | sha256sum of the rendered ConfigMap in a pod annotation | Helm charts | Only works if the template includes it |
| oc rollout restart | Adds a restartedAt annotation to the template | One off fixes | Easy to forget; not in Git |
| App hot reload | App watches the mounted file and reloads | Feature flags, log levels | Not with subPath or env vars |

In Helm, the common pattern is an annotation on the pod template such as `checksum/config: {{ include (print $.Template.BasePath "/configmap.yaml") . | sha256sum }}`. It does the same job as the hash suffix.

---

## 7. Saanvi's Fix, Step by Step

1. **Stop the bleeding:** `oc rollout restart deployment/checkout -n checkout-prod` so the pods pick up 8000 ms.
2. **Move config into Git:** replace the hand made checkout-config with two configMapGenerator entries in the base.
3. **Add overlay values:** dev, stage and prod set their own timeouts and log levels with `behavior: merge`.
4. **Check the render:** `oc kustomize overlays/prod` shows the hashed names in both the ConfigMap and the Deployment.
5. **Ship through GitOps:** the OpenShift GitOps Application points at overlays/prod, with pruning on for old ConfigMaps.
6. **Test the loop:** change LOG_LEVEL in stage and confirm a rollout starts on its own.

> 💡 **What changed**
> 
> The next timeout change, two weeks later, was a one line pull request. The merge produced a new hash, Argo CD synced it, and both checkout pods were replaced within a minute. Saanvi did not touch the cluster, and nobody had to ask whether the pods restarted.

---

## 8. Common Myths

**✅ Pros**

- Reality: an in place edit updates stored data, but running env vars never change.
- Reality: mounted files update after a short delay, and only if no subPath is used.
- Reality: hashed names make every config change a normal, reversible rollout.
- Reality: ConfigMaps are for non secret data; passwords and keys belong in Secrets.

**❌ Cons**

- Myth: oc apply on a ConfigMap instantly changes the running app.
- Myth: mounted ConfigMap files never change after the pod starts.
- Myth: hash suffixes are just noise you should turn off.
- Myth: a ConfigMap is fine for a database password if the project is private.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing a ConfigMap and walking away | Pods keep old env values for hours | Use hashed names or a checksum annotation |
| Turning off the hash with disableNameSuffixHash | Changes no longer trigger a rollout | Keep the hash unless something outside Kustomize needs a fixed name |
| Overlay merge with a wrong name | Build fails: does not exist; cannot merge or replace | Use the exact generator name from the base |
| Using subPath for a file you hot reload | The file never updates in the pod | Mount the whole volume and read the file from it |
| Hand edits with oc edit in prod | Git and cluster drift apart | Change Git, let the pipeline apply |
| Putting tokens in a ConfigMap | Anyone with view rights can read them | Use a Secret, covered next |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| You updated a ConfigMap but the app still uses old values. Why? | Env vars are read at start; subPath never updates; pods need a rollout |
| How do you make config changes trigger a rollout? | Kustomize hash suffix or Helm checksum annotation in the pod template |
| What does configMapGenerator behavior merge do? | Overlay adds or overwrites keys in the base ConfigMap |
| Why keep old hashed ConfigMaps for a while? | Rollback to the previous ReplicaSet still finds its config |
| ConfigMap or Secret for an API key? | Secret, with RBAC and encryption at rest; ConfigMap is non secret only |

#### A weak answer and a strong one

> If the ConfigMap changes, I restart the pods with oc delete pod so they read the new values.

> Env vars are copied in at container start, so an in place ConfigMap edit never reaches them. I generate ConfigMaps with Kustomize, which hashes the data into the name, so every change updates the pod template and OpenShift does a normal rolling update. Old ConfigMaps stay until pruned, so rollback works. In Helm I use a checksum annotation for the same effect.

The first answer works once but causes downtime and depends on memory. The second explains why it happens and builds the fix into the deployment.

---

## 11. Try This Today

You only need `kubectl` or `oc` on your laptop. The last step uses the free Developer Sandbox for Red Hat OpenShift.

- **Generate:** make a base with a configMapGenerator holding `GREETING=hello` and a Deployment that uses it through envFrom.
- **Render:** run `kubectl kustomize .` and note the hash in the ConfigMap name and in the Deployment.
- **Change:** set `GREETING=namaste`, render again and confirm both names changed together.
- **Overlay:** add overlays/prod with `behavior: merge` and a different value, then render it.
- **Watch it roll:** on the sandbox, `oc apply -k` twice with different values and run `oc rollout status`.

---

## 12. Key Takeaways

- Running env vars never change after an in place ConfigMap edit; subPath files never update either.
- configMapGenerator keeps config in Git, and overlays change values with behavior: merge.
- The hash suffix puts a new name into the pod template, so every config change becomes a rollout.
- Keep old hashed ConfigMaps until pruned so rollbacks still work.
- Use a Helm checksum annotation when the app is deployed with Helm.
- Next up is **Secrets**, which applies the same generate, overlay and roll out pattern to passwords and keys without committing them to Git.
