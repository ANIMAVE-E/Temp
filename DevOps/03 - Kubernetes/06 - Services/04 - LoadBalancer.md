# LoadBalancer

*Kubernetes › Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-loadbalancer

Aarav was the only SRE at an edtech company in Pune that ran live classes and online exams for about 60,000 students. The exam API ran on an Amazon EKS cluster. Months earlier someone had exposed it as a NodePort Service on port 31080 and then created a load balancer by hand in the AWS console, pointing it at the IP addresses of four worker nodes. It worked, so nobody touched it again.

Then came a Sunday evening mock test. At 7:05 PM the cluster autoscaler replaced two nodes that had been running for months. The new nodes came up with new IP addresses, but the hand made load balancer still pointed at the old ones. Half of all requests went to machines that no longer existed. For 22 minutes students saw timeouts, and around 9,000 answer submissions failed. Aarav spent the next morning on a call with the founders explaining why a routine node change had broken exam night.

The real problem was simple. Kubernetes knew exactly which nodes and pods were alive, but the load balancer was managed outside Kubernetes, so nothing kept it in sync. This lesson is about the Service type that fixes exactly that.

![Map of this topic. A black header node reads LoadBalancer and points to six parts in a dashed box. What it is, a Service with a cloud LB. Cloud annotations, internal, NLB and subnets. How traffic flows, LB, node, kube-proxy and pod. Source IP and health, externalTrafficPolicy. Your first manifest, from pending to a real address. Interview questions, what they really ask.](../images/kubernetes-loadbalancer/1796028631389-627929848.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a LoadBalancer Service Is

> 💡 **In one line**
> 
> A LoadBalancer Service is a Kubernetes Service that asks the cloud provider to create a real external load balancer, points it at your cluster, and keeps it updated automatically as nodes and pods change.

You already know **ClusterIP**, which gives pods a stable virtual IP inside the cluster, and **NodePort**, which opens the same port on every node. `type: LoadBalancer` builds on top of both. Kubernetes still creates a ClusterIP and, by default, a NodePort. Then a controller talks to your cloud (AWS, Azure, Google Cloud and others) and creates a load balancer with a public or private address in front of them.

The important word is *automatically*. You never type a node IP anywhere. When a node joins, leaves or gets replaced, the controller updates the load balancer targets. When you delete the Service, the controller deletes the load balancer too.

> NodePort opens a door on every node. LoadBalancer puts a receptionist in front of all those doors and keeps the list of doors up to date.

---

## 2. How Traffic Reaches Your Pods

In the classic setup, the cloud load balancer sends traffic to the NodePort on your nodes, and kube-proxy forwards it to a ready pod, which may be on the same node or a different one.

![Traffic flow from top to bottom. Users on the internet call app.example.in on port 80. The cloud load balancer, such as an AWS NLB, Azure Load Balancer or Google Cloud load balancer, shown in black. It forwards to any healthy node where NodePort 31847 is open. kube-proxy rules on that node, shown in yellow, pick one ready pod. The request reaches the orders-api container in a pod on port 8080.](../images/kubernetes-loadbalancer/1796028632086-711185828.png)

*The load balancer only needs to know the nodes. kube-proxy finds the pod.*

Some setups skip the node hop. On EKS, the AWS Load Balancer Controller can register **pod IPs** directly as targets (IP target mode), because pods get real VPC addresses from the VPC CNI. GKE can do something similar with container native load balancing. Either way, Kubernetes keeps the target list correct for you.

#### Where LoadBalancer sits among the Service types

| Type | Reachable from | Address you get | Good for |
|---|---|---|---|
| ClusterIP | Inside the cluster only | Virtual IP like 10.100.42.17 | Service to service calls |
| NodePort | Anyone who can reach a node | NodeIP:30000 to 32767 | Labs, or behind your own LB |
| LoadBalancer | Internet or your VPC, as configured | Cloud LB hostname or IP | Exposing one TCP or UDP service |
| Ingress or Gateway | Internet, through one shared LB | One LB for many HTTP routes | Many HTTP services, host and path routing |

---

## 3. Who Actually Creates the Load Balancer

Kubernetes itself does not know how to build an AWS or Azure load balancer. A controller does that work. In managed clusters it is usually the **cloud controller manager** run by the provider. On EKS, most teams install the **AWS Load Balancer Controller**, which creates Network Load Balancers for Services and Application Load Balancers for Ingress.

![Control loop in two rows. First row: you apply a Service with type LoadBalancer, the API server stores the Service, and the load balancer controller, in yellow, sees a new Service. Second row: the controller makes a cloud API call to create the load balancer and its targets, in yellow. The Service status is updated with a hostname or IP. Finally EXTERNAL-IP, in black, shows in kubectl.](../images/kubernetes-loadbalancer/1796028632783-388629252.png)

*Like everything in Kubernetes, this is a control loop that keeps reality matching your YAML.*

The controller writes the result into the Service under `status.loadBalancer.ingress`. AWS gives a DNS *hostname*, while Azure and Google Cloud usually give an *IP address*. Until that field is filled, kubectl shows `<pending>`.

> **Note**
> 
> On a laptop cluster like minikube or kind, or on bare metal, there is no cloud to call. The Service stays at pending forever unless you add something like `minikube tunnel`, cloud-provider-kind or MetalLB to play the controller's role.

---

## 4. Your First LoadBalancer Service

Here is the Service Aarav wrote for the exam API on EKS, with the AWS Load Balancer Controller already installed in the cluster.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: orders-api
  namespace: prod
  annotations:
    service.beta.kubernetes.io/aws-load-balancer-type: external
    service.beta.kubernetes.io/aws-load-balancer-nlb-target-type: ip
    service.beta.kubernetes.io/aws-load-balancer-scheme: internet-facing
spec:
  type: LoadBalancer
  selector:
    app: orders-api
  ports:
    - name: http
      port: 80
      targetPort: 8080
      protocol: TCP
```

*The selector finds the pods, `port` is what the load balancer listens on, and `targetPort` is the container port.*

- **type: LoadBalancer:** the line that asks for a cloud load balancer.
- **aws-load-balancer-type: external:** hands this Service to the AWS Load Balancer Controller, which creates a Network Load Balancer.
- **nlb-target-type: ip:** registers pod IPs as targets instead of nodes, so there is no extra node hop.
- **scheme: internet-facing:** makes it public. With this controller the default is `internal`, reachable only inside the VPC.

```bash
kubectl apply -f orders-api-svc.yaml
kubectl get svc orders-api -n prod
```

On an EKS cluster in ap-south-1 the first output looks like this; your names and IPs will differ.

```plaintext
NAME         TYPE           CLUSTER-IP      EXTERNAL-IP   PORT(S)        AGE
orders-api   LoadBalancer   10.100.118.42   <pending>     80:31847/TCP   4s
```

About a minute later, the controller has created the NLB and written its DNS name back. Note the `80:31847`: port 80 on the load balancer and NodePort 31847 that Kubernetes allocated anyway.

```plaintext
NAME         TYPE           CLUSTER-IP      EXTERNAL-IP                                                                  PORT(S)        AGE
orders-api   LoadBalancer   10.100.118.42   k8s-prod-ordersap-5c2e8f1a9b-3d7e4a1c9f2b6e80.elb.ap-south-1.amazonaws.com   80:31847/TCP   70s
```

```bash
kubectl get svc orders-api -n prod -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'
kubectl describe svc orders-api -n prod | tail -4
```

*The jsonpath query prints just the hostname, handy for scripts and DNS records.*

```plaintext
Events:
  Type    Reason                  Age   From     Message
  ----    ------                  ----  ----     -------
  Normal  SuccessfullyReconciled  71s   service  Successfully reconciled
```

A new NLB can take two or three minutes before its DNS name resolves and targets pass health checks, so a failed `curl` in the first minute is normal. Aarav then pointed `exam-api.example.in` at that hostname with a CNAME record.

---

## 5. Cloud Specific Settings With Annotations

The Service spec is the same on every cloud, but details like internal or public, which subnets, or health check paths live in **annotations**. Each provider reads its own keys.

| Need | AWS (Load Balancer Controller) | Azure (AKS) | Google Cloud (GKE) |
|---|---|---|---|
| Private load balancer | aws-load-balancer-scheme: internal | azure-load-balancer-internal: "true" | networking.gke.io/load-balancer-type: "Internal" |
| Public load balancer | aws-load-balancer-scheme: internet-facing | Default | Default |
| Pick subnets | aws-load-balancer-subnets | azure-load-balancer-internal-subnet | networking.gke.io/internal-load-balancer-subnet |
| Typical address | DNS hostname | IP address | IP address |

The AWS and Azure keys above all start with `service.beta.kubernetes.io/`. Always check the current docs of your controller version, because these keys are provider specific and a typo is silently ignored.

#### Allow only certain clients

```yaml
spec:
  type: LoadBalancer
  loadBalancerSourceRanges:
    - 203.0.113.0/24
    - 198.51.100.10/32
```

*Only these CIDR ranges can reach the load balancer. The controller turns them into firewall or security group rules.*

You may see `spec.loadBalancerIP` in old blog posts. It has been deprecated since Kubernetes 1.24; use your provider's annotation for a static IP instead.

---

## 6. Source IPs, Health Checks and externalTrafficPolicy

When the load balancer sends traffic to nodes, one field decides how nodes treat it: `externalTrafficPolicy`.

| Setting | Which nodes receive traffic | Client source IP | Trade off |
|---|---|---|---|
| Cluster (default) | Every node, even without a local pod | Usually replaced by a node IP | Even spread, but an extra hop and lost client IP |
| Local | Only nodes with a ready local pod | Preserved | Real client IP, but uneven load if pods are unevenly placed |

With `Local`, Kubernetes allocates a `healthCheckNodePort`. The load balancer checks it, and only nodes that actually run a ready pod answer healthy. That is how traffic avoids nodes with nothing to serve.

> 💡 **Why the exam API needed the real client IP**
> 
> Aarav's team rate limits answer submissions per student IP to stop scripted cheating. With the default policy and node targets, every request looked like it came from a node, so the rate limiter would have blocked whole nodes. Preserving the source IP, through Local or through IP targets with client IP preservation turned on, keeps per client rules meaningful.

---

## 7. Aarav's Exam Night, Fixed Properly

Two weeks after the outage, Aarav replaced the hand made setup in one afternoon.

1. **Install the controller:** AWS Load Balancer Controller through Helm, with an IAM role for its service account.
2. **Write the Service:** `type: LoadBalancer` with NLB, IP targets and internet facing annotations.
3. **Wait for the address:** `kubectl get svc -w` until EXTERNAL-IP shows the NLB hostname.
4. **Switch DNS:** point the exam API CNAME at the new hostname with a low TTL, then watch errors.
5. **Delete the old pieces:** remove the manual load balancer and change the old Service back to ClusterIP.
6. **Test a node change:** drain one node on purpose with `kubectl drain` and confirm no failed requests.

The next mock test had 63,000 students. During it the autoscaler added three nodes and removed one. The NLB targets updated within seconds, the error rate stayed under 0.1%, and nobody noticed. The internal services stayed ClusterIP, so the company paid for exactly one new load balancer, not twelve.

---

## 8. Common Myths

**✅ Pros**

- Reality: Kubernetes asks a controller, and the controller asks the cloud, so without one you get pending.
- Reality: each LoadBalancer Service usually means its own cloud load balancer and its own bill.
- Reality: a LoadBalancer Service still gets a ClusterIP and, by default, a NodePort.
- Reality: many HTTP apps share one load balancer through Ingress or Gateway API.

**❌ Cons**

- Myth: Kubernetes itself builds the load balancer on any cluster.
- Myth: LoadBalancer Services are free, so expose everything that way.
- Myth: LoadBalancer replaces ClusterIP and NodePort completely.
- Myth: every web app needs its own LoadBalancer Service.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using LoadBalancer on minikube or bare metal | EXTERNAL-IP stays pending forever | Use minikube tunnel, cloud-provider-kind or MetalLB |
| One LoadBalancer per microservice | Twenty load balancers and twenty bills | Keep internal services ClusterIP and share one Ingress or Gateway |
| Forgetting the scheme annotation on AWS | The NLB is internal and the public cannot reach it | Set the scheme explicitly every time |
| Pointing users at node IPs | Breaks when nodes are replaced | Use the load balancer hostname through a DNS CNAME |
| Deleting the Service during a migration | The cloud load balancer and its address are deleted too | Switch DNS first, delete the old Service last |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does a LoadBalancer Service work? | Builds on ClusterIP and NodePort, a controller creates a cloud LB and writes its address to status |
| Why is EXTERNAL-IP pending? | No controller or cloud integration, missing permissions or subnet tags, check describe events |
| LoadBalancer vs Ingress? | Layer 4, one LB per Service versus layer 7 routing for many HTTP apps behind one LB |
| How do you keep the client IP? | externalTrafficPolicy Local or IP targets with client IP preservation, and the trade offs |
| How do you make it private? | Provider annotation for an internal load balancer, plus loadBalancerSourceRanges |

#### A weak answer and a strong one

> LoadBalancer gives the Service an external IP so users can access it.

> A LoadBalancer Service still gets a ClusterIP and usually a NodePort, and then a controller like the cloud controller manager or the AWS Load Balancer Controller creates a real cloud load balancer and keeps its targets in sync with the nodes or pods. If EXTERNAL-IP stays pending I check kubectl describe events first. For many HTTP services I would rather use one Ingress or Gateway than pay for a load balancer per Service.

The strong answer explains who does the work, gives a debugging step and shows cost awareness. Interviewers love that last part because it is exactly the kind of judgement production work needs.

---

## 11. Try This Today

You can see the whole pending to address journey for free on your laptop with minikube, in about 15 minutes.

```bash
minikube start
kubectl create deployment hello --image=kicbase/echo-server:1.0
kubectl expose deployment hello --type=LoadBalancer --port=8080
kubectl get svc hello
```

*First notice EXTERNAL-IP is pending, because minikube has no cloud controller.*

- **Step 1:** in a second terminal run `minikube tunnel` and leave it running.
- **Step 2:** run `kubectl get svc hello -w` and watch EXTERNAL-IP fill in.
- **Step 3:** `curl` the external address on port 8080 and read the echoed request.
- **Step 4:** run `kubectl get svc hello -o yaml` and find `nodePort` and `status.loadBalancer.ingress`.
- **Step 5:** stop the tunnel, delete the Service and note that the address disappears with it.

---

## 12. Key Takeaways

- `type: LoadBalancer` asks a controller to create a real cloud load balancer and keep it in sync with your cluster.
- It builds on ClusterIP and NodePort, so `80:31847/TCP` in kubectl is normal.
- Cloud details such as internal or public, subnets and NLB settings live in provider annotations.
- `externalTrafficPolicy: Local` keeps the client IP but can spread load unevenly.
- Each LoadBalancer Service usually costs money, so share one Ingress or Gateway for HTTP apps.
- Next up is **ExternalName**, which gives an outside service such as a managed database a friendly in cluster DNS name without any proxying at all.
