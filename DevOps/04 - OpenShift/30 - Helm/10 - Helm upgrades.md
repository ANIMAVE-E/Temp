# Helm upgrades

*OpenShift › Helm*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-helm-upgrades

Aadhya is a DevOps engineer at an edtech company in Hyderabad. Every Sunday at 10 AM about 40,000 students take a national mock test, and the exam API that saves their answers runs as 8 pods on OpenShift, each with a 2 GiB memory limit. At 9:40 one Sunday a developer found a bug in answer autosave, built image 5.2.1 and ran one quick command to ship it: `helm upgrade exam-api ./exam-chart -n exam-prod --set image.tag=5.2.1`.

The command succeeded. Twenty minutes later, as the test started, pods began dying with `OOMKilled`. There were only 2 of them, each with a 512 MiB limit. The production values file had not been passed, so Helm built the release from the chart's defaults plus that single `--set`. For 26 minutes about 11,000 students saw "submission failed", and the support inbox filled with angry parents.

Nobody had done anything strange. They had run `helm upgrade` without knowing exactly how it picks values and what it changes. Aadhya spent that week learning both, and this lesson follows the same path.

![Map of this topic. A black header node, Helm upgrades, points to six parts. What upgrade does, a new revision. Which values win, reuse or reset. How Helm patches, a three way merge. A safe upgrade, with diff, atomic and timeout. When it goes wrong, Aadhya's exam morning. Interview questions, what they really ask.](../images/openshift-helm-upgrades/1796030962139-721853068.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What helm upgrade Actually Does

> 💡 **In one line**
> 
> `helm upgrade` renders a chart with a chosen set of values, compares the result with the release's previous revision and the live cluster, patches only what differs, and records the outcome as a new numbered revision of that release.

A Helm **release** is a named install of a chart in a namespace. Every install, upgrade or rollback adds a **revision**. Helm stores each revision as a Secret of type `helm.sh/release.v1` in the release's namespace, holding the rendered manifest, the values and the status.

```bash
oc get secrets -n exam-prod -l owner=helm,name=exam-api
```

*Each revision of the release is one Secret labelled with owner=helm.*

```plaintext
NAME                              TYPE                 DATA   AGE
sh.helm.release.v1.exam-api.v30   helm.sh/release.v1   1      14d
sh.helm.release.v1.exam-api.v31   helm.sh/release.v1   1      7d
sh.helm.release.v1.exam-api.v32   helm.sh/release.v1   1      3h
```

An upgrade can change three things at once: the chart version, the image tag and the values. Helm does not care which one changed. It renders everything again and works out the difference.

---

## 2. Which Values Win on Upgrade

This is where Aadhya's Sunday went wrong. Within one command, values merge in a fixed order, and later sources override earlier ones:

1. The chart's own `values.yaml` defaults.
2. Each `-f` file, in the order given.
3. `--set`, `--set-string` and `--set-file` flags.

What surprises people is what happens to the values from the previous revision. That depends on the flags.

![Decision tree for values on upgrade. helm upgrade runs, shown in black. First question: were any -f or --set flags given? If no, Helm reuses the last release's values, silently copied over, shown in grey. If yes, second question: is --reuse-values set? If yes, Helm uses the last values plus your new flags. If no, Helm uses the chart defaults plus your new flags, highlighted in yellow because that is the case that dropped Aadhya to 2 replicas.](../images/openshift-helm-upgrades/1796030965669-761866988.png)

*Passing a single --set without the values file means chart defaults plus that one flag.*

| Flag | What the new revision starts from | When to use it |
|---|---|---|
| No values flags at all | The previous revision's values | Rarely on purpose; it hides what was deployed |
| -f or --set only | Chart defaults plus what you pass | Always, with the full environment values file |
| --reuse-values | Previous values plus what you pass | Quick tweaks; new chart defaults are ignored |
| --reset-values | Chart defaults plus what you pass | Make the reset explicit |
| --reset-then-reuse-values | New chart defaults, then previous values, then yours | Chart bumps that add new defaults (Helm 3.14 and later) |

After the incident, `helm get values` showed the problem in one line. It prints only the user supplied values of the current revision.

```bash
helm get values exam-api -n exam-prod
```

```plaintext
USER-SUPPLIED VALUES:
image:
  tag: 5.2.1
```

> **Note**
> 
> Treat values files as part of the deploy, not an option. Keep `values-prod.yaml` in Git next to the chart and pass it with `-f` on every upgrade. Add `--all` to `helm get values` to see the fully computed values.

---

## 3. How Helm Patches Live Resources

Helm 3 does not delete and recreate your Deployment. It builds a **three way patch** from the last manifest it deployed, the object as it exists live in the cluster, and the newly rendered manifest.

![Three way patch flow. Three inputs in one row: the last manifest from the release secret, the live object that runs now, and the new manifest from the chart plus values. All three feed the three way patch, highlighted in yellow, which contains only real differences. The API server applies it and pods roll gradually. Helm then waits for readiness when --wait or --atomic is set. Finally revision 32 is deployed and revision 31 is marked superseded, shown in black.](../images/openshift-helm-upgrades/1796030963636-998709430.png)

*Helm compares what it deployed last, what is running now and what you asked for.*

- **Fields the chart sets:** go back to the chart's value. If someone ran `oc scale --replicas=12` and the chart says 8, the next upgrade sets 8 again.
- **Fields the chart does not set:** are left alone, such as a sidecar injected by a service mesh.
- **Unchanged objects:** get no patch at all, so a Service with no differences is not touched.

Helm 4 adds support for Kubernetes server side apply, where the API server tracks which tool owns which field. The idea for you stays the same: what the chart sets, the chart controls.

A patch on a Deployment changes its pod template, and the normal rolling update does the rest. Two details make that roll safe.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .Release.Name }}
spec:
  replicas: {{ .Values.replicaCount }}
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 25%
      maxUnavailable: 0
  selector:
    matchLabels:
      app.kubernetes.io/instance: {{ .Release.Name }}
  template:
    metadata:
      annotations:
        checksum/config: {{ include (print $.Template.BasePath "/configmap.yaml") . | sha256sum }}
      labels:
        app.kubernetes.io/instance: {{ .Release.Name }}
    spec:
      containers:
        - name: exam-api
          image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
          ports:
            - name: http
              containerPort: 8080
          envFrom:
            - configMapRef:
                name: {{ .Release.Name }}-config
          readinessProbe:
            httpGet:
              path: /health/ready
              port: http
            periodSeconds: 5
          resources:
            {{- toYaml .Values.resources | nindent 12 }}
