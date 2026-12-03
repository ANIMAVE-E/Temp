# Config change triggers

*OpenShift › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-config-change-triggers

Kiara was an SRE at a logistics company in Chennai that delivered parcels for online sellers across South India. The route planning API ran as a Deployment with 24 pods on an OpenShift 4.18 cluster. Two days before Diwali, at 7 PM, order volume was three times normal and database connections were timing out. The fix was clear: raise the connection pool timeout from 10 seconds to 30. Kiara edited the value in the `route-api-config` ConfigMap, saw `configmap/route-api-config edited`, and went back to the dashboard.

Nothing changed. For almost two hours the timeouts continued, and about 4,000 delivery status updates failed. A teammate then tried a different route and changed three environment variables one after another with `oc set env`. That caused three back to back rollouts of all 24 pods, each one taking around six minutes, with pods starting and stopping for 18 minutes in the middle of peak traffic.

Both problems came from the same misunderstanding. One change did not start a rollout when Kiara expected it to, and three changes started three rollouts when one was enough. Both are explained by a single rule: the **config change trigger**.

![Map of this topic. A black header node reads Config change triggers and points to six parts. What the trigger is, a template edit leads to a rollout. What counts, and what does not. How it works, the template hash and the ReplicaSet. Batching changes, pause then resume. ConfigMaps and Secrets, Kiara's peak night, fixed. And interview questions, what they really ask.](../images/openshift-config-change-triggers/1796026657119-28976392.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Config Change Trigger Is

> 💡 **In one line**
> 
> A config change trigger starts a new rollout whenever the pod template of a workload changes, so any edit to what a pod looks like, such as its environment, resources, image or volumes, is rolled out to new pods automatically.

The **pod template** is the `spec.template` section of a Deployment or DeploymentConfig. It is the blueprint for every pod. When the blueprint changes, the running pods no longer match it, so OpenShift replaces them using the rollout strategy you chose, rolling or recreate.

On a DeploymentConfig this behaviour is an explicit entry, `- type: ConfigChange` in `spec.triggers`, and you can remove it. On a Kubernetes Deployment it is built in and always on. The only way to hold it back is to pause the Deployment.

> The trigger looks at one thing only: did the pod template change? Everything else, including the ConfigMap your app reads, is outside its view.

---

## 2. What Counts as a Config Change

Most surprises come from not knowing which edits touch the pod template. Keep this table handy.

| Change you make | Inside the pod template? | New rollout? |
|---|---|---|
| `oc set env deployment/route-api DB_POOL_TIMEOUT=30s` | Yes, container env | Yes |
| `oc set resources ... --limits=memory=1Gi` | Yes, container resources | Yes |
| New image written by an image change trigger | Yes, container image | Yes |
| Adding a label under `spec.template.metadata` | Yes, pod metadata | Yes |
| `oc scale deployment/route-api --replicas=30` | No, it is `spec.replicas` | No |
| Changing `strategy` or a label on the Deployment itself | No, outside the template | No |
| Editing the data inside a ConfigMap or Secret | No, separate object | No |
| `oc rollout restart deployment/route-api` | Yes, adds a restartedAt annotation | Yes |

The last row is a nice detail. A restart is not magic; it simply writes a timestamp annotation into the pod template, which is a config change, so the normal rollout follows.

---

## 3. How It Works: Template Hash and ReplicaSets

![Decision diagram. A black node: you edit a Deployment with set env, scale or edit. It leads to a yellow decision node: pod template changed, compare template hashes. If yes, a yellow node: a new template hash, and a new ReplicaSet is created, which leads to a rolling update where new pods replace old ones. If no, a grey node: the same ReplicaSet, only the replica count moves, which leads to no rollout, running pods untouched.](../images/openshift-config-change-triggers/1796026657931-476018222.png)

*A Deployment compares template hashes. Same hash, same ReplicaSet; new hash, new rollout.*

The Deployment controller computes a hash of the pod template and stores it in the `pod-template-hash` label on each ReplicaSet. When you edit the template, the hash changes, no existing ReplicaSet matches, and a new one is created. The old ReplicaSet is scaled down as the new one scales up. When you only scale, the hash is the same, so the existing ReplicaSet just gets a new replica count.

A DeploymentConfig works the same way in spirit but uses ReplicationControllers named `NAME-1`, `NAME-2` and so on, and it only creates a new one on a template change if the ConfigChange trigger is present.

---

## 4. Watching a Config Change Happen

These outputs are from an OpenShift 4.18 cluster; your names, hashes and ages will differ.

```bash
oc set env deployment/route-api DB_POOL_TIMEOUT=30s -n logistics
oc rollout status deployment/route-api -n logistics
```

*Change one environment variable and follow the rollout it starts.*

```plaintext
deployment.apps/route-api updated
Waiting for deployment "route-api" rollout to finish: 6 out of 24 new replicas have been updated...
Waiting for deployment "route-api" rollout to finish: 18 out of 24 new replicas have been updated...
Waiting for deployment "route-api" rollout to finish: 3 old replicas are pending termination...
deployment "route-api" successfully rolled out
```

```bash
oc get rs -l app=route-api -n logistics
oc rollout history deployment/route-api -n logistics
```

```plaintext
NAME                   DESIRED   CURRENT   READY   AGE
route-api-5f7c9d8b6d   0         0         0       3d
route-api-7b9d6c4f8b   24        24        24      6m
deployment.apps/route-api 
REVISION  CHANGE-CAUSE
4         <none>
5         <none>
```

A new ReplicaSet with a new hash, and a new revision in the history. Now compare scaling: `oc scale deployment/route-api --replicas=30` prints `deployment.apps/route-api scaled`, the same ReplicaSet grows to 30, and the history stays at revision 5.

---

## 5. Batching Several Changes Into One Rollout

If you need to change three things, you want one rollout, not three. On a Deployment, pause it first. While paused, template edits are saved but not rolled out.

```bash
oc rollout pause deployment/route-api -n logistics
oc set env deployment/route-api DB_POOL_TIMEOUT=30s DB_POOL_MAX=60 -n logistics
oc set resources deployment/route-api -c route-api --limits=memory=1Gi -n logistics
oc rollout resume deployment/route-api -n logistics
```

*Pause, make every edit, resume. One rollout carries all of them.*

```plaintext
deployment.apps/route-api paused
deployment.apps/route-api updated
deployment.apps/route-api resource requirements updated
deployment.apps/route-api resumed
```

On a DeploymentConfig the equivalent is to remove the ConfigChange trigger, make the edits, start one rollout by hand and then add the trigger back.

```bash
oc set triggers dc/legacy-billing --from-config --remove -n logistics
oc set env dc/legacy-billing TAX_RATE=18 INVOICE_PREFIX=CHN -n logistics
oc rollout latest dc/legacy-billing -n logistics
oc set triggers dc/legacy-billing --from-config -n logistics
```

> **Note**
> 
> Do not leave a Deployment paused after you finish. A paused Deployment also ignores image trigger updates, so the next release would sit there silently. `oc get deployment route-api -o jsonpath='{.spec.paused}'` prints `true` if you forgot.

---

## 6. ConfigMaps and Secrets: The Gap

ConfigMaps and Secrets are separate objects. The pod template only holds a *reference* to them by name, so editing their data leaves the template, and the hash, unchanged. What happens next depends on how the pod reads the data.

![Diagram of three paths after a ConfigMap is edited, shown in black at the top. First path: read as env vars, fixed at pod start, leads to a yellow node, oc rollout restart, so new pods read the values. Second path: mounted as a volume, where files refresh in time, leads to the app reloading the files or a restart. Third path, in yellow: a generated name with a Kustomize hash suffix leads to a black node, the template changes and the rollout starts itself.](../images/openshift-config-change-triggers/1796026658551-898084236.png)

*Only the generated name pattern turns a data change into a real config change.*

- **Environment variables:** values are copied into the container when it starts. They never change in a running pod. Kiara's timeout was read this way, which is why nothing happened.
- **Volume mounts:** the kubelet refreshes the files after a delay, usually within a minute or two, but only if the app rereads them. Files mounted with `subPath` never refresh.
- **Quick fix:** `oc rollout restart deployment/route-api` after editing the ConfigMap.
- **Lasting fix:** give the ConfigMap a name that changes with its content, so the pod template changes too.

Kustomize does this for you with `configMapGenerator`. It adds a hash of the data to the ConfigMap name and rewrites every reference in the Deployment. Helm charts reach the same result with a `checksum/config` annotation on the pod template.

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: logistics
resources:
  - deployment.yaml
configMapGenerator:
  - name: route-api-config
    literals:
      - DB_POOL_TIMEOUT=30s
      - DB_POOL_MAX=60
```

*kustomization.yaml. Change a literal and the generated name changes.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: route-api
spec:
  replicas: 24
  selector:
    matchLabels:
      app: route-api
  template:
    metadata:
      labels:
        app: route-api
    spec:
      containers:
        - name: route-api
          image: quay.io/fastparcel/route-api:3.2.0
          envFrom:
            - configMapRef:
                name: route-api-config
          ports:
            - containerPort: 8080
```

*deployment.yaml refers to the plain name. Kustomize rewrites it to the hashed name.*

```bash
oc apply -k .
```

```plaintext
configmap/route-api-config-7bf869gg6k created
deployment.apps/route-api configured
```

The ConfigMap got a new name, the Deployment now points at it, the template hash changed, and the config change trigger rolled out new pods without anyone running a restart.

---

## 7. Kiara's Peak Night, Replayed Properly

1. **Spot the type of change:** the timeout lived in a ConfigMap read through `envFrom`, so editing it alone would never reach running pods.
2. **Pause before editing:** `oc rollout pause deployment/route-api` so related edits land together.
3. **Make every change:** update the ConfigMap and set the two pool variables and the memory limit.
4. **Resume once:** `oc rollout resume`, then `oc rollout restart` so pods also pick up the ConfigMap data. One rollout, about six minutes.
5. **Verify:** `oc exec deploy/route-api -- printenv DB_POOL_TIMEOUT` prints `30s`.
6. **Fix it for good:** move the ConfigMap into a Kustomize `configMapGenerator` so the next value change rolls out by itself.

After Diwali the team replayed the same change in staging with the new setup. The edit reached all 24 pods in one rollout in under seven minutes, and connection timeouts dropped from about 900 a minute to almost none.

> 💡 **The rule to remember**
> 
> Ask one question before any change: will this edit the pod template? If yes, expect a rollout and batch related edits with pause and resume. If no, decide how the pods will learn about it, because the trigger will not tell them.

---

## 8. Common Myths

**✅ Pros**

- Reality: editing a ConfigMap changes nothing in running pods that read it as environment variables.
- Reality: scaling changes only spec.replicas, so no rollout happens.
- Reality: oc rollout restart works by editing the pod template, which is a config change.
- Reality: pause and resume let many edits share one rollout.

**❌ Cons**

- Myth: OpenShift redeploys pods automatically when their ConfigMap changes.
- Myth: scaling up a Deployment restarts all the existing pods.
- Myth: a restart is a special command that bypasses the rollout strategy.
- Myth: every oc set command must cause its own rollout.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing a ConfigMap and waiting | Pods keep old values for hours | Restart the rollout or use a generated name |
| Several `oc set env` calls in a row | One rollout per call during peak traffic | Pause, edit everything, then resume |
| Forgetting to resume | Later releases never roll out | Check `.spec.paused` after every change |
| Mounting config with `subPath` | File never refreshes in the pod | Mount the whole volume or restart |
| Removing ConfigChange on a DC and forgetting | Template edits silently wait forever | Add it back with `--from-config` |

---

## 10. Interview Questions on This Topic

Interviewers love this topic because the ConfigMap gap catches many experienced engineers.

| Question | What a strong answer includes |
|---|---|
| What is a config change trigger? | A rollout on any pod template change; explicit on DC, built in on Deployment |
| Does updating a ConfigMap restart pods? | No; env vars are fixed at start, volumes refresh but the app must reload |
| How do you roll out ConfigMap changes automatically? | Hash suffixed names with Kustomize or a checksum annotation in Helm |
| How do you apply five changes with one rollout? | oc rollout pause, make the edits, oc rollout resume |
| Why does scaling not create a new ReplicaSet? | replicas is outside the template, so the pod template hash is unchanged |

#### A weak answer and a strong one

> When you change the config, OpenShift automatically redeploys the pods with the new config.

> A config change trigger rolls out new pods whenever the pod template changes. On a Deployment it is built in; the controller sees a new pod template hash and creates a new ReplicaSet. Editing a ConfigMap does not change the template, so pods using env vars keep old values. During a Diwali peak we hit exactly that, so we now use a Kustomize configMapGenerator, which changes the name and the template together, and we pause and resume to batch related edits.

The weak answer is the very belief that cost Kiara two hours. The strong one draws the line between the template and the data it points to.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox or OpenShift Local. About 25 minutes.

- **Create an app:** `oc create deployment hello --image=quay.io/openshift/origin-hello-openshift:latest --replicas=2`.
- **Trigger and compare:** run `oc set env deployment/hello MODE=one`, then `oc scale deployment/hello --replicas=3`, and check `oc get rs` and `oc rollout history` after each.
- **Batch:** pause, set two variables and a memory limit, resume, and confirm the history grew by exactly one.
- **See the gap:** create a ConfigMap, add it with `oc set env deployment/hello --from=configmap/NAME`, edit the ConfigMap, and check that `oc exec deploy/hello -- env` still shows the old value until you run `oc rollout restart`.

---

## 12. Key Takeaways

- A config change trigger rolls out new pods whenever the pod template changes.
- It is an explicit ConfigChange entry on a DeploymentConfig and always on for a Deployment.
- Scaling, strategy edits and ConfigMap or Secret data changes do not start a rollout.
- Use `oc rollout pause` and `resume` to batch edits into one rollout.
- Hash suffixed ConfigMap names or checksum annotations turn data changes into real template changes.
- Next up is **Deployment health**, which shows how OpenShift decides whether a rollout actually worked and when to stop a bad one.
