# ImagePullBackOff

*Kubernetes › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-imagepullbackoff

Aadhya was a platform engineer at an edtech company in Pune. On a Sunday morning the company ran a national mock exam for about 12,000 students, starting at 10 AM. At 9:52 the cluster autoscaler did its job and added 6 new worker nodes to handle the login spike. The new `exam-api` Pods were scheduled on those nodes within seconds. None of them started.

The dashboard showed 18 Pods stuck in `ImagePullBackOff`. The strange part was that the 10 old Pods were perfectly healthy and running the exact same image tag. Aadhya checked the manifest three times, found no typo, and lost 35 minutes convinced the registry itself was down. Meanwhile the old Pods ran at 95% CPU and about 2,300 students saw a spinning loader instead of question one. The answer was in a single event line that said `401 Unauthorized`.

![Map of this topic. A black header node ImagePullBackOff points to six parts in a dashed box. What it means, the image never arrived. How a pull works, kubelet, runtime and registry. Reading the error, not found, 401 and timeout. Private registries, imagePullSecrets done right. Pull policy and tags, Always versus IfNotPresent. And interview questions, what they really ask.](../images/kubernetes-imagepullbackoff/1796029458929-238245830.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What ImagePullBackOff Means

> 💡 **In one line**
> 
> ImagePullBackOff is the waiting state Kubernetes shows when the node could not download a container image and the kubelet is pausing, with a growing delay, before it tries the pull again.

Compare this with CrashLoopBackOff from the previous topic. There, the container ran and then died. Here, the container **never started**. The Pod is scheduled on a node, but the node cannot get the image, so there is no process, no application log and nothing for `kubectl logs` to show.

You usually see two statuses one after the other. **ErrImagePull** appears right after a pull attempt fails. After repeated failures the kubelet backs off, and the status becomes **ImagePullBackOff** while it waits. The delay grows the same way as for crash loops, up to a cap of 5 minutes. Both names describe the same problem at different moments.

> No image on the node means no container, and no container means no logs. The evidence is in the events.

---

## 2. How an Image Pull Works

To fix a failed pull, you need to know who does the pulling. It is not the API server and not the scheduler. It is the kubelet on the specific node, asking the container runtime (containerd on most clusters today) to fetch the image.

![Image pull flow from top to bottom. The kubelet sees a Pod assigned to its node. It asks the container runtime, containerd, to pull. The runtime resolves the name and tag, meaning the registry, repository and tag or digest, highlighted in yellow. It then authenticates using a pull secret or the node identity, also highlighted. It downloads the layers for this CPU architecture. Finally the container is created and the Pod can start, shown in black. A dotted arrow labelled any step fails leads from the authenticate step to a grey box, ErrImagePull then ImagePullBackOff.](../images/kubernetes-imagepullbackoff/1796029459753-647600821.png)

*Every pull goes through the same steps on the node itself. A failure at any step ends in ErrImagePull.*

- **Resolve:** the runtime splits `harbor.example.in/exams/exam-api:3.8.0` into registry host, repository and tag. An image with no host, like `nginx:1.27`, means Docker Hub.
- **Authenticate:** public images need no login. Private ones need credentials from an `imagePullSecret`, or from the node's cloud identity on EKS, AKS and GKE.
- **Download:** the registry returns a manifest, the runtime picks the variant for the node's architecture (amd64 or arm64), then downloads each layer.

Because the pull happens per node, one node can succeed while another fails. That single fact explains Aadhya's mystery.

---

## 3. Reading the Error

The outputs below are from a Kubernetes 1.33 cluster using containerd; your names and timings will differ.

#### Step 1: spot the Pods

```bash
kubectl get pods -n exams -l app=exam-api -o wide
```

*`-o wide` adds the NODE column, which matters for pull problems.*

```plaintext
NAME                       READY   STATUS             RESTARTS   AGE   IP            NODE
exam-api-5b8c9d7f6-2xkpl   1/1     Running            0          2d    10.42.1.17    worker-01
exam-api-5b8c9d7f6-h7v4n   0/1     ImagePullBackOff   0          6m    10.42.7.4     worker-new-03
exam-api-5b8c9d7f6-qz9wd   0/1     ErrImagePull       0          6m    10.42.8.9     worker-new-04
```

Healthy Pods on old nodes, failing Pods only on new nodes. The restart count stays at 0 because the container never ran even once.

#### Step 2: read the Failed event

```bash
kubectl describe pod exam-api-5b8c9d7f6-h7v4n -n exams
```

*Scroll straight to Events at the bottom.*

```plaintext
Events:
  Type     Reason   Age                   From     Message
  ----     ------   ----                  ----     -------
  Normal   Pulling  3m15s (x5 over 6m1s)  kubelet  Pulling image "harbor.example.in/exams/exam-api:3.8.0"
  Warning  Failed   3m15s (x5 over 6m1s)  kubelet  Failed to pull image "harbor.example.in/exams/exam-api:3.8.0": failed to pull and unpack image "harbor.example.in/exams/exam-api:3.8.0": failed to authorize: failed to fetch oauth token: unexpected status: 401 Unauthorized
  Warning  Failed   3m15s (x5 over 6m1s)  kubelet  Error: ErrImagePull
  Normal   BackOff  55s (x21 over 6m)     kubelet  Back-off pulling image "harbor.example.in/exams/exam-api:3.8.0"
  Warning  Failed   55s (x21 over 6m)     kubelet  Error: ImagePullBackOff
```

Ignore the generic *ErrImagePull* and *ImagePullBackOff* lines. The useful one is the long **Failed to pull image** message. Here it says `401 Unauthorized`: the image exists, but the registry did not accept the credentials.

![Diagnosis path from top to bottom. kubectl get pods shows ErrImagePull or ImagePullBackOff. kubectl describe pod, highlighted in yellow, is where you read the Failed event. From there three arrows lead to three outcomes side by side: not found means fix the image name or tag. 401 or 403 means fix the pull secret or IAM role. Timeout or no such host means fix DNS, NAT or the firewall.](../images/kubernetes-imagepullbackoff/1796029460447-519017591.png)

*The Failed event message decides which of three directions you go.*

---

## 4. The Causes and the Messages They Leave

Each cause leaves a recognisable phrase in the event. Learn to match them and most pull problems take minutes.

| Cause | Typical phrase in the Failed event | Fix |
|---|---|---|
| Typo in image name or tag | not found, or manifest unknown | Compare the image in the Pod spec with what the registry really has |
| Tag never pushed by CI | not found | Check the pipeline run; deploy by a tag or digest CI actually produced |
| Missing or wrong pull secret | 401 Unauthorized, or pull access denied | Create the secret in the same namespace and reference it |
| Expired registry token | 401 Unauthorized | Rotate the token and update the secret |
| Node IAM role cannot read ECR | 403 Forbidden | Attach a policy such as AmazonEC2ContainerRegistryReadOnly to the node role |
| No route to the registry | i/o timeout, or no such host | Check node DNS, NAT gateway, VPC endpoints, proxy and firewall |
| Docker Hub rate limit | toomanyrequests | Authenticate pulls or use a registry mirror |
| Wrong CPU architecture | no match for platform in manifest | Build a multi architecture image or schedule on matching nodes |

> **Note**
> 
> A Secret that does not exist at all does not block the Pod. Kubernetes logs a warning and tries the pull without credentials, so a typo in the secret name usually shows up as 401 or pull access denied, not as a separate error.

---

## 5. Private Registries and imagePullSecrets

For a private registry such as Harbor, GitLab Container Registry or Docker Hub private repos, Pods need a Secret of type `kubernetes.io/dockerconfigjson`. It must live in the **same namespace** as the Pod.

```bash
kubectl create secret docker-registry harbor-pull \
  --docker-server=harbor.example.in \
  --docker-username="$HARBOR_USER" \
  --docker-password="$HARBOR_TOKEN" \
  -n exams --dry-run=client -o yaml | kubectl apply -f -
```

*Creates or updates the secret. The dry run plus apply pattern works both the first time and when rotating a token.*

```plaintext
secret/harbor-pull configured
```

To check what is really inside a secret, decode it. Look at the server name and make sure it matches the registry host in the image exactly.

```bash
kubectl get secret harbor-pull -n exams \
  -o jsonpath='{.data.\.dockerconfigjson}' | base64 -d
```

```plaintext
{"auths":{"harbor.example.in":{"username":"robot$exams+puller","password":"<token>","auth":"<base64 of user:token>"}}}
```

Now reference it from the Pod template. You can also attach it to the namespace's service account so every Pod gets it automatically.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: exam-api
  namespace: exams
spec:
  replicas: 10
  selector:
    matchLabels:
      app: exam-api
  template:
    metadata:
      labels:
        app: exam-api
    spec:
      imagePullSecrets:
        - name: harbor-pull
      containers:
        - name: exam-api
          image: harbor.example.in/exams/exam-api:3.8.0
          imagePullPolicy: IfNotPresent
          ports:
            - containerPort: 8080
```

*imagePullSecrets sits at the Pod spec level, next to containers, not inside a container.*

```bash
kubectl patch serviceaccount default -n exams \
  -p '{"imagePullSecrets":[{"name":"harbor-pull"}]}'
```

*Pods that use the default service account in exams now pick up the secret without changing every manifest.*

On managed clouds you often skip secrets entirely. EKS nodes pull from ECR using the node IAM role, AKS uses a managed identity attached to Azure Container Registry, and GKE nodes pull from Artifact Registry using the node service account. In those setups a 403 points at cloud permissions, not at Kubernetes.

---

## 6. Pull Policy and Tags

`imagePullPolicy` decides whether the kubelet even contacts the registry. It also explains why a broken pull can hide for days.

| Policy | What the kubelet does | Default when |
|---|---|---|
| Always | Checks the registry on every container start; uses the cached layers if the digest matches | Tag is :latest or no tag is given |
| IfNotPresent | Pulls only if the image is not already on the node | Any other tag, or an image pinned by digest |
| Never | Never pulls; the image must already be on the node | Never a default; you set it yourself |

With `IfNotPresent`, old nodes that already cached `exam-api:3.8.0` never asked the registry again, so expired credentials did not matter there. Brand new nodes had an empty cache and had to pull. Any new node, autoscaled or replaced, is where pull problems show up first.

On local clusters the opposite trap is common. You build an image, load it with `kind load docker-image myapp:latest`, and the Pod still fails, because the `:latest` tag defaults to `Always` and there is no registry with that image. Use a real version tag or set `imagePullPolicy: IfNotPresent`.

---

## 7. Aadhya's Incident, Replayed Properly

Here is the same Sunday morning with the right habits. It takes about seven minutes instead of thirty five.

1. **Look at nodes, not just Pods:** `kubectl get pods -o wide` shows every failing Pod is on a new node.
2. **Read the Failed event:** `kubectl describe pod` says 401 Unauthorized, so the image exists and the credentials are the problem.
3. **Check the secret:** decoding `harbor-pull` shows the right server and robot account, so the token itself is suspect.
4. **Confirm at the registry:** the Harbor robot account shows its 30 day token expired at midnight.
5. **Rotate and update:** create a new token and run the dry run plus apply command from section 5.
6. **Speed up recovery:** the kubelet reads the secret again on its next attempt, so `kubectl rollout restart` skips the backoff wait.

```bash
kubectl rollout restart deployment/exam-api -n exams
kubectl rollout status deployment/exam-api -n exams --timeout=5m
```

```plaintext
deployment.apps/exam-api restarted
Waiting for deployment "exam-api" rollout to finish: 4 out of 10 new replicas have been updated...
Waiting for deployment "exam-api" rollout to finish: 9 of 10 updated replicas are available...
deployment "exam-api" successfully rolled out
```

When the event message is unclear, test the pull on the node itself. If `crictl` fails there too, the problem is the node's network or credentials, not your YAML.

```bash
sudo crictl pull --creds "$HARBOR_USER:$HARBOR_TOKEN" harbor.example.in/exams/exam-api:3.8.0
```

*Run on the worker node over SSH or SSM. crictl talks to containerd directly.*

> 💡 **What changed**
> 
> Nothing about the registry or the image. Aadhya stopped staring at the manifest and read the Failed event, which named the exact step that broke. The lasting fix was a calendar reminder plus an alert on token expiry, and a check that every new node can pull before traffic lands on it.

---

## 8. Common Myths

**✅ Pros**

- Reality: if old Pods run, it may only mean the image is cached on those nodes.
- Reality: the Failed event names the exact cause; describe beats guessing.
- Reality: the kubelet retries on its own and picks up a fixed secret on the next try.
- Reality: :latest makes pulls unpredictable; pin a version tag or digest.

**❌ Cons**

- Myth: other Pods with the same image are running, so the registry and credentials must be fine.
- Myth: ImagePullBackOff always means a typo in the image name.
- Myth: you must delete the Deployment and create it again after fixing the secret.
- Myth: using :latest is fine because it always gets the newest image.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running kubectl logs on the Pod | No container ran, so there are no logs | Read the Failed event in kubectl describe |
| Secret in a different namespace | Pods cannot use it and pulls get 401 | Create the pull secret in the Pod's namespace |
| imagePullSecrets inside the container block | The field is ignored or rejected | Put it under the Pod spec, next to containers |
| Deploying :latest to production | Nodes may run different builds of the same tag | Use version tags or pin by digest |
| Registry tokens with no expiry alert | Pulls fail suddenly on the next new node | Track expiry and rotate before it lapses |

---

## 10. Interview Questions on This Topic

This comes up as a scenario question in most Kubernetes interviews, right after CrashLoopBackOff.

| Question | What a strong answer includes |
|---|---|
| ErrImagePull vs ImagePullBackOff? | Same failure; the first is the immediate error, the second is the backoff wait |
| How do you debug it? | describe pod, read the Failed event, match not found, 401, 403 or timeout |
| Why do some Pods run and others fail? | Pulls happen per node; IfNotPresent hides problems on nodes with a cached image |
| How do Pods pull from a private registry? | dockerconfigjson secret in the same namespace, imagePullSecrets or a service account |
| How does EKS pull from ECR without secrets? | Node IAM role with ECR read permissions, plus a network path to ECR |

#### A weak answer and a strong one

> ImagePullBackOff means the image is wrong, so I would check the image name and redeploy.

> It means the kubelet on that node could not pull the image and is backing off between retries. There are no logs, so I read the Failed event in describe. Not found means a wrong name or tag, 401 or 403 means credentials or IAM, and a timeout means networking. I also check which nodes fail, because IfNotPresent can hide an expired token on nodes that already cached the image. That is exactly what hit us when the autoscaler added nodes.

The strong answer explains who pulls, where the evidence lives, how to decode it and why some nodes behave differently.

---

## 11. Try This Today

Break and fix an image pull on a free local kind cluster in about 15 minutes.

```bash
kind create cluster --name lab
kubectl run badtag --image=nginx:1.27-doesnotexist
kubectl get pod badtag -w
```

*Watch it move from ErrImagePull to ImagePullBackOff, then press Ctrl+C.*

```plaintext
NAME     READY   STATUS              RESTARTS   AGE
badtag   0/1     ContainerCreating   0          1s
badtag   0/1     ErrImagePull        0          4s
badtag   0/1     ImagePullBackOff    0          17s
```

- **Read it:** run `kubectl describe pod badtag` and find the *not found* message.
- **Fix it in place:** `kubectl set image pod/badtag badtag=nginx:1.27`, since a Pod's container image can be changed.
- **Try the local trap:** build any image as `myapp:latest`, load it with `kind load docker-image`, run it and see the pull fail; then set `imagePullPolicy: IfNotPresent`.
- **Clean up:** `kind delete cluster --name lab`.

---

## 12. Key Takeaways

- ImagePullBackOff means the node could not get the image, so the container never started and there are no logs.
- ErrImagePull is the immediate failure; ImagePullBackOff is the waiting state after repeated failures.
- The Failed event in kubectl describe names the cause: not found, 401 or 403, timeout, rate limit or platform.
- Pull secrets must be in the Pod's namespace and listed under imagePullSecrets or on the service account.
- Pulls happen per node, and IfNotPresent can hide broken credentials until a new node joins.
- Next up is **OOMKilled**, which covers containers that start fine but get killed by the kernel for using more memory than their limit.
