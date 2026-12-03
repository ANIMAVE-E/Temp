# OpenShift Service Mesh

*OpenShift › Service Mesh*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openshift-service-mesh

Saanvi was the platform engineer at an insurance tech company in Gurugram. The claims product ran as 35 microservices on OpenShift, written in Java, Node.js and Go by six different teams. Every Monday morning, when agents uploaded the weekend's claims, the p99 response time of the claim submit API jumped from 400 milliseconds to over 6 seconds. One request touched seven services, and nobody could say which hop was slow. Each team swore it was someone else.

Then the compliance team added a second problem. An audit finding said traffic between services inside the cluster was plain HTTP, and it had to be encrypted before the next review in 10 weeks. The teams estimated three weeks each to add TLS libraries, certificates and rotation to their services. That was 18 team weeks of work nobody had planned, and the Monday slowness would still be there at the end of it.

Saanvi's manager asked a fair question: is there a way to get encryption and visibility for all 35 services without touching 35 codebases? There is, and on OpenShift it is called OpenShift Service Mesh.

![Map of this topic. A black header node, OpenShift Service Mesh, points to six parts in two rows. The idea, network logic out of code. Installing it, with the operator and the Istio and IstioCNI resources. Why teams add it, mTLS, retries and visibility. Joining apps, with labels and sidecars. The parts, control plane and data plane. Interview questions, what they really ask.](../images/openshift-openshift-service-mesh/1796031551549-334404025.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OpenShift Service Mesh Is

> 💡 **In one line**
> 
> OpenShift Service Mesh is Red Hat's supported build of Istio for OpenShift: it puts a small proxy next to every app pod, and those proxies handle encryption, routing, retries and telemetry for service to service traffic, so application code does not have to.

A **service mesh** is a dedicated layer for the calls services make to each other. Instead of every team writing its own TLS setup, retry loop and metrics code, the mesh adds an **Envoy** proxy, called a *sidecar*, into each pod. All traffic in and out of the app goes through that proxy. A central control plane tells every proxy what to do.

**OpenShift Service Mesh 3** is the current major version. It is installed with an operator from OperatorHub, it follows upstream Istio closely, and it is part of the OpenShift subscription. You will study Istio and Envoy themselves in the next two topics. This topic is about the OpenShift product: what it adds, how to install it and how apps join it.

---

## 2. Why Teams Add a Mesh

A mesh is not free. It adds a proxy to every pod and a new system to operate. Teams add one when the same networking problem shows up in many services at once, which is exactly Saanvi's situation.

| Problem without a mesh | What the mesh gives you | Where you configure it |
|---|---|---|
| Service to service traffic is plain HTTP | Automatic mutual TLS with certificates rotated for you | PeerAuthentication |
| Any pod can call any service | Allow and deny rules based on workload identity | AuthorizationPolicy |
| No idea which hop is slow | Per call metrics, a live traffic graph and traces | Kiali, Prometheus, Tempo |
| Every team writes its own retries | Retries and timeouts set per route | VirtualService |
| Releases go to 100% of users at once | Weighted traffic splitting and canaries | VirtualService and DestinationRule |
| Outside calls to vendors are invisible | Egress traffic listed and controlled | ServiceEntry |

The key word is *consistent*. Java and Go teams get the same encryption, metrics and retry behaviour, because the proxy does the work.

---

## 3. The Parts: Control Plane and Data Plane

Every Istio based mesh has two halves. The **control plane** decides; the **data plane** carries traffic.

![Architecture of OpenShift Service Mesh 3. At the top, the Service Mesh 3 operator, in grey, watches the Istio and IstioCNI resources. It runs istiod, in yellow, which handles config, certificates and discovery, and the istio-cni node agent, which sets up traffic redirect on each node. istiod sends config and certificates to two Envoy sidecars, one in the claims-api pod and one in the policy-svc pod. The two sidecars talk to each other over mTLS. The sidecar group feeds Kiali and Prometheus, shown in black, for the graph, metrics and traces.](../images/openshift-openshift-service-mesh/1796031553025-158092756.png)

*The operator runs the control plane. istiod programs every sidecar, and the sidecars carry the real traffic.*

- **Service Mesh 3 operator:** installed from OperatorHub as `servicemeshoperator3`. It watches two custom resources and creates everything else.
- **Istio resource:** a cluster scoped object, usually named `default`, that describes the control plane. The operator turns it into an `istiod` deployment in the namespace you choose.
- **istiod:** the control plane. It watches Services and pods, works out routes, issues a certificate to every workload and pushes config to each proxy.
- **IstioCNI resource:** runs the `istio-cni-node` DaemonSet. On OpenShift this is required, because it sets up the traffic redirect for each pod without giving app pods extra privileges.
- **Envoy sidecars:** the data plane. One `istio-proxy` container per pod, injected automatically.
- **Observability add ons:** Kiali for the graph, OpenShift user workload monitoring for metrics and the Red Hat build of Tempo with OpenTelemetry for traces. Each is installed with its own operator.

---

## 4. Service Mesh 3 Compared With Service Mesh 2

Many clusters still run Service Mesh 2.x, and many blog posts describe it. The two versions are installed and managed quite differently, so check which one you are reading about.

| Area | Service Mesh 2.x | Service Mesh 3 |
|---|---|---|
| Base | Maistra, a Red Hat fork of Istio | Upstream Istio through the Sail operator |
| Control plane resource | ServiceMeshControlPlane | Istio, plus IstioCNI |
| Which namespaces join | ServiceMeshMemberRoll lists them | Namespace labels, scoped with discoverySelectors |
| Sidecar injection | Annotation on each pod template | Namespace label, like upstream Istio |
| Kiali and tracing | Bundled and configured by the control plane | Installed and configured separately |
| Upgrades | Operator upgrades the fork | In place or revision based canary upgrades |

> **Note**
> 
> There is no automatic in place conversion from 2.x to 3. Red Hat documents a migration path where both control planes run side by side and workloads move namespace by namespace. Plan it like a project, not a patch.

---

## 5. Installing Service Mesh 3

Saanvi's cluster was OpenShift 4.18 on VMware. You can install the operator from the web console under *Operators* then *OperatorHub*, but a Subscription in Git is easier to review and repeat.

```yaml
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: servicemeshoperator3
  namespace: openshift-operators
spec:
  channel: stable
  installPlanApproval: Manual
  name: servicemeshoperator3
  source: redhat-operators
  sourceNamespace: openshift-marketplace
```

*Subscribes to the Service Mesh 3 operator in all namespaces. Manual approval means upgrades wait for a human to approve the InstallPlan.*

Once the operator is running, create the two namespaces and then the two resources that describe the mesh.

```yaml
apiVersion: sailoperator.io/v1
kind: Istio
metadata:
  name: default
spec:
  namespace: istio-system
  updateStrategy:
    type: InPlace
  values:
    meshConfig:
      discoverySelectors:
        - matchLabels:
            istio-discovery: enabled
---
apiVersion: sailoperator.io/v1
kind: IstioCNI
metadata:
  name: default
spec:
  namespace: istio-cni
```

*One Istio control plane named default and one IstioCNI. discoverySelectors limits the mesh to namespaces with the label istio-discovery=enabled, instead of watching the whole cluster.*

```bash
oc apply -f servicemesh-subscription.yaml
oc create namespace istio-system
oc create namespace istio-cni
oc label namespace istio-system istio-discovery=enabled
oc apply -f istio.yaml
oc wait --for=condition=Ready istio/default --timeout=5m
oc get istio
oc get istiocni
oc get pods -n istio-system
```

*The control plane namespace also needs the discovery label, or istiod will not see itself.*

On a cluster like Saanvi's the output looks like this; your versions and pod names will differ.

```plaintext
istio.sailoperator.io/default condition met
NAME      REVISIONS   READY   IN USE   ACTIVE REVISION   STATUS    VERSION   AGE
default   1           1       0        default           Healthy   v1.27.3   58s
NAME      READY   STATUS    VERSION   AGE
default   True    Healthy   v1.27.3   61s
NAME                      READY   STATUS    RESTARTS   AGE
istiod-7d9c6b8f5d-q2lmx   1/1     Running   0          55s
```

`IN USE 0` is expected: no workload is using this control plane yet. Without `spec.version` the operator installs its default Istio version. Many teams pin a version from the operator's release notes so upgrades happen only when they choose.

---

## 6. Bringing Apps Into the Mesh

Because the Istio resource is named `default`, the familiar upstream label works. A namespace joins in three steps: make it visible to istiod, turn on injection and restart the pods so they get a sidecar.

```bash
oc label namespace claims istio-discovery=enabled istio-injection=enabled
oc -n claims rollout restart deployment
oc -n claims get pods
```

*Existing pods never get a sidecar on their own. The restart creates new pods, and the injection webhook adds the proxy.*

```plaintext
NAME                          READY   STATUS    RESTARTS   AGE
claims-api-6f7b9d8c4-8kq2w    2/2     Running   0          41s
doc-ocr-5c8d7f6b9-zt5nh       2/2     Running   0          39s
policy-svc-7b6c5d9f8-mx4rp    2/2     Running   0          40s
```

`2/2` means the app container and the `istio-proxy` container are both ready. If a pod still shows `1/1`, it was not restarted or the namespace label is missing.

![Path of one call through the mesh. First row: the claims-api app calls policy-svc on port 8080. Its own sidecar, in yellow, picks a healthy pod and adds a retry. The call crosses the network encrypted with mTLS. Second row: the policy-svc sidecar, in yellow, checks the caller's identity and policy, then hands the request to the policy-svc app, shown in black, as plain HTTP inside the same pod.](../images/openshift-openshift-service-mesh/1796031554070-31881864.png)

*The apps still speak plain HTTP. The two sidecars do the encryption, routing and checks in between.*

#### Seeing the traffic

Kiali is installed with the Kiali operator provided by Red Hat. In Service Mesh 3 it reads metrics from OpenShift monitoring through the Thanos querier, so user workload monitoring must be on and scraping istiod and the sidecars.

```yaml
apiVersion: kiali.io/v1alpha1
kind: Kiali
metadata:
  name: kiali
  namespace: istio-system
spec:
  external_services:
    prometheus:
      auth:
        type: bearer
        use_kiali_token: true
      thanos_proxy:
        enabled: true
      url: https://thanos-querier.openshift-monitoring.svc.cluster.local:9091
```

*A minimal Kiali that reads mesh metrics from OpenShift monitoring using Kiali's own service account token, which needs the cluster-monitoring-view role.*

---

## 7. Saanvi's Rollout, Done Properly

Saanvi did not flip the whole company into the mesh on one Friday. The plan took two weeks.

1. **Install in staging first:** operator, Istio, IstioCNI, Kiali and user workload monitoring.
2. **Join one namespace:** the `claims` namespace with 7 services, restarted during a quiet hour.
3. **Watch, do not enforce:** mTLS stays in the default PERMISSIVE mode, so unmeshed callers keep working.
4. **Find the slow hop:** the Kiali graph and traces showed `doc-ocr` calling an outside OCR vendor with no timeout. Monday p99 on that edge was 5.8 seconds.
5. **Fix it in config:** a 2 second timeout and one retry on that route, set in a VirtualService. No code change.
6. **Go STRICT:** once Kiali showed a lock icon on every edge, a STRICT PeerAuthentication per namespace.

```yaml
apiVersion: security.istio.io/v1
kind: PeerAuthentication
metadata:
  name: default
  namespace: claims
spec:
  mtls:
    mode: STRICT
```

*After this, the claims namespace accepts only mutual TLS traffic from other sidecars.*

All 35 services were in the mesh in 11 working days. Monday p99 dropped to 700 milliseconds, and the audit finding was closed with a Kiali screenshot and the PeerAuthentication YAML instead of 18 team weeks of library work.

> 💡 **What changed**
> 
> The teams did not write a single line of TLS or retry code. Saanvi moved the network concerns out of 35 codebases and into one place that the platform team owns, reviews and can see.

---

## 8. Common Myths

**✅ Pros**

- Reality: the mesh solves cross cutting network problems; your app still needs good code and sensible timeouts.
- Reality: OpenShift Service Mesh 3 is upstream Istio with Red Hat support, so Istio docs mostly apply.
- Reality: each sidecar costs some CPU, memory and a little latency, so size and measure it.
- Reality: you can join namespaces one at a time and keep mTLS permissive during migration.

**❌ Cons**

- Myth: a service mesh fixes slow or buggy services by itself.
- Myth: Service Mesh is a Red Hat only product unrelated to Istio.
- Myth: sidecars are free and add no overhead.
- Myth: the mesh must be switched on for the whole cluster at once.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Labelling a namespace but not restarting pods | Pods stay at 1/1 with no sidecar | Run oc rollout restart after labelling |
| Following Service Mesh 2 docs on a 3 install | ServiceMeshMemberRoll does nothing | Check the version and use Istio and namespace labels |
| Skipping IstioCNI | Pods with sidecars fail to start or traffic is not redirected | Create the IstioCNI resource before joining apps |
| Turning on STRICT mTLS on day one | Calls from unmeshed pods are reset | Stay PERMISSIVE until Kiali shows every edge secured |
| Forgetting the discovery label on istio-system | istiod does not see its own namespace | Label the control plane namespace too |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a service mesh? | Sidecar proxies plus a control plane handling mTLS, routing and telemetry outside app code |
| How is OpenShift Service Mesh related to Istio? | Version 3 is upstream Istio installed by the Sail based operator with Red Hat support |
| How does a namespace join the mesh in version 3? | Discovery label, injection label, then restart pods to get sidecars |
| What does IstioCNI do? | Sets up pod traffic redirect at the node level so pods need no extra privileges |
| When would you not use a mesh? | Few services, tight latency budgets or no team to run it |

#### A weak answer and a strong one

> A service mesh is Istio. You install it and it secures your microservices.

> A mesh moves service to service concerns into Envoy sidecars controlled by istiod. On OpenShift I install the Service Mesh 3 operator, create the Istio and IstioCNI resources, scope it with discoverySelectors and join namespaces with labels and a rollout restart. In one project we used Kiali traces to find a vendor call with no timeout, fixed it with a VirtualService and then moved to STRICT mTLS for 35 services.

The strong answer names the real resources, shows the order of operations and ends with a result.

---

## 11. Try This Today

A full OpenShift cluster is heavy for a laptop, but Service Mesh 3 is Istio, so you can practise the same ideas for free in about 30 minutes.

- **Create a cluster:** install kind and run `kind create cluster --name mesh`.
- **Install Istio:** download istioctl from the Istio site and run `istioctl install --set profile=demo -y`.
- **Join a namespace:** `kubectl label namespace default istio-injection=enabled`, then deploy the Bookinfo sample from the Istio download folder.
- **Check the sidecars:** `kubectl get pods` should show `2/2` for every Bookinfo pod.
- **If you have more RAM:** OpenShift Local is free with a Red Hat developer account; install the Service Mesh 3 operator there and repeat the steps from this lesson.

---

## 12. Key Takeaways

- OpenShift Service Mesh 3 is Red Hat's supported Istio, installed with the servicemeshoperator3 operator.
- The Istio and IstioCNI resources describe the control plane; istiod programs Envoy sidecars in every meshed pod.
- Namespaces join with labels and a rollout restart; discoverySelectors keeps the mesh scoped.
- Version 3 drops ServiceMeshControlPlane and MemberRoll, so check which version any guide is written for.
- Start permissive, watch in Kiali, then enforce STRICT mTLS namespace by namespace.
- Next up is **Istio**, which opens up the engine underneath: istiod, the Istio resources you will write every day and the istioctl commands that debug them.
