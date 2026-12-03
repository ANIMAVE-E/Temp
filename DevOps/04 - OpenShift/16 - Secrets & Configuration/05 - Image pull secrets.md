# Image pull secrets

*OpenShift › Secrets & Configuration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-image-pull-secrets

Manav was a DevOps engineer at an edtech company in Noida that ran exam result pages for coaching institutes. On results day for a national level test series, traffic went from 4,000 to 1.8 lakh students in ten minutes. The OpenShift cluster autoscaler did its job and added 12 new worker nodes. Then the dashboard turned red: 46 new pods stuck in `ImagePullBackOff`.

Two things had gone wrong at once. The results API image lived in a private Quay.io repository, and the team had moved it to a new project called `results-prod` the week before without copying the registry login. The old pods kept running only because their nodes already had the image cached. Second, a small Redis sidecar came from Docker Hub without any login, and 12 fresh nodes behind one NAT gateway hit the anonymous pull limit together.

The results page was slow for 25 minutes while Manav created secrets by hand. That evening Manav wrote down how image pull secrets really work in OpenShift, so the next autoscale would be boring. This lesson follows those notes.

![Map of this topic. At the top is Image pull secrets. Below it six parts: what they are, registry logins for pods. How pulls are allowed, through the kubelet and CRI-O. Creating one from a robot account. Where to attach it: pod, service account or cluster. Fixing ImagePullBackOff by reading the event first. And interview questions, what they really ask.](../images/openshift-image-pull-secrets/1796024321796-437900820.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Image Pull Secret Is

> 💡 **In one line**
> 
> An image pull secret is a Secret of type kubernetes.io/dockerconfigjson that holds a registry login, which the node uses to pull a private container image for a pod.

When a pod needs `quay.io/edu-acme/results-api:5.2.0`, it is not your laptop that pulls it. It is **CRI-O**, the container runtime on the worker node, asked by the kubelet. A private registry will refuse that request unless the node presents a login. The pull secret is how you hand that login to the node, for just the pods that need it.

Inside, the Secret holds one key, `.dockerconfigjson`, with the same JSON format that `docker login` or `podman login` writes on your machine: a map of registry hosts to credentials.

> A pod can only run an image that its node is allowed to pull.

---

## 2. How a Pull Gets Authorised

![Pull flow from top to bottom. First row from left to right: a pod is created with an image on quay.io, then admission adds the service account's pull secrets to the pod. Second row: the kubelet and CRI-O, highlighted in yellow, try the pod's secrets and then the node's global file, then the registry checks the robot login. At the bottom, the image is pulled and the container starts.](../images/openshift-image-pull-secrets/1796024323054-320319989.png)

*Credentials come from the pod first, then from the node's cluster wide file.*

- **Pod spec:** lists secrets under `imagePullSecrets`. You can write them yourself.
- **Service account:** has its own `imagePullSecrets` list. When a pod is created, admission copies those into the pod. Pods that already exist are not changed.
- **Node global file:** OpenShift writes the cluster pull secret to `/var/lib/kubelet/config.json` on every node. It is used for Red Hat registries and anything else you add there.
- **Internal registry:** OpenShift automatically creates a `<sa>-dockercfg-xxxxx` secret for every service account, so pods can pull from the internal registry of their own project without you doing anything.

---

## 3. Creating a Pull Secret

Manav first created a **robot account** in Quay, named `edu-acme+results_puller`, with read only access to one repository. Never use a person's own login for this.

```bash
oc create secret docker-registry quay-pull \
  --docker-server=quay.io \
  --docker-username='edu-acme+results_puller' \
  --docker-password="$QUAY_ROBOT_TOKEN" \
  -n results-prod
```

*The server must match the image host exactly: quay.io, not https://quay.io/edu-acme.*

```plaintext
secret/quay-pull created
```

If you already ran `podman login` to several registries, you can turn that whole file into one Secret.

```bash
oc create secret generic multi-pull \
  --from-file=.dockerconfigjson="${XDG_RUNTIME_DIR}/containers/auth.json" \
  --type=kubernetes.io/dockerconfigjson \
  -n results-prod
```

To check what is inside, decode it. The output below is from Manav's cluster with the token cut short.

```bash
oc get secret quay-pull -n results-prod -o jsonpath='{.data.\.dockerconfigjson}' | base64 -d | jq .
```

```plaintext
{
  "auths": {
    "quay.io": {
      "username": "edu-acme+results_puller",
      "password": "Q7M2...",
      "auth": "ZWR1LWFjbWUrcmVzdWx0c19wdWxsZXI6UTdNMi4uLg=="
    }
  }
}
```

---

## 4. Three Places to Attach It

| Where | How | Scope | Use it when |
|---|---|---|---|
| Pod spec | imagePullSecrets in the pod template | One workload | One app needs one special registry |
| Service account | oc secrets link SA SECRET --for=pull | Every new pod using that SA | A whole project pulls from the same private repo |
| Cluster pull secret | pull-secret in openshift-config | Every node in the cluster | A registry all teams share, or a Docker Hub login for the cluster |

#### Pod spec

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: results-api
  namespace: results-prod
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
      serviceAccountName: results-api
      imagePullSecrets:
        - name: quay-pull
      containers:
        - name: results-api
          image: quay.io/edu-acme/results-api:5.2.0
          ports:
            - containerPort: 8080
```

*The Secret must live in the same project as the pod.*

#### Service account

```bash
oc secrets link default quay-pull --for=pull -n results-prod
oc get sa default -n results-prod -o jsonpath='{range .imagePullSecrets[*]}{.name}{"\n"}{end}'
```

*`--for=pull` adds the secret to the service account's imagePullSecrets list.*

```plaintext
default-dockercfg-7tq2m
quay-pull
```

The first entry is the one OpenShift made for the internal registry. The second is Manav's. Remember to restart existing pods, for example with `oc rollout restart deployment/results-api`, because only new pods get the list.

#### Cluster wide pull secret

For a registry that every project uses, a cluster admin can add the login to the global pull secret. This is the documented way: download it, add a login, upload it back.

```bash
#!/usr/bin/env bash
set -euo pipefail

oc get secret/pull-secret -n openshift-config \
  --template='{{index .data ".dockerconfigjson" | base64decode}}' > pull-secret.json

oc registry login --registry=quay.io/edu-acme \
  --auth-basic="edu-acme+cluster_puller:${QUAY_ROBOT_TOKEN}" \
  --to=pull-secret.json

oc set data secret/pull-secret -n openshift-config \
  --from-file=.dockerconfigjson=pull-secret.json

rm -f pull-secret.json
```

*Never replace the file with only your login, or the cluster loses access to Red Hat registries.*

> **Note**
> 
> After this change the Machine Config Operator rolls the new `/var/lib/kubelet/config.json` to every node. On current OpenShift 4 releases a pull secret change does not need node reboots, but it can take several minutes across a large cluster. Watch `oc get mcp` until every pool shows UPDATED as True.

---

## 5. Pulling Across Projects in the Internal Registry

A common OpenShift pattern is to build images in one project and run them in another. The internal registry checks RBAC, not a password, so you grant the running project's service account the `system:image-puller` role on the build project.

```bash
oc policy add-role-to-user system:image-puller \
  system:serviceaccount:results-prod:default \
  -n results-builds
```

*Pods using the default service account in results-prod can now pull images from results-builds.*

```plaintext
clusterrole.rbac.authorization.k8s.io/system:image-puller added: "system:serviceaccount:results-prod:default"
```

---

## 6. Reading an ImagePullBackOff

Every pull failure leaves an event that tells you exactly what the registry said. This is what Manav saw on results day. Your pod names will differ.

```bash
oc describe pod results-api-6c8f7b9d4-x2k9p -n results-prod | sed -n '/Events:/,$p'
```

```plaintext
Events:
  Type     Reason     Age                 From               Message
  ----     ------     ----                ----               -------
  Normal   Scheduled  2m10s               default-scheduler  Successfully assigned results-prod/results-api-6c8f7b9d4-x2k9p to worker-7
  Normal   Pulling    41s (x4 over 2m9s)  kubelet            Pulling image "quay.io/edu-acme/results-api:5.2.0"
  Warning  Failed     40s (x4 over 2m8s)  kubelet            Failed to pull image "quay.io/edu-acme/results-api:5.2.0": reading manifest 5.2.0 in quay.io/edu-acme/results-api: unauthorized: access to the requested resource is not authorized
  Warning  Failed     40s (x4 over 2m8s)  kubelet            Error: ErrImagePull
  Normal   BackOff    12s (x6 over 2m7s)  kubelet            Back-off pulling image "quay.io/edu-acme/results-api:5.2.0"
  Warning  Failed     12s (x6 over 2m7s)  kubelet            Error: ImagePullBackOff
```

![Troubleshooting tree. At the top, ImagePullBackOff: run oc describe pod and read the Events. It branches three ways. Unauthorized, highlighted in yellow, means no login or a wrong login, and the fix is to correct the secret: host, robot account and link. Toomanyrequests, highlighted in yellow, means a registry rate limit, and the fix is to authenticate or use a mirror and stop anonymous pulls. Manifest unknown means the tag does not exist, and the fix is to correct the tag by checking the pipeline output.](../images/openshift-image-pull-secrets/1796024323907-982095104.png)

*The registry's own words in the event tell you which branch you are on.*

`ErrImagePull` is the first failure, and `ImagePullBackOff` means the kubelet is now waiting longer between retries, up to five minutes. Fixing the secret does not cancel that wait, so delete the stuck pods to retry at once.

> 💡 **Manav's rule**
> 
> Never guess at an ImagePullBackOff. Read the Failed event, copy the registry's message, and pick the branch. Unauthorized is a login problem, toomanyrequests is a rate problem, and manifest unknown is a tag problem. Each one has a different fix.

---

## 7. Manav's Results Day, Done Properly

1. **Robot accounts:** one read only Quay robot per product, never a personal login.
2. **Pull secret in every project:** created by the pipeline that creates the project, not by hand.
3. **Link to the service account:** `oc secrets link results-api quay-pull --for=pull`, so new Deployments work without extra YAML.
4. **No anonymous Docker Hub pulls:** the Redis image moved to a mirror in Quay, and the Docker Hub login went into the cluster pull secret for the few images left.
5. **Test a cold node:** before every results day, scale a fresh node and start one pod of each Deployment on it, so cached images cannot hide a missing secret.
6. **Alert early:** an alert on the `kube_pod_container_status_waiting_reason` metric with reason ImagePullBackOff, firing after 2 minutes.

At the next results day the autoscaler added 15 nodes. Every new pod pulled its images in under 20 seconds, and the dashboard stayed green for all 2.1 lakh students who checked their scores.

---

## 8. Common Myths

**✅ Pros**

- Reality: running pods only worked because the node had the image cached.
- Reality: linking a secret to a service account affects new pods only.
- Reality: a pull secret is a login file; treat it like any other credential.
- Reality: the internal registry uses RBAC, so cross project pulls need system:image-puller.

**❌ Cons**

- Myth: if existing pods run fine, the pull secret must be correct.
- Myth: oc secrets link fixes pods that are already stuck.
- Myth: a pull only token is harmless, so it can sit in Git.
- Myth: any pod can pull any image from the internal registry.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| --docker-server=https://quay.io/edu-acme | Host does not match quay.io, so the login is never used | Use only the host, such as quay.io |
| Secret in a different project | Pod cannot see it and the pull is anonymous | Create the secret in the pod's own project |
| Personal login as pull secret | Pulls break when that person leaves or changes password | Use a read only robot or service account |
| Overwriting the cluster pull secret | Red Hat images stop pulling on new nodes | Download, add with oc registry login, upload |
| Anonymous Docker Hub pulls on many nodes | toomanyrequests during a scale up | Authenticate or mirror images to your registry |
| Waiting for the back off after a fix | Pods sit for up to five minutes | Delete the stuck pods so they retry at once |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an image pull secret? | Secret of type kubernetes.io/dockerconfigjson used by the node runtime to log in to a registry |
| Where can you attach it? | Pod imagePullSecrets, service account with oc secrets link, cluster pull secret in openshift-config |
| Pod is in ImagePullBackOff. What do you do? | oc describe pod, read the Failed event, split unauthorized, rate limit and missing tag |
| How do pods pull from another project's internal registry? | Grant system:image-puller to the service account on the source project |
| Why did pods break only on new nodes? | Old nodes had the image cached; new nodes need a working pull |

#### A weak answer and a strong one

> I create a docker registry secret and add it to the deployment, and then the image pulls.

> A pull secret is a dockerconfigjson Secret the node's CRI-O uses to log in. I create it from a read only robot account in the pod's project and link it to the service account with oc secrets link --for=pull, remembering that only new pods get it. Shared registries go in the cluster pull secret in openshift-config. For ImagePullBackOff I read the Failed event first, because unauthorized, toomanyrequests and manifest unknown need different fixes.

The strong answer explains who actually pulls, shows the scope of each option and gives a real debugging method, which is what on call interviews look for.

---

## 11. Try This Today

Use a free Quay.io account and the free Developer Sandbox for Red Hat OpenShift, about 25 minutes.

- **Make a private image:** push any small image to a private Quay repository, for example by retagging `registry.access.redhat.com/ubi9/ubi-minimal` with podman.
- **See it fail:** `oc create deployment priv --image=quay.io/YOUR_USER/YOUR_REPO:latest -- sleep infinity` and read the event with `oc describe pod`.
- **Fix it:** create a robot account with read access, then `oc create secret docker-registry quay-pull ...` and `oc secrets link default quay-pull --for=pull`.
- **Retry:** `oc delete pod -l app=priv` and watch the new pod start with `oc get pods -w`.

---

## 12. Key Takeaways

- An image pull secret is a dockerconfigjson Secret the node uses to log in to a private registry.
- Attach it per pod, per service account with oc secrets link --for=pull, or cluster wide in openshift-config.
- Service account links and cluster changes affect new pods, so restart old ones after a fix.
- Cross project pulls from the internal registry need the system:image-puller role, not a password.
- Read the Failed event: unauthorized, toomanyrequests and manifest unknown each need a different fix.
- Next up is **TLS secrets**, which covers storing certificates and keys in OpenShift and using them for routes and services.
