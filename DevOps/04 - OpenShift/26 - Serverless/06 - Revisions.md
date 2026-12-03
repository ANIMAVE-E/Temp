# Revisions

*OpenShift › Serverless*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-revisions

Yuvan is a backend engineer at a food delivery startup in Hyderabad. The team runs its surge pricing service on OpenShift Serverless, because outside lunch and dinner it gets almost no traffic and happily sits at zero pods. One Friday at 7:55 PM, just before the dinner rush, Yuvan shipped a new build that changed how rain affects delivery fees. A misplaced decimal turned a ₹35 fee into ₹350.

Orders started dropping within minutes. Yuvan wanted to roll back, but the old build had been pushed with the tag `latest`, and that tag now pointed to the broken image. Someone had to find the old commit, rebuild the image and redeploy. It took 22 minutes, and in that time about 1,900 customers abandoned their carts. The painful part came the next Monday: a colleague showed Yuvan that Knative had kept the old version all along, ready to take traffic again with one command. This lesson is about that feature, Revisions.

![Map of this topic. A black header node named Revisions points to six parts. What a Revision is, a frozen snapshot. Inside one Revision, its Deployment, autoscaler and pods. Rolling back, one command in seconds. Canary with Revisions, tag, then 10 percent, then 100 percent. Yuvan's Friday rush, a 350 rupee delivery fee. And interview questions, what they really ask.](../images/openshift-revisions/1796031744123-404304903.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Revision Is

> 💡 **In one line**
> 
> A Revision is an immutable, point in time snapshot of a Knative Service's code and configuration, created automatically every time you change the service's template, and kept so traffic can be sent to it again later.

A Knative Service has a `spec.template` section that describes the container image, environment variables, resource limits, concurrency and autoscaling settings. Every change to that template creates a new **Revision**, named after the service with a counter: `surge-price-00001`, `surge-price-00002` and so on. The resource is `revisions.serving.knative.dev`, short name `rev`.

Two details make Revisions powerful. First, they cannot be edited. To change anything you create a new Revision. Second, Knative resolves the image tag to its **digest** when it creates a Revision, so the Revision remembers the exact image bytes even if someone later moves the tag. That is what would have saved Yuvan's Friday.

| Change you make | New Revision? | Why |
|---|---|---|
| New image or image tag | Yes | It is part of spec.template |
| Environment variable added or changed | Yes | Part of the container spec |
| CPU or memory limits | Yes | Part of the container spec |
| Autoscaling annotation in the template | Yes | Template metadata counts too |
| Traffic split or tags | No | That lives in spec.traffic, handled by the Route |
| Labels on the Service itself | No | Service metadata is outside the template |

---

## 2. Inside One Revision

A Revision is not just a record. Each one owns real Kubernetes objects, and each one scales on its own.

![Object tree from top to bottom. The Knative Service surge-price, in black, owns a Configuration that holds the latest template. The Configuration creates Revision surge-price-00004, in yellow, which stores the image digest plus settings. The Revision owns a Deployment, one per Revision, and a PodAutoscaler that scales this Revision only. The Deployment runs pods, in yellow, each with your app container and a queue-proxy sidecar.](../images/openshift-revisions/1796031746829-742255893.png)

*Every Revision has its own Deployment and autoscaler, so an old Revision at 0% costs nothing but a few objects.*

- **Deployment:** named `REVISION-deployment`. Its replica count is driven by the autoscaler, so do not scale it by hand.
- **PodAutoscaler:** decides how many pods this Revision needs. A Revision with no traffic scales to zero.
- **Pods:** run your container as `user-container` beside the `queue-proxy` sidecar that reports request counts.
- **Services:** each Revision gets Kubernetes Services so the gateway and activator can reach its pods.

---

## 3. Looking at Revisions

The outputs below are from an OpenShift 4.18 cluster with OpenShift Serverless; your ages and digests will differ.

```bash
kn revision list -s surge-price -n delivery
```

```plaintext
NAME                SERVICE       TRAFFIC   TAGS   GENERATION   AGE   CONDITIONS   READY   REASON
surge-price-00004   surge-price   100%             4            14m   4 OK / 4     True
surge-price-00003   surge-price                    3            3d    3 OK / 4     True
surge-price-00002   surge-price                    2            9d    3 OK / 4     True
```

`3 OK / 4` on older Revisions is normal. The *Active* condition is false because they have scaled to zero, but they are still ready to serve.

```bash
kn revision describe surge-price-00003 -n delivery
```

```plaintext
Name:       surge-price-00003
Namespace:  delivery
Age:        3d
Image:      quay.io/fooddash/surge-price:latest (pinned to 7c41e9)
Replicas:   0/0
Env:        RAIN_MULTIPLIER=1.2
Service:    surge-price

Conditions:
  OK TYPE                  AGE REASON
  ++ Ready                  3d
  ++ ContainerHealthy       3d
  ++ ResourcesAvailable     3d
   I Active                 2d NoTraffic
```

Look at `pinned to 7c41e9`. Even though the tag `latest` moved, this Revision still runs the old digest. With plain `oc` you can see the same data:

```bash
oc get rev -n delivery
oc get rev surge-price-00003 -n delivery -o jsonpath='{.status.containerStatuses[0].imageDigest}'
```

---

## 4. Rolling Back in Seconds

A rollback is just a traffic change. No build, no new image, no new Revision.

```bash
kn service update surge-price -n delivery --traffic surge-price-00003=100
```

```plaintext
Updating Service 'surge-price' in namespace 'delivery':

  0.038s The Route is still working to reflect the latest desired specification.
  0.215s Ingress has not yet been reconciled.
  0.402s Ready to serve.

Service 'surge-price' with latest revision 'surge-price-00004' (unchanged) is available at URL:
http://surge-price-delivery.apps.ocp.example.com
```

If `surge-price-00003` had scaled to zero, the first requests wait in the activator while a pod starts, usually a few seconds for a small Go or Node.js service. Keep that in mind for heavy Java images.

The same change is available in the OpenShift web console. In the Developer view, open **Topology**, select the Knative Service and choose **Set traffic distribution** from the actions menu. You pick a Revision, type a percentage and save. That is handy when the person on call is more comfortable with a browser than with a terminal, but put the final state back into Git afterwards so the next deploy from the pipeline does not undo the rollback.

> **Note**
> 
> After this command, traffic is pinned to a named Revision. When you later deploy a fix as surge-price-00005, it gets 0% until you run kn service update surge-price --traffic @latest=100. Many teams forget this and wonder why the fix is not live.

---

## 5. Canary Releases with Revisions

Revisions make careful releases easy. You can choose the Revision name, keep the new one at 0% with a tag, test it, and then move traffic in steps.

```yaml
apiVersion: serving.knative.dev/v1
kind: Service
metadata:
  name: surge-price
  namespace: delivery
spec:
  template:
    metadata:
      name: surge-price-v2-6-0
    spec:
      containerConcurrency: 50
      timeoutSeconds: 30
      containers:
        - image: quay.io/fooddash/surge-price:2.6.0
          env:
            - name: RAIN_MULTIPLIER
              value: "1.2"
          ports:
            - containerPort: 8080
  traffic:
    - revisionName: surge-price-00004
      percent: 100
    - revisionName: surge-price-v2-6-0
      percent: 0
      tag: candidate
```

*A custom Revision name must start with the service name. Using a version tag instead of latest makes the history readable.*

- **template.metadata.name:** fixes the Revision name. Applying the same name with a different template is rejected, which stops two builds from sharing one name.
- **containerConcurrency:** the hard limit of requests one pod handles at the same time. 0 means no limit.
- **timeoutSeconds:** how long a request may run before Knative cuts it off. The default is 300 seconds.
- **traffic:** keeps 100% on the stable Revision while the candidate warms up with its own URL.

![Canary flow from top to bottom: new Revision surge-price-v2-6-0 with 0 percent traffic and the tag candidate, then test the tagged URL candidate-surge-price, then move 10 percent and watch errors for 15 minutes, in yellow. From there two outcomes side by side: errors go up, in grey, so put 00004 back at 100 percent; or all healthy, in black, so @latest gets 100 percent.](../images/openshift-revisions/1796031748210-368001285.png)

*A canary is three traffic changes and a decision. The old Revision stays ready the whole time.*

```bash
kn service update surge-price -n delivery --traffic surge-price-00004=90 --traffic surge-price-v2-6-0=10
kn service update surge-price -n delivery --traffic @latest=100 --untag candidate
```

*Step to 10%, watch dashboards, then hand everything to @latest so future deploys roll out normally.*

For automatic gradual rollouts, the annotation `serving.knative.dev/rollout-duration: "300s"` on the Service makes Knative shift traffic to a new latest Revision over 5 minutes instead of all at once.

---

## 6. Cleaning Up Old Revisions

Revisions pile up quickly in a busy CI pipeline. Knative garbage collects them, and Revisions that a traffic target still references are never removed. On OpenShift Serverless you tune this in the `KnativeServing` resource, not by editing config maps directly, because the operator manages them.

```yaml
apiVersion: operator.knative.dev/v1beta1
kind: KnativeServing
metadata:
  name: knative-serving
  namespace: knative-serving
spec:
  config:
    gc:
      retain-since-create-time: "48h"
      retain-since-last-active-time: "15h"
      min-non-active-revisions: "20"
      max-non-active-revisions: "1000"
```

*These are the upstream defaults. Lower max-non-active-revisions if hundreds of old Revisions clutter your namespaces.*

Keep enough history to roll back past a bad weekend. Twenty non active Revisions is a good floor for most services.

---

## 7. Yuvan's Friday, Replayed Properly

Here is the same Friday once the team uses Revisions on purpose. The broken fee is live to almost nobody, and the fix takes seconds.

1. **Build with a version:** CI pushes `surge-price:2.6.0`, never `latest`.
2. **Deploy dark:** the new Revision `surge-price-v2-6-0` starts at 0% with the tag `candidate`.
3. **Smoke test:** a script calls the candidate URL with a rainy Hyderabad order and checks the fee is under ₹60.
4. **Canary:** 10% of real traffic for 15 minutes while the team watches checkout errors and average fee.
5. **Roll back if needed:** `kn service update surge-price --traffic surge-price-00004=100`, live in under a second.
6. **Promote:** if healthy, `--traffic @latest=100` and remove the tag.

> 💡 **What changed**
> 
> Nothing about the code or the cluster. Yuvan stopped treating a deploy as replacing the old version and started treating it as adding a new Revision beside it. The old one stays ready, so a rollback is a traffic change, not an emergency build.

---

## 8. Common Myths

**✅ Pros**

- Reality: old Revisions at 0% scale to zero and cost almost nothing.
- Reality: a Revision pins the image digest, so a moved tag does not change it.
- Reality: traffic changes never create a Revision; only template changes do.
- Reality: you cannot edit a Revision; every change is a new one.

**❌ Cons**

- Myth: keeping old Revisions wastes CPU and memory.
- Myth: rolling back to a Revision pulls whatever the tag points to now.
- Myth: every kn service update creates a new Revision.
- Myth: you can patch a running Revision to fix a typo.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving traffic pinned after a rollback | New deploys get 0% and the fix never goes live | Set --traffic @latest=100 once the fix is ready |
| Scaling the Revision Deployment with oc scale | The autoscaler overrides it within seconds | Use autoscaling annotations like min-scale |
| Using the latest tag for every build | History is unreadable and humans confuse versions | Push versioned tags and name Revisions after them |
| Custom Revision name without the service prefix | The update is rejected | Start the name with the service name |
| Setting garbage collection too aggressively | The Revision you need for rollback is gone | Keep at least 20 non active Revisions |

---

## 10. Interview Questions on This Topic

Expect these in any interview that mentions Knative or OpenShift Serverless.

| Question | What a strong answer includes |
|---|---|
| What is a Knative Revision? | Immutable snapshot of template, created on every template change, named service-0000N |
| What does not create a Revision? | Traffic and tag changes, Service level labels |
| How do you roll back? | Send 100% traffic to the previous Revision; no rebuild |
| Why is rollback safe if the tag moved? | Revisions resolve and pin the image digest |
| How do you do a canary? | New Revision at 0% with a tag, test, move 10%, then @latest 100% |

#### A weak answer and a strong one

> A Revision is a version of the service. You can go back to old versions if something breaks.

> A Revision is an immutable snapshot of a Knative Service's template, created whenever the image, env or settings change, and it pins the image digest. Each one has its own Deployment and autoscaler and scales to zero when idle. Rolling back is a traffic change like --traffic name-00003=100, which takes under a second. We release by deploying at 0% with a tag, testing the tagged URL, then moving 10% before going to @latest.

The strong answer explains immutability, digest pinning and a real release flow, all in under a minute.

---

## 11. Try This Today

Practise a full release and rollback for free in about 30 minutes.

- **Get a cluster:** use the Developer Sandbox for Red Hat OpenShift if Serverless is available in your account, or run `kn quickstart kind` to get Knative Serving locally.
- **Make three Revisions:** `kn service create hello --image ghcr.io/knative/helloworld-go:latest --env TARGET=one`, then update with `TARGET=two` and `TARGET=three`.
- **Inspect:** run `kn revision list` and `kn revision describe` and find the pinned digest.
- **Roll back and forward:** send 100% to the first Revision, curl the URL, then return to `@latest`.

---

## 12. Key Takeaways

- A Revision is an immutable snapshot created on every change to a Knative Service's template.
- Revisions pin the image digest, so old ones run exactly the bits they ran before.
- Each Revision has its own Deployment and autoscaler and scales to zero when it gets no traffic.
- Rollback is a traffic change; remember to return to @latest afterwards.
- Tags and percentages turn Revisions into safe canary releases.
- Next up is **Routes**, which explains how Knative gives each service its URL and sends requests to the right Revision.
