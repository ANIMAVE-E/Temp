# Drift detection

*OpenShift › GitOps*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-drift-detection

Vanya was an SRE at a health insurance company in Pune. The claims API ran on an OpenShift cluster, and every manifest lived in Git and was deployed with OpenShift GitOps. One night during a festival sale spike, a colleague fixed a memory problem in a hurry: `oc set resources` raised the claims API memory limit from 1Gi to 2Gi, and `oc scale` took it to 8 replicas. The fix worked. Nobody touched Git, and everyone went to sleep happy.

Twelve days later a developer merged a small logging change and clicked Sync in the Argo CD console. Argo CD did exactly its job: it applied what Git said, which was still 1Gi and 4 replicas. By 10:40 the next morning the pods were being OOMKilled every few minutes. For 40 minutes about 3,200 customers saw "Something went wrong" when they submitted a claim. The post mortem had one line that stung: the cluster had been different from Git for twelve days, and nobody knew.

The problem was never the hotfix. The problem was that the difference stayed invisible. This lesson is about making that difference visible within minutes, and deciding what should happen when it appears.

![Map of this topic. A black header node reads Drift detection and points to six parts. What drift is, live state differs from Git. Self heal, Argo CD puts it back. How Argo CD compares, desired versus live. Noise versus real drift, ignoreDifferences. Seeing drift, oc get and argocd app diff. Interview questions, what they really ask.](../images/openshift-drift-detection/1796031786278-496265666.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Drift Detection Actually Is

> 💡 **In one line**
> 
> Drift detection is the continuous check that compares what Git says should be running with what is actually running in the cluster, and flags any difference so it can be reverted or committed back to Git.

**Drift** is any difference between the desired state in Git and the live state in the cluster. It happens for ordinary reasons: a hotfix with `oc edit`, someone changing a value in the web console, a script that patches a ConfigMap, or an operator that rewrites a field it owns.

In OpenShift GitOps, which is Red Hat's supported build of Argo CD, drift detection is built in. Every Application has a **sync status**. `Synced` means the live objects match Git. `OutOfSync` means at least one object differs, is missing, or exists in the cluster but should be pruned. This is separate from **health status** (Healthy, Progressing, Degraded and so on), which tells you whether the app is actually working.

> **Note**
> 
> An app can be Healthy and OutOfSync at the same time. That was exactly Vanya's situation for twelve days: the pods were fine, but the cluster no longer matched Git.

---

## 2. How Argo CD Spots Drift

Two inputs feed the comparison. The **repo server** fetches Git and renders the manifests (plain YAML, Kustomize or Helm). The **application controller** keeps a watch on the live objects through the Kubernetes API. It compares the two after normalising fields that are expected to differ, such as status and server generated metadata.

![How Argo CD compares state. The Git repository, overlays/prod on main, feeds the repo server, which renders Kustomize or Helm. The repo server feeds the application controller, highlighted in yellow, which compares desired with live. Live cluster objects, watched through the API, also feed the controller. The controller produces either Synced, nothing to do, or OutOfSync, drift found, shown in black.](../images/openshift-drift-detection/1796031788661-526462128.png)

*Desired state comes from Git, live state comes from the cluster, and the controller compares them.*

- **Live changes:** are noticed within seconds, because the controller watches cluster objects instead of polling them.
- **Git changes:** are picked up on a reconciliation loop, about every three minutes by default, or straight away if you configure a Git webhook.
- **Missing objects:** such as a deleted Service, show as OutOfSync with health Missing.
- **Extra objects:** that carry the app's tracking label or annotation but are no longer in Git show as needing prune.

---

## 3. Seeing Drift From the Command Line

Argo CD Applications in the default OpenShift GitOps instance live in the `openshift-gitops` namespace, so plain `oc` gives you a quick fleet view.

```bash
oc get applications.argoproj.io -n openshift-gitops
```

*Lists every Application with its sync and health status.*

```plaintext
NAME              SYNC STATUS   HEALTH STATUS
claims-api-prod   OutOfSync     Healthy
policy-web-prod   Synced        Healthy
notify-prod       Synced        Progressing
```

To see which objects drifted, use the `argocd` CLI after logging in to your Argo CD server. The output below is from Vanya's cluster; names and hashes will differ on yours.

```bash
argocd app get claims-api-prod --refresh
```

*`--refresh` forces a fresh comparison instead of using the cached result.*

```plaintext
Name:               openshift-gitops/claims-api-prod
Project:            default
Server:             https://kubernetes.default.svc
Namespace:          claims
Source:
- Repo:             https://github.com/example-org/claims-config.git
  Target:           main
  Path:             overlays/prod
Sync Policy:        Manual
Sync Status:        OutOfSync from main (4f2c9e1)
Health Status:      Healthy

GROUP  KIND        NAMESPACE  NAME           STATUS     HEALTH   HOOK  MESSAGE
       ConfigMap   claims     claims-config  Synced
       Service     claims     claims-api     Synced     Healthy
apps   Deployment  claims     claims-api     OutOfSync  Healthy
```

Now see the exact fields that changed:

```bash
argocd app diff claims-api-prod
```

*Prints the difference between live objects and Git. Lines starting with < are live, lines starting with > are from Git.*

```plaintext
===== apps/Deployment claims/claims-api ======
12c12
<   replicas: 8
---
>   replicas: 4
41c41
<             memory: 2Gi
---
>             memory: 1Gi
```

`argocd app diff` exits with code 1 when there is a difference and 0 when there is none, so it fits nicely into a nightly CI job or a pre change check. A code of 2 means the command itself failed.

---

## 4. Self Heal: Let Argo CD Put It Back

Detection tells you about drift. **Self heal** fixes it. With `selfHeal: true`, Argo CD runs a sync automatically whenever live state drifts, even if Git has not changed. Without it, automated sync only reacts to new Git commits.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: claims-api-prod
  namespace: openshift-gitops
spec:
  project: default
  source:
    repoURL: https://github.com/example-org/claims-config.git
    targetRevision: main
    path: overlays/prod
  destination:
    server: https://kubernetes.default.svc
    namespace: claims
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
    syncOptions:
      - RespectIgnoreDifferences=true
```

*Automated sync with prune and self heal for the claims API.*

- **automated:** syncs whenever Git changes.
- **prune:** deletes objects that were removed from Git. Without it they stay in the cluster as extras.
- **selfHeal:** reverts manual changes to tracked fields shortly after they happen.
- **RespectIgnoreDifferences:** makes the sync itself skip the fields you told Argo CD to ignore, covered in the next section.

![Self heal flow in two rows. First row: a manual oc edit changes memory from 1Gi to 2Gi. A watch event, the controller notices. Diff found, the app is OutOfSync, in yellow. Second row: selfHeal is on, so a sync runs in seconds, in yellow. Git is applied and memory goes back to 1Gi. Synced again, Git is the truth, in black.](../images/openshift-drift-detection/1796031789642-642428203.png)

*With self heal, a manual edit lasts only seconds.*

Self heal changes team habits. Once it is on, `oc edit` stops working as a fix, because Argo CD undoes it. The only lasting change is a commit. That is the point, but tell your on call team before you turn it on in production.

---

## 5. Noise Versus Real Drift: ignoreDifferences

Some differences are expected. A HorizontalPodAutoscaler changes `spec.replicas` all day. An operator injects a `caBundle` into a webhook. If Argo CD treats those as drift, apps sit OutOfSync forever and self heal fights the autoscaler. People then learn to ignore the yellow badge, which defeats the whole idea.

```yaml
spec:
  ignoreDifferences:
    - group: apps
      kind: Deployment
      name: claims-api
      jsonPointers:
        - /spec/replicas
    - group: admissionregistration.k8s.io
      kind: MutatingWebhookConfiguration
      jqPathExpressions:
        - .webhooks[]?.clientConfig.caBundle
    - group: "*"
      kind: "*"
      managedFieldsManagers:
        - kube-controller-manager
```

*Part of the Application spec. Each entry narrows what counts as drift.*

| Option | What it matches | Typical use |
|---|---|---|
| jsonPointers | An exact path like /spec/replicas | Replica count owned by an HPA |
| jqPathExpressions | A jq path that can loop over lists | caBundle inside every webhook entry |
| managedFieldsManagers | Fields written by a named field manager | Fields a controller owns through server side apply |
| name and namespace | Limits the rule to one object | Ignore replicas on one Deployment only |

Keep these rules narrow. Ignoring a whole `/spec` hides exactly the drift Vanya needed to see. Also remember the rule is about what to ignore when comparing. Add `RespectIgnoreDifferences=true` so a sync does not overwrite those fields either.

---

## 6. Alerting on Drift and Choosing a Mode

If self heal is off, you still want to hear about drift. Argo CD exports the metric `argocd_app_info`, which carries a `sync_status` label, and OpenShift GitOps exposes these metrics to the cluster monitoring stack. A PrometheusRule turns that into an alert. Recent OpenShift GitOps versions may already ship a sync alert, so check with `oc get prometheusrule -n openshift-gitops` first.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: argocd-drift
  namespace: openshift-gitops
spec:
  groups:
    - name: argocd-drift
      rules:
        - alert: ArgoAppOutOfSync
          expr: sum by (name) (argocd_app_info{sync_status="OutOfSync"}) > 0
          for: 15m
          labels:
            severity: warning
          annotations:
            summary: "Argo CD app {{ $labels.name }} is OutOfSync"
            description: "Live state has differed from Git for over 15 minutes."
```

*Fires when any app stays OutOfSync for 15 minutes. The `for` window skips short gaps during normal syncs.*

| Mode | What happens on drift | Good fit |
|---|---|---|
| Detect only | App shows OutOfSync, nobody is told | Learning, early adoption |
| Detect and alert | Alert after a delay, a human decides | Production apps with manual sync |
| Self heal | Argo CD reverts the change in seconds | Mature teams where Git is the only path |
| Self heal and alert | Reverted, and repeated reverts get noticed | Regulated or high traffic production |

---

## 7. Vanya's Cluster, Done Properly

After the post mortem, Vanya's team made drift loud and short lived. The rollout took one sprint.

1. **Find existing drift:** run `argocd app diff` on every production app and sort each difference into commit to Git or revert.
2. **Commit the good changes:** the 2Gi memory limit was correct, so it went into `overlays/prod` through a reviewed pull request.
3. **Stop fighting the HPA:** add an `ignoreDifferences` rule for `/spec/replicas` on the claims Deployment, with `RespectIgnoreDifferences=true`.
4. **Alert first:** deploy the PrometheusRule and route warnings to the team's Slack channel for two weeks.
5. **Then self heal:** once the alert stayed quiet, turn on `selfHeal: true` and `prune: true` for production.
6. **Write the hotfix rule:** emergency changes go through a fast track pull request, and the runbook shows how to pause auto sync for a short incident.

> 💡 **What changed**
> 
> The cluster and the tools stayed the same. What changed was that a difference from Git now became visible within minutes, and the only way to make a change stick was a commit. The next festival spike was handled by a pull request merged in six minutes, and nobody was surprised twelve days later.

---

## 8. Common Myths

**✅ Pros**

- Reality: Git only tells you what should run. Drift detection tells you what actually runs.
- Reality: Healthy and Synced are separate checks, and you need both.
- Reality: expected differences can be ignored precisely with ignoreDifferences.
- Reality: a reviewed fast track pull request is quick enough for most hotfixes.

**❌ Cons**

- Myth: if everything is in Git, the cluster must match Git.
- Myth: a green Healthy badge means nothing has drifted.
- Myth: autoscaling and drift detection cannot work together.
- Myth: self heal makes emergency fixes impossible.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving apps OutOfSync for weeks | The next sync silently reverts old hotfixes | Alert on OutOfSync and fix it within a day |
| Self heal on a Deployment with an HPA | Argo CD and the HPA fight over replicas | Ignore /spec/replicas and respect it on sync |
| Ignoring all of /spec | Real drift is hidden along with the noise | Ignore single fields on named objects |
| Turning on self heal without telling on call | Engineers think oc edit is broken | Announce it and update the runbook |
| Using prune without checking | Objects missing from Git get deleted | Run argocd app diff before enabling prune |

---

## 10. Interview Questions on This Topic

GitOps interviews often move from what Argo CD is to what happens when someone changes the cluster by hand.

| Question | What a strong answer includes |
|---|---|
| What is configuration drift? | Live state differs from Git, common causes like oc edit and console changes |
| How does Argo CD detect drift? | Rendered Git manifests compared with watched live objects, Synced vs OutOfSync |
| Sync status vs health status? | Sync is match with Git, health is whether the app works; both are independent |
| What does selfHeal do? | Syncs on live drift without a new commit, reverts manual edits |
| How do you handle HPA replicas? | ignoreDifferences on /spec/replicas plus RespectIgnoreDifferences |

#### A weak answer and a strong one

> Argo CD keeps the cluster in sync with Git, so drift cannot happen.

> Drift still happens through oc edit or console changes. Argo CD compares the rendered Git manifests with the live objects it watches and marks the app OutOfSync. We alert if an app stays OutOfSync for 15 minutes, and in production we run selfHeal with narrow ignoreDifferences for HPA replicas. In my last team, argocd app diff found a memory limit hotfix that had never reached Git, and we committed it before the next sync reverted it.

The strong answer admits drift is normal, explains the mechanism, names the noise problem and ends with a real example.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, or a local OpenShift Local cluster with the OpenShift GitOps operator installed. About 30 minutes.

- **Create an app:** point an Argo CD Application at a public sample repo with a simple Deployment, with sync set to manual. If you use the default instance, label the target namespace with `argocd.argoproj.io/managed-by=openshift-gitops`.
- **Cause drift:** run `oc scale deployment/<name> --replicas=3` and watch the app turn OutOfSync.
- **Inspect it:** run `argocd app diff` and read which lines are live and which are from Git.
- **Turn on self heal:** set `selfHeal: true`, scale again, and time how fast Argo CD puts it back.
- **Add an ignore rule:** ignore `/spec/replicas`, scale once more, and confirm the app stays Synced.

---

## 12. Key Takeaways

- Drift is any difference between Git and the live cluster, and it happens in every real team.
- Argo CD compares rendered Git manifests with watched live objects and marks apps Synced or OutOfSync.
- argocd app diff shows the exact fields, and its exit code fits CI checks.
- selfHeal reverts manual changes in seconds; prune removes objects deleted from Git.
- Use narrow ignoreDifferences for fields owned by autoscalers and operators, plus RespectIgnoreDifferences.
- Next up is **Multi-cluster GitOps**, which shows how one Git repository and Argo CD keep a whole fleet of OpenShift clusters in line.
