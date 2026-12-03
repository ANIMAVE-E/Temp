# DeploymentConfigs

*OpenShift › Pods & Workloads*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-deploymentconfigs

Jiya was a platform engineer at a logistics company in Chennai. The cluster had been moved from OpenShift 3.11 to OpenShift 4 years earlier, and its 22 applications came along unchanged as `DeploymentConfig` objects. After the upgrade to OpenShift 4.16, every `oc get dc` printed a deprecation warning that everyone had learned to ignore.

On a Thursday, the billing team released a fix for GST rounding on invoices. Jenkins built the image, pushed it, and showed a green tick. Two days later, the finance team found 1,100 invoices still rounded the old way. The fix had never gone live. The new pods could not start because a Secret key the new version needed was missing, the rollout timed out after 600 seconds, and OpenShift quietly scaled the old version back up. Nobody was told.

Jiya found the truth in one line of `oc rollout history`: revision 8, *Failed*. That weekend became a crash course in how DeploymentConfigs really work, why they behave differently from Deployments, and how to move away from them safely.

![Map of this topic. A black header node reads DeploymentConfigs and points to six parts. What a DC is, OpenShift's older workload. The YAML, triggers, strategy and selector. Deployer pods, how a rollout runs. Hooks and strategies, pre, mid and post. Jiya's silent rollback, found and fixed. And interview questions, what they really ask.](../images/openshift-deploymentconfigs/1796026906800-842467800.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a DeploymentConfig Is

> 💡 **In one line**
> 
> A DeploymentConfig is an OpenShift specific workload object in the apps.openshift.io/v1 API that rolls out applications using ReplicationControllers, a deployer pod, built in triggers and lifecycle hooks, and it has been deprecated since OpenShift 4.14 in favour of the Kubernetes Deployment.

DeploymentConfigs came first. OpenShift 3 shipped them before Kubernetes Deployments were mature, and they added features Kubernetes did not have then: automatic redeploys when an image stream changes, hooks that run before or after a rollout, and custom rollout logic. Over time Kubernetes Deployments caught up on most of this, and Red Hat now recommends Deployments for all new work.

Deprecated does not mean removed. DeploymentConfigs still work on OpenShift 4.16 and later, get bug and security fixes, but receive no new features. On clusters installed with the optional `DeploymentConfig` capability disabled, the API is not there at all. Any OpenShift engineer working with older clusters will still read and fix them regularly.

> You will rarely write a new DeploymentConfig. You will often inherit one.

---

## 2. The DeploymentConfig YAML, Field by Field

This is the billing API as Jiya found it, cleaned up a little. Notice how much of it looks like a Deployment, and where it differs.

```yaml
apiVersion: apps.openshift.io/v1
kind: DeploymentConfig
metadata:
  name: billing-api
  namespace: billing
spec:
  replicas: 3
  revisionHistoryLimit: 5
  selector:
    app: billing-api
  strategy:
    type: Rolling
    rollingParams:
      maxSurge: 25%
      maxUnavailable: 0
      timeoutSeconds: 600
  triggers:
    - type: ConfigChange
    - type: ImageChange
      imageChangeParams:
        automatic: true
        containerNames:
          - api
        from:
          kind: ImageStreamTag
          name: billing-api:latest
  template:
    metadata:
      labels:
        app: billing-api
    spec:
      containers:
        - name: api
          image: image-registry.openshift-image-registry.svc:5000/billing/billing-api:latest
          ports:
            - containerPort: 8080
          env:
            - name: GST_ROUNDING_MODE
              valueFrom:
                secretKeyRef:
                  name: billing-config
                  key: gst-rounding-mode
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
```

*billing-api-dc.yaml: a DeploymentConfig with both kinds of trigger.*

- **apiVersion:** `apps.openshift.io/v1`, an OpenShift API, not Kubernetes `apps/v1`.
- **selector:** a plain map of labels. There is no `matchLabels` or `matchExpressions`, because underneath it uses ReplicationControllers.
- **strategy.type:** `Rolling`, `Recreate` or `Custom`. Rolling uses `rollingParams` with defaults of 25% surge, 25% unavailable and a 600 second timeout.
- **triggers:** `ConfigChange` rolls out when the template changes. `ImageChange` rolls out when the watched image stream tag points to a new image.
- **template:** an ordinary pod template. The new release added the `GST_ROUNDING_MODE` variable read from a Secret.

---

## 3. How a DeploymentConfig Rollout Runs

A Deployment is rolled out by a controller inside the control plane. A DeploymentConfig is different. The controller creates a new **ReplicationController** for each revision, then starts a short lived **deployer pod** in your project that performs the rollout and exits.

![DeploymentConfig rollout in two rows. Top row from left to right: a trigger fires because of a config or image change. A new ReplicationController is created, billing-api-8 with 0 pods. The deployer pod billing-api-8-deploy starts, highlighted in yellow. Bottom row: the deployer scales the new RC up and the old one down while waiting for readiness, highlighted in yellow. It then branches to two outcomes. Success in black: RC 8 serves traffic. Timeout or failure in grey: RC 7 is scaled back up.](../images/openshift-deploymentconfigs/1796026907614-978026111.png)

*The deployer pod drives every rollout and rolls back to the last good revision if it fails.*

1. A trigger fires, or someone runs `oc rollout latest`, and the DC's `latestVersion` goes up by one.
2. The controller creates a ReplicationController named after the DC and the revision, such as `billing-api-8`.
3. A deployer pod named `billing-api-8-deploy` starts and runs any pre hook in a separate hook pod.
4. The deployer scales the new RC up and the old RC down, waiting for readiness within the timeout.
5. On success it runs any post hook and exits. On failure it marks the revision Failed and scales the last successful RC back up.

That last step is what happened to Jiya. A Deployment stops and waits when a rollout fails. A DeploymentConfig *reverts automatically*, which keeps users safe but hides the failure from anyone who does not check.

---

## 4. Working with DeploymentConfigs in oc

The outputs below are from an OpenShift 4.16 cluster; your names, ages and counts will differ.

```bash
oc get dc billing-api
oc get rc -l app=billing-api
oc get pods -l app=billing-api
```

*List the DC, its ReplicationControllers and the application pods.*

```plaintext
Warning: apps.openshift.io/v1 DeploymentConfig is deprecated in v4.14+, unavailable in v4.10000+
NAME          REVISION   DESIRED   CURRENT   TRIGGERED BY
billing-api   8          3         3         config,image(billing-api:latest)
NAME            DESIRED   CURRENT   READY   AGE
billing-api-6   0         0         0       41d
billing-api-7   3         3         3       9d
billing-api-8   0         0         0       2d
NAME                  READY   STATUS    RESTARTS   AGE
billing-api-7-4wq9c   1/1     Running   0          9d
billing-api-7-k8m2t   1/1     Running   0          9d
billing-api-7-zr5xd   1/1     Running   0          9d
```

Revision 8 exists, but all three pods belong to `billing-api-7`. The history and the deployer log explain why.

```bash
oc rollout history dc/billing-api
oc logs dc/billing-api
```

*For a DC, oc logs shows the log of the latest deployer pod.*

```plaintext
deploymentconfigs "billing-api"
REVISION   STATUS     CAUSE
6          Complete   config change
7          Complete   image change
8          Failed     image change
--> Scaling up billing-api-8 from 0 to 3, scaling down billing-api-7 from 3 to 0 (keep 3 pods available, don't exceed 4 pods)
    Scaling billing-api-8 up to 1
error: update acceptor rejected billing-api-8: pods for rc 'billing/billing-api-8' took longer than 600 seconds to become available
```

#### Everyday commands

| Task | DeploymentConfig | Deployment |
|---|---|---|
| Start a rollout by hand | oc rollout latest dc/NAME | oc rollout restart deployment/NAME |
| Watch a rollout | oc rollout status dc/NAME | oc rollout status deployment/NAME |
| Stop a running rollout | oc rollout cancel dc/NAME | oc rollout pause deployment/NAME |
| Roll back | oc rollout undo dc/NAME | oc rollout undo deployment/NAME |
| Rollout logs | oc logs dc/NAME | No deployer pod; use events and pod logs |

> **Note**
> 
> Rolling back a DeploymentConfig turns off its image change triggers, so the next image push does not undo the rollback. Turn them back on with `oc set triggers dc/NAME --auto` once the fix is ready.

---

## 5. Strategies and Lifecycle Hooks

Hooks are the feature people miss most when they leave DeploymentConfigs. Each hook runs in its own pod built from the DC's pod template, and its `failurePolicy` decides what happens if it fails: `Abort` fails the rollout, `Retry` runs it again, and `Ignore` carries on.

| Strategy | How pods are replaced | Hooks available | Typical use |
|---|---|---|---|
| Rolling | Gradually, within maxSurge and maxUnavailable | pre, post | Most stateless services |
| Recreate | Scale old to 0, then new up | pre, mid, post | Apps that cannot run two versions together |
| Custom | Your own deployer image does the work | Defined by your image | Rare, special rollout logic |

```yaml
strategy:
  type: Recreate
  recreateParams:
    timeoutSeconds: 600
    mid:
      failurePolicy: Abort
      execNewPod:
        containerName: api
        command: ["/opt/app-root/bin/migrate", "--apply"]
```

*A Recreate strategy with a mid hook that runs a migration from the api container's image while no app pods are running.*

The `mid` hook exists only for Recreate, because only Recreate has a moment when no old or new pods are running. That makes it a natural place for a schema migration that must not overlap with either version.

---

## 6. DeploymentConfig Compared with Deployment

|  | DeploymentConfig | Deployment |
|---|---|---|
| API | apps.openshift.io/v1, OpenShift only | apps/v1, any Kubernetes |
| Pods owned by | ReplicationControllers | ReplicaSets |
| Who runs the rollout | A deployer pod in your project | The controller manager |
| Failed rollout | Rolls back to the last good revision | Stops and reports ProgressDeadlineExceeded |
| Image stream trigger | Built into spec.triggers | image.openshift.io/triggers annotation |
| Lifecycle hooks | pre, mid and post | None; use Jobs or init containers |
| Status | Deprecated since 4.14 | Recommended for new work |

Red Hat describes the trade off this way: DeploymentConfigs prefer consistency, because a single deployer pod controls each rollout, while Deployments prefer availability, because the controller keeps working even if a node holding a rollout dies. In practice Deployments are simpler to reason about and work with every Kubernetes tool, from Helm to Argo CD.

---

## 7. Jiya's Silent Rollback, Replayed Properly

Jiya fixed the immediate problem first, then the process that hid it.

1. **Fix the cause:** add the missing `gst-rounding-mode` key to the `billing-config` Secret.
2. **Roll out again:** `oc rollout latest dc/billing-api`, and revision 9 completes in about 90 seconds.
3. **Make failures loud:** add `oc rollout status dc/billing-api` to the Jenkins pipeline so a failed or reverted rollout turns the build red.
4. **Migrate billing-api:** rewrite it as a Deployment with the same probe and Secret, and restore the image trigger.
5. **Plan the rest:** list the other 21 DCs with their triggers and hooks, plan a Kubernetes Job for every hook, and migrate two per sprint.

![Decision diagram for migrating one DeploymentConfig. A black node reads migrating one DC and branches into three parts. Selector and strategy, matchLabels and RollingUpdate, leads to rewrite the spec as an apps/v1 Deployment. Image change trigger, oc set triggers, leads to the image.openshift.io/triggers annotation. Lifecycle hooks, which have no direct equivalent, lead to a Job or init container that runs the hook work. The three outcomes are yellow.](../images/openshift-deploymentconfigs/1796026908257-795245277.png)

*Every DC feature has a home in the Deployment world, but hooks need the most thought.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: billing-api
  namespace: billing
spec:
  replicas: 3
  revisionHistoryLimit: 5
  selector:
    matchLabels:
      app: billing-api
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 25%
      maxUnavailable: 0
  template:
    metadata:
      labels:
        app: billing-api
    spec:
      containers:
        - name: api
          image: image-registry.openshift-image-registry.svc:5000/billing/billing-api:latest
          ports:
            - containerPort: 8080
          env:
            - name: GST_ROUNDING_MODE
              valueFrom:
                secretKeyRef:
                  name: billing-config
                  key: gst-rounding-mode
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
```

*billing-api-deploy.yaml: the same app as a Deployment.*

```bash
oc apply -f billing-api-deploy.yaml
oc set triggers deployment/billing-api --from-image=billing-api:latest -c api
oc rollout status deployment/billing-api
oc delete dc billing-api
```

*Create the Deployment, restore the image trigger, confirm it is healthy, and only then delete the DC.*

> 💡 **What changed**
> 
> The application did not change at all. What changed was visibility. Before, a failed release reverted in silence. After, the pipeline failed loudly, and the new Deployment stopped with old pods serving instead of hiding the failure.

---

## 8. Common Myths

**✅ Pros**

- Reality: DeploymentConfigs are deprecated but still supported and working on current OpenShift 4 releases.
- Reality: a failed DC rollout reverts to the last good revision, which can hide a broken release.
- Reality: Deployments can follow image streams through the image.openshift.io/triggers annotation.
- Reality: hooks have no direct Deployment field, so migrations need a Job or init container plan.

**❌ Cons**

- Myth: DeploymentConfigs stopped working when they were deprecated.
- Myth: a green pipeline means the DC rollout succeeded.
- Myth: only DeploymentConfigs can redeploy when an image stream changes.
- Myth: converting a DC is just changing apiVersion and kind.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Not waiting on oc rollout status dc/NAME | Silent auto rollbacks go unnoticed for days | Make the pipeline wait and fail on errors |
| Forgetting triggers after a rollback | New images stop deploying | Run oc set triggers dc/NAME --auto when ready |
| Copying a DC selector into a Deployment | apps/v1 rejects a plain map selector | Use selector.matchLabels |
| Dropping hooks during migration | Migrations or cache warmups stop running | Move hook work into a Job or init container |
| Deleting the DC before the Deployment is ready | Downtime during the switch | Run both, check readiness, then delete the DC |

---

## 10. Interview Questions on This Topic

Interviewers for OpenShift roles ask this to check whether you have worked on real, older clusters.

| Question | What a strong answer includes |
|---|---|
| DeploymentConfig vs Deployment? | OpenShift API vs Kubernetes, RC vs RS, deployer pod, hooks, deprecated since 4.14 |
| What is a deployer pod? | A pod per revision that runs hooks and scales RCs, then exits |
| What happens when a DC rollout fails? | Revision marked Failed and the last good RC scaled back up |
| What lifecycle hooks exist? | pre and post for Rolling, plus mid for Recreate, with failurePolicy |
| How do you migrate a DC? | matchLabels selector, RollingUpdate, triggers annotation, hooks into Jobs, test then delete |

#### A weak answer and a strong one

> DeploymentConfig is the OpenShift version of Deployment and it is old, so we should use Deployment.

> A DeploymentConfig is the OpenShift specific workload in apps.openshift.io/v1. It uses ReplicationControllers and a deployer pod per revision, supports ConfigChange and ImageChange triggers and pre, mid and post hooks, and rolls back automatically on failure. It has been deprecated since 4.14. When I migrated one, I added oc rollout status to the pipeline first, then used the triggers annotation for the image stream and planned Jobs for services that had hooks.

The strong answer shows the mechanism, the failure behaviour and a real migration decision, which is what separates daily users from readers of release notes.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. About 25 minutes.

- **Create:** save a minimal DC with image `registry.access.redhat.com/ubi9/httpd-24`, a `ConfigChange` trigger and 2 replicas, then `oc apply -f` it and note the deprecation warning.
- **Watch:** run `oc get pods` and spot the `-deploy` pod, then `oc logs dc/NAME`.
- **Roll out:** change an environment variable with `oc set env dc/NAME GREETING=hello` and run `oc rollout history dc/NAME`.
- **Migrate:** write the same app as a Deployment, apply it, check `oc rollout status`, then delete the DC.

---

## 12. Key Takeaways

- A DeploymentConfig is OpenShift's older workload object, deprecated since 4.14 but still supported.
- It rolls out through ReplicationControllers and a deployer pod per revision.
- Triggers live in spec.triggers, and Rolling, Recreate and Custom strategies support lifecycle hooks.
- A failed DC rollout reverts automatically, so pipelines must wait on oc rollout status to catch it.
- Migrate by switching to matchLabels and RollingUpdate, using the triggers annotation and moving hooks into Jobs.
- Next up is **StatefulSets**, which covers workloads like databases that need stable names, ordered startup and their own storage per pod.
