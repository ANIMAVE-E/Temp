# Helm hooks

*OpenShift › Helm*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-helm-hooks

Advik is a platform engineer at a logistics startup in Pune. The orders service runs as 6 pods on OpenShift and books about 900 deliveries an hour on a weekday evening. For two years, database migrations ran inside the app itself: on startup, Flyway applied anything new before the app served traffic.

Then a release added a column and an index to the 40 GB shipments table. During the rolling update the first new pod took the Flyway lock and started the migration. It needed about 9 minutes. The liveness probe gave up after 3, OpenShift killed the pod, the lock stayed behind, and the next new pod sat waiting for it. The rollout stalled halfway, and for 22 minutes about 3,100 delivery bookings failed with timeouts.

In the review Advik wrote one line on the whiteboard: the migration must run once, before any new pod starts, and the deploy must stop if it fails. The service was already deployed with Helm, and Helm has a feature built for exactly this: hooks.

![Map of this topic. A black header node, Helm hooks, points to six parts. What a hook is, an annotated manifest. The nine hook points, from install to rollback. A migration hook, a Job that runs before the upgrade. Weights and cleanup, order and delete policy. When a hook fails, Advik's migration Job. Interview questions, what they really ask.](../images/openshift-helm-hooks/1796030766379-947811279.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Helm Hook Is

> 💡 **In one line**
> 
> A Helm hook is an ordinary Kubernetes manifest in your chart with a `helm.sh/hook` annotation, which tells Helm to create it at a specific point in the release lifecycle, such as before an upgrade or after an install, instead of together with the rest of the chart.

Without hooks, `helm install` and `helm upgrade` send every rendered manifest to the cluster in one go. Some work has to happen at a precise moment instead: a schema migration before new code starts, or a backup before someone uninstalls the release.

A hook is usually a **Job**, because a Job runs to completion and reports success or failure. It can also be a Pod, a ConfigMap, a Secret or any other kind. Helm treats hook resources differently from the rest of the chart in three ways:

- **Timing:** they are created only at their hook point, not with the main resources.
- **Waiting:** for a Job or Pod, Helm blocks until it finishes. For other kinds, Helm moves on as soon as the object is created.
- **Ownership:** hook resources are not tracked as part of the release. `helm uninstall` does not remove them; delete policies handle cleanup.

#### The nine hook points

These are the values you can put in the `helm.sh/hook` annotation. One resource can carry several, separated by commas.

| Hook | When it runs | Typical use |
|---|---|---|
| pre-install | After templates render, before any resource is created | Create a database or a one time schema |
| post-install | After all resources are created | Seed data, register with a service catalogue |
| pre-upgrade | After templates render, before any resource is updated | Database migrations, backups |
| post-upgrade | After all resources are updated | Cache warm up, smoke checks, notifications |
| pre-rollback | Before resources are rolled back | Snapshot data, pause consumers |
| post-rollback | After resources are rolled back | Notify the team, clear caches |
| pre-delete | Before any resource is deleted on uninstall | Take a final backup, drain queues |
| post-delete | After all release resources are deleted | Clean up external DNS or buckets |
| test | Only when you run helm test | Check the release actually works |

A migration usually needs both `pre-install` and `pre-upgrade`, so the schema is ready on the very first install and on every upgrade after that.

---

## 2. Where Hooks Sit in an Upgrade

Here is the order of events when Advik runs `helm upgrade` on the orders chart.

![Upgrade flow in two rows. First row: helm upgrade with the new chart, then Render, where hook resources are split out, then pre-upgrade hooks while Helm waits, highlighted in yellow. Second row: Apply resources such as the Deployment and Route, then post-upgrade hooks while Helm waits, also in yellow, and finally Deployed, where the release secret is updated, shown in black.](../images/openshift-helm-hooks/1796030767879-596120699.png)

*Helm does not touch the Deployment until every pre-upgrade hook has finished successfully.*

That blocking wait is the whole point. New pods cannot start before the migration finishes, because Helm has not sent the new Deployment yet. If the migration fails, Helm stops and the old pods keep serving.

| Approach | Runs how often | Blocks the rollout on failure | Good for |
|---|---|---|---|
| Migration inside app startup | Once per pod start | No, pods crash loop one by one | Tiny schemas, single replica |
| Init container | Once per pod start | Only for that pod | Waiting for a dependency |
| pre-upgrade hook Job | Once per helm upgrade | Yes, Helm stops the upgrade | Schema migrations, one time tasks |

---

## 3. Writing a Migration Hook

Advik moved the SQL files into a small image built from the official Flyway image, so its entrypoint is `flyway` and the only argument needed is `migrate`. The hook lives in the chart as `templates/db-migrate-job.yaml`.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: {{ .Release.Name }}-db-migrate
  labels:
    app.kubernetes.io/instance: {{ .Release.Name }}
    app.kubernetes.io/component: db-migrate
  annotations:
    "helm.sh/hook": pre-install,pre-upgrade
    "helm.sh/hook-weight": "0"
    "helm.sh/hook-delete-policy": before-hook-creation
spec:
  backoffLimit: 1
  activeDeadlineSeconds: 900
  ttlSecondsAfterFinished: 86400
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: migrate
          image: "{{ .Values.migrations.image }}:{{ .Values.image.tag }}"
          args: ["migrate"]
          envFrom:
            - configMapRef:
                name: {{ .Release.Name }}-migrate-settings
          env:
            - name: FLYWAY_URL
              valueFrom:
                secretKeyRef:
                  name: orders-db
                  key: jdbc-url
            - name: FLYWAY_USER
              valueFrom:
                secretKeyRef:
                  name: orders-db
                  key: username
            - name: FLYWAY_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: orders-db
                  key: password
          securityContext:
            allowPrivilegeEscalation: false
            runAsNonRoot: true
            capabilities:
              drop: ["ALL"]
            seccompProfile:
              type: RuntimeDefault
          resources:
            requests:
              cpu: 200m
              memory: 256Mi
            limits:
              memory: 512Mi
```

*A pre-install and pre-upgrade hook Job that runs Flyway once per release.*

- **helm.sh/hook:** runs this Job on the first install and on every upgrade.
- **helm.sh/hook-weight:** a string number that orders hooks of the same type. Lower runs first.
- **helm.sh/hook-delete-policy:** `before-hook-creation` deletes the previous run's Job just before creating the new one, so the last run stays around for debugging.
- **backoffLimit: 1:** one retry only. A failing migration needs a human, not more attempts.
- **activeDeadlineSeconds: 900:** the Job is failed after 15 minutes. Keep Helm's `--timeout` longer than this so the Job decides, not the client.
- **ttlSecondsAfterFinished:** lets Kubernetes remove the finished Job after a day.
- **securityContext:** fits the OpenShift `restricted-v2` SCC. The image must also work with the random user ID OpenShift assigns, so never hard code `runAsUser: 0`.

> **Note**
> 
> The `orders-db` Secret is created outside this chart. If a pre-install hook reads a Secret that the same chart creates as a normal template, the first install fails, because normal templates do not exist yet when pre-install hooks run.

---

## 4. Ordering With Weights and Cleaning Up With Delete Policies

When several hooks share a hook point, Helm sorts them by weight, from lowest to highest, then by resource kind and name. Weights can be negative. Advik added a small settings ConfigMap that the Job reads, and gave it a lower weight so it exists first.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ .Release.Name }}-migrate-settings
  annotations:
    "helm.sh/hook": pre-install,pre-upgrade
    "helm.sh/hook-weight": "-5"
    "helm.sh/hook-delete-policy": before-hook-creation
data:
  FLYWAY_CONNECT_RETRIES: "5"
  FLYWAY_LOCK_RETRY_COUNT: "50"
```

*Weight -5 runs before the Job at weight 0.*

| Delete policy | What Helm deletes | When to use it |
|---|---|---|
| before-hook-creation | The old hook resource, just before creating a new one | Default when no policy is set; best for debugging |
| hook-succeeded | The resource right after it succeeds | Noisy hooks you never need to inspect |
| hook-failed | The resource if it fails | Rarely; it throws away the evidence |

Policies can be combined, for example `before-hook-creation,hook-succeeded`. Advik kept only `before-hook-creation` on the migration, because at 2 AM the logs of the last run are worth more than a tidy namespace.

---

## 5. Advik's Upgrade, Run Properly

1. **Check the hook renders:** `helm template orders ./orders-chart -f values-prod.yaml -s templates/db-migrate-job.yaml` prints only the Job.
2. **Upgrade with a timeout longer than the Job deadline:** `helm upgrade orders ./orders-chart -n orders-prod -f values-prod.yaml --set image.tag=2.8.0 --timeout 20m`.
3. **Watch the hook from a second terminal:** `oc get jobs,pods -n orders-prod -l app.kubernetes.io/component=db-migrate -w`.
4. **Read the migration output:** `oc logs job/orders-db-migrate -n orders-prod`.
5. **Confirm the result:** `helm status orders -n orders-prod` and the new pods rolling out.

On an OpenShift 4.18 cluster with Helm 3, the upgrade looked like this. The terminal sat silent for about 9 minutes while the Job ran; your timings will differ.

```plaintext
Release "orders" has been upgraded. Happy Helming!
NAME: orders
LAST DEPLOYED: Mon Nov 30 21:12:40 2026
NAMESPACE: orders-prod
STATUS: deployed
REVISION: 14
TEST SUITE: None
```

The watch in the second terminal showed the hook Job finishing before a single new orders pod appeared.

```plaintext
NAME                          STATUS    COMPLETIONS   DURATION   AGE
job.batch/orders-db-migrate   Running   0/1           12s        12s

NAME                          READY   STATUS    RESTARTS   AGE
pod/orders-db-migrate-7xk2p   1/1     Running   0          12s

job.batch/orders-db-migrate   Complete   1/1           8m51s      8m51s
pod/orders-db-migrate-7xk2p   0/1        Completed   0          8m51s
```

To list the hooks a live release carries, run `helm get hooks orders -n orders-prod`.

---

## 6. When a Hook Fails

Two weeks later a migration hit a duplicate key while building a unique index. This is what failure looks like with a pre-upgrade hook.

![Failure path of a pre-upgrade hook, top to bottom. The pre-upgrade Job orders-db-migrate runs, in yellow. A decision node checks the Job result. If the Job is Complete, Helm applies the new manifests and pods roll to version 2.8.0, shown in black. If the Job reports BackoffLimitExceeded, the upgrade fails and the revision is marked failed. Then the old pods keep serving because the Deployment was never touched, shown in grey. Finally the engineer reads the Job logs, fixes the problem and reruns the upgrade, and before-hook-creation clears the old Job.](../images/openshift-helm-hooks/1796030773939-266834995.png)

*A failed pre-upgrade hook stops Helm before it changes the running app.*

```plaintext
Error: UPGRADE FAILED: pre-upgrade hooks failed: job failed: BackoffLimitExceeded
```

```bash
helm history orders -n orders-prod --max 3
oc logs job/orders-db-migrate -n orders-prod --tail=20
oc get pods -n orders-prod -l app.kubernetes.io/name=orders
```

*First see what Helm recorded, then read the hook's own logs, then confirm the app pods are untouched.*

```plaintext
REVISION  UPDATED                   STATUS      CHART         APP VERSION  DESCRIPTION
14        Mon Nov 30 21:12:40 2026  deployed    orders-2.8.0  2.8.0        Upgrade complete
15        Mon Dec 14 20:41:05 2026  failed      orders-2.9.0  2.9.0        Upgrade "orders" failed: pre-upgrade hooks failed: job failed: BackoffLimitExceeded
```

The orders pods were still on 2.8.0, still serving. Advik cleaned the duplicate rows, ran the same `helm upgrade` again, the delete policy removed the failed Job, and a fresh one succeeded.

> 💡 **Why this beat the old setup**
> 
> The migration did not get faster. What changed is where it runs. As a pre-upgrade hook it runs once, outside the pods, with no liveness probe to kill it, and a failure stops the deploy before any running pod is replaced.

One caution. If you use `--no-hooks` on install, upgrade, rollback or uninstall, Helm skips every hook. That is handy in a broken situation, but on a migration chart it means new code can start against an old schema.

---

## 7. Test Hooks and helm test

A `test` hook never runs during install or upgrade. It runs only when someone calls `helm test`, which makes it a cheap smoke check after a deploy. By convention the files live in `templates/tests/`.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: {{ .Release.Name }}-test-api
  annotations:
    "helm.sh/hook": test
    "helm.sh/hook-delete-policy": before-hook-creation
spec:
  restartPolicy: Never
  containers:
    - name: check
      image: registry.access.redhat.com/ubi9/ubi-minimal:9.6
      command: ["curl", "-fsS", "--max-time", "5", "http://{{ .Release.Name }}:8080/actuator/health"]
      securityContext:
        allowPrivilegeEscalation: false
        runAsNonRoot: true
        capabilities:
          drop: ["ALL"]
        seccompProfile:
          type: RuntimeDefault
```

*The test passes if the Pod exits with code 0.*

```bash
helm test orders -n orders-prod --logs
```

```plaintext
NAME: orders
LAST DEPLOYED: Mon Nov 30 21:12:40 2026
NAMESPACE: orders-prod
STATUS: deployed
REVISION: 14
TEST SUITE:     orders-test-api
Last Started:   Mon Nov 30 21:23:02 2026
Last Completed: Mon Nov 30 21:23:09 2026
Phase:          Succeeded

POD LOGS: orders-test-api
{"status":"UP"}
```

Advik's pipeline now runs `helm test` after every upgrade and pages on call if it fails.

---

## 8. Common Myths

**✅ Pros**

- Reality: hooks are plain manifests with annotations; the logic lives in your Job.
- Reality: Helm waits only for Jobs and Pods; other kinds count as ready once created.
- Reality: hook resources are not part of the release, so uninstall leaves them unless a delete policy removes them.
- Reality: a test hook runs only when someone calls helm test.

**❌ Cons**

- Myth: hooks are a special Helm object type with their own syntax.
- Myth: Helm waits for every hook resource, including ConfigMaps, to become healthy.
- Myth: helm uninstall cleans up every hook Job the chart ever created.
- Myth: test hooks run automatically on every install and upgrade.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hook Job reads a Secret made by the same chart | First install fails because the Secret does not exist yet | Create the Secret outside the chart or as a lower weight hook |
| Helm --timeout shorter than the migration | Helm gives up and marks the release failed while the Job still runs | Set --timeout above activeDeadlineSeconds |
| Default backoffLimit of 6 on a migration | A bad migration runs again and again | Set backoffLimit to 0 or 1 |
| Weights written as numbers, not strings | The annotation value must be a string, so the YAML is rejected | Quote it: "-5", "0", "10" |
| Hook image runs as root | Pod is blocked by the restricted-v2 SCC | Build images that run as any non root user ID |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a Helm hook? | A manifest with the helm.sh/hook annotation that runs at a lifecycle point |
| How do you run a DB migration with Helm? | pre-install and pre-upgrade Job, backoffLimit, deadline, delete policy, timeout |
| How do you order several hooks? | helm.sh/hook-weight as a string, lower first, then kind and name |
| What happens if a pre-upgrade hook fails? | Upgrade fails, revision marked failed, main resources unchanged |
| Are hook resources deleted on uninstall? | No, they are not part of the release; use delete policies |
| What does helm test do? | Runs resources annotated with the test hook and reports pass or fail |

#### A weak answer and a strong one

> Hooks let you run scripts in Helm before or after installing something.

> A hook is a normal manifest, usually a Job, with the helm.sh/hook annotation. For migrations I use pre-install and pre-upgrade, so Helm runs the Job once and waits for it before touching the Deployment. I set a low backoffLimit, an activeDeadlineSeconds, a Helm timeout above that, and before-hook-creation so the last run's logs stay. When one of ours failed on a duplicate key, the old pods kept serving and we just fixed the data and reran the upgrade.

---

## 11. Try This Today

Use a free Red Hat Developer Sandbox account or a local OpenShift Local or kind cluster, plus the `helm` CLI. Allow about 30 minutes.

- **Create a chart:** `helm create hookdemo`. Open `templates/tests/test-connection.yaml` and find the test hook annotation.
- **Make it OpenShift friendly:** install with `--set image.repository=nginxinc/nginx-unprivileged --set image.tag=1.27-alpine --set service.port=8080`, since the default nginx image wants root and port 80.
- **Add a hook:** write a `post-install,post-upgrade` Job that runs `sleep 20` and then prints a message, with weight "0" and `before-hook-creation`.
- **Watch it:** run `helm upgrade` and notice the CLI waits about 20 seconds. Then run `helm get hooks` and `helm test --logs`.
- **Break it:** change the command to `exit 1`, upgrade again and read the error, then check `helm history`.

---

## 12. Key Takeaways

- A hook is a normal manifest with the helm.sh/hook annotation, created at a lifecycle point instead of with the rest of the chart.
- For Jobs and Pods Helm waits; a failed pre-upgrade hook stops the upgrade before any running pod changes.
- Weights order hooks of the same type, lowest first, and must be written as strings.
- Hook resources are not part of the release; delete policies, with before-hook-creation as the default, keep them tidy.
- Give migration Jobs a low backoffLimit, a deadline and a Helm timeout longer than that deadline.
- Next up is **Helm upgrades**, which shows exactly how Helm merges values, patches live resources and records each new revision.
