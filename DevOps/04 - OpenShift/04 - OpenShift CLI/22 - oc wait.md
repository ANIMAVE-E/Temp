# oc wait

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oc-wait

Harsh is a DevOps engineer at a health insurance startup in Pune. The claims service deploys to an OpenShift cluster about 40 times a day from a Jenkins pipeline. The pipeline had one line everybody had stopped noticing: `sleep 90`, placed right after `oc apply` and right before the smoke tests. Somebody had added it two years ago because the tests kept hitting pods that were not ready yet.

Ninety seconds was a guess, and guesses age badly. On a quiet day the new pods were ready in 25 seconds, so every run wasted more than a minute. On a busy day, when the image pull from the internal registry was slow, the pods needed close to three minutes, and the smoke tests failed against old pods or no pods at all. About one run in eight went red for no real reason. Developers had learned to click Retry without reading the logs, which is exactly how real failures get missed. Harsh wanted the pipeline to wait for the actual state of the cluster, not for a clock.

![Map of this topic. A black header node reads oc wait and points to six parts. What it does, it blocks until a condition is true. OpenShift waits, for builds, machine config pools and operators. The --for forms, condition, jsonpath and delete. Harsh's pipeline, no more sleep 90. Timeouts and exit codes, a 30 second default and exit code 1. Interview questions, what they really ask.](../images/openshift-oc-wait/1796026856708-781872472.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What oc wait Actually Does

> 💡 **In one line**
> 
> `oc wait` blocks your terminal or script until one or more OpenShift resources reach a condition you name, such as Ready, Complete or deleted, and then exits 0, or exits 1 if the timeout runs out first.

`oc wait` is the OpenShift CLI version of `kubectl wait`. The `oc` binary bundles the upstream kubectl commands, so the flags and behaviour are the same, and it works on every resource type the cluster knows about, including OpenShift ones like builds, machine config pools and cluster operators.

The important part is what it does not do. It does not create, change or delete anything. It only reads status. That makes it safe to put anywhere in a script: the worst case is that it waits too long and fails.

> A sleep says "I hope the cluster is ready by now". oc wait says "tell me the moment it is".

---

## 2. How It Works Under the Hood

When you run `oc wait`, the client first fetches the objects you named, then opens a watch on them through the API server. Every time the object changes, the client checks the condition again. There is no busy loop hammering the API every second, which matters when 30 pipelines run at once.

![Flow of oc wait from top to bottom. A black node reads oc wait with --for=condition=Ready pod/api-x. It gets the object from the API server, then watches for changes with no polling loop. A yellow decision asks whether the condition is true. If yes, a black node prints condition met and exits with code 0. If no, a white decision asks whether the timeout has passed. If not, it goes back to watching. If yes, a grey node prints the timed out error and exits with code 1.](../images/openshift-oc-wait/1796026857531-211815715.png)

*oc wait reacts to watch events from the API server and stops at the first of two things: the condition or the timeout.*

The conditions it reads are the ones you already see in `oc describe` or `oc get -o yaml` under `status.conditions`. A pod has *Ready* and *ContainersReady*. A Job has *Complete* and *Failed*. A Deployment has *Available* and *Progressing*. If you can see it in the status, you can wait for it.

---

## 3. The Forms of --for

The `--for` flag decides what "done" means. There are four forms you will use.

| Form | Example | Use it for |
|---|---|---|
| condition | --for=condition=Ready | Pods, nodes, Jobs, CRDs, anything with status.conditions |
| condition with value | --for=condition=Progressing=false | Waiting until something stops changing |
| jsonpath | --for=jsonpath='{.status.phase}'=Complete | Resources that report a phase instead of conditions, like builds |
| delete | --for=delete | Making sure a pod, project or namespace is really gone |
| create | --for=create | Waiting for an object an operator will create; needs oc 4.18 or later |

#### Wait for pods by label

```bash
oc wait --for=condition=Ready pod -l app=claims-api -n claims-prod --timeout=180s
```

*`-l` selects every pod with that label. The command succeeds only when all of them are Ready.*

On an OpenShift 4.17 cluster the output looks like this; your pod names will differ.

```plaintext
pod/claims-api-6c9d8b7f5d-4kq2x condition met
pod/claims-api-6c9d8b7f5d-9xwzt condition met
pod/claims-api-6c9d8b7f5d-ltm7v condition met
```

#### Wait for a Job to finish

```bash
oc wait --for=condition=Complete job/claims-db-migrate -n claims-prod --timeout=10m
```

```plaintext
job.batch/claims-db-migrate condition met
```

#### Wait on a field with jsonpath

```bash
oc wait --for=jsonpath='{.status.readyReplicas}'=3 deployment/claims-api -n claims-prod --timeout=5m
```

*Single quotes keep the shell away from the curly braces.*

#### Wait for something to be deleted

```bash
oc delete project claims-pr-1423 --wait=false
oc wait --for=delete namespace/claims-pr-1423 --timeout=5m
```

*Project deletion is asynchronous. Waiting on the namespace tells you when the name can be reused.*

---

## 4. Timeouts and Exit Codes

The default timeout is **30 seconds**. That is too short for most real work, so always pass `--timeout` with a unit, like `180s` or `10m`. A value of 0 checks once without waiting, and a negative value waits for a week, which you almost never want in a pipeline.

When the timeout runs out, `oc wait` prints an error naming the object that was not ready and exits with code 1. Here is a run where one pod was stuck pulling its image:

```plaintext
pod/claims-api-6c9d8b7f5d-4kq2x condition met
pod/claims-api-6c9d8b7f5d-9xwzt condition met
error: timed out waiting for the condition on pods/claims-api-6c9d8b7f5d-ltm7v
```

If the label matches nothing, you get `error: no matching resources found` straight away. That usually means a wrong label, a wrong namespace, or pods that have not been created yet.

> **Note**
> 
> A Job that fails never becomes Complete. `oc wait --for=condition=Complete` will simply sit there until the timeout, so keep the timeout close to how long the Job really takes, and print the Job logs when the wait fails.

---

## 5. Waits That Are Specific to OpenShift

Because `oc wait` works on any resource, it is the standard tool for OpenShift cluster tasks that take minutes, not seconds.

| Situation | Command |
|---|---|
| A build started with oc start-build | oc wait --for=jsonpath='{.status.phase}'=Complete build/claims-api-14 --timeout=15m |
| Worker nodes rolling out a MachineConfig | oc wait mcp/worker --for=condition=Updated --timeout=45m |
| All cluster operators settled after a change | oc wait clusteroperators --all --for=condition=Progressing=false --timeout=20m |
| A new CRD from an operator is usable | oc wait --for=condition=Established crd/kafkas.kafka.strimzi.io --timeout=2m |
| Every node is Ready after maintenance | oc wait --for=condition=Ready node --all --timeout=15m |

For builds there is also a shortcut: `oc start-build claims-api --wait --follow` streams the build log and exits non zero if the build fails. Use that when you start the build yourself, and `oc wait` when something else started it.

---

## 6. oc wait or oc rollout status?

This is the trap Harsh nearly fell into. The obvious idea is `oc wait --for=condition=Available deployment/claims-api`. But a Deployment stays Available during a rolling update, because the old pods are still serving. The wait returns at once, before a single new pod is up.

| Goal | Best command | Why |
|---|---|---|
| New version of a Deployment fully rolled out | oc rollout status deployment/claims-api --timeout=5m | Tracks updated replicas, not just availability |
| Pods with a label are Ready | oc wait --for=condition=Ready pod -l app=claims-api | Checks each pod's own Ready condition |
| Job finished | oc wait --for=condition=Complete job/name | Jobs have no rollout |
| Object deleted or created | oc wait --for=delete or --for=create | rollout status cannot do this |

> 💡 **Pick by question**
> 
> Ask what you are really waiting for. "Has my new version replaced the old one?" is a rollout question. "Is this thing in this state?" is a wait question. Most pipelines need both, one after the other.

---

## 7. Harsh's Pipeline, Fixed Properly

Harsh replaced the sleep with a short script that waits for each real step. The steps are:

1. **Apply:** `oc apply -k overlays/prod` applies the migration Job and the new Deployment.
2. **Migrate:** wait for the Job to be Complete, and print its logs if it is not.
3. **Roll out:** `oc rollout status` waits until every new pod has replaced an old one.
4. **Ready check:** `oc wait` confirms all pods with the app label are Ready.
5. **Test:** the smoke tests call the route only after all of that passes.

![Pipeline in two rows. First row: oc apply applies the job and deployment, then oc wait waits for the migration job to be Complete, then oc rollout status waits until new pods are rolled out. Second row: oc wait waits for pods with the app label to be Ready, then smoke tests curl the route, then a black node shows the pipeline green in 38 seconds.](../images/openshift-oc-wait/1796026858248-748303324.png)

*Every step waits for real cluster state, so a slow day makes the pipeline slower, not red.*

```bash
#!/usr/bin/env bash
set -euo pipefail

NS=claims-prod
APP=claims-api

oc apply -k overlays/prod -n "$NS"

if ! oc wait --for=condition=Complete job/claims-db-migrate -n "$NS" --timeout=10m; then
  oc logs job/claims-db-migrate -n "$NS" --tail=50
  exit 1
fi

oc rollout status deployment/"$APP" -n "$NS" --timeout=5m
oc wait --for=condition=Ready pod -l app="$APP" -n "$NS" --timeout=2m

HOST=$(oc get route "$APP" -n "$NS" -o jsonpath='{.spec.host}')
curl -fsS "https://${HOST}/healthz"
```

*deploy.sh, checked with shellcheck. set -e makes any failed wait stop the pipeline with a clear error.*

Over the next two weeks the average wait dropped from a fixed 90 seconds to 38 seconds, and the false red runs went to zero. On the one day the registry really was down, the pipeline failed with `timed out waiting for the condition` on a named pod, which pointed straight at the image pull.

---

## 8. Common Myths

**✅ Pros**

- Reality: oc wait watches the API, so it returns within moments of the change.
- Reality: Available on a Deployment can be true in the middle of a rollout.
- Reality: the default timeout is only 30 seconds, so set your own.
- Reality: it only reads status and never changes the cluster.

**❌ Cons**

- Myth: a sleep is just as good if the number is big enough.
- Myth: condition=Available means the new version is live.
- Myth: oc wait waits as long as it takes by default.
- Myth: oc wait can restart or fix a stuck resource.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No --timeout flag | Long tasks fail after 30 seconds | Set a timeout that fits the task, like 10m for a migration |
| Waiting for Available after a rollout | Returns before any new pod is up | Use oc rollout status for Deployments |
| Waiting right after create with -l | No matching resources found error | Wait on the controller first, or use --for=create |
| Forgetting -n in scripts | Waits in whatever project is current | Always pass -n with the namespace |
| jsonpath without quotes | Shell mangles the braces | Wrap the expression in single quotes |
| Waiting only for Complete on a Job | Failed Jobs hang until timeout | Short timeout plus oc logs on failure |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why not use sleep in a deploy pipeline? | Too short fails, too long wastes time; wait on real state instead |
| How does oc wait know a condition changed? | It watches the object through the API server and rechecks on each event |
| oc wait vs oc rollout status? | Available stays true mid rollout; rollout status tracks updated replicas |
| How do you wait for a build that has no conditions? | jsonpath on .status.phase, or oc start-build --wait |
| What happens on timeout? | Error naming the object and exit code 1, which fails the script |

#### A weak answer and a strong one

> oc wait is a command that waits for pods to start before running the next command.

> oc wait watches resources through the API server until a condition like Ready or Complete is true, or a jsonpath field matches, or the object is deleted. It exits 0 when met and 1 on timeout, and the default timeout is 30 seconds. For Deployments I use oc rollout status, because Available stays true during a rolling update. In our pipeline it replaced a sleep 90 and removed every false failure.

The strong answer covers the mechanism, the exit codes, the rollout trap and a real result. That is what tells an interviewer you have used it, not just read about it.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox, or OpenShift Local on your laptop, and spend 20 minutes on this:

- **Create a Deployment:** `oc create deployment hello --image=registry.access.redhat.com/ubi9/httpd-24 --replicas=2`
- **Wait for its pods:** `oc wait --for=condition=Ready pod -l app=hello --timeout=120s` and note the condition met lines.
- **Force a timeout:** run the same wait with `--timeout=1s` straight after `oc rollout restart deployment/hello` and read the error and `echo $?`.
- **Wait for a delete:** `oc delete deployment hello --wait=false`, then `oc wait --for=delete deployment/hello --timeout=60s`.

---

## 12. Key Takeaways

- oc wait blocks until resources reach a condition, then exits 0, or exits 1 on timeout.
- It watches the API server, so it reacts fast and never changes anything.
- Use condition for status conditions, jsonpath for phases and fields, delete and create for existence.
- Always set --timeout, because the default is 30 seconds.
- For Deployments use oc rollout status; Available can be true mid rollout.
- Next up is **CLI configuration**, which explains where oc keeps its settings and how to set it up cleanly for more than one cluster.
