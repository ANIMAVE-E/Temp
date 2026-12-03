# Pull Images

*CI/CD › Docker in CI/CD*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-pull-images

Kartik was the DevOps engineer at an edtech company in Hyderabad that ran mock board exams for school students. On results day for a state level mock test, about 4 lakh students were expected to check scores between 10 AM and noon. The `results-api` ran on Amazon EKS in Mumbai, and the cluster autoscaler did its job: it added 20 nodes in four minutes.

Then nothing happened. The new pods sat in `ImagePullBackOff` for 18 minutes. The app image came from Amazon ECR and pulled fine, but every pod also ran a log shipper sidecar pulled anonymously from Docker Hub. All nodes left the VPC through one NAT gateway, so Docker Hub saw one IP address, and the self hosted CI runners in the same VPC had already used up its anonymous pull quota that morning. Around 11,000 students saw a 503 page. Kartik spent the evening learning how pulls really work, and this topic follows that evening.

![Map of this topic. In the centre is Pull Images. Around it are six parts: what a pull does, with the manifest, platform and layers. Tags and digests, naming what you want. Private registries with node roles and secrets. Pull policies, Always, IfNotPresent and Never. Rate limits, with mirrors and caches. And interview questions, what they really ask.](../images/ci-cd-pull-images/1796033948404-569701688.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pulling an Image Really Does

> 💡 **In one line**
> 
> Pulling an image means asking a registry what a tag or digest points to, choosing the manifest for your CPU and operating system, downloading only the layers the machine does not already have, verifying every layer by its sha256 hash, and unpacking them so a container can start.

The previous topic sent images to a registry. Pulling is the other half, and it happens far more often. Every deploy target pulls: a plain EC2 server running Docker, every Kubernetes node that runs a pod, and every CI job that uses a base image or a database for tests. One push can lead to hundreds of pulls.

![Flow of a pull in two rows. Top row: docker pull of results-api tag sha-9d2e4b1, then resolve tag where the registry returns the image index, then pick platform, the linux/amd64 manifest, highlighted in yellow. Bottom row: compare layers and skip what exists locally, then download and verify the sha256 of each layer, then image ready, unpacked and able to run, shown as the final outcome.](../images/ci-cd-pull-images/1796033953828-701363428.png)

*A pull downloads only what is missing, and every byte is checked against its hash.*

Most popular images are **multi platform**. The tag points to an image index that lists one manifest per platform, such as `linux/amd64` and `linux/arm64`. Docker or containerd picks the one matching the machine, which is why the same `nginx` tag works on an Intel server and on a Graviton node.

---

## 2. Tags, Digests and Full Image Names

The same image can be named in several ways. The difference matters a lot in production.

| You write | Docker reads it as | Can it change later? |
|---|---|---|
| nginx | docker.io/library/nginx:latest | Yes, latest moves all the time |
| nginx:1.27-alpine | docker.io/library/nginx:1.27-alpine | Yes, patch releases update it |
| acme/report:2.3.0 | docker.io/acme/report:2.3.0 | Yes, unless the registry blocks overwrites |
| ghcr.io/acme/report:2.3.0 | Registry ghcr.io, not Docker Hub | Yes, same as any tag |
| results-api@sha256:5be2... | One exact manifest | No, a digest never changes |

```bash
docker pull 123456789012.dkr.ecr.ap-south-1.amazonaws.com/results-api:sha-9d2e4b1
docker pull 123456789012.dkr.ecr.ap-south-1.amazonaws.com/results-api@sha256:5be2d1c87f04a9e3b6c210d8f47a95e3c0b1d6f82e9a4c7b30f5d1e8a2c69b47
docker pull --platform linux/arm64 nginx:1.27-alpine
```

*Pull by tag, pull by digest, and pull a specific platform from a multi platform image.*

On an Ubuntu 24.04 EC2 server that already has the base layers, the first pull looks like this; IDs and digests will differ:

```plaintext
sha-9d2e4b1: Pulling from results-api
2d4f1a0c8e37: Already exists
7b91e5c3d0f2: Already exists
c4a8e2f6b913: Pull complete
9e0d3b7a1c58: Pull complete
Digest: sha256:5be2d1c87f04a9e3b6c210d8f47a95e3c0b1d6f82e9a4c7b30f5d1e8a2c69b47
Status: Downloaded newer image for 123456789012.dkr.ecr.ap-south-1.amazonaws.com/results-api:sha-9d2e4b1
123456789012.dkr.ecr.ap-south-1.amazonaws.com/results-api:sha-9d2e4b1
```

*Already exists* means the layer was found locally. Run the same command again and the status line changes to `Status: Image is up to date`, because Docker only checked the digest with the registry and downloaded nothing.

---

## 3. Pulling From Private Registries

Public images pull without a login. Your own images live in private repositories, so the machine that pulls needs read access. How it gets that depends on where it runs.

- **Plain Docker server:** run `docker login` the same way as for a push, ideally through a credential helper so the token refreshes itself.
- **EKS nodes and ECR:** no secret needed. The node IAM role carries a read only ECR policy such as `AmazonEC2ContainerRegistryReadOnly`, and the kubelet uses it to pull.
- **Other clusters or registries:** store credentials in a Kubernetes secret of type `docker-registry` and reference it with `imagePullSecrets`.

```bash
kubectl create secret docker-registry ghcr-cred \
  --namespace results \
  --docker-server=ghcr.io \
  --docker-username=acme-bot \
  --docker-password="$GHCR_READ_TOKEN"
```

*Creates a pull secret for GitHub Container Registry. Use a token that can only read packages.*

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: report-worker
  namespace: results
spec:
  imagePullSecrets:
    - name: ghcr-cred
  containers:
    - name: worker
      image: ghcr.io/acme/report-worker:2.3.0
```

*The pod tells the kubelet which secret to use when pulling.*

> **Note**
> 
> A pull secret lives in one namespace. A pod in the staging namespace cannot use a secret created in results. Attaching the secret to the namespace's default service account saves repeating it in every pod.

---

## 4. Pull Policies in Kubernetes

The kubelet decides whether to contact the registry at all, based on `imagePullPolicy`.

| Policy | What the kubelet does | Good for |
|---|---|---|
| Always | Asks the registry for the current digest every time a container starts, downloads only if it differs | Mutable tags you must not cache |
| IfNotPresent | Uses the local image if it is already on the node, pulls only if missing | Unique tags and digests, the normal production choice |
| Never | Never pulls; the container fails if the image is not already there | Air gapped nodes with preloaded images |
| Not set, tag is latest or missing | Kubernetes defaults to Always | Avoid this in production |
| Not set, any other tag or a digest | Kubernetes defaults to IfNotPresent | Fine when tags are unique |

![Flow of an image pull on a Kubernetes node in two rows. Top row: the pod is scheduled on a new node, then the kubelet, highlighted in yellow, reads imagePullPolicy, then containerd pulls using the node role. Bottom row: the ECR pull through cache fetches the Docker Hub image once, then the container starts and the pod becomes Ready, shown as the final outcome.](../images/ci-cd-pull-images/1796033954545-148544313.png)

*On a new node every image is missing, so every container in the pod triggers a real pull.*

This is how Kartik's Deployment looks after the fix. The app is pinned by digest and the sidecar comes from ECR, not straight from Docker Hub.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: results-api
  namespace: results
spec:
  replicas: 6
  selector:
    matchLabels:
      app: results-api
  template:
    metadata:
      labels:
        app: results-api
    spec:
      containers:
        - name: results-api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/results-api@sha256:5be2d1c87f04a9e3b6c210d8f47a95e3c0b1d6f82e9a4c7b30f5d1e8a2c69b47
          imagePullPolicy: IfNotPresent
          ports:
            - containerPort: 8080
        - name: log-shipper
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/docker-hub/fluent/fluent-bit:3.1
          imagePullPolicy: IfNotPresent
```

*results-api Deployment. Both images now come from the account's own ECR.*

---

## 5. Rate Limits, Mirrors and Pull Through Caches

Docker Hub limits how many pulls anonymous users can make from one IP address in a time window, and signed in accounts get a higher limit. When you cross it, the kubelet events show exactly what happened. This is `kubectl describe pod` from Kartik's cluster that morning:

```plaintext
Events:
  Type     Reason     Age                  From               Message
  ----     ------     ----                 ----               -------
  Normal   Scheduled  3m                   default-scheduler  Successfully assigned results/results-api-7d9f8b6c5d-x2kqp to ip-10-0-12-34.ap-south-1.compute.internal
  Normal   Pulling    55s (x4 over 3m)     kubelet            Pulling image "fluent/fluent-bit:3.1"
  Warning  Failed     54s (x4 over 3m)     kubelet            Failed to pull image "fluent/fluent-bit:3.1": 429 Too Many Requests - Server message: toomanyrequests: You have reached your unauthenticated pull rate limit. https://www.docker.com/increase-rate-limit
  Warning  Failed     54s (x4 over 3m)     kubelet            Error: ErrImagePull
  Normal   BackOff    20s (x7 over 3m)     kubelet            Back-off pulling image "fluent/fluent-bit:3.1"
  Warning  Failed     20s (x7 over 3m)     kubelet            Error: ImagePullBackOff
```

There are three common fixes, and big teams use all three.

- **Authenticate:** log in to Docker Hub on runners and nodes so pulls count against an account, not a shared NAT IP.
- **Pull through cache:** let your own registry fetch an upstream image once and serve every later pull itself. ECR, Artifact Registry remote repositories, Harbor and Nexus all support this.
- **Mirror:** point the Docker daemon at a mirror for Docker Hub images in `/etc/docker/daemon.json`. This only applies to Docker Hub, not to other registries.

```bash
aws ecr create-pull-through-cache-rule \
  --ecr-repository-prefix docker-hub \
  --upstream-registry-url registry-1.docker.io \
  --credential-arn arn:aws:secretsmanager:ap-south-1:123456789012:secret:ecr-pullthroughcache/docker-hub-Xk92Lm \
  --region ap-south-1
```

*Creates an ECR rule so images under docker-hub/ are fetched from Docker Hub once, using a Docker Hub token stored in Secrets Manager. The secret name must start with ecr-pullthroughcache/.*

```json
{
  "registry-mirrors": ["https://mirror.gcr.io"]
}
```

*/etc/docker/daemon.json on a self hosted runner. Restart Docker after changing it.*

---

## 6. Pulling Inside CI Pipelines

CI jobs pull more than people expect: base images during builds, databases as service containers, and tool images. On self hosted runners that share one IP, log in first.

```yaml
name: test
on: [pull_request]
jobs:
  integration:
    runs-on: [self-hosted, linux]
    services:
      redis:
        image: redis:7.4-alpine
        credentials:
          username: ${{ vars.DOCKERHUB_USERNAME }}
          password: ${{ secrets.DOCKERHUB_TOKEN }}
        ports:
          - 6379:6379
    steps:
      - uses: actions/checkout@v4
      - uses: docker/login-action@v3
        with:
          username: ${{ vars.DOCKERHUB_USERNAME }}
          password: ${{ secrets.DOCKERHUB_TOKEN }}
      - run: docker pull node:22-alpine
      - run: docker run --rm --network host -v "$PWD":/app -w /app node:22-alpine npm test
```

*.github/workflows/test.yml. Service containers have their own credentials field because they start before any step runs.*

- **services.redis.credentials:** used when the runner pulls the service image, before the login step exists.
- **docker/login-action:** logs in for the steps that follow, so later pulls are authenticated.
- **vars and secrets:** the username is not secret; the access token is.

---

## 7. Kartik's Results Day, Replayed Properly

A week later Kartik ran a load test that added 25 nodes. Every pod was Ready in under 90 seconds. These were the changes.

1. **Cache Docker Hub in ECR:** a pull through cache rule, and every Docker Hub image in manifests rewritten to the `docker-hub/` path.
2. **Keep traffic inside AWS:** VPC endpoints for `ecr.api` and `ecr.dkr`, plus an S3 gateway endpoint because ECR serves layers from S3.
3. **Authenticate CI runners:** Docker Hub login on every self hosted runner job.
4. **Pin by digest:** the deploy step writes the digest from the push job, with `IfNotPresent`.
5. **Watch pull time:** an alert when pods stay in ContainerCreating for more than 2 minutes.
6. **Shrink the image:** the 1.9 GB app image went on the list for the next sprint.

> 💡 **What changed**
> 
> The cluster, the app and the autoscaler stayed the same. What changed was where images came from. Every pull now stays inside the company's AWS account, uses credentials the node already has, and names one exact digest, so scaling no longer depends on a third party's rate limit.

---

## 8. Common Myths

**✅ Pros**

- Reality: Always only checks the digest and downloads layers only when they changed.
- Reality: public images can still be rate limited, so cache them in your own registry.
- Reality: a tag can be overwritten; a digest pins one exact image forever.
- Reality: the same tag can hold several platforms, and the client picks the right one.

**❌ Cons**

- Myth: imagePullPolicy Always downloads the whole image on every start.
- Myth: public images are free to pull as often as you like.
- Myth: pulling the same tag twice always gives the same image.
- Myth: an image built on a Mac can never run on an x86 server.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using latest in Kubernetes | Nodes run different versions after a scale up | Use unique tags or digests |
| Anonymous Docker Hub pulls behind one NAT | Rate limit hits during scale ups and CI peaks | Pull through cache or authenticated pulls |
| Pull secret in the wrong namespace | Pods fail with ErrImagePull and an auth error | Create the secret in the pod's namespace |
| Giving nodes push rights | A compromised node can overwrite images | Read only registry policies for nodes |
| Ignoring image size | Each new node waits minutes before pods start | Slim images with multi stage builds |
| Reading only kubectl get pods | ImagePullBackOff hides the real reason | Read kubectl describe pod events |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What happens during docker pull? | Tag resolved to an index, platform manifest chosen, missing layers downloaded and verified, unpacked |
| How do you debug ImagePullBackOff? | kubectl describe pod events: auth, wrong name, missing tag, rate limit, network |
| IfNotPresent versus Always? | Local cache use versus a digest check on every start, plus the default rules |
| How do EKS nodes pull from ECR? | Node IAM role with a read only ECR policy, no secret needed |
| How do you avoid Docker Hub rate limits? | Authenticate, pull through cache in your own registry, or a mirror |

#### A weak answer and a strong one

> ImagePullBackOff means Kubernetes cannot download the image, so I would delete the pod and try again.

> I run kubectl describe pod and read the Failed event. It tells me whether it is a 401 from a missing pull secret, a not found from a wrong tag, or a 429 rate limit. In one incident it was a Docker Hub limit behind a shared NAT gateway, so we moved those images behind an ECR pull through cache, added ECR VPC endpoints and pinned our app by digest.

The strong answer starts from evidence, lists the real causes and ends with a fix that removes the problem for good.

---

## 11. Try This Today

This takes about 20 minutes on any laptop with Docker, free of cost.

- **Watch layer reuse:** `docker pull node:22-alpine`, then `docker pull node:22-slim`, and compare which layers download.
- **Pull by digest:** copy the Digest line from the first pull and run `docker pull node@sha256:...`. It should be instant.
- **Try another platform:** `docker pull --platform linux/arm64 alpine:3.20`, then `docker image inspect alpine:3.20 --format '{{.Architecture}}'`.
- **Check the index:** `docker buildx imagetools inspect nginx:1.27-alpine` and count the platforms listed.
- **Break it on purpose:** in a kind or minikube cluster, deploy a pod with a typo in the tag and read the events.

---

## 12. Key Takeaways

- A pull resolves a tag, picks the platform manifest, downloads only missing layers and verifies each hash.
- Digests never change; tags can. Pin production deployments by digest or unique tags.
- EKS nodes pull from ECR with their IAM role; other registries need imagePullSecrets in the right namespace.
- Know the pull policy defaults: latest means Always, anything else means IfNotPresent.
- Protect scale ups from public rate limits with authentication and a pull through cache.
- Next up is **Multi-stage Builds**, which shows how to ship small images that pull in seconds by leaving compilers and build tools out of the final image.
