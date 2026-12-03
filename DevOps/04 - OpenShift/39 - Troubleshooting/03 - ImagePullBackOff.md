# ImagePullBackOff

*OpenShift › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-imagepullbackoff

Harsh ran DevOps for a lending startup in Ahmedabad with about 40 engineers. After a security review, the team stopped pushing images to a public Docker Hub repository and moved them to a private organisation on Quay.io. Staging was switched over first and worked well for a week. On Friday at 5:30 PM Harsh released `loans-api` 2.8.1 to the new `loans-prod` project on OpenShift, eight replicas, ready for the 6 PM batch that pays out loans to 3,200 customers.

All eight pods went to `ErrImagePull` and then `ImagePullBackOff`. Harsh's first thought was that Quay was down, so Harsh ran `docker pull` on the laptop. It worked. Then Harsh suspected the cluster network and opened a ticket with the network team. Forty minutes passed, the payout batch was delayed, and the operations team started calling. The error message had explained everything from the first minute; nobody had read it to the end.

![Map of this topic. A black header node reads ImagePullBackOff and points to six parts. What it means, the node cannot get the image. Pull secrets: create, link, restart. How a pull works, through the kubelet, CRI-O and the registry. Beyond secrets: internal registry, mirrors and nodes. Read the exact error: manifest, auth or network. And interview questions, what they really ask.](../images/openshift-imagepullbackoff/1796029155749-149317063.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What ImagePullBackOff Means

> 💡 **In one line**
> 
> ImagePullBackOff means the node tried to download the pod's container image, failed, and is now waiting longer and longer between retries; the real reason is always in the pull error message in the pod's events.

The first failure shows as `ErrImagePull`. After that the kubelet backs off, just like with crashing containers: about 10 seconds, then doubling, up to 5 minutes. While it waits, STATUS shows `ImagePullBackOff`. Your app code never ran, so app logs are empty and `oc logs` only tells you the container is waiting to start.

Almost every pull failure falls into one of four groups: the image name or tag is wrong, the node has no permission, the node cannot reach the registry, or the image does not exist for the node's CPU architecture.

---

## 2. How a Node Pulls an Image

Pulling is done by the node, not by you and not by the API server. That is why a pull working on your laptop proves very little.

![How an image pull works, in two rows. Top row, left to right: the pod is scheduled on a worker node; the kubelet asks CRI-O to pull the image; the yellow step, CRI-O picks credentials from the pod's pull secrets and the cluster global pull secret. Bottom row: the yellow step, the registry checks the repository, the tag and the permission; the layers download over the node network; and the black outcome, the container is created and the pod moves on.](../images/openshift-imagepullbackoff/1796029156658-811828217.png)

*The node, using the pod's credentials, must reach the registry and be allowed to read that exact tag.*

- **Kubelet:** sees the pod on its node and asks the container runtime for the image.
- **CRI-O:** the runtime on OpenShift nodes. It downloads the image with credentials from the pod's `imagePullSecrets` and from the cluster wide pull secret.
- **Pod pull secrets:** usually come from the pod's service account. They are copied into the pod when the pod is created.
- **Global pull secret:** the `pull-secret` Secret in the `openshift-config` project, used by every node for registries like `registry.redhat.io`.

---

## 3. Read the Exact Error

```bash
oc project loans-prod
oc get pods -l app=loans-api
oc describe pod loans-api-6f9d8b7c5-4wq2m | sed -n '/^Events:/,$p'
```

*The `sed` part prints only the Events section, where the pull error lives.*

On an OpenShift 4.18 cluster Harsh saw this; your names and ages will differ.

```plaintext
NAME                         READY   STATUS             RESTARTS   AGE
loans-api-6f9d8b7c5-4wq2m    0/1     ImagePullBackOff   0          6m
loans-api-6f9d8b7c5-7xkpl    0/1     ErrImagePull       0          6m
loans-api-6f9d8b7c5-9hz4r    0/1     ImagePullBackOff   0          6m
...
Events:
  Type     Reason          Age                 From               Message
  ----     ------          ----                ----               -------
  Normal   Scheduled       6m                  default-scheduler  Successfully assigned loans-prod/loans-api-6f9d8b7c5-4wq2m to worker-1.ocp.example.in
  Normal   AddedInterface  6m                  multus             Add eth0 [10.130.0.88/23] from ovn-kubernetes
  Normal   Pulling         4m (x4 over 6m)     kubelet            Pulling image "quay.io/ahd-lending/loans-api:2.8.1"
  Warning  Failed          4m (x4 over 6m)     kubelet            Failed to pull image "quay.io/ahd-lending/loans-api:2.8.1": initializing source docker://quay.io/ahd-lending/loans-api:2.8.1: reading manifest 2.8.1 in quay.io/ahd-lending/loans-api: unauthorized: access to the requested resource is not authorized
  Warning  Failed          4m (x4 over 6m)     kubelet            Error: ErrImagePull
  Normal   BackOff         58s (x21 over 6m)   kubelet            Back-off pulling image "quay.io/ahd-lending/loans-api:2.8.1"
  Warning  Failed          58s (x21 over 6m)   kubelet            Error: ImagePullBackOff
```

The line that matters is the long *Failed to pull image* message. Read it to the very end. Here the last words are **unauthorized: access to the requested resource is not authorized**. The registry answered, so the network was fine. The tag was never even checked, because the node was not allowed in.

---

## 4. Error Messages Decoded

The end of the pull error tells you which group you are in. Learn these and most pull problems take five minutes.

| End of the error message | What it means | First fix to try |
|---|---|---|
| manifest unknown | The repository exists but this tag does not | Check the tag spelling, and that CI really pushed it |
| unauthorized or authentication required | The node has no valid credentials for this repo | Add or fix the pull secret for the pod's service account |
| name unknown or repository not found | The repository path is wrong | Check registry host, organisation and repo name |
| toomanyrequests | Docker Hub rate limit for the node's IP | Authenticate pulls or mirror images to your own registry |
| dial tcp ... i/o timeout or no such host | The node cannot reach or resolve the registry | Check DNS, firewall, egress and cluster proxy settings |
| no image found in manifest list for architecture | No build for the node's CPU, for example arm64 | Build a multi architecture image |

#### Check the image from outside the pod

`oc image info` reads an image's metadata straight from the registry, using credentials from your local registry login. It proves whether the tag exists and which architecture it was built for.

```bash
oc image info quay.io/ahd-lending/loans-api:2.8.1
```

```plaintext
Name:          quay.io/ahd-lending/loans-api:2.8.1
Digest:        sha256:4b1c9e0d7a2f6c83e5d91b0a7f3c2e6d8b4a1f09c7e5d3b2a6f8e1c4d7b9a0e3
Media Type:    application/vnd.oci.image.manifest.v1+json
Created:       2d ago
Image Size:    142.6MB in 9 layers
OS:            linux
Arch:          amd64
Entrypoint:    java -jar /deployments/loans-api.jar
User:          185
```

*Trimmed output. The tag exists and is built for amd64, so the cluster's problem was not the image.*

> **Note**
> 
> This works from Harsh's laptop for the same reason `docker pull` did: the laptop is logged in to Quay. A pull that works for you only proves the image exists. It says nothing about the credentials the node uses.

---

## 5. Pull Secrets: Create, Link, Restart

For a private registry, the pod's service account needs a pull secret. Use a robot account with read only access, never a person's password.

```bash
oc create secret docker-registry quay-ahd-lending \
  --docker-server=quay.io \
  --docker-username='ahd-lending+loans_puller' \
  --docker-password="$QUAY_ROBOT_TOKEN"

oc secrets link loans-api quay-ahd-lending --for=pull
oc get sa loans-api -o jsonpath='{.imagePullSecrets[*].name}{"\n"}'
```

*Quay robot accounts are named `organisation+robot`. The token comes from an environment variable, so it never lands in your shell history.*

```plaintext
secret/quay-ahd-lending created
loans-api-dockercfg-8xk2p quay-ahd-lending
```

The service account now lists two secrets: the one OpenShift creates automatically for the internal registry, and the new Quay secret.

> 💡 **The step everyone forgets**
> 
> Pull secrets from a service account are copied into a pod only when the pod is created. Pods that already exist keep failing even after you link the secret. Run `oc rollout restart deployment/loans-api` so new pods are created with the secret.

For GitOps, keep the link in Git too. The Secret itself should come from a sealed or external secret tool, never as plain YAML in the repo:

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: loans-api
  namespace: loans-prod
imagePullSecrets:
  - name: quay-ahd-lending
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: loans-api
  namespace: loans-prod
spec:
  replicas: 8
  selector:
    matchLabels:
      app: loans-api
  template:
    metadata:
      labels:
        app: loans-api
    spec:
      serviceAccountName: loans-api
      containers:
        - name: loans-api
          image: quay.io/ahd-lending/loans-api:2.8.1
          imagePullPolicy: IfNotPresent
          ports:
            - containerPort: 8080

```

*The service account carries the pull secret, and the Deployment runs as that service account.*

---

## 6. Beyond Pull Secrets

#### Images from another project's internal registry

A common OpenShift setup builds images in one project and runs them in another. The pulling service account needs the `system:image-puller` role in the project that owns the image:

```bash
oc policy add-role-to-user system:image-puller system:serviceaccount:loans-prod:loans-api -n loans-build
```

```plaintext
clusterrole.rbac.authorization.k8s.io/system:image-puller added: "system:serviceaccount:loans-prod:loans-api"
```

#### Cluster wide settings

- **Global pull secret:** registries every project needs, such as `registry.redhat.io`, belong in `pull-secret` in `openshift-config`. A change there is rolled out to every node.
- **Mirrors:** disconnected clusters use `ImageDigestMirrorSet` and `ImageTagMirrorSet` to send pulls to a local mirror. A missing mirror entry looks like a network timeout.
- **Proxy:** if nodes reach the internet through a proxy, the cluster proxy settings must allow the registry host.

#### Test the pull from the node itself

When you suspect the network, test from the exact node that failed. `crictl pull` on the node uses the global pull secret, not the project's secrets, so it is a clean check of network and cluster wide access.

```bash
oc debug node/worker-1.ocp.example.in
chroot /host
crictl pull registry.access.redhat.com/ubi9/ubi-minimal:latest
```

```plaintext
Image is up to date for registry.access.redhat.com/ubi9/ubi-minimal@sha256:9e4f2c7b1d8a3e6f0c5b2a7d4e1f8c3b6a9d2e5f7c0b4a8e3d6f1c9b2a5e7d0f
```

If a public image pulls fine from the node, the network path works, and the problem is credentials or the name.

---

## 7. Harsh's Release, Fixed Properly

![The incident in two rows. Top row, left to right: images move to a private Quay organisation; the yellow step, the pull secret exists only in staging and loans-prod has none; 8 pods fail to pull with unauthorized. Bottom row: the yellow step, the secret is created and linked to the loans-api service account; a rollout restart creates new pods that get the secret; and the black outcome, 8 of 8 pods running and the disbursals go out.](../images/openshift-imagepullbackoff/1796029157504-517617276.png)

*The secret was in staging, not in production. One missing object stopped eight pods.*

1. **Read the whole error:** *unauthorized* means credentials, not network, not Quay.
2. **Compare projects:** `oc get secrets -n loans-staging | grep quay` found the secret; the same command in `loans-prod` found nothing.
3. **Create the secret** with the read only robot token and link it to the `loans-api` service account for pulls.
4. **Restart the rollout** so new pods are created with the secret.
5. **Watch** until all eight pods are running.
6. **Prevent it:** add the ServiceAccount and an external secret to the production GitOps folder, so every new project gets them.

```bash
oc rollout restart deployment/loans-api
oc rollout status deployment/loans-api
```

```plaintext
deployment.apps/loans-api restarted
Waiting for deployment "loans-api" rollout to finish: 4 of 8 updated replicas are available...
Waiting for deployment "loans-api" rollout to finish: 7 of 8 updated replicas are available...
deployment "loans-api" successfully rolled out
```

From reading the error to eight running pods took six minutes. The payout batch ran at 6:52 PM, and every one of the 3,200 customers got their money that evening. The network ticket was closed with a short apology.

---

## 8. Common Myths

**✅ Pros**

- Reality: the node pulls the image with its own credentials, not yours.
- Reality: existing pods never pick up a newly linked pull secret; new pods do.
- Reality: the end of the pull error almost always names the group of the problem.
- Reality: a fixed version tag or digest makes pulls predictable and rollbacks honest.

**❌ Cons**

- Myth: if docker pull works on my laptop, the cluster can pull it too.
- Myth: linking the secret fixes the failing pods by itself.
- Myth: ImagePullBackOff usually means the registry is down.
- Myth: the latest tag is fine for production deployments.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reading only the status | Guessing between network, auth and tag | Read the Failed to pull message to the end |
| Using a personal password in the secret | Pulls break when the person leaves or rotates it | Use a read only robot account or token |
| Linking the secret to the wrong account | Pods run as a different service account | Check spec.serviceAccountName first |
| Not restarting after linking | Old pods keep failing | Run oc rollout restart |
| Short image names like loans-api:2.8.1 | The runtime may look in the wrong registry | Always use the full registry path |
| Relying on anonymous Docker Hub pulls | Rate limits hit during busy rollouts | Authenticate or mirror to your own registry |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is ImagePullBackOff? | Pull failed, kubelet retries with backoff, first shown as ErrImagePull |
| How do you find the cause? | oc describe pod, read the Failed to pull message, decode its ending |
| Why can a pull work locally but fail on the cluster? | The node uses its own credentials and network, not yours |
| You linked a pull secret but pods still fail. Why? | Secrets are added at pod creation; restart the rollout |
| How does a pod pull from another project's registry? | system:image-puller role for the pulling service account |

#### A weak answer and a strong one

> ImagePullBackOff means the registry is down or the image is missing, so I check if the image is there and try again later.

> It means the node failed to pull the image and is backing off between retries. I read the Failed to pull event to the end: manifest unknown is a wrong tag, unauthorized is credentials, a timeout is network. Once production failed with unauthorized after a move to private Quay. The pull secret existed only in staging, so I created it with a robot token, linked it to the service account, restarted the rollout and added it to our GitOps repo.

---

## 11. Try This Today

Reproduce two kinds of pull failure on the free Red Hat Developer Sandbox or OpenShift Local.

- **Wrong tag:** `oc create deployment badtag --image=registry.access.redhat.com/ubi9/ubi:no-such-tag -- sleep infinity`, then read the events and find *manifest unknown*.
- **Fix it:** `oc set image deployment/badtag ubi=registry.access.redhat.com/ubi9/ubi:latest` and watch the pod start.
- **Missing credentials:** push a small image to a free private Docker Hub repository, deploy it and read the auth error.
- **Fix that too:** create a docker-registry secret with a Docker Hub access token, link it with `--for=pull`, then restart the rollout.

---

## 12. Key Takeaways

- ImagePullBackOff means the node could not pull the image and is retrying with growing delays.
- The end of the Failed to pull message tells you whether it is the tag, credentials, network or architecture.
- The node pulls with the pod's pull secrets and the global pull secret, never with your laptop login.
- After linking a pull secret, restart the rollout, because only new pods receive it.
- Cross project internal registry pulls need the system:image-puller role.
- Next up is **Pending pods**, which explains why the scheduler cannot place a pod and how to read resource, taint and volume problems.
