# Ingress Controller

*Kubernetes › Ingress*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-ingress-controller

Vanya was an SRE at a logistics company in Gurugram whose delivery rider app talked to 14 web services behind one Ingress. The community ingress-nginx project had been retired in March 2026, so the team planned a move to Traefik. Vanya installed it with Helm on a Tuesday, moved the Ingress objects over, and everything worked. The Helm chart defaults were left as they were, which meant one controller Pod.

Two weeks later the EKS node group got its monthly upgrade. The node running that single Traefik Pod was drained at 11:40 AM, in the middle of the lunch rush. The new Pod landed on a fresh node, pulled its image, and waited for the network load balancer health checks to pass. For about 6 minutes every request returned an error. Around 3,800 riders could not mark orders as picked up, and the support team took 900 calls by the afternoon.

Nothing in the Ingress rules was wrong. The weak point was the thing that reads them. This lesson is about that thing.

![Map of this topic. A black header node named Ingress Controller points to six parts in a dashed box. What a controller is, Pods that read rules. How it works, watch, build, route. Two kinds, proxy or cloud balancer. IngressClass, who handles which. Install and harden, Helm, replicas and PDB. And interview questions, what they really ask.](../images/kubernetes-ingress-controller/1796029014027-165452053.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Ingress Controller Is

> 💡 **In one line**
> 
> An Ingress controller is a program running in or alongside the cluster that watches Ingress objects through the Kubernetes API and turns their host, path and TLS rules into a working HTTP load balancer, either its own proxy Pods or a cloud load balancer it configures.

Kubernetes ships controllers for Deployments, ReplicaSets, Jobs and EndpointSlices inside kube-controller-manager. It does **not** ship an Ingress controller. You choose one and install it, and until you do, every Ingress object is just text stored in etcd.

Most controllers are an ordinary Deployment. The Pods run a reverse proxy such as Envoy, HAProxy, NGINX or Traefik, plus a small piece of code that talks to the API server. Because they are normal Pods, everything you know about Deployments applies: replicas, probes, resource requests, Pod disruption budgets. Vanya's outage was a Deployment problem, not an Ingress problem.

> If the Ingress is the rule sheet, the controller is the receptionist. One receptionist on a lunch break means nobody gets in.

---

## 2. How a Controller Works Inside

Every Ingress controller runs the same watch and reconcile loop that the rest of Kubernetes uses.

![How an Ingress controller works. The API server with Ingress objects, Services and Secrets, and the EndpointSlices with live Pod IPs, both feed the controller, which watches only its own IngressClass, highlighted in yellow. The controller builds proxy config with hosts, paths and certificates, also yellow. From there the proxy routes requests straight to Pod IPs, shown in black, and the controller writes the Ingress status with the load balancer address.](../images/kubernetes-ingress-controller/1796029014822-920531095.png)

*Watch, build config, route traffic, report status. The loop runs every time something changes.*

- **Watch:** it lists and watches Ingress, IngressClass, Service, EndpointSlice and Secret objects. It needs RBAC permission for each, which the Helm chart creates.
- **Filter:** it keeps only Ingresses whose class belongs to it, so two controllers can live in one cluster.
- **Build:** it turns rules into proxy configuration: routes, upstream Pod IPs and TLS certificates. Traefik and Envoy based controllers apply changes in memory without restarting.
- **Route:** most proxy controllers send traffic straight to Pod IPs from EndpointSlices, skipping the Service ClusterIP and kube-proxy.
- **Report:** it writes its public address into `status.loadBalancer` of each Ingress, which is the ADDRESS column you see in kubectl.

```bash
kubectl auth can-i watch endpointslices.discovery.k8s.io --as=system:serviceaccount:traefik:traefik
```

*When a controller ignores your Ingress, check that its service account can read what it needs.*

```plaintext
yes
```

---

## 3. Two Kinds of Controllers

Controllers fall into two families, and the difference decides where your traffic actually flows.

![Two kinds of Ingress controllers in two rows. First row: a black proxy controller node, such as Traefik, HAProxy or NGINX. Then a cloud load balancer that forwards to proxy Pods. Then the proxy Pods in yellow, which route to app Pods. Second row: a black cloud controller node, the AWS Load Balancer Controller. It programs an ALB with rules from the Ingress. Then the ALB in yellow sends traffic to Pod IPs directly.](../images/kubernetes-ingress-controller/1796029015451-872074022.png)

*A proxy controller sits in the traffic path. A cloud controller only configures a load balancer that does.*

| Controller | Where traffic flows | Notes |
|---|---|---|
| Traefik | Through Traefik Pods in your cluster | Dynamic config without reloads, class usually traefik |
| HAProxy Kubernetes Ingress Controller | Through HAProxy Pods | Mature proxy, strong TCP and HTTP tuning |
| F5 NGINX Ingress Controller | Through NGINX Pods | Maintained by F5, a separate project from the retired community ingress-nginx |
| AWS Load Balancer Controller | Through an AWS ALB outside the cluster | Class alb, targets Pod IPs in ip mode |
| GKE Ingress | Through a Google Cloud Application Load Balancer | Built into GKE, class gce |

A proxy controller works the same on any cloud or on bare metal, and you control its version and config. A cloud controller moves the data path out of the cluster, so there are no proxy Pods to scale, but features and pricing follow the cloud provider. Many teams run both: a cloud ALB for public traffic and a proxy controller for internal tools.

> **Note**
> 
> The community ingress-nginx controller, the one with the class `nginx` in countless tutorials, was retired in March 2026 and gets no more security fixes. If a cluster still runs it, plan a move to a maintained Ingress controller or to a Gateway API implementation.

---

## 4. IngressClass: Who Handles What

An **IngressClass** object names a controller. An Ingress points at a class with `spec.ingressClassName`, and only the controller behind that class acts on it.

```yaml
apiVersion: networking.k8s.io/v1
kind: IngressClass
metadata:
  name: traefik
  annotations:
    ingressclass.kubernetes.io/is-default-class: "true"
spec:
  controller: traefik.io/ingress-controller
```

*The Traefik Helm chart creates this for you. The annotation makes it the default for Ingresses with no class.*

```bash
kubectl get ingressclass
```

```plaintext
NAME      CONTROLLER                      PARAMETERS   AGE
alb       ingress.k8s.aws/alb             <none>       210d
traefik   traefik.io/ingress-controller   <none>       14d
```

*Output from Vanya's cluster, which runs both a cloud controller and a proxy controller; your list will differ.*

- **spec.controller:** a string the controller recognises as its own. You do not choose it; the controller's docs give it.
- **Default class:** only one class should carry the default annotation. With two defaults, new Ingresses without a class are rejected.
- **Old annotation:** `kubernetes.io/ingress.class` is the deprecated way to pick a class. Use `ingressClassName` in new manifests.

---

## 5. Installing a Controller With Helm

Here is the values file Vanya should have used on day one. Check key names against the Traefik chart version you pin with `--version`, because chart values change between major versions.

```yaml
deployment:
  replicas: 3
podDisruptionBudget:
  enabled: true
  minAvailable: 2
ingressClass:
  enabled: true
  isDefaultClass: true
resources:
  requests:
    cpu: 250m
    memory: 256Mi
  limits:
    memory: 512Mi
topologySpreadConstraints:
  - maxSkew: 1
    topologyKey: topology.kubernetes.io/zone
    whenUnsatisfiable: DoNotSchedule
    labelSelector:
      matchLabels:
        app.kubernetes.io/name: traefik
service:
  annotations:
    service.beta.kubernetes.io/aws-load-balancer-type: external
    service.beta.kubernetes.io/aws-load-balancer-nlb-target-type: ip
    service.beta.kubernetes.io/aws-load-balancer-scheme: internet-facing
```

*traefik-values.yaml*

- **replicas and PDB:** three Pods, and a disruption budget that never lets a drain take more than one away at a time.
- **topologySpreadConstraints:** one Pod per availability zone, so losing a zone or a node never removes all of them.
- **resources:** requests so the scheduler places the Pods properly, and a memory limit so a leak cannot eat the node.
- **service annotations:** with the AWS Load Balancer Controller installed, these create one internet facing network load balancer that sends traffic straight to the Traefik Pod IPs.

```bash
helm repo add traefik https://traefik.github.io/charts
helm repo update
helm upgrade --install traefik traefik/traefik -n traefik --create-namespace -f traefik-values.yaml
kubectl get pods -n traefik -o custom-columns=NAME:.metadata.name,STATUS:.status.phase,NODE:.spec.nodeName
kubectl get pdb -n traefik
```

```plaintext
NAME                       STATUS    NODE
traefik-6f8b9d7c54-2xkqp   Running   ip-10-0-21-37.ap-south-1.compute.internal
traefik-6f8b9d7c54-h7vnm   Running   ip-10-0-45-112.ap-south-1.compute.internal
traefik-6f8b9d7c54-q9tzr   Running   ip-10-0-78-9.ap-south-1.compute.internal
NAME      MIN AVAILABLE   MAX UNAVAILABLE   ALLOWED DISRUPTIONS   AGE
traefik   2               N/A               1                     3m
```

*Three Pods on nodes in three different subnets, one per zone, and one disruption allowed. Output from an EKS cluster in Mumbai; your names will differ.*

---

## 6. Vanya's Cutover, Replayed Properly

After the incident review, Vanya redid the setup and tested it the hard way before the next upgrade window.

1. **Scale and spread:** three replicas across three zones with the values file above.
2. **Protect from drains:** a PodDisruptionBudget with `minAvailable: 2`.
3. **Check the class:** every Ingress sets `ingressClassName: traefik`, and only one class is default.
4. **Run a probe:** a script hits the health URL five times a second for five minutes.
5. **Drain a node on purpose:** while the probe runs, drain the node holding one Traefik Pod.
6. **Watch the numbers:** zero failed requests means the next node upgrade is safe.

```bash
#!/usr/bin/env bash
set -uo pipefail

url="${1:?usage: probe.sh URL}"
ok=0
fail=0
end=$((SECONDS + 300))

while (( SECONDS < end )); do
  code=$(curl -s -o /dev/null -m 2 -w '%{http_code}' "$url") || true
  if [[ "$code" == "200" ]]; then
    ok=$((ok + 1))
  else
    fail=$((fail + 1))
  fi
  sleep 0.2
done

echo "ok=$ok failed=$fail"
```

*probe.sh counts good and bad responses for five minutes.*

```bash
kubectl drain ip-10-0-21-37.ap-south-1.compute.internal --ignore-daemonsets --delete-emptydir-data
```

*Run in a second terminal while probe.sh is running.*

```plaintext
ok=1418 failed=0
```

The next monthly upgrade replaced every node in the group during the lunch rush. The riders never noticed, and the support team had a normal day.

> 💡 **What changed**
> 
> The routing rules stayed exactly the same. Vanya started treating the Ingress controller as the most important Deployment in the cluster, because every external request passes through it. It got the replicas, spread, budget and drain test that any critical service deserves.

---

## 7. Common Myths

**✅ Pros**

- Reality: Kubernetes ships no Ingress controller; you install and run one.
- Reality: a controller is usually a Deployment and needs replicas and a PDB like any critical app.
- Reality: several controllers can share a cluster, each owning its own IngressClass.
- Reality: the Ingress API is still supported, even though the community ingress-nginx project is retired.

**❌ Cons**

- Myth: the Ingress controller is part of the control plane, like the scheduler.
- Myth: chart defaults are production ready, so one replica is fine.
- Myth: a cluster can only have one Ingress controller.
- Myth: ingress-nginx retiring means Ingress objects stop working.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running one controller replica | A node drain takes all external traffic down | Run at least two or three replicas across zones |
| No PodDisruptionBudget | A drain can evict every controller Pod at once | Set minAvailable so one Pod always stays |
| Two default IngressClasses | New Ingresses without a class are rejected | Mark exactly one class as default |
| Installing from a moving main branch URL | The next apply pulls an untested version | Pin a Helm chart version and upgrade on purpose |
| Staying on a retired controller | No security fixes for the most exposed component | Move to a maintained controller or the Gateway API |

---

## 9. Interview Questions on This Topic

Interviewers like this topic because it shows whether you understand what really serves traffic.

| Question | What a strong answer includes |
|---|---|
| What is an Ingress controller? | A program that watches Ingress objects and runs or configures the load balancer |
| Does Kubernetes include one? | No; you install one, such as Traefik, HAProxy, F5 NGINX or a cloud controller |
| What is an IngressClass? | An object naming a controller; Ingresses choose it with ingressClassName |
| Proxy controller vs cloud controller? | Proxy Pods in the data path versus a cloud load balancer configured from outside |
| How do you make it highly available? | Replicas across zones, PDB, resource requests, pinned versions, drain tests |

#### A weak answer and a strong one

> The Ingress controller is nginx. You install it and it handles the Ingress.

> An Ingress controller watches Ingress, Service and EndpointSlice objects for its IngressClass and turns them into a running load balancer. Proxy controllers like Traefik or HAProxy run as a Deployment in the data path, while the AWS Load Balancer Controller configures an ALB instead. Because every request passes through it, we run three replicas across zones with a PodDisruptionBudget, and we drain test it before node upgrades after a single replica once cost us six minutes of errors.

The strong answer explains the loop, separates the two families and shows production judgement from a real incident.

---

## 10. Try This Today

On a free kind cluster, about 20 minutes, see a controller react to drains.

```bash
kind create cluster --name ctrl-lab
helm repo add traefik https://traefik.github.io/charts
helm install traefik traefik/traefik -n traefik --create-namespace --set deployment.replicas=2 --set podDisruptionBudget.enabled=true --set podDisruptionBudget.minAvailable=1
kubectl get ingressclass
kubectl get pods -n traefik
kubectl get pdb -n traefik
```

- **Look:** at the IngressClass the chart created and note its controller string.
- **Then:** delete one Traefik Pod and watch the Deployment replace it with `kubectl get pods -n traefik -w`.
- **Finally:** run `helm get values traefik -n traefik` to see what you changed from the defaults, then `kind delete cluster --name ctrl-lab`.

---

## 11. Key Takeaways

- An Ingress controller watches Ingress objects and turns their rules into a working load balancer.
- Kubernetes ships none; you install one such as Traefik, HAProxy, F5 NGINX or a cloud controller.
- IngressClass links an Ingress to its controller through ingressClassName.
- Proxy controllers sit in the traffic path, so give them replicas, zone spread and a PodDisruptionBudget.
- The community ingress-nginx is retired, so pick a maintained controller or the Gateway API.
- Next up is **Path-Based Routing**, which goes deeper into sending different URL paths to different Services and the rewrite rules that come with it.
