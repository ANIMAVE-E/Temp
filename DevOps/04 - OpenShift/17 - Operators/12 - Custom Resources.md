# Custom Resources

*OpenShift › Operators*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-custom-resources

Diya was the on call SRE at an edtech company in Hyderabad during the week of a national mock exam. About 1.2 lakh students were expected to log in between 7 and 9 PM, and the exam service ran on OpenShift with its PostgreSQL database managed by an in house Operator. Developers never created StatefulSets for the database. They created one small object of kind `Database`, and the Operator built everything else.

At 7:12 PM read latency jumped from 40 ms to 900 ms. A senior developer on the call ran `oc scale statefulset exams-db-pg --replicas=5`. The pods started, then within 30 seconds two of them were terminated. The developer scaled again. The same thing happened. For 25 minutes three people fought an invisible opponent while students waited on a spinning loader and the support inbox filled with around 3,000 complaints.

The opponent was the Operator, doing exactly what it was built for. The source of truth was the `Database` custom resource, which still said `replicas: 3`. This topic is about working with custom resources the way they are meant to be used.

![Map of this topic. A black header node, Custom Resources, points to six parts. What a CR is, one object of a CRD. Changing a CR safely, with patch, apply and GitOps. Spec and status, yours and theirs. Diya's exam night, 25 minutes of reverts. Owned children, through ownerReferences. And interview questions, what they ask.](../images/openshift-custom-resources/1796023910533-697261765.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Custom Resource Is

> 💡 **In one line**
> 
> A custom resource (CR) is a single object of a type defined by a Custom Resource Definition, stored in etcd and handled by the API server just like a Pod or a Route, which describes what you want so that a controller can make it real.

The CRD is the table design; a CR is one row in that table. When you install an Operator on OpenShift, you get its CRDs. You then create CRs to ask for things: a database, a Kafka topic, a certificate, a backup schedule. The Operator's controller watches those CRs and creates or changes ordinary Kubernetes objects to match.

Everything you already know about OpenShift objects still works on CRs: `oc get`, `oc describe`, labels, annotations, RBAC, watches, `oc wait` and GitOps. The difference is that the meaning of each field comes from the Operator's author, not from Kubernetes.

|  | Built in resource | Custom resource |
|---|---|---|
| Type defined by | Kubernetes or OpenShift itself | A CRD, usually shipped by an Operator |
| Example | Deployment, Route, Secret | Database, Certificate, KafkaTopic |
| Who acts on it | Built in controllers such as the deployment controller | The Operator's controller |
| If the controller is missing | Not possible on a healthy cluster | Object is stored, nothing happens |
| Docs | oc explain and the OpenShift docs | oc explain from the CRD schema and the Operator's docs |

---

## 2. Anatomy of a Custom Resource

Here is the CR that defined Diya's exam database. It is short on purpose; the Operator fills in every detail it can.

```yaml
apiVersion: db.example.com/v1
kind: Database
metadata:
  name: exams-db
  namespace: exams-prod
  labels:
    app.kubernetes.io/part-of: exams
spec:
  version: "16"
  replicas: 3
  storage: 50Gi
  backup:
    schedule: "0 1 * * *"
    retentionDays: 14
```

*One Database custom resource. apiVersion is the CRD group and version, kind comes from the CRD names.*

- **apiVersion and kind:** must match a served version and kind of an installed CRD, or `oc apply` fails with *no matches for kind*.
- **metadata:** name, namespace, labels and annotations work exactly as on any other object.
- **spec:** your request: version 16, three replicas, 50 GiB of storage, nightly backups kept for 14 days.
- **status:** not in the file at all. The controller writes it after it acts.

```bash
oc explain database.spec.backup
oc get databases -n exams-prod
```

*Read the field docs straight from the CRD schema, then list CRs with the columns the CRD author chose.*

On the exam cluster the list looked like this; your columns depend on the CRD.

```plaintext
NAME       VERSION   REPLICAS   READY   AGE
exams-db   16        3          3       28d
```

---

## 3. Spec Is Yours, Status Is Theirs

The most useful habit with any CR is to read both halves. `oc describe` shows them together.

```bash
oc describe database exams-db -n exams-prod
```

This is the output from that evening, a few minutes before the latency spike; your timestamps and UID will differ.

```plaintext
Name:         exams-db
Namespace:    exams-prod
Labels:       app.kubernetes.io/part-of=exams
Annotations:  <none>
API Version:  db.example.com/v1
Kind:         Database
Metadata:
  Creation Timestamp:  2026-11-02T09:14:51Z
  Generation:          4
  Resource Version:    9183342
  UID:                 3b9d6f12-8e4a-4c1b-a7f0-5d2e91c4b6a8
Spec:
  Backup:
    Retention Days:  14
    Schedule:        0 1 * * *
  Replicas:          3
  Storage:           50Gi
  Version:           16
Status:
  Conditions:
    Last Transition Time:  2026-11-29T18:02:40Z
    Message:               3 of 3 replicas ready
    Reason:                AllReplicasReady
    Status:                True
    Type:                  Ready
  Observed Generation:     4
  Ready Replicas:          3
Events:                    <none>
```

| Part | Who writes it | What to look for |
|---|---|---|
| spec | You, Git or a pipeline | What was asked for |
| status.conditions | The controller | Ready, Degraded, Progressing with a reason and message |
| metadata.generation | API server, bumps on spec changes | Which version of the spec exists |
| status.observedGeneration | The controller | Which version of the spec it has acted on |

When `generation` and `observedGeneration` match and `Ready` is `True`, the Operator agrees with your request. When they differ for minutes, the controller is behind or failing, and its pod logs are the next stop. A quick check for scripts:

```bash
oc get database exams-db -n exams-prod \
  -o jsonpath='{.metadata.generation} {.status.observedGeneration} {.status.conditions[?(@.type=="Ready")].status}{"\n"}'
```

```plaintext
4 4 True
```

---

## 4. Owned Children and ownerReferences

The Operator turned that one CR into several normal objects. Each one carries an `ownerReference` that points back to the CR.

![How one custom resource owns other objects. At the top, in black, the Database exams-db with spec.replicas 3. It points to the Database controller in yellow, which reconciles every change. The controller creates three owned objects in white: the StatefulSet exams-db-pg, the Service exams-db and the Secret exams-db-app. A dotted arrow labelled writes status goes from the controller back to the Database.](../images/openshift-custom-resources/1796023912275-889975434.png)

*The CR is the parent. Everything below it is generated and kept in line by the controller.*

```bash
oc get statefulset,service,secret -n exams-prod -l app.kubernetes.io/instance=exams-db
oc get statefulset exams-db-pg -n exams-prod \
  -o jsonpath='{range .metadata.ownerReferences[*]}{.kind}/{.name} controller={.controller}{"\n"}{end}'
```

*List the children by label, then confirm who owns the StatefulSet.*

```plaintext
NAME                           READY   AGE
statefulset.apps/exams-db-pg   3/3     28d

NAME               TYPE        CLUSTER-IP      EXTERNAL-IP   PORT(S)    AGE
service/exams-db   ClusterIP   172.30.148.21   <none>        5432/TCP   28d

NAME                  TYPE     DATA   AGE
secret/exams-db-app   Opaque   4      28d
Database/exams-db controller=true
```

`controller=true` is the important part. It says this StatefulSet is managed by the Database controller, so any manual change to it is drift that will be corrected on the next reconcile. Owner references also drive garbage collection: delete the CR and OpenShift removes the children for you.

> **Note**
> 
> A quick way to spot an Operator managed object: run `oc get OBJECT -o yaml` and look for `ownerReferences` near the top. If you see one with `controller: true`, change the parent, not the child.

---

## 5. Changing a Custom Resource Safely

There are four common ways to change a CR. Pick the one that matches who owns the object.

| Method | Command | Best for |
|---|---|---|
| Merge patch | oc patch database exams-db --type=merge -p ... | Quick, targeted changes during an incident |
| Interactive edit | oc edit database exams-db | Exploring and small one off fixes |
| Apply a file | oc apply -f exams-db.yaml | Teams that keep YAML in a repo |
| GitOps | Commit to Git, Argo CD syncs | Production, where Git is the source of truth |

```bash
oc patch database exams-db -n exams-prod --type=merge -p '{"spec":{"replicas":5}}'
oc wait database/exams-db -n exams-prod --for=jsonpath='{.status.readyReplicas}'=5 --timeout=600s
```

*Change the request on the CR, then wait until the controller reports five ready replicas.*

```plaintext
database.db.example.com/exams-db patched
database.db.example.com/exams-db condition met
```

If OpenShift GitOps manages the CR with self heal turned on, an `oc patch` will itself be reverted on the next sync, exactly like the StatefulSet was. In that case the change belongs in Git. In a real incident, many teams patch first and raise the pull request right after, or briefly pause auto sync for that application.

> 💡 **The rule that saves the night**
> 
> Every managed object has exactly one source of truth above it. For a StatefulSet created by an Operator, that is the CR. For a CR synced by Argo CD, that is Git. Change things at the top of the chain and the change sticks.

---

## 6. Who Can Touch Custom Resources

CRs follow normal RBAC. A Role or ClusterRole lists the group and the plural, for example `db.example.com` and `databases`. When OLM installs an Operator, it creates admin, edit and view ClusterRoles for each CRD the Operator owns and aggregates them into the built in roles, so a project `edit` user can usually manage those CRs without extra setup.

```bash
oc auth can-i patch databases.db.example.com -n exams-prod
oc auth can-i patch databases.db.example.com/status -n exams-prod
```

*Check your own rights on the CR and on its status subresource.*

```plaintext
yes
no
```

That second *no* is correct. Only the controller's service account should write status. If a human could, they could make a broken database look Ready.

---

## 7. Diya's Exam Night, Fixed Properly

![Two ways to handle the same exam load. At the top, in black: exam load spikes, need 5 database replicas. On the left, oc scale statefulset edits the child; this leads to a grey node where the controller sees drift and reverts to 3 replicas. On the right, in yellow, oc patch database edits the CR spec; this leads to a yellow node where the controller scales the StatefulSet to 5, and then a black node, status.readyReplicas 5, the change sticks.](../images/openshift-custom-resources/1796023917205-898620452.png)

*Editing the child loses the fight with the controller. Editing the CR wins it in one step.*

A month later, during the final exam, read latency climbed again. This time Diya followed a short runbook.

1. **Find the source of truth:** `oc get statefulset exams-db-pg -o yaml` showed an owner reference to `Database/exams-db`.
2. **Check the CR is healthy:** generation 4, observedGeneration 4, Ready True.
3. **Change the CR:** `oc patch database exams-db --type=merge -p '{"spec":{"replicas":5}}'`.
4. **Wait on status, not on luck:** `oc wait --for=jsonpath='{.status.readyReplicas}'=5` returned in about 4 minutes.
5. **Record it in Git:** a pull request set `replicas: 5` for exam week so the next sync kept it.
6. **Scale back later:** after the exam the pull request was reverted and the Operator scaled down cleanly.

Read latency was back under 60 ms within six minutes of the first alert. No pod was killed by surprise, and the incident note was four lines long.

---

## 8. Common Myths

**✅ Pros**

- Reality: a CR is plain data. Without its controller running, nothing changes in the cluster.
- Reality: oc get, describe, wait, labels and RBAC all work on CRs like any other object.
- Reality: children owned by a controller are rewritten on every reconcile, so edits there do not last.
- Reality: status is written by the controller and is the best place to see what really happened.

**❌ Cons**

- Myth: creating a CR always creates something, even if the Operator is uninstalled.
- Myth: custom resources need special tools; oc does not understand them.
- Myth: a quick fix on the generated StatefulSet is fine during an incident.
- Myth: status is just decoration and you can ignore it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing objects the Operator owns | Changes are reverted within seconds | Check ownerReferences and change the CR |
| Putting status in your YAML | It is ignored, so you think a field is set when it is not | Keep only spec and metadata in Git |
| Sleeping in pipelines after creating a CR | Flaky jobs that pass or fail by timing | Use oc wait on a condition or a jsonpath |
| Patching a CR that Argo CD self heals | The patch is undone on the next sync | Change Git, or pause sync for that app briefly |
| Deleting a CR to restart its app | Owned objects, sometimes data volumes, are garbage collected | Read the Operator docs for a safe restart field |

---

## 10. Interview Questions on This Topic

Interviewers like this topic because it shows whether you have run Operators in production or only installed them.

| Question | What a strong answer includes |
|---|---|
| What is a custom resource? | One object of a CRD type, stored by the API server, acted on by a controller |
| Why did my manual change get reverted? | The object is owned by a controller; the CR spec is the source of truth |
| How do you know a CR is really ready? | Ready condition, generation equal to observedGeneration, oc wait |
| Who can write status? | The controller's service account through the status subresource |
| How do you manage CRs in production? | In Git with GitOps, with RBAC from OLM generated roles |

#### A weak answer and a strong one

> Custom resources are like custom objects in Kubernetes that Operators use. You create them with YAML.

> A custom resource is one object of a CRD type. I write the spec, the Operator's controller makes it real and reports back in status, and I trust it once Ready is True and observedGeneration matches generation. In one incident a scale on a generated StatefulSet kept getting reverted, because it had a controller owner reference. Patching replicas on the Database CR fixed it in one step, and then we put the change in Git.

The strong answer covers spec, status and ownership, and the story proves the candidate has been on call with Operators.

---

## 11. Try This Today

Use OpenShift Local on your laptop, or the free Developer Sandbox, where Red Hat has already installed a few Operators such as OpenShift Pipelines.

- **Find CRs:** run `oc api-resources --api-group=tekton.dev` to see the Pipeline, Task and PipelineRun kinds that the OpenShift Pipelines Operator added.
- **Read one:** `oc get KIND -A`, then `oc describe` one object and point at its spec, status and conditions.
- **Trace children:** pick a Deployment or StatefulSet in that project and read its `ownerReferences`.
- **Feel the revert:** on OpenShift Local, scale an Operator owned Deployment by hand and watch it snap back with `oc get deploy -w`.
- **Do it right:** change the matching field on the CR instead and use `oc wait` until status agrees.

---

## 12. Key Takeaways

- A custom resource is one object of a CRD type; the spec says what you want and the controller makes it real.
- Status, conditions and observedGeneration tell you whether the Operator agrees with your request.
- Objects with a controller owner reference are managed; change the CR, not the child.
- Use oc patch, oc apply or GitOps on the CR, and oc wait on status instead of sleeping.
- OLM gives project users edit rights on CRs, while only the controller should write status.
- Next up is **Operator upgrades**, which shows how OLM moves an Operator to a new version and what that means for the CRs you already run.
