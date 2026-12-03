# Internal registry

*OpenShift › Container Images*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-internal-registry

Arnav joined a healthtech startup in Hyderabad to set up its first OpenShift cluster. The cluster ran on vSphere in the company's own data centre, six workers, and the plan was simple: developers would push code, OpenShift builds would turn it into images, and everything would stay inside the network because patient data was involved.

On day one every build failed at the push step. The internal registry was not even running. Arnav found a forum answer that said to set its storage to `emptyDir`, tried it, and builds went green. Twelve days later a routine node patch restarted the registry pod. Every image built in those twelve days, about 40 GB across 23 services, vanished with it. Pods that were already running kept going, but anything that scaled or rescheduled hit `ImagePullBackOff`, and the team spent two hours rebuilding images on a Tuesday afternoon.

Nothing was wrong with OpenShift. The registry had done exactly what it was told. Arnav simply had not understood how the internal registry works, where it keeps data and what the operator expects. That is what this lesson covers.

![Map of this topic. A black header node reads Internal registry and points to six parts. What it is, a registry inside the cluster. The operator, one Config object. Storage choices, Arnav's lost images. Push and pull, route, login and roles. Pruning, keep storage in check. And interview questions, what they really ask.](../images/openshift-internal-registry/1796026363944-264479027.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Internal Registry Is

> 💡 **In one line**
> 
> The internal registry, officially the OpenShift image registry, is a container image registry that runs as pods inside the cluster, managed by the Cluster Image Registry Operator, where builds push images and image streams keep them close to the nodes that pull them.

In the previous topic you saw the many registries a cluster can talk to. This one is special because it is part of the platform. It lives in the `openshift-image-registry` namespace and is reachable inside the cluster at `image-registry.openshift-image-registry.svc:5000`.

- **Builds push here:** S2I and Docker strategy builds write their output image into the project's image stream, stored in this registry.
- **It understands projects:** the path is `registry/project/imagestream`, and access follows OpenShift RBAC, not a separate user database.
- **It is integrated with image streams:** pushing an image creates or updates an image stream tag automatically.
- **It is not a general company registry:** for images shared across many clusters, teams usually run Red Hat Quay or a cloud registry.

---

## 2. The Operator and Its One Config Object

You never edit the registry Deployment directly. The Cluster Image Registry Operator owns it and rebuilds it from one cluster scoped object: `configs.imageregistry.operator.openshift.io/cluster`.

![Internal registry architecture, top to bottom. The Image Registry Operator, the black header node, watches the Config named cluster. It manages the image-registry pods, highlighted, a Deployment in its own namespace. The pods write to a storage backend, which can be S3, a PVC, Azure Blob or Google Cloud Storage. The pods are reached through a Service on port 5000, used inside the cluster. An optional default-route, shown in grey, exposes the registry for pushes from outside.](../images/openshift-internal-registry/1796026364815-147808314.png)

*One object drives everything: replicas, storage, routes and whether the registry exists at all.*

The field that confuses everyone first is `managementState`.

| managementState | What the operator does | When you see it |
|---|---|---|
| Managed | Runs the registry and keeps it matching the Config | Normal running cluster |
| Removed | Deletes the registry pods and leaves it off | Default after install on platforms without shared object storage, such as bare metal and vSphere |
| Unmanaged | Stops reconciling and leaves resources as they are | Rare, only for debugging under guidance |

On AWS, Azure and Google Cloud the installer sets up object storage and the registry starts as `Managed`. On vSphere and bare metal it starts as `Removed`, which is why Arnav's first builds could not push. Check the state like this; on an OpenShift 4.16 cluster the output looks similar.

```bash
oc get configs.imageregistry.operator.openshift.io cluster \
  -o jsonpath='{.spec.managementState}{"\n"}'
oc get clusteroperator image-registry
```

```plaintext
Removed
NAME             VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
image-registry   4.16.21   True        False         False      12d     Available: The registry is removed...
```

---

## 3. Storage Choices and Why They Matter

The registry stores every layer of every image pushed to it. Where those layers live decides whether they survive a pod restart.

| Storage | Survives pod restart | Replicas | Use it for |
|---|---|---|---|
| Object storage: S3, Azure Blob, GCS | Yes | 2 or more | Cloud clusters, the default there |
| PVC with ReadWriteMany | Yes | 2 or more | On premises with a shared file system such as OpenShift Data Foundation |
| PVC with ReadWriteOnce | Yes | Exactly 1, rollout strategy Recreate | Small on premises clusters with block storage |
| emptyDir | No, data is lost | Any | Throwaway lab clusters only |

> **Note**
> 
> emptyDir storage lives on the node's disk only for the life of the pod. When the registry pod restarts or moves, every image in it is gone, while image streams still point at digests that no longer exist. This is exactly what happened to Arnav.

Arnav's cluster had the vSphere CSI driver with the `thin-csi` storage class, which gives ReadWriteOnce volumes. Red Hat documents 100 GiB as the minimum capacity for registry storage on bare metal style platforms, so Arnav created that claim first.

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: image-registry-storage
  namespace: openshift-image-registry
spec:
  accessModes:
    - ReadWriteOnce
  storageClassName: thin-csi
  resources:
    requests:
      storage: 100Gi
```

*A ReadWriteOnce claim in the registry's own namespace.*

Then Arnav pointed the operator at it. With ReadWriteOnce, two pods cannot mount the volume at the same time, so the registry needs one replica and the `Recreate` rollout strategy.

```yaml
apiVersion: imageregistry.operator.openshift.io/v1
kind: Config
metadata:
  name: cluster
spec:
  managementState: Managed
  replicas: 1
  rolloutStrategy: Recreate
  defaultRoute: true
  storage:
    pvc:
      claim: image-registry-storage
```

*Apply the spec with `oc apply` or set the same fields with `oc patch`. If `claim` is left empty, the operator creates a claim with this name itself.*

```bash
oc patch configs.imageregistry.operator.openshift.io cluster --type merge \
  -p '{"spec":{"managementState":"Managed","replicas":1,"rolloutStrategy":"Recreate","storage":{"pvc":{"claim":"image-registry-storage"}}}}'
oc get pods -n openshift-image-registry -l docker-registry=default
oc get pvc -n openshift-image-registry
```

```plaintext
config.imageregistry.operator.openshift.io/cluster patched
NAME                              READY   STATUS    RESTARTS   AGE
image-registry-6d8f7b9c5d-k2vxp   1/1     Running   0          2m
NAME                     STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   AGE
image-registry-storage   Bound    pvc-3b7e2c1a-9d4f-4e8b-a6c5-1f0e2d3c4b5a   100Gi      RWO            thin-csi       3m
```

---

## 4. How Builds and Deployments Use It

Inside the cluster, everything talks to the registry through its Service. A build pushes, the image stream tag moves, and the Deployment pulls from the same place.

![Build to deploy flow in two rows. First row: a build runs as the builder service account. It pushes to the registry at svc:5000/clinic-dev/app, highlighted. The ImageStream tag is updated to the new digest. Second row: the image trigger fires and the Deployment rolls out. The node pulls the image from the same internal registry, shown as the black final node.](../images/openshift-internal-registry/1796026365666-585821622.png)

*Images never leave the cluster network on their way from build to running pod.*

Permissions come from roles OpenShift creates for you. Every project has a `builder` service account with push rights to its own image streams, and a `default` service account that can pull from its own project. Across projects, or for humans, grant roles explicitly.

| Role | What it allows | Typical holder |
|---|---|---|
| registry-viewer | Pull images from the project | Developers who inspect images |
| registry-editor | Pull and push images to the project | CI systems pushing from outside |
| system:image-puller | Pull images, for service accounts | Pods in another project |
| system:image-builder | Push images, for service accounts | The builder service account |

---

## 5. Pushing From Outside the Cluster

Sometimes a CI server outside OpenShift needs to push. Setting `defaultRoute: true` creates a route called `default-route` through the cluster's ingress.

```bash
HOST=$(oc get route default-route -n openshift-image-registry --template='{{ .spec.host }}')
echo "$HOST"
podman login -u "$(oc whoami)" -p "$(oc whoami -t)" "$HOST"
podman tag localhost/lab-reports:1.4 "$HOST/clinic-dev/lab-reports:1.4"
podman push "$HOST/clinic-dev/lab-reports:1.4"
oc get is lab-reports -n clinic-dev
```

*The password is your OpenShift token. A token from a service account works the same way for CI.*

```plaintext
default-route-openshift-image-registry.apps.ocp.clinic.internal
Login Succeeded!
Getting image source signatures
Copying blob 5c4e1b2f0a7d done
Copying blob 9a3d7f1e2b6c done
Copying config 2f8e4a1c9b done
Writing manifest to image destination
NAME          IMAGE REPOSITORY                                                                       TAGS   UPDATED
lab-reports   default-route-openshift-image-registry.apps.ocp.clinic.internal/clinic-dev/lab-reports   1.4    5 seconds ago
```

The push created the `lab-reports` image stream by itself. If the route uses the default ingress certificate and your machine does not trust the cluster's CA, the login fails with a certificate error. The right fix is to trust that CA on the CI machine, not to switch off TLS checks.

```bash
oc policy add-role-to-user registry-editor system:serviceaccount:ci-tools:pusher -n clinic-dev
```

---

## 6. Pruning: Keeping Storage in Check

Every build adds layers. Without cleanup, Arnav's new 100 GiB volume would fill in a few months. OpenShift runs an automatic image pruner, configured by another cluster object, `imagepruner.imageregistry.operator.openshift.io/cluster`.

```yaml
apiVersion: imageregistry.operator.openshift.io/v1
kind: ImagePruner
metadata:
  name: cluster
spec:
  schedule: "0 1 * * *"
  suspend: false
  keepTagRevisions: 5
  keepYoungerThanDuration: 60m
  successfulJobsHistoryLimit: 3
  failedJobsHistoryLimit: 3
```

*The defaults keep 3 revisions per tag and run at midnight. Arnav kept 5 revisions to allow deeper rollbacks, and moved the run to 1 AM.*

You can also run a prune by hand. Without `--confirm` it is a dry run that only lists what it would remove.

```bash
oc adm prune images --keep-tag-revisions=5 --keep-younger-than=60m
oc adm prune images --keep-tag-revisions=5 --keep-younger-than=60m --confirm
```

```plaintext
Dry run enabled - no modifications will be made. Add --confirm to remove images
Summary: deleted 0 objects, would delete 214 image stream tag revisions, 186 images and 1342 blobs, about 18.6 GiB
```

The exact summary text varies a little between oc versions, but the dry run always comes first. Read it before adding `--confirm`.

---

## 7. Arnav's Rebuild, Done Properly

1. **Pick real storage:** a 100 GiB ReadWriteOnce claim on `thin-csi`, with one replica and `Recreate`.
2. **Turn the registry on:** `managementState: Managed` in the operator Config.
3. **Check health:** `oc get co image-registry` shows Available True and Degraded False.
4. **Rebuild once:** `oc start-build` for all 23 services, now landing on persistent storage.
5. **Tune pruning:** keep 5 revisions so rollbacks survive the nightly job.
6. **Prove it survives:** delete the registry pod on purpose and confirm images are still pullable.

```bash
oc delete pod -n openshift-image-registry -l docker-registry=default
oc wait --for=condition=Ready pod -l docker-registry=default -n openshift-image-registry --timeout=180s
oc rollout restart deployment/lab-reports -n clinic-dev
oc rollout status deployment/lab-reports -n clinic-dev
```

```plaintext
pod "image-registry-6d8f7b9c5d-k2vxp" deleted
pod/image-registry-6d8f7b9c5d-w8tqm condition met
deployment.apps/lab-reports restarted
deployment "lab-reports" successfully rolled out
```

> 💡 **What changed**
> 
> A month later the cluster was upgraded from 4.16 to 4.17. Every node rebooted and the registry pod moved twice. Not one image was lost, and the nightly pruner held storage at about 38 GB. The difference was a single storage decision, made on purpose this time.

---

## 8. Common Myths

**✅ Pros**

- Reality: on vSphere and bare metal the registry starts as Removed until you give it storage.
- Reality: emptyDir loses every image when the pod restarts.
- Reality: access uses OpenShift users, tokens and roles, not a separate login system.
- Reality: old layers stay until the pruner or oc adm prune removes them.

**❌ Cons**

- Myth: the internal registry always works right after installation.
- Myth: emptyDir is fine because pods rarely restart.
- Myth: the registry needs its own username and password database.
- Myth: deleting an image stream tag frees disk space straight away.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| emptyDir storage on a real cluster | All images vanish on the next pod restart | Use object storage or a PVC |
| Two replicas on a ReadWriteOnce claim | The second pod stays Pending, rollouts hang | Use 1 replica with Recreate, or RWX storage |
| Editing the image-registry Deployment directly | The operator reverts the change | Change the operator Config object |
| Using --tls-verify=false on CI permanently | Credentials can be intercepted | Trust the cluster ingress CA on the CI host |
| Suspending the pruner and forgetting | Storage fills and pushes start failing | Keep the pruner on with sensible revisions |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Where does the internal registry run? | Pods in openshift-image-registry, Service on port 5000, managed by an operator |
| Why is it Removed after a bare metal install? | No shared object storage, so you must configure storage and set Managed |
| PVC with RWO, what must you set? | replicas 1 and rolloutStrategy Recreate |
| How do you push from outside? | defaultRoute true, podman login with an OpenShift token, registry-editor role |
| How is storage cleaned up? | The ImagePruner cluster object, or oc adm prune images with a dry run first |

#### A weak answer and a strong one

> OpenShift has a built in Docker registry. You can push images to it and use them in your pods.

> The OpenShift image registry runs as pods in openshift-image-registry, managed by the Cluster Image Registry Operator through the configs.imageregistry cluster object. On vSphere it starts as Removed, so I gave it a 100 GiB ReadWriteOnce PVC with one replica and the Recreate strategy. I learned the hard way that emptyDir loses every image on restart, and now the nightly pruner keeps 5 revisions per tag.

The strong answer names the operator and the Config object, explains the storage trade off and shows that the candidate has run the registry in real life.

---

## 11. Try This Today

OpenShift Local runs a full single node cluster on a laptop with a free Red Hat account, and its internal registry is already enabled. You need about 16 GB of RAM.

- **Inspect:** run `oc get configs.imageregistry.operator.openshift.io cluster -o yaml` as kubeadmin and find `managementState`, `storage` and `replicas`.
- **Expose:** set `defaultRoute: true` with `oc patch` and read the route host.
- **Push:** build a tiny image with podman, log in with your token and push it into a project. Watch the image stream appear.
- **Prune:** run `oc adm prune images --keep-tag-revisions=1` without `--confirm` and read the dry run summary.

---

## 12. Key Takeaways

- The internal registry runs as pods in `openshift-image-registry` and is reached at `image-registry.openshift-image-registry.svc:5000`.
- The Cluster Image Registry Operator drives it from one object, `configs.imageregistry.operator.openshift.io/cluster`.
- On bare metal and vSphere it starts as Removed; give it object storage or a PVC and set Managed.
- emptyDir loses every image on restart; ReadWriteOnce needs one replica and Recreate.
- Access follows OpenShift roles, and the ImagePruner keeps storage under control.
- Next up is **External registries**, which shows how OpenShift works with Quay, Amazon ECR, Azure Container Registry and other registries outside the cluster.