```

*templates/deployment.yaml in the exam chart.*

- **maxUnavailable: 0:** no old pod stops until a new one is ready, so capacity never drops during the roll.
- **checksum/config:** a hash of the rendered ConfigMap. A config only change alters the hash, which changes the pod template, which triggers a rollout. Without it, pods keep the old config until they restart.
- **readinessProbe:** the signal Helm's `--wait` and the rolling update both rely on.

---

## 4. A Safe Upgrade, Step by Step

Aadhya replaced the one line habit with a short script that every engineer and the pipeline now use.

```bash
#!/usr/bin/env bash
set -euo pipefail

RELEASE="exam-api"
NAMESPACE="exam-prod"
CHART="./charts/exam-api"
VALUES="$CHART/values-prod.yaml"
TAG="${1:?usage: upgrade.sh IMAGE_TAG}"

helm lint "$CHART" -f "$VALUES"

helm diff upgrade "$RELEASE" "$CHART" \
  --namespace "$NAMESPACE" \
  -f "$VALUES" \
  --set image.tag="$TAG"

read -r -p "Apply this upgrade? (yes/no) " answer
[ "$answer" = "yes" ] || exit 1

helm upgrade "$RELEASE" "$CHART" \
  --install \
  --namespace "$NAMESPACE" \
  -f "$VALUES" \
  --set image.tag="$TAG" \
  --atomic \
  --timeout 10m \
  --history-max 15

