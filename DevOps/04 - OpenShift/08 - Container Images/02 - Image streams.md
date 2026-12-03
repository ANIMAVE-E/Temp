# Image streams

*OpenShift › Container Images*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-image-streams

Pari was a platform engineer at a payments company in Gurugram. The team ran nine microservices on OpenShift, each in three projects: dev, qa and prod. Every Deployment pointed straight at an image in Quay, such as `quay.io/acme/payments-api:1.4.0`. Each Thursday release meant someone ran `oc set image` by hand, nine services across two environments, 18 commands copied from a wiki page.

One Thursday at 4:10 PM a tired engineer pasted the qa command into the prod terminal. Production picked up a build that still pointed at the sandbox refund gateway. For 25 minutes refunds silently went to the sandbox, and about 1,400 customers waited an extra day for their money. The fix took two minutes. Finding out which image prod had been running before took twenty, because nothing inside the cluster recorded it.

Pari's manager asked for one thing: production should change only when someone deliberately promotes an image, and that promotion should roll out by itself. OpenShift has a resource built for exactly that, the **ImageStream**.

![Map of this topic. A black header node reads Image streams and points to six parts. What it is, pointers, not layers. Why it exists, controlled changes. Getting images in, import, tag and lookup. Image triggers, the tag moves and pods roll. Builds and registry, Pari's release fixed. And interview questions, what they really ask.](../images/openshift-image-streams/1796026531000-822570091.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Image Stream Is

> 💡 **In one line**
> 
> An ImageStream is an OpenShift resource that gives a group of related container images one name inside a project, with tags that point to exact image digests, so builds, Deployments and triggers can refer to the name instead of a registry address.

An image stream lives in the `image.openshift.io/v1` API group, short name `is`. It is metadata only. It does not hold layers. The layers stay in a registry, either an external one like Quay or the cluster's internal registry. The stream records which digest each tag points to, when it changed and where the image came from.

Think of it as a contact list for images. Your phone stores the name *Amma* and the number behind it. If the number changes, you update the contact once and every app that calls Amma keeps working. A Deployment that uses `payments-api:prod` works the same way.

> A registry stores images. An image stream decides which of those images your cluster should use.

---

## 2. Why OpenShift Added Image Streams

Plain Kubernetes points every workload straight at a registry reference. That works, but it leaves the problems Pari hit.

| Need | Plain registry reference | With an ImageStream |
|---|---|---|
| Change what production runs | Edit every Deployment with oc set image | Move one tag with oc tag |
| Roll out when a new image arrives | A CI job must patch the Deployment | An image trigger rolls it out automatically |
| Know what ran before | Dig through CI logs | Tag history is stored in the stream |
| Protect against a tag being overwritten upstream | Nodes may pull the new latest by surprise | The stream keeps the digest it imported |
| Short image names in pod specs | Full registry path every time | payments-api:prod with local lookup |

Image streams are an OpenShift feature, so they do not exist on plain Kubernetes. They are still fully supported in OpenShift 4, and BuildConfigs, the web console and `oc new-app` all create and use them.

---

## 3. Anatomy of an ImageStream

Here is the stream Pari created for payments-api in the prod project. `spec.tags` says where each tag should come from. OpenShift fills in `status.tags` with the digests it actually resolved.

```yaml
apiVersion: image.openshift.io/v1
kind: ImageStream
metadata:
  name: payments-api
  namespace: payments
spec:
  lookupPolicy:
    local: true
  tags:
    - name: "1.4.0"
      from:
        kind: DockerImage
        name: quay.io/acme/payments-api:1.4.0
      importPolicy:
        scheduled: false
      referencePolicy:
        type: Local
    - name: prod
      from:
        kind: ImageStreamTag
        name: "1.4.0"
      referencePolicy:
        type: Local
```

- **lookupPolicy.local:** lets pods in this project write `image: payments-api:prod` and have it resolved through the stream.
- **from.kind DockerImage:** imports the tag from an external registry once, and again only when asked or when scheduled.
- **from.kind ImageStreamTag:** makes `prod` follow another tag in the same stream.
- **referencePolicy Local:** pods pull through the internal registry instead of going to Quay directly, which also lets the cluster use one pull secret for the source.

![Structure of an image stream from top to bottom. A black node, the ImageStream payments-api, holds metadata only. It has two tags: tag 1.4.0, imported from Quay, and tag prod, highlighted in yellow, which is what production runs. Both tags point to the same digest, sha256:82a9, one exact image. That digest points to the layers in a registry, Quay or the internal registry, shown in grey.](../images/openshift-image-streams/1796026531731-732340058.png)

*Tags are names. The digest is the image. The layers stay in a registry.*

---

## 4. Creating Streams and Importing Images

You can apply the YAML above, but most people use `oc`. The outputs below are from an OpenShift 4.16 cluster; your digests and times will differ.

```bash
oc create imagestream payments-api -n payments
oc import-image payments-api:1.4.0 --from=quay.io/acme/payments-api:1.4.0 --reference-policy=local --confirm -n payments
oc tag payments-api:1.4.0 payments-api:prod -n payments
oc set image-lookup payments-api -n payments
```

*Create the stream, import one tag from Quay, point prod at it and turn on local lookup.*

```plaintext
imagestream.image.openshift.io/payments-api created
imagestream.image.openshift.io/payments-api imported
Tag payments-api:prod set to payments-api@sha256:82a9e802b79375aba7cb7d19ad3a429f88d31f0534b8701dd8f05ef998519324.
imagestream.image.openshift.io/payments-api image lookup updated
```

`oc import-image` also prints a full description of the stream after the first line; it is trimmed here. `oc tag` copies the current digest, so prod is pinned to exactly what 1.4.0 meant at that moment. If you want a tag to keep checking upstream, add `--scheduled` to `oc tag` or set `importPolicy.scheduled: true`, and OpenShift re-imports it on a timer, every 15 minutes by default.

```bash
oc get is -n payments
oc describe is payments-api -n payments | sed -n '7,20p'
```

```plaintext
NAME           IMAGE REPOSITORY                                                         TAGS          UPDATED
payments-api   image-registry.openshift-image-registry.svc:5000/payments/payments-api   prod,1.4.0    2 minutes ago

Image Lookup:		local=true
Unique Images:		1
Tags:			2

prod
  tagged from payments-api@sha256:82a9e802b79375aba7cb7d19ad3a429f88d31f0534b8701dd8f05ef998519324

  * quay.io/acme/payments-api@sha256:82a9e802b79375aba7cb7d19ad3a429f88d31f0534b8701dd8f05ef998519324
      2 minutes ago

1.4.0
  tagged from quay.io/acme/payments-api:1.4.0
    prefer registry pullthrough when referencing this tag

```

---

## 5. Image Triggers: Let a Tag Move the Deployment

The real power shows up when a Deployment watches a tag. OpenShift reads the `image.openshift.io/triggers` annotation, and whenever the tag's digest changes, it patches the container image and a normal rolling update follows.

```bash
oc set triggers deployment/payments-api --from-image=payments-api:prod -c payments-api -n payments
```

```plaintext
deployment.apps/payments-api triggers updated
```

That command writes this annotation for you. Keeping it in Git is better than running the command by hand.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payments-api
  namespace: payments
  annotations:
    image.openshift.io/triggers: '[{"from":{"kind":"ImageStreamTag","name":"payments-api:prod"},"fieldPath":"spec.template.spec.containers[?(@.name==\"payments-api\")].image"}]'
spec:
  replicas: 4
  selector:
    matchLabels:
      app: payments-api
  template:
    metadata:
      labels:
        app: payments-api
    spec:
      containers:
        - name: payments-api
          image: payments-api:prod
          ports:
            - containerPort: 8080
```

*`fieldPath` picks which container to update. The annotation value is a JSON list, so one Deployment can watch several tags.*

![Release flow in two rows. First row: CI pushes 1.5.0 to quay.io. oc import-image adds tag 1.5.0 in the stream. oc tag to prod, highlighted in yellow, points prod at 1.5.0. Second row: the trigger controller, highlighted in yellow, sees that prod changed. It patches the Deployment with the new image digest. A rolling update, shown in black, starts new pods on 1.5.0.](../images/openshift-image-streams/1796026532562-642088747.png)

*One oc tag command replaces eighteen oc set image commands, and the rollout follows by itself.*

> **Note**
> 
> If you use Argo CD or another GitOps tool, image triggers change the live Deployment, and the tool may report drift. Either tell the GitOps tool to ignore the image field, or promote by changing the tag in Git instead. Pick one owner for the image field.

---

## 6. Builds and the Internal Registry

Image streams are also where OpenShift builds put their results. A BuildConfig's output points at an ImageStreamTag, and the built image is pushed into the internal registry under that project.

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: payments-api
  namespace: payments-dev
spec:
  source:
    git:
      uri: https://github.com/acme/payments-api.git
      ref: main
  strategy:
    dockerStrategy: {}
  output:
    to:
      kind: ImageStreamTag
      name: payments-api:latest
  triggers:
    - type: ConfigChange
```

Every successful build updates `payments-api:latest` in payments-dev, and any Deployment with a trigger on that tag rolls out. The image itself lives at `image-registry.openshift-image-registry.svc:5000/payments-dev/payments-api`. To let the qa and prod projects pull it, grant their service accounts the `system:image-puller` role in payments-dev.

```bash
oc policy add-role-to-group system:image-puller system:serviceaccounts:payments -n payments-dev
```

---

## 7. Pari's Release Flow, Rebuilt

1. **One stream per service per project:** nine streams in qa and nine in prod, each created from YAML in Git.
2. **CI imports, never deploys:** after a green pipeline, CI runs `oc import-image` so the new version appears as a tag in qa.
3. **Triggers on every Deployment:** qa Deployments watch the `qa` tag, prod Deployments watch the `prod` tag.
4. **Promote with one command:** on Thursday, `oc tag payments-qa/payments-api:1.5.0 payments/payments-api:prod` copies the tested digest from qa to prod and the rollout starts.
5. **Roll back from history:** `oc describe is` shows every digest prod has used, so going back is another `oc tag`.
6. **Lock down who can tag prod:** only the release group gets edit rights on image streams in the prod project.

The next Thursday release took four minutes instead of forty, with no copied commands. When a bad build slipped through in December, Pari rolled prod back to the previous digest in under a minute, straight from the stream's history.

> 💡 **What changed**
> 
> The images were the same and so was the registry. What changed was that production stopped pointing at a registry address and started pointing at a tag that only moves on purpose, with every move recorded.

---

## 8. Common Myths

**✅ Pros**

- Reality: an image stream stores only metadata; the layers stay in a registry.
- Reality: imported tags keep the digest they resolved until they are re-imported.
- Reality: image streams work with external registries like Quay, not only the internal one.
- Reality: image triggers work on standard Kubernetes Deployments through an annotation.

**❌ Cons**

- Myth: an image stream is a copy of the image inside the cluster.
- Myth: a stream always follows whatever upstream latest is right now.
- Myth: you must use the internal registry to use image streams.
- Myth: image triggers only work with the old DeploymentConfig.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing image: payments-api:prod without local lookup | Pods try docker.io and fail with ErrImagePull | Run oc set image-lookup or use triggers |
| Scheduled import on a production tag | An upstream push rolls prod without review | Import to version tags, promote with oc tag |
| Forgetting image-puller rights across projects | Pods in prod show ImagePullBackOff | Grant system:image-puller to the target project |
| Triggers plus GitOps both owning the image | Constant drift and fights over the field | Choose one owner for the image field |
| Never pruning old images | Internal registry storage keeps growing | Run oc adm prune images on a schedule |

---

## 10. Interview Questions on This Topic

Image streams are a favourite OpenShift specific question, because they separate people who have only used Kubernetes from people who have run OpenShift.

| Question | What a strong answer includes |
|---|---|
| What is an ImageStream? | OpenShift resource of named tags pointing to digests; metadata only, layers stay in a registry |
| How does an image change trigger work? | Annotation on the Deployment; tag digest changes, controller patches image, rolling update |
| oc import-image versus oc tag? | import-image pulls metadata from a registry; oc tag points one stream tag at another or a digest |
| What does lookupPolicy local do? | Lets pods in the project use the short stream:tag name as the image |
| How do you promote an image to prod? | oc tag to the prod tag; trigger rolls out; history allows rollback |

#### A weak answer and a strong one

> An image stream is where OpenShift stores images, like a registry inside the cluster.

> An ImageStream is metadata: named tags that point to exact digests, with history, while the layers stay in Quay or the internal registry. We import versions with oc import-image, promote with oc tag, and Deployments watch the prod tag through an image trigger, so a promotion rolls out by itself and a rollback is one more oc tag. That replaced 18 manual oc set image commands per release for us.

The weak answer repeats the most common misunderstanding. The strong one corrects it, explains the flow and ends with a measurable result.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. Both images below are free UBI images that listen on 8080.

```bash
oc import-image web:a --from=registry.access.redhat.com/ubi9/httpd-24:latest --confirm
oc import-image web:b --from=registry.access.redhat.com/ubi9/nginx-124:latest --confirm
oc tag web:a web:stable
oc set image-lookup web
oc create deployment web --image=web:stable
oc set triggers deployment/web --from-image=web:stable -c web
oc tag web:b web:stable
oc rollout status deployment/web
```

- **Watch:** after the second `oc tag`, the Deployment rolls out on its own. Check with `oc get pods` and `oc describe is web`.
- **Roll back:** run `oc tag web:a web:stable` and watch it roll back.
- **Clean up:** `oc delete deployment/web is/web`.

---

## 12. Key Takeaways

- An ImageStream gives related images one name in a project, with tags that point to exact digests.
- It stores metadata only; the layers stay in Quay, another registry or the internal registry.
- oc import-image brings tags in, oc tag moves them, and oc set image-lookup enables short names.
- Image triggers roll out a Deployment whenever its watched tag changes, which makes promotion one command.
- Builds push into image streams, and cross project pulls need the system:image-puller role.
- Next up is **Image stream tags**, which goes deeper into tag types, tag history, promotion between environments and one command rollbacks.
