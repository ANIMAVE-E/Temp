# Image change triggers

*OpenShift › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-image-change-triggers

Atharv was the platform engineer at an edtech company in Hyderabad that ran live classes for about 80,000 students. Their OpenShift 4.17 cluster hosted 11 services, and the CI pipeline pushed every image to `quay.io`. Each Deployment had an image change trigger, so the team believed that any new image would reach production on its own.

Then a critical OpenSSL vulnerability was announced. The security team rebuilt the base image, CI rebuilt all 11 services and pushed them to Quay by 11 AM, and everyone relaxed. Three days later an external audit scanned the cluster and found 22 pods still running the vulnerable image. Not one Deployment had rolled out. The triggers were there. They were simply watching image stream tags that never moved, because nothing told OpenShift to look at Quay again.

Atharv spent that evening learning what an image change trigger really reacts to. The answer turned out to be precise, and once it was clear, the fix took less than an hour.

![Map of this topic. A black header node reads Image change triggers and points to six parts. What the trigger is, watch a tag and roll out. Tags and digests, what really moves. Setting it up, with oc set triggers. External registries, using scheduled imports. Promotion with oc tag, Atharv's CVE, fixed. And interview questions, what they really ask.](../images/openshift-image-change-triggers/1796026517528-127708269.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Image Change Trigger Is

> 💡 **In one line**
> 
> An image change trigger watches one image stream tag and, whenever that tag starts pointing to a different image digest, writes the new image into the workload's pod template so OpenShift rolls out new pods.

The trigger never talks to a registry. It does not know that Quay, Docker Hub or Artifactory exist. It only watches an **ImageStreamTag**, which is an OpenShift object inside a project. Everything depends on something moving that tag.

You can attach an image change trigger to a DeploymentConfig through its `spec.triggers` list, or to a Kubernetes Deployment, StatefulSet and a few other workload types through the `image.openshift.io/triggers` annotation. BuildConfigs have their own image triggers too, but those start builds, not rollouts.

> The trigger watches the tag, not the registry. If the tag does not move, nothing rolls out, however many images you push.

---

## 2. Tags and Digests: What Really Moves

An image stream tag such as `web:latest` is a pointer to one exact image, identified by a **digest** like `sha256:94030b...`. A digest is a hash of the image content, so the same content always has the same digest. The trigger fires only when the digest behind the tag changes.

| Event | Does the tag move? | Does the trigger fire? |
|---|---|---|
| A build with output to `ImageStreamTag web:latest` finishes | Yes, to the new image | Yes |
| `podman push` to the internal registry as `web:latest` | Yes, if the content changed | Yes, if the digest changed |
| Push to `quay.io`, no import configured | No | No |
| Scheduled import notices a new digest on Quay | Yes | Yes |
| `oc tag learnly-dev/web:latest learnly-prod/web:release` | Yes, the target tag moves | Yes, for workloads watching the target |
| Same image pushed again with no changes | Same digest | No |

The fourth row is the one that bit Atharv. A tag that was imported once from an external registry stays frozen at that digest unless someone imports again or the tag is set to import on a schedule.

---

## 3. How the Trigger Fires

![Flow of an image change trigger. Three white source nodes at the top: build or push into the internal registry, scheduled import that polls quay.io, and oc tag, a promotion by a person. All three point to a yellow node, tag web:latest updated. That leads to a yellow decision, new digest? If yes, a black node: the trigger patches the image and the Deployment rolls out. If no, a grey node: nothing happens and pods keep running.](../images/openshift-image-change-triggers/1796026519064-339750997.png)

*Three things can move a tag. The trigger only cares whether the digest changed.*

For a Deployment, a controller in the OpenShift controller manager watches image streams. When a watched tag gets a new digest, it patches the container image field named in the annotation's `fieldPath` to a digest based reference. Because the pod template changed, the Deployment controller then creates a new ReplicaSet and rolls out using your normal strategy, rolling or recreate.

Using a digest rather than a tag name is deliberate. Every pod in the rollout runs exactly the same image, and a node that restarts a pod tomorrow pulls the same bytes, not whatever `latest` means by then.

---

## 4. Setting It Up on a Deployment

Atharv's project had an image stream and a Deployment called `web`. The outputs below are from an OpenShift 4.17 cluster; your names, digests and ages will differ.

```bash
oc set triggers deployment/web --from-image=web:latest -c web -n learnly-dev
oc get deployment/web -n learnly-dev -o jsonpath='{.metadata.annotations.image\.openshift\.io/triggers}{"\n"}'
```

*Add the trigger, then print the annotation it wrote. Dots in the annotation key are escaped for jsonpath.*

```plaintext
deployment.apps/web triggers updated
[{"from":{"kind":"ImageStreamTag","name":"web:latest"},"fieldPath":"spec.template.spec.containers[?(@.name==\"web\")].image"}]
```

Once the tag resolves, the container image in the template is no longer a tag name. Check it like this.

```bash
oc get deployment/web -n learnly-dev -o jsonpath='{.spec.template.spec.containers[0].image}{"\n"}'
```

```plaintext
image-registry.openshift-image-registry.svc:5000/learnly-dev/web@sha256:94030bf08039f96abdc5eacb122db4f46c0107ecacd5163786b6ecdb3ba77d3b
```

- **--from-image:** the image stream tag to watch, as `name:tag`, or `project/name:tag` for another project.
- **-c:** the container to update. Leave out a sidecar such as a log shipper so it keeps its own image.
- **--manual:** keeps the trigger but sets `"paused":true`, so tag changes are ignored until you run `--auto` again.

> **Note**
> 
> If the image stream lives in another project, the service account that runs the pods needs pull access there: `oc policy add-role-to-user system:image-puller system:serviceaccount:learnly-prod:default -n learnly-dev`. Without it the rollout starts but pods fail with ImagePullBackOff.

---

## 5. External Registries: Scheduled Imports

When images live in Quay, Docker Hub or a company registry, an image stream tag is filled by **importing** image metadata. A one time import freezes the digest. A scheduled import makes OpenShift check the registry again periodically, by default about every 15 minutes, and move the tag when the digest changes.

```bash
oc import-image web:latest --from=quay.io/learnly/web:latest --confirm --scheduled --reference-policy=local -n learnly-dev
oc describe imagestream web -n learnly-dev
```

*`--scheduled` keeps checking the source; `--reference-policy=local` makes pods pull through the internal registry.*

```plaintext
imagestream.image.openshift.io/web imported
...
Name:            web
Namespace:       learnly-dev
Image Repository:  image-registry.openshift-image-registry.svc:5000/learnly-dev/web

latest
  updates automatically from registry quay.io/learnly/web:latest
  prefer registry pullthrough when referencing this tag

  * quay.io/learnly/web@sha256:94030bf08039f96abdc5eacb122db4f46c0107ecacd5163786b6ecdb3ba77d3b
      4 minutes ago
```

*Trimmed output. The line updates automatically from registry is the one Atharv's tags were missing.*

If you need a release to go out right now instead of waiting for the next check, run `oc import-image web:latest -n learnly-dev` again. It imports immediately and the trigger fires if the digest changed.

| Way to fill a tag | Moves on its own later? | Good for |
|---|---|---|
| One time `oc import-image --confirm` | No | Pinned third party images such as a database |
| `oc import-image --scheduled` | Yes, about every 15 minutes | Dev projects that should follow a registry tag |
| Build output to an image stream tag | Yes, on every build | Source to image and Docker builds in the cluster |
| `oc tag` from another tag | Only when you run it again | Controlled promotion to staging and prod |

---

## 6. Promotion With oc tag

Automatic rollouts are great in dev. In production most teams want a person or a pipeline step to say "this exact image is approved". `oc tag` does that by copying the current digest of one tag to another.

![Promotion flow in two rows. Top row: CI pushes version 2.4.1 to quay.io. The tag learnly-dev/web:latest picks it up through a scheduled import. QA passes after the dev pods are tested, highlighted in yellow. Bottom row: oc tag to prod copies the exact digest, in yellow, and then the prod trigger fires and learnly-prod rolls out, shown in black as the outcome.](../images/openshift-image-change-triggers/1796026520776-150377668.png)

*Dev follows the registry automatically. Prod moves only when someone promotes.*

```bash
oc tag learnly-dev/web:latest learnly-prod/web:release --reference-policy=local
oc rollout status deployment/web -n learnly-prod
```

*Copies whatever digest dev latest points to right now into prod release, then waits for the prod rollout the trigger starts.*

```plaintext
Tag web:release set to learnly-dev/web@sha256:94030bf08039f96abdc5eacb122db4f46c0107ecacd5163786b6ecdb3ba77d3b.
Waiting for deployment "web" rollout to finish: 1 out of 3 new replicas have been updated...
Waiting for deployment "web" rollout to finish: 2 out of 3 new replicas have been updated...
Waiting for deployment "web" rollout to finish: 1 old replicas are pending termination...
deployment "web" successfully rolled out
```

By default `oc tag` copies a snapshot. If dev latest moves again an hour later, prod release stays where it is. Adding `--alias=true` would make the prod tag follow the dev tag, which defeats the point of a gate, so avoid it for production.

> 💡 **Why a gate matters**
> 
> An image change trigger is only as safe as whatever moves the tag. In dev, let a schedule move it. In prod, let only a reviewed promotion move it, and keep the old digest in the tag history for a one command rollback.

---

## 7. Atharv's CVE Fix, Replayed Properly

Here is how Atharv got all 11 services patched that evening, and set things up so the next base image fix would flow on its own.

1. **Find frozen tags:** `oc describe is -n learnly-dev` showed no tag with *updates automatically from registry*.
2. **Turn on scheduled imports** in dev for each service with `oc import-image NAME:latest --from=quay.io/learnly/NAME:latest --confirm --scheduled`.
3. **Watch dev roll out:** `oc rollout status deployment/web -n learnly-dev` finished within a couple of minutes for each service.
4. **Promote after smoke tests:** `oc tag learnly-dev/NAME:latest learnly-prod/NAME:release` for each service.
5. **Verify every pod:** list running images and confirm each one shows the patched digest.
6. **Add an alert** in the CI pipeline that fails if a pushed digest is not seen in dev within 30 minutes.

```bash
#!/usr/bin/env bash
set -euo pipefail

for app in web api live-class; do
  oc tag "learnly-dev/${app}:latest" "learnly-prod/${app}:release" --reference-policy=local
done
oc get pods -n learnly-prod -o jsonpath='{range .items[*]}{.metadata.name}{"  "}{.spec.containers[0].image}{"\n"}{end}'
```

*Promote three services and print the image each prod pod is running.*

```plaintext
Tag web:release set to learnly-dev/web@sha256:94030bf08039f96abdc5eacb122db4f46c0107ecacd5163786b6ecdb3ba77d3b.
Tag api:release set to learnly-dev/api@sha256:3124b412bf5487e112b131c7690637e6b7aca44fcb74b2153f0c113cb320b8d9.
Tag live-class:release set to learnly-dev/live-class@sha256:e09876489922c14c000c8ad855473ef56a01cf28d99e8824a7a82bad9cf8fe21.
web-7d9c5b6f4-2xkqp  image-registry.openshift-image-registry.svc:5000/learnly-prod/web@sha256:94030bf08039f96abdc5eacb122db4f46c0107ecacd5163786b6ecdb3ba77d3b
api-6b8f9d7c5-m4wzt  image-registry.openshift-image-registry.svc:5000/learnly-prod/api@sha256:3124b412bf5487e112b131c7690637e6b7aca44fcb74b2153f0c113cb320b8d9
```

By 9 PM the audit scanner showed zero vulnerable pods. A month later a second base image fix reached dev in 12 minutes without anyone touching the cluster, and prod followed after a single promotion step.

---

## 8. Common Myths

**✅ Pros**

- Reality: the trigger watches an image stream tag; a push to an external registry changes nothing until the tag is imported again.
- Reality: the same digest never starts a rollout, however many times it is pushed.
- Reality: Deployments and StatefulSets support image triggers through an annotation.
- Reality: oc tag copies a snapshot by default, so prod does not drift after promotion.

**❌ Cons**

- Myth: an image change trigger notices any push to Quay or Docker Hub instantly.
- Myth: pushing the same image again forces a fresh rollout.
- Myth: image change triggers only work on DeploymentConfigs.
- Myth: oc tag links two tags forever, so prod always follows dev.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One time import of an external tag | Tag stays frozen and new pushes never deploy | Use `--scheduled` or import again in the pipeline |
| Scheduled imports in production | Any push to the registry goes live untested | Promote to prod with `oc tag` after tests |
| Using `--alias=true` for promotion | Prod quietly follows every dev change | Use the default snapshot copy |
| Cross project trigger without pull rights | Pods fail with ImagePullBackOff | Grant `system:image-puller` to the service account |
| Trigger on every container | Sidecars get the app image and crash | Name only the app container with `-c` |

---

## 10. Interview Questions on This Topic

These come up for OpenShift administrator and platform roles, often as a scenario about images not updating.

| Question | What a strong answer includes |
|---|---|
| What does an image change trigger watch? | An image stream tag, and only reacts to a new digest |
| We pushed to Quay but nothing deployed. Why? | The tag was imported once; use scheduled imports or import in the pipeline |
| How do you promote an image to prod? | oc tag copies the exact digest from the dev tag to the prod tag |
| Why does the Deployment show an image with sha256? | The trigger writes a digest based reference so every pod runs the same bytes |
| How do you stop a trigger during an incident? | oc set triggers --manual, which sets paused to true |

#### A weak answer and a strong one

> An image change trigger redeploys the app when a new image is pushed to the registry.

> An image change trigger watches one image stream tag. When that tag starts pointing at a new digest, a controller patches the workload's container image to that digest and a normal rollout follows. The tag moves through a build, a push to the internal registry, a scheduled import from an external registry, or oc tag. In a CVE patch I found our dev tags had only been imported once, so I enabled scheduled imports in dev and promoted to prod with oc tag.

The weak answer is exactly the misunderstanding that left Atharv's pods vulnerable for three days. The strong one names the tag, the digest and the ways a tag can move.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox or OpenShift Local. It takes about 20 minutes.

- **Import with a schedule:** `oc import-image hello:latest --from=quay.io/openshift/origin-hello-openshift:latest --confirm --scheduled`, then read `oc describe is hello`.
- **Create and wire a Deployment:** `oc create deployment hello --image=quay.io/openshift/origin-hello-openshift:latest`, then `oc set triggers deployment/hello --from-image=hello:latest -c origin-hello-openshift`.
- **Check the digest:** print the container image with jsonpath and confirm it now ends in `@sha256:`.
- **Promote:** `oc tag hello:latest hello:release`, then `oc get istag` and compare the two digests.
- **Pause and resume:** run `oc set triggers deployment/hello --manual`, read the annotation, then switch back with `--auto`.

---

## 12. Key Takeaways

- An image change trigger watches an image stream tag and fires only when its digest changes.
- Builds, pushes to the internal registry, scheduled imports and `oc tag` are the ways a tag moves.
- A one time import from an external registry freezes the tag; use `--scheduled` where you want it to follow.
- The trigger writes a digest based image into the pod template, so every pod runs identical bytes.
- Let schedules move dev tags and let reviewed `oc tag` promotions move prod tags.
- Next up is **Config change triggers**, which explains exactly which edits start a rollout, which do not, and how to batch several changes into one.
