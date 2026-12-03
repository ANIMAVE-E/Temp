# ImagePullPolicy

*OpenShift › Container Images*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-imagepullpolicy

Aadhya worked on the platform team at a healthtech company in Hyderabad that billed about 300 partner clinics. One Tuesday a bug in the billing service charged 18% GST on consultations that should have been exempt. The developers fixed it in twenty minutes, and the pipeline rebuilt the image and pushed it to Quay with the same tag, `v2.3.1`, because the release notes already said v2.3.1.

Aadhya ran `oc rollout restart deployment/billing`, watched eight new pods come up, and closed the ticket. Two hours later the clinics were still complaining. Five of the eight pods had landed on nodes that already had an image called `v2.3.1` cached, the old one. Their pull policy was `IfNotPresent`, so those nodes never asked the registry whether the tag had changed. About 1,900 invoices went out wrong before anyone noticed that the pods were running two different builds under one tag. The fix was not a new command. It was understanding one small field.

![Map of this topic. A black header node reads ImagePullPolicy and points to six parts. The three values, Always, IfNotPresent and Never. The default rules for latest, tags and digests. What Always really does, a digest check and not a redownload. Spotting mixed versions with imageID and crictl. Digests and triggers, Aadhya's invoice bug. And interview questions, what they really ask.](../images/openshift-imagepullpolicy/1796026317760-643225093.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What ImagePullPolicy Is

> 💡 **In one line**
> 
> ImagePullPolicy is a field on every container in a pod that tells the kubelet when to contact the registry for the image: on every container start (`Always`), only when the image is missing from the node (`IfNotPresent`), or never (`Never`).

OpenShift uses the standard Kubernetes field without changes. It lives at `spec.containers[].imagePullPolicy` in a pod, which means inside the pod template of a Deployment, StatefulSet, DaemonSet or Job. Each container in a pod can have its own value, including init containers.

The policy does not decide *which* image runs. The image name does that. The policy decides whether the node trusts what it already has, and that is exactly where a reused tag turns into two different versions running side by side.

---

## 2. The Three Values

| Policy | What the kubelet does | If the registry is down | Good for |
|---|---|---|---|
| Always | Resolves the tag to a digest at the registry on every container start | New containers fail to start, even if a copy is cached | Mutable tags, sensitive private images |
| IfNotPresent | Uses the cached image if one with that name exists, pulls only if missing | Cached nodes keep working | Immutable version tags and digests |
| Never | Never pulls; uses a local image or fails | Not affected | Preloaded images, air gapped labs |

Here is what a pod template with an explicit policy looks like. Writing the field yourself removes any guessing.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: billing
  namespace: billing
spec:
  replicas: 8
  selector:
    matchLabels:
      app: billing
  template:
    metadata:
      labels:
        app: billing
    spec:
      containers:
        - name: api
          image: quay.io/medibill/billing:v2.3.1
          imagePullPolicy: IfNotPresent
          ports:
            - containerPort: 8080
```

*This was Aadhya's Deployment. IfNotPresent plus a reused tag is the dangerous mix.*

---

## 3. The Default Rules

If you leave the field out, the API server fills it in when the object is created, based on the image reference:

- **Tag is :latest or there is no tag:** the default is `Always`.
- **Any other tag, like :v2.3.1:** the default is `IfNotPresent`.
- **A digest, like @sha256:9f2c...:** the default is `IfNotPresent`, which is safe because a digest can never point to different content.

You can see the filled in value straight after creating a Deployment. On an OpenShift 4.x cluster the output looks like this:

```bash
oc create deployment web --image=quay.io/medibill/web:latest -n billing
oc create deployment api --image=quay.io/medibill/billing:v2.3.1 -n billing
oc get deployment web api -n billing \
  -o custom-columns='NAME:.metadata.name,POLICY:.spec.template.spec.containers[0].imagePullPolicy'
```

```plaintext
deployment.apps/web created
deployment.apps/api created
NAME   POLICY
web    Always
api    IfNotPresent
```

> **Note**
> 
> The default is set once, at creation. If you later change the image from :latest to :v2.3.1, the policy stays Always, and if you change :v2.3.1 to :latest, it stays IfNotPresent. Set the field explicitly so nobody depends on history.

---

## 4. What Always Really Does

Many engineers avoid `Always` because they think it downloads the whole image on every pod start. It does not. The kubelet asks the registry which digest the tag points to right now, which is one small manifest request, and downloads layers only if that digest is not already on the node.

![Decision flow when the policy is Always. A black node says the kubelet starts a container with policy Always. It asks the registry what digest v2.3.1 points to now, highlighted in yellow. A white node asks whether the same digest is cached, comparing with the node copy. If yes, it uses the local copy and downloads no layers. If no, it pulls the new layers, highlighted in yellow, and then starts.](../images/openshift-imagepullpolicy/1796026318549-971011828.png)

*Always is a digest check first. Layers move only when the content changed.*

The pod events show the difference clearly. With `IfNotPresent` on a node that had the old image, Aadhya's pod said:

```plaintext
Normal  Pulled  12s  kubelet  Container image "quay.io/medibill/billing:v2.3.1" already present on machine
```

With `Always` on a node where the digest had changed, the same rollout said:

```plaintext
Normal  Pulling  14s  kubelet  Pulling image "quay.io/medibill/billing:v2.3.1"
Normal  Pulled   11s  kubelet  Successfully pulled image "quay.io/medibill/billing:v2.3.1" in 2.84s (2.84s including waiting). Image size: 187604213 bytes.
```

The real costs of `Always` are different. Every container start depends on the registry being reachable, and every start uses a request against registry rate limits. If Quay has an outage, a pod that crashes and restarts on a node that has the image can still fail to come back.

`Never` fails loudly when the image is missing. The pod sits in `ErrImageNeverPull` with an event like this:

```plaintext
Warning  ErrImageNeverPull  5s  kubelet  Container image "quay.io/medibill/billing:v2.3.1" is not present with pull policy of Never
```

---

## 5. Spotting Mixed Versions

The pod spec shows the tag you asked for. The pod *status* shows the digest that actually runs. Comparing `imageID` across pods is how Aadhya finally saw the problem.

```bash
oc get pods -n billing -l app=billing \
  -o custom-columns='POD:.metadata.name,NODE:.spec.nodeName,IMAGE_ID:.status.containerStatuses[0].imageID'
```

```plaintext
POD                       NODE        IMAGE_ID
billing-6f9c7d8b5-2kq7x   worker-01   quay.io/medibill/billing@sha256:4b1e93c07a5f2d81e6b04c9a37d2f58e10c6a94b7d3e25f8a1c09b46e7d2a3f1
billing-6f9c7d8b5-8mzlp   worker-02   quay.io/medibill/billing@sha256:4b1e93c07a5f2d81e6b04c9a37d2f58e10c6a94b7d3e25f8a1c09b46e7d2a3f1
billing-6f9c7d8b5-c4wrt   worker-05   quay.io/medibill/billing@sha256:e07d2a58c1b94f36a2d7e05c8b13f9a46d2e71c0b5a83f94e6c1d07b2a58f3e9
billing-6f9c7d8b5-v9hns   worker-06   quay.io/medibill/billing@sha256:e07d2a58c1b94f36a2d7e05c8b13f9a46d2e71c0b5a83f94e6c1d07b2a58f3e9
```

Two digests under one tag. To find which one is current, ask the registry directly with `skopeo`, and check what a node has cached with `crictl` through a debug pod.

```bash
skopeo inspect docker://quay.io/medibill/billing:v2.3.1 --format '{{.Digest}}'
oc debug node/worker-01 -- chroot /host crictl images --digests quay.io/medibill/billing
```

```plaintext
sha256:e07d2a58c1b94f36a2d7e05c8b13f9a46d2e71c0b5a83f94e6c1d07b2a58f3e9
IMAGE                       TAG      DIGEST          IMAGE ID        SIZE
quay.io/medibill/billing    v2.3.1   4b1e93c07a5f2   a91f0c6e2d7b4   188MB
```

The registry says `e07d...`, worker-01 holds `4b1e...`. Worker-01 is running the buggy build.

---

## 6. Digests, Image Streams and Triggers

Switching every Deployment to `Always` would have hidden the problem, not removed it. The real cause was a reused tag. The lasting fix has two parts: never overwrite a version tag, and deploy by digest so every node runs exactly the same bytes.

OpenShift makes the digest part easy with image streams. An **image trigger** on a Deployment watches an image stream tag. When a build updates the tag, OpenShift writes the new `@sha256` digest into the pod template, which starts a rollout.

```bash
oc set triggers deployment/billing --from-image=billing:prod -c api -n billing
oc get deployment billing -n billing -o jsonpath='{.spec.template.spec.containers[0].image}{"\n"}'
```

*The trigger is stored as the `image.openshift.io/triggers` annotation on the Deployment.*

```plaintext
deployment.apps/billing triggers updated
image-registry.openshift-image-registry.svc:5000/billing/billing@sha256:e07d2a58c1b94f36a2d7e05c8b13f9a46d2e71c0b5a83f94e6c1d07b2a58f3e9
```

![Image trigger flow in two rows. Top row from left to right: a build finishes and pushes billing:prod. The image stream tag now points to a new digest, highlighted in yellow. The image trigger on the Deployment fires, highlighted in yellow. Bottom row: the pod template is updated with the image at its sha256 digest, then a rollout runs so every pod runs the same build, shown in black.](../images/openshift-imagepullpolicy/1796026319255-665079231.png)

*With a digest in the pod template, the pull policy can no longer cause mixed versions.*

If you want plain Kubernetes objects to use short image stream names, run `oc set image-lookup billing -n billing`. Pods in that project can then say `image: billing:prod` and OpenShift resolves it to the digest when the pod is created.

> 💡 **Policy follows the tag style**
> 
> If your tags never change, IfNotPresent is fast and safe. If a tag can move, like latest or prod, either use Always or, better, let a trigger turn it into a digest. The policy is only a guess about whether your tags can be trusted.

---

## 7. Aadhya's Fix, Done Properly

1. **Stop the bleeding:** listed imageIDs, found the old digest, and patched the policy to Always for that one release, which rolled every pod and made each node check the digest.
2. **No overwrites:** the pipeline now runs `skopeo inspect` before every push and fails if the version tag already exists.
3. **New version for every build:** the hotfix became `v2.3.2`, and the pipeline adds the Git commit as a second tag.
4. **Digests in production:** the billing Deployment now uses an image trigger, so the template always holds a `@sha256` digest.
5. **Explicit policy:** `imagePullPolicy: IfNotPresent` written in every manifest, safe now that references never move.
6. **A check in the runbook:** after every rollout, compare imageIDs across pods before closing the ticket.

The next hotfix, a month later, rolled out to all eight pods in four minutes, and every pod reported the same digest. Clinic invoices were correct from the first one.

---

## 8. Common Myths

**✅ Pros**

- Reality: Always checks the digest and reuses cached layers when nothing changed.
- Reality: IfNotPresent compares names only, so a reused tag can run old code.
- Reality: the default is filled in once at creation and does not follow later image changes.
- Reality: a digest reference makes the policy almost irrelevant, because content cannot change.

**❌ Cons**

- Myth: Always downloads the full image on every pod start.
- Myth: IfNotPresent notices when a tag in the registry moves.
- Myth: changing the tag to latest later switches the policy to Always.
- Myth: the pull policy alone keeps all replicas on the same version.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pushing a fix under an existing tag | Nodes with the old image keep running it | Bump the version and block tag overwrites |
| Using :latest in production | Every start depends on the registry and versions drift | Pin a version tag or digest |
| Relying on the default | Policy depends on what the tag was at creation | Write imagePullPolicy explicitly |
| Setting Never on a normal cluster | Pods fail on any node without the image | Keep Never for preloaded or lab setups |
| Checking only the spec after a rollout | Spec shows the tag, not what runs | Compare status imageID across pods |

---

## 10. Interview Questions on This Topic

This is a favourite follow up after any question about Deployments or rollouts.

| Question | What a strong answer includes |
|---|---|
| What are the three pull policies? | Always, IfNotPresent, Never and what the kubelet does for each |
| What is the default? | Always for latest or no tag, IfNotPresent otherwise, set once at creation |
| Does Always mean a full download each time? | No, a digest check; layers only when the digest changed |
| Two replicas run different code with the same tag. Why? | Reused tag plus IfNotPresent on nodes with stale caches |
| How do you guarantee identical images? | Immutable tags, deploy by digest, OpenShift image triggers |

#### A weak answer and a strong one

> I always use Always so that the latest image is pulled every time.

> The policy only decides whether the node trusts its cache. Always does a digest check on every start and costs a registry round trip, IfNotPresent trusts the cached name. The default is Always for latest and IfNotPresent for other tags, fixed at creation. We once had five of eight pods on an old build because a hotfix reused v2.3.1, so now tags are immutable and production Deployments use OpenShift image triggers that write the sha256 digest into the template.

The strong answer explains the mechanism, the defaults and the trade off, then shows the real fix was about tags, not the policy.

---

## 11. Try This Today

Use the free Developer Sandbox or OpenShift Local, plus a free Quay.io account.

- **Defaults:** create two Deployments, one with :latest and one with a version tag, and read the policy each one got.
- **Reuse a tag:** push two different builds under `demo:v1`, scale a Deployment with IfNotPresent, and compare `imageID` across pods.
- **Switch to Always:** patch the policy, let the rollout finish, and read the Pulling and Pulled events.
- **Never:** set `imagePullPolicy: Never` on an image the node lacks and read the ErrImageNeverPull event.

---

## 12. Key Takeaways

- ImagePullPolicy decides when the kubelet contacts the registry, not which image runs.
- Default is Always for latest or no tag and IfNotPresent otherwise, set once when the object is created.
- Always is a digest check on each container start; layers download only when the content changed.
- A reused tag with IfNotPresent can leave replicas on different builds; compare status imageID to catch it.
- Immutable tags, digests and OpenShift image triggers make every pod run the same bytes.
- Next up is **Image tagging**, which covers how to name and version images so tags stay trustworthy from build to production.
