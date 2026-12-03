# Deployment triggers

*OpenShift › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-deployment-triggers

Saanvi was a DevOps engineer at a health insurance startup in Gurugram. The company ran 14 microservices on an OpenShift 4.16 cluster, and every service had been created years earlier as a `DeploymentConfig`. Releases were boring in the best way. Jenkins built an image, pushed it to the internal registry, and within a minute the new pods were running. Nobody on the team could say exactly why it worked. It just did.

Red Hat had deprecated DeploymentConfig in OpenShift 4.14, so Saanvi spent a sprint converting all 14 services to standard Kubernetes `Deployment` objects. The YAML looked cleaner, the tests passed, and the change went live on a Tuesday. On Wednesday the claims team shipped a fix for a bug that was rejecting about 300 claims a day. Jenkins showed green. The image was in the registry. But the pods kept running Monday's image for six hours, until a developer noticed the bug was still there and someone ran a manual restart.

Over the next week the team restarted services by hand about 40 times. Each release now took around 45 minutes of chasing instead of one. The missing piece had a name: **deployment triggers**. The old objects had them, the new ones did not, and nobody had noticed because triggers are invisible when they work.

![Map of this topic. A black header node reads Deployment triggers and points to six parts. What a trigger is, a reason to roll out. Two trigger types, config change and image change. DeploymentConfig, the older triggers field. Deployments today, the triggers annotation. oc set triggers, Saanvi's migration, fixed. And interview questions, what they really ask.](../images/openshift-deployment-triggers/1796026346054-598724631.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Deployment Trigger Is

> 💡 **In one line**
> 
> A deployment trigger is a rule that tells OpenShift to start a new rollout of an application automatically when something it watches changes, either the pod template itself or the image behind an image stream tag.

A rollout is the process of replacing old pods with new ones. You can always start one yourself with a command. A trigger removes that manual step. It answers a simple question for the platform: *when should this application be redeployed without anyone asking?*

OpenShift has two kinds of deployment triggers. A **config change** trigger fires when the pod template changes, for example when you add an environment variable or raise a memory limit. An **image change** trigger fires when an image stream tag that the application watches starts pointing at a new image. Build triggers on a BuildConfig are a separate thing that you met in the builds module; they start builds, not rollouts.

> A trigger does not deploy anything by itself. It only decides that a rollout should start, and the normal rollout strategy takes over from there.

---

## 2. The Two Trigger Types

Both types exist on both workload kinds, but they are configured differently. This table is worth keeping close during any migration.

|  | DeploymentConfig (apps.openshift.io/v1) | Deployment (apps/v1) |
|---|---|---|
| Config change trigger | Explicit entry `type: ConfigChange` in `spec.triggers` | Always on; any pod template change starts a rollout |
| Image change trigger | Explicit entry `type: ImageChange` with `imageChangeParams` | Annotation `image.openshift.io/triggers` on the object |
| Who acts on it | The DeploymentConfig controller in OpenShift | OpenShift trigger controller patches the image, Kubernetes rolls out |
| Turn off config change | Remove the ConfigChange entry | Pause the rollout with `oc rollout pause` |
| Manual rollout | `oc rollout latest dc/NAME` | `oc rollout restart deployment/NAME` |
| Status in 2026 | Deprecated since OpenShift 4.14, still works | The recommended choice for new apps |

The key difference is that a Kubernetes Deployment has no idea what an image stream is. It only knows image strings. OpenShift bridges the gap with a controller that watches image streams and writes the new image into the Deployment for you. That is exactly the piece Saanvi lost.

---

## 3. How a Trigger Fires Under the Hood

Follow one release from push to running pods. The image change trigger and the config change trigger work together here, even on a plain Deployment.

![Flow of an image change trigger in two rows. Top row from left to right: an image is pushed and web:latest moves. The ImageStream tag gets a new digest. The trigger controller, highlighted in yellow, sees the change. Bottom row: the pod template is patched so the image field is set to the new digest, highlighted in yellow. Then a new rollout starts and new pods replace the old ones, shown in black as the final outcome.](../images/openshift-deployment-triggers/1796026347284-138943188.png)

*The image trigger only edits the pod template. The rollout itself happens because the template changed.*

This is the part most people miss. On a Deployment, the image trigger does not create pods. It patches `spec.template.spec.containers[].image` to a digest based reference like `image-registry.openshift-image-registry.svc:5000/claims/web@sha256:...`. That edit is a pod template change, so the normal Kubernetes rollout begins. In other words, an image trigger ends in a config change.

Not every edit counts. The decision below shows which changes start a rollout and which do not.

![Decision diagram. A black node asks What changed? Three branches come out. First, pod template edited, such as env, resources or the image field, leads to a yellow node Config change, rollout starts. Second, image stream tag moved, with a new digest behind the tag, leads to a yellow node Image change, rollout starts if watched. Third, a grey node replicas or ConfigMap, a scale or data change only, leads to a white node No rollout, restart it yourself.](../images/openshift-deployment-triggers/1796026348368-686593065.png)

*Scaling and ConfigMap edits never start a rollout on their own.*

---

## 4. Triggers on a DeploymentConfig

Many clusters still run DeploymentConfigs, so you need to read this format. Triggers live in a list under `spec.triggers`.

```yaml
apiVersion: apps.openshift.io/v1
kind: DeploymentConfig
metadata:
  name: claims-api
  namespace: claims
spec:
  replicas: 3
  selector:
    app: claims-api
  template:
    metadata:
      labels:
        app: claims-api
    spec:
      containers:
        - name: claims-api
          image: " "
          ports:
            - containerPort: 8080
  triggers:
    - type: ConfigChange
    - type: ImageChange
      imageChangeParams:
        automatic: true
        containerNames:
          - claims-api
        from:
          kind: ImageStreamTag
          name: claims-api:latest
```

*The old style. Two triggers: one for template changes, one that watches the claims-api:latest tag.*

- **type: ConfigChange:** any change to the pod template starts a new rollout. Without it, nothing happens until you run `oc rollout latest`.
- **type: ImageChange:** watches an image stream tag and fills in the container image when the tag moves.
- **automatic: true:** start a rollout as soon as the tag changes. With `false` the trigger is recorded but you roll out by hand.
- **containerNames:** which containers in the pod get the new image. A sidecar is left alone unless listed.
- **image: " ":** a placeholder. The trigger writes the real image reference here.

---

## 5. Triggers on a Kubernetes Deployment

A Deployment has no `triggers` field, so OpenShift reads a JSON list from an annotation instead. This is what Saanvi's new YAML was missing.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-api
  namespace: claims
  annotations:
    image.openshift.io/triggers: '[{"from":{"kind":"ImageStreamTag","name":"claims-api:latest"},"fieldPath":"spec.template.spec.containers[?(@.name==\"claims-api\")].image","paused":false}]'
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
          image: image-registry.openshift-image-registry.svc:5000/claims/claims-api:latest
          ports:
            - containerPort: 8080
```

*The same behaviour on a Deployment. The annotation holds the image trigger; the config change behaviour is built in.*

- **from:** the image stream tag to watch. Add `"namespace"` if the image stream lives in another project.
- **fieldPath:** a JSONPath that says which field to overwrite. Here it picks the container named claims-api.
- **paused:** set to `true` to stop the trigger for a while without deleting it.

> **Note**
> 
> Writing this JSON by hand inside YAML is easy to get wrong because of the escaped quotes. Most engineers let `oc set triggers` write it and then commit the result to Git.

---

## 6. Managing Triggers With oc set triggers

One command reads and changes triggers on both kinds of workload. The outputs below are from an OpenShift 4.16 cluster; names and ages on yours will differ.

#### See what triggers a workload has

```bash
oc set triggers deployment/claims-api -n claims
```

```plaintext
NAME                    TYPE    VALUE  AUTO
deployments/claims-api  config         true
```

Only the built in config change row is there. No image trigger, which explains six hours of stale pods.

#### Add an image change trigger

```bash
oc set triggers deployment/claims-api --from-image=claims-api:latest -c claims-api -n claims
oc set triggers deployment/claims-api -n claims
```

*`--from-image` names the image stream tag; `-c` names the container to update.*

```plaintext
deployment.apps/claims-api triggers updated
NAME                    TYPE    VALUE                            AUTO
deployments/claims-api  config                                   true
deployments/claims-api  image   claims-api:latest (claims-api)   true
```

#### Pause, resume and remove

```bash
oc set triggers deployment/claims-api --manual -n claims
oc set triggers deployment/claims-api --auto -n claims
oc set triggers dc/legacy-reports --from-config --remove -n claims
oc set triggers dc/legacy-reports --remove-all -n claims
```

*Set to manual, back to automatic, drop only the config change trigger on a DeploymentConfig, then drop every trigger.*

With triggers in manual mode you start rollouts yourself: `oc rollout latest dc/NAME` for a DeploymentConfig and `oc rollout restart deployment/NAME` for a Deployment.

---

## 7. Saanvi's Migration, Replayed Properly

Here is how the conversion should have gone, and how Saanvi fixed all 14 services in one afternoon.

1. **List old triggers first:** `oc set triggers dc --all -n claims` showed every DeploymentConfig with both a config and an image trigger.
2. **Convert the workload:** write the Deployment YAML with the same labels, ports, probes and resources.
3. **Recreate the image trigger:** run `oc set triggers deployment/NAME --from-image=NAME:latest -c NAME` for each service.
4. **Capture it in Git:** `oc get deployment/NAME -o yaml`, copy the annotation into the repo so the next apply keeps it.
5. **Prove it works:** push a test image, then watch `oc rollout status deployment/NAME` finish on its own.
6. **Delete the old DeploymentConfig** only after the new Deployment has rolled out once through its trigger.

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="claims"
for app in claims-api policy-api payments-api; do
  oc set triggers "deployment/${app}" --from-image="${app}:latest" -c "${app}" -n "${ns}"
done
oc set triggers deployment --all -n "${ns}"
```

*A small loop Saanvi used for the first three services. It passes shellcheck cleanly.*

```plaintext
deployment.apps/claims-api triggers updated
deployment.apps/policy-api triggers updated
deployment.apps/payments-api triggers updated
NAME                      TYPE    VALUE                                AUTO
deployments/claims-api    config                                       true
deployments/claims-api    image   claims-api:latest (claims-api)       true
deployments/policy-api    config                                       true
deployments/policy-api    image   policy-api:latest (policy-api)       true
deployments/payments-api  config                                       true
deployments/payments-api  image   payments-api:latest (payments-api)   true
```

The next claims release went from Jenkins push to running pods in 70 seconds. Manual restarts that week: zero.

> 💡 **What changed**
> 
> The migration itself was fine. What broke was an invisible behaviour that lived in the old object. Before converting any workload, list its triggers, hooks and strategy, and make sure each one has a home in the new object.

---

## 8. Common Myths

**✅ Pros**

- Reality: Kubernetes Deployments get image triggers in OpenShift through the image.openshift.io/triggers annotation.
- Reality: an image trigger fires only when the tag points to a new digest, not on every push.
- Reality: editing a ConfigMap never starts a rollout; only pod template changes do.
- Reality: DeploymentConfig is deprecated but still supported, so you can migrate at a steady pace.

**❌ Cons**

- Myth: only DeploymentConfigs can redeploy when a new image arrives.
- Myth: pushing the same image again always forces a fresh rollout.
- Myth: a config change trigger watches ConfigMaps and Secrets for you.
- Myth: DeploymentConfigs stopped working the day they were deprecated.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Converting a DC without its triggers | New images sit in the registry and pods stay old | List triggers with `oc set triggers` before converting |
| Wrong container name in fieldPath | The trigger silently updates nothing | Match the name in `[?(@.name==...)]` exactly |
| Using an external image string, not a tag | No image stream exists, so nothing is watched | Import the image into an image stream first |
| GitOps tool and image trigger fighting | Argo CD sees the patched image as drift and reverts it | Ignore the image field in Argo CD or update the tag in Git instead |
| Leaving triggers on manual after an incident | Later releases never roll out | Run `oc set triggers ... --auto` once the incident is closed |

---

## 10. Interview Questions on This Topic

Expect these in OpenShift admin and platform engineer interviews, often as follow ups to a question about DeploymentConfig.

| Question | What a strong answer includes |
|---|---|
| What are deployment triggers? | Rules that start rollouts automatically; config change and image change |
| How do image triggers work on a Deployment? | The image.openshift.io/triggers annotation; a controller patches the image field |
| Why does editing a ConfigMap not redeploy? | It is not part of the pod template; use oc rollout restart or a checksum annotation |
| How do you stop automatic rollouts briefly? | oc set triggers --manual, or oc rollout pause for a Deployment |
| What breaks when moving from DC to Deployment? | Triggers, lifecycle hooks and custom strategies must be recreated |

#### A weak answer and a strong one

> Triggers redeploy the app when something changes. DeploymentConfig has them and Deployment does not.

> A deployment trigger starts a rollout automatically. There are two types: config change, which fires on any pod template edit, and image change, which watches an image stream tag. On a Deployment the config change behaviour is built in and the image trigger lives in the image.openshift.io/triggers annotation, which a controller uses to patch the container image to the new digest. When we moved 14 services off DeploymentConfig we lost those triggers at first, and I fixed it with oc set triggers and committed the annotation to Git.

The strong answer corrects the common belief that Deployments cannot have image triggers, explains the mechanism, and ends with a real migration story.

---

## 11. Try This Today

You can do this free in the Red Hat Developer Sandbox, which gives you an OpenShift project in the browser, or on a laptop with OpenShift Local.

- **Create an image stream:** `oc import-image hello:latest --from=quay.io/openshift/origin-hello-openshift:latest --confirm`.
- **Create a Deployment:** `oc create deployment hello --image=quay.io/openshift/origin-hello-openshift:latest`.
- **Add the trigger:** `oc set triggers deployment/hello --from-image=hello:latest -c origin-hello-openshift`, then list triggers and read the new annotation with `oc get deployment/hello -o yaml`.
- **Watch a config change:** `oc set env deployment/hello GREETING=namaste`, then `oc rollout history deployment/hello` and note the new revision.
- **Compare:** scale with `oc scale deployment/hello --replicas=2` and confirm the history does not grow.

---

## 12. Key Takeaways

- A deployment trigger starts a rollout automatically; OpenShift has config change and image change triggers.
- DeploymentConfigs list triggers in `spec.triggers`; Deployments use built in template rollouts plus the `image.openshift.io/triggers` annotation.
- An image trigger works by patching the pod template, which then causes a normal rollout.
- Scaling and ConfigMap edits do not start rollouts.
- `oc set triggers` lists, adds, pauses and removes triggers on both kinds of workload.
- Next up is **Image change triggers**, which goes deep on how image streams, tags, imports and promotions decide exactly when your pods get a new image.