helm test "$RELEASE" --namespace "$NAMESPACE" --logs
```

*upgrade.sh: lint, preview, confirm, upgrade, test.*

1. **Lint:** `helm lint` catches template and values errors before anything reaches the cluster.
2. **Preview:** `helm diff upgrade`, from the open source helm-diff plugin, prints exactly what would change.
3. **Confirm:** a human reads the diff and types yes.
4. **Upgrade:** `--install` also works for a first deploy, `--atomic` waits for readiness and rolls back automatically on failure, `--timeout 10m` sets how long to wait, and `--history-max 15` keeps 15 revisions instead of the default 10.
5. **Test:** `helm test` runs the chart's test hooks against the new revision.

Had the script existed that Sunday, the diff would have shouted. On a cluster with the helm-diff plugin installed, the relevant part looked like this:

```plaintext
exam-prod, exam-api, Deployment (apps) has changed:
...
-   replicas: 8
+   replicas: 2
...
-               memory: 2Gi
+               memory: 512Mi
...
-           image: "image-registry.openshift-image-registry.svc:5000/exam-prod/exam-api:5.2.0"
+           image: "image-registry.openshift-image-registry.svc:5000/exam-prod/exam-api:5.2.1"
```

Three changes for a one line hotfix is a clear signal to stop. Aadhya's team now treats any unexpected line in the diff as a blocker. Helm 4 renames `--atomic` to `--rollback-on-failure`; check `helm version` on your runners.

---

## 5. When an Upgrade Goes Wrong

These are the failures Aadhya sees most often, with what each one means.

#### The new pods never become ready

```plaintext
Error: UPGRADE FAILED: release exam-api failed, and has been rolled back due to atomic being set: context deadline exceeded
```

With `--atomic`, Helm waited 10 minutes, the readiness probe never passed, and Helm rolled back to the last good revision on its own. Check `oc get pods` and `oc describe pod` for the reason, often a bad image tag or a crashing app.

#### A field that cannot change

```plaintext
Error: UPGRADE FAILED: cannot patch "exam-api" with kind Deployment: Deployment.apps "exam-api" is invalid: spec.selector: Invalid value: v1.LabelSelector{MatchLabels:map[string]string{"app":"exam-api", "tier":"web"}, MatchExpressions:[]v1.LabelSelectorRequirement(nil)}: field is immutable
```

A Deployment's selector cannot change after creation. Keep selector labels stable across chart versions; if you truly must change them, plan a migration to a new Deployment name.

#### A stuck release

```plaintext
Error: UPGRADE FAILED: another operation (install/upgrade/rollback) is in progress
```

```bash
helm history exam-api -n exam-prod --max 3
```

```plaintext
REVISION  UPDATED                   STATUS           CHART           APP VERSION  DESCRIPTION
31        Sun Nov 22 09:12:44 2026  superseded       exam-api-3.4.0  5.2.0        Upgrade complete
32        Sun Nov 29 18:03:10 2026  deployed         exam-api-3.4.1  5.2.1        Upgrade complete
33        Mon Nov 30 11:47:29 2026  pending-upgrade  exam-api-3.4.2  5.2.2        Preparing upgrade
```

A pipeline runner was killed mid upgrade, and revision 33 stayed in `pending-upgrade`. Helm refuses new upgrades while a revision is pending. The clean way out is a rollback to the last deployed revision, which the next lesson covers.

> 💡 **The real lesson from that Sunday**
> 
> The tool did exactly what it was told. A safe upgrade is not one clever flag; it is a habit: always the full values file, always a diff, always a wait with automatic rollback, and always a test after.

---

## 6. Upgrade Flags Reference

| Flag | What it does | Watch out for |
|---|---|---|
| --install | Installs if the release does not exist yet | Typos in the release name create a second release |
| --wait | Waits until pods, PVCs and Services are ready | Default timeout is 5m0s |
| --atomic | Waits, and rolls back on failure | Renamed --rollback-on-failure in Helm 4 |
| --timeout | How long to wait for readiness and hooks | Must exceed slow startups and migrations |
| --cleanup-on-fail | Deletes new resources created by a failed upgrade | Only resources this upgrade added |
| --history-max | Revisions kept per release, default 10 | Old revisions beyond it cannot be rolled back to |
| --dry-run | Renders and simulates without changing anything | Use --dry-run=server for lookups against the cluster |
| --force | Replaces resources instead of patching them | Can delete and recreate objects; avoid in production |

---

## 7. Common Myths

**✅ Pros**

- Reality: Helm patches only what differs, so unchanged objects are not touched.
- Reality: passing any -f or --set starts from chart defaults, not from the last revision.
- Reality: Helm sets fields the chart owns back to the chart's value on the next upgrade.
- Reality: without --wait or --atomic, Helm reports success as soon as the API accepts the change.

**❌ Cons**

- Myth: helm upgrade deletes and recreates every resource in the release.
- Myth: Helm always remembers the values you used last time.
- Myth: a quick oc edit on a Helm managed Deployment will survive upgrades.
- Myth: "has been upgraded" means the new pods are healthy.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Upgrading with only --set image.tag | Replicas, limits and hosts fall back to chart defaults | Always pass the environment values file with -f |
| Setting replicas in the chart when an HPA scales the app | Every upgrade resets the pod count | Skip spec.replicas when autoscaling is enabled |
| No checksum annotation on config | ConfigMap changes but pods keep old settings | Hash the ConfigMap into a pod annotation |
| Upgrading without --wait or --atomic | Pipeline goes green while pods crash | Use --atomic with a realistic --timeout |
| Renaming selector labels in a new chart version | Upgrade fails with field is immutable | Keep selector labels stable forever |
| Hand editing live objects | Changes vanish on the next upgrade | Change values in Git and upgrade |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What happens during helm upgrade? | Values merge, render, hooks, three way patch, new revision secret |
| How does Helm decide which values to use? | Defaults, then -f files, then --set; reuse versus reset flags |
| What is --atomic? | Implies --wait, rolls back automatically on failure; Helm 4 name |
| How do you make pods pick up a ConfigMap change? | Checksum annotation on the pod template |
| How do you preview an upgrade? | helm diff plugin, helm template, --dry-run=server |
| Release stuck in pending-upgrade? | Check helm history, roll back to the last deployed revision |

#### A weak answer and a strong one

> helm upgrade updates the release with the new chart and values. If something fails we roll back.

> helm upgrade merges chart defaults, our -f files and --set flags, renders the templates, runs pre-upgrade hooks and applies a three way patch against the last manifest and the live objects, then stores a new revision secret. We always pass the full values file, preview with helm diff and run with --atomic and a 10 minute timeout. We learned that after an upgrade with only --set image.tag dropped production from 8 replicas to 2.

---

## 10. Try This Today

Free on a Red Hat Developer Sandbox or a local OpenShift Local or kind cluster, in about 30 minutes.

- **Install:** `helm create upg`, then install it with `--set replicaCount=3` plus `--set image.repository=nginxinc/nginx-unprivileged --set image.tag=1.27-alpine --set service.port=8080` so it runs as non root.
- **Trap yourself:** upgrade with only `--set image.tag=1.27` and watch replicas drop to 1 and the image switch back to plain nginx, which crashes on OpenShift. Run `helm get values upg`.
- **Compare:** upgrade again with `--reuse-values --set image.tag=1.27-alpine` and check `helm get values upg --all`.
- **Watch the history:** `helm history upg` shows each revision and its status.
- **Break it safely:** upgrade with `--set image.tag=does-not-exist --atomic --timeout 2m` and read the rollback message.

---

## 11. Key Takeaways

- Each helm upgrade renders the chart again and stores a new revision as a helm.sh/release.v1 Secret.
- Passing any -f or --set starts from chart defaults; always pass the full environment values file.
- Helm 3 uses a three way patch, so it fixes drift in fields the chart sets and leaves other fields alone.
- Use helm diff before and --atomic with a realistic timeout during every production upgrade.
- A checksum annotation makes config changes roll pods; stable selector labels avoid immutable field errors.
- Next up is **Helm rollback**, which shows how to return a release to a known good revision quickly and what a rollback cannot undo.
