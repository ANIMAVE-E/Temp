# Kubernetes concepts used by OpenShift

*OpenShift › OpenShift Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-kubernetes-concepts-used-by-openshift

Charvi was a backend developer at a logistics company in Hyderabad that delivers about 40,000 parcels a day. The parcel tracking service had lived on two virtual machines for years. The company bought OpenShift, and Charvi got the job of moving the tracker over in one sprint. Charvi had read a few OpenShift blog posts, and most of them talked about Routes, builds and the developer console. So that is where Charvi started.

Two days later the Deployment showed three green pods, but the Route returned the grey OpenShift page that says *Application is not available*. Charvi spent almost two hours restarting pods, rebuilding the image and recreating the Route. The real problem was one word: the Service selected `app: parcel-tracker` while the pods were labelled `app: tracker`. Nothing in OpenShift was broken. A plain Kubernetes concept was. Charvi's tech lead said something that changed how Charvi learnt the platform: "OpenShift is Kubernetes first. Learn the Kubernetes objects and half of OpenShift explains itself."

![Map of this topic. A black header node reads Kubernetes concepts used by OpenShift and points to six parts. Same engine, OpenShift is Kubernetes. Pods and Deployments, what actually runs. Labels and Services, Charvi's 503 page. Config and secrets, ConfigMap and Secret. Desired state, controllers do the work. Interview questions, what they ask.](../images/openshift-kubernetes-concepts-used-by-openshift/1796033465212-499869234.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. OpenShift Is Kubernetes Underneath

> 💡 **In one line**
> 
> OpenShift Container Platform is a Kubernetes distribution: every cluster runs a real Kubernetes control plane, so Pods, Deployments, Services, ConfigMaps, Secrets and Namespaces behave exactly as they do upstream, and OpenShift adds its own objects next to them.

Each OpenShift release is built on a specific Kubernetes release. OpenShift 4.20, for example, is based on Kubernetes 1.33. There is one API server, and it serves both the standard Kubernetes API groups such as `apps/v1` and the OpenShift groups such as `route.openshift.io`, `build.openshift.io` and `image.openshift.io`.

```bash
oc version
oc api-resources --api-group=route.openshift.io
```

*The first command shows which Kubernetes version your cluster runs. The second proves that Route is just another API resource on the same server.*

On an OpenShift 4.20 cluster the output looks like this; your versions will differ.

```plaintext
Client Version: 4.20.4
Kustomize Version: v5.6.0
Server Version: 4.20.4
Kubernetes Version: v1.33.5
NAME     SHORTNAMES   APIVERSION              NAMESPACED   KIND
routes                route.openshift.io/v1   true         Route
```

That is the key mental model for this whole course. OpenShift adds new nouns like Route and BuildConfig. It does not change the meaning of the old ones.

---

## 2. Pods: What Actually Runs

A **Pod** is the smallest thing Kubernetes runs: one or more containers that share a network address and storage volumes and always land on the same node. On OpenShift the container runtime is **CRI-O**, and the nodes run Red Hat Enterprise Linux CoreOS, but the Pod object is identical to upstream Kubernetes.

Pods are disposable. A node drain, a new release or a crash replaces them with new pods that have new names and new IP addresses. That is why you almost never create a bare Pod. You create something that manages pods for you.

> **Note**
> 
> One OpenShift difference shows up here. By default, pods run under the `restricted-v2` Security Context Constraint, which starts containers as a random high user ID instead of root. Images that insist on running as root, or on writing to root owned folders, fail on OpenShift even though they worked on a laptop.

---

## 3. Deployments and ReplicaSets

A **Deployment** says how many copies of a pod template you want and how to roll out a new version. It creates a **ReplicaSet** for each version, and the ReplicaSet keeps the right number of pods alive. This is the manifest Charvi wrote for the tracker.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tracker
  namespace: parcel-dev
  labels:
    app: tracker
spec:
  replicas: 3
  selector:
    matchLabels:
      app: tracker
  template:
    metadata:
      labels:
        app: tracker
    spec:
      containers:
        - name: tracker
          image: quay.io/example/parcel-tracker:3.2.0
          ports:
            - name: http
              containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
          resources:
            requests:
              cpu: 250m
              memory: 384Mi
            limits:
              memory: 768Mi
          securityContext:
            allowPrivilegeEscalation: false
            runAsNonRoot: true
            capabilities:
              drop:
                - ALL
```

*deployment.yaml: three replicas, a readiness probe, resource requests and a security context that fits OpenShift's restricted-v2 rules.*

- **selector.matchLabels:** how the Deployment finds its own pods. It must match the labels in the template.
- **readinessProbe:** a pod only receives traffic after `/healthz` answers. This matters again in section 4.
- **resources:** requests reserve capacity for scheduling; the memory limit stops one pod eating a whole node.
- **securityContext:** no root, no privilege escalation and no extra Linux capabilities, which is what OpenShift expects.

You may also meet **DeploymentConfig**, an older OpenShift only object. Red Hat deprecated it in OpenShift 4.14. Existing ones still run, but new work should use the standard Deployment.

---

## 4. Labels, Selectors and Services

Labels are key value tags on objects, such as `app: tracker`. A selector is a query over labels. Almost every link between Kubernetes objects is a selector, and it fails silently: if nothing matches, nothing errors, it just finds zero pods.

A **Service** gives a changing set of pods one stable name and virtual IP inside the cluster. On OpenShift, a **Route** then gives that Service a public hostname. Here is the corrected pair.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: tracker
  namespace: parcel-dev
spec:
  selector:
    app: tracker
  ports:
    - name: http
      port: 8080
      targetPort: http
---
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: tracker
  namespace: parcel-dev
spec:
  to:
    kind: Service
    name: tracker
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

*service-route.yaml: the Service selects app: tracker; the Route is the OpenShift object on top and points at the Service by name.*

![Request path in two rows. Top row: a user sends HTTPS to the app host, the router pods running HAProxy ingress receive it, and the Route maps the host to a Service. Bottom row: the Service with selector app=tracker, highlighted in yellow, the EndpointSlice listing the IPs of ready pods, and finally the pods labelled app=tracker, shown in black.](../images/openshift-kubernetes-concepts-used-by-openshift/1796033466290-996696515.png)

*The Route is the only OpenShift object here. Everything below it is plain Kubernetes, and the selector is the link that broke for Charvi.*

The router reads the EndpointSlices behind a Service to find pod IPs. With a wrong selector there are no pod IPs, so the router shows its 503 page. This is how Charvi should have checked.

```bash
oc get pods -n parcel-dev --show-labels
oc get endpointslices -n parcel-dev -l kubernetes.io/service-name=tracker
```

With the broken selector, the output on Charvi's cluster looked like this. The empty EndpointSlice is the whole answer.

```plaintext
NAME                       READY   STATUS    RESTARTS   AGE   LABELS
tracker-7c9d8f6b4c-2mxkq   1/1     Running   0          41m   app=tracker,pod-template-hash=7c9d8f6b4c
tracker-7c9d8f6b4c-8pzvn   1/1     Running   0          41m   app=tracker,pod-template-hash=7c9d8f6b4c
tracker-7c9d8f6b4c-tw5hd   1/1     Running   0          41m   app=tracker,pod-template-hash=7c9d8f6b4c
NAME            ADDRESSTYPE   PORTS     ENDPOINTS   AGE
tracker-q8x4t   IPv4          <unset>   <unset>     41m
```

---

## 5. ConfigMaps and Secrets

A **ConfigMap** holds plain settings. A **Secret** holds sensitive values such as passwords and tokens. Both can reach a pod as environment variables or as mounted files, and both are standard Kubernetes objects on OpenShift.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: tracker-config
  namespace: parcel-dev
data:
  CARRIER_API_URL: https://carrier.example.com/v2
  LOG_LEVEL: info
---
apiVersion: v1
kind: Secret
metadata:
  name: tracker-db
  namespace: parcel-dev
type: Opaque
stringData:
  DB_PASSWORD: replace-me-in-the-cluster
```

*config.yaml: stringData lets you write the Secret value as plain text; the API server stores it base64 encoded.*

```bash
oc set env deployment/tracker --from=configmap/tracker-config -n parcel-dev
oc set env deployment/tracker --from=secret/tracker-db -n parcel-dev
```

*oc set env adds envFrom style references to the Deployment, which triggers a new rollout.*

Base64 is encoding, not encryption. Anyone who can read a Secret in a project can decode it, so RBAC on Secrets matters, and many teams add etcd encryption and an external secret store on top.

---

## 6. Namespaces, Service Accounts and RBAC

OpenShift wraps several Kubernetes ideas in friendlier forms. The table shows what stays the same and what OpenShift adds.

| Kubernetes concept | On OpenShift | What it means for you |
|---|---|---|
| Namespace | Project, a namespace with display name and request rules | oc new-project creates both; kubectl still sees a namespace |
| Ingress | Route, with Ingress still supported | Most teams use Routes; Ingress objects are turned into Routes |
| ServiceAccount | Same object, plus default builder and deployer accounts | Pipelines and pods authenticate the same way |
| RBAC Role and RoleBinding | Same objects, plus admin, edit and view used everywhere | oc policy add-role-to-user is a shortcut for a RoleBinding |
| Pod Security Admission | Works alongside Security Context Constraints | restricted-v2 SCC is the default for normal pods |
| Container image | ImageStream adds a tracked pointer to images | Optional; plain image references in Deployments work |

---

## 7. Desired State and Controllers

Every object above follows the same life cycle. You declare what you want, the API server stores it, and controllers keep working until reality matches. Nothing in OpenShift skips this loop, including Routes and builds.

![Life of a Deployment in two rows. Top row: oc apply sends a Deployment that wants 3 pods, the API server saves it to etcd, highlighted in yellow, and the Deployment controller makes a ReplicaSet. Bottom row: the ReplicaSet controller makes 3 pods, the scheduler picks nodes for them, highlighted in yellow, and finally the kubelet and CRI-O start the containers, shown in black.](../images/openshift-kubernetes-concepts-used-by-openshift/1796033467258-207586969.png)

*You only talk to the API server. Controllers, the scheduler and the kubelet do the rest.*

#### Charvi's migration, replayed properly

1. **Apply the plain Kubernetes objects first:** `oc apply -f config.yaml -f deployment.yaml`.
2. **Wait for real readiness:** `oc rollout status deployment/tracker -n parcel-dev`.
3. **Apply the Service and check it found pods:** the EndpointSlice must list three pod IPs before anything else.
4. **Only then add the OpenShift layer:** apply the Route and open its host with `oc get route tracker`.
5. **Load test briefly:** 500 requests through the Route, all answered in under 120 ms.

> 💡 **What changed**
> 
> Charvi stopped debugging from the top of the stack. Checking Deployment, then Service endpoints, then Route turned a two hour mystery into a three minute check. The tracker went live on Friday of the same sprint, and the two old virtual machines were switched off the following week.

---

## 8. Common Myths

**✅ Pros**

- Reality: Pods, Deployments and Services behave exactly as in upstream Kubernetes.
- Reality: kubectl works against OpenShift because there is one standard API server.
- Reality: Deployment is the default today; DeploymentConfig is deprecated.
- Reality: Secrets are only base64 encoded and need RBAC and encryption to stay safe.

**❌ Cons**

- Myth: OpenShift changes how core Kubernetes objects work.
- Myth: OpenShift runs its own separate API next to Kubernetes.
- Myth: you must use DeploymentConfig on OpenShift.
- Myth: a Secret is encrypted just because it is a Secret.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Service selector does not match pod labels | Route shows Application is not available | Compare --show-labels with the selector and check EndpointSlices |
| Image that must run as root | Pod fails under restricted-v2 SCC | Use a non root image that works with a random UID |
| No readiness probe | Traffic reaches pods that are still starting | Add a readiness probe on a real health path |
| Secret values committed to Git | Passwords leak with the repository | Create Secrets in the cluster or use an external secret store |
| Debugging the Route first | Hours spent on the wrong layer | Check Deployment, then Service, then Route |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How is OpenShift related to Kubernetes? | A Kubernetes distribution with one API server, extra API groups and opinions |
| Deployment or DeploymentConfig? | Deployment; DeploymentConfig deprecated since 4.14 |
| How does a Service find pods? | Label selector, EndpointSlices with ready pod IPs |
| Route returns 503 but pods run. Why? | Selector mismatch, failing readiness, wrong target port |
| Is a Secret encrypted? | Base64 only, protect with RBAC and etcd encryption |

#### A weak answer and a strong one

> OpenShift is Red Hat's version of Kubernetes with a nicer UI.

> OpenShift is a Kubernetes distribution. Pods, Deployments, Services, ConfigMaps and Secrets work exactly as upstream, and OpenShift adds objects like Routes, BuildConfigs and ImageStreams on the same API server, plus stricter defaults like the restricted-v2 SCC. When a Route showed 503 with healthy pods, I checked the Service EndpointSlices, found a selector mismatch and fixed the label.

The strong answer separates the shared Kubernetes core from the OpenShift additions and proves it with a real debugging path.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox or OpenShift Local and spend about 30 minutes.

- **Apply:** the three YAML files from this lesson with your own project name and a public image such as `registry.access.redhat.com/ubi9/httpd-24`.
- **Break it:** change the Service selector to `app: wrong` and open the Route. Note the 503 page.
- **Diagnose:** run `oc get endpointslices -l kubernetes.io/service-name=tracker` and see the empty slice.
- **Fix and watch:** restore the selector and run the same command until three pod IPs appear.

---

## 12. Key Takeaways

- OpenShift is Kubernetes underneath, with extra objects on the same API server.
- Pods, Deployments, ReplicaSets, Services, ConfigMaps and Secrets behave exactly as upstream.
- Labels and selectors link objects, and a mismatch fails silently.
- Use Deployment for new work; DeploymentConfig is deprecated.
- Debug from the bottom up: pods, then Service endpoints, then the Route.
- Next up is **OpenShift CLI (oc)**, which shows how to drive all of these objects from the command line, safely and repeatably.
