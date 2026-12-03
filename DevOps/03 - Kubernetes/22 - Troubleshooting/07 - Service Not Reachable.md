# Service Not Reachable

*Kubernetes › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-service-not-reachable

Samar had moved from backend development into the DevOps team of an insurance startup in Gurugram. On a Tuesday afternoon the team shipped a rewritten `quote-service`, a Python API that prices bike insurance. The rollout looked perfect. Three Pods, all *Running*, all *1/1 Ready*. Five minutes later the checkout team posted a graph: 18% of policy purchases were failing with `Connection refused` while calling the new service.

Samar's first move was to restart the Pods, and then the checkout Pods, and then to suspect the cloud network. Thirty five minutes passed and about 640 customers saw an error page. Everything looked healthy, yet nothing could reach the Service. The cause turned out to be two small typos in a YAML file. This lesson follows the checklist Samar now uses, which finds this kind of problem in under five minutes.

![Map of this topic. A black header node, Service Not Reachable, points to a dashed box with six parts. The request path: name, ClusterIP and Pod. Selector and endpoints: empty slice and typo labels. Readiness and policy: probes and NetworkPolicy. Refused or timeout: what the error says. Ports: port, targetPort and container port. Interview questions: what they really ask.](../images/kubernetes-service-not-reachable/1796029745568-308871542.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Service Not Reachable Means

> 💡 **In one line**
> 
> A Service is not reachable when clients cannot get a response through its name or ClusterIP, and the cause almost always sits in one of five places: DNS, the Service port, the selector and its endpoints, the Pod's listening port, or a network policy.

A Kubernetes Service is not a process. Nothing listens on a ClusterIP. It is a stable virtual address plus a set of rules on every node that forward traffic to Pods chosen by a label selector. So when a Service fails, you are really debugging that chain of rules and labels.

The good news is that the chain is short and every link can be checked with one command. Samar lost 35 minutes by guessing. The checklist below never guesses.

---

## 2. How a Request Reaches a Pod

![The request path in two rows. First row: the client Pod calls quote-service on port 8080, CoreDNS turns the name into a ClusterIP, and the request goes to ClusterIP and port 172.20.118.42:8080, highlighted in yellow. Second row: kube-proxy rules pick one ready endpoint, highlighted in yellow, NetworkPolicy allows or drops the packet, and the packet arrives at Pod IP and targetPort 10.0.12.31:8000, shown in black.](../images/kubernetes-service-not-reachable/1796029748094-428427615.png)

*The Service port and the Pod port are two different numbers. Many outages hide in that gap.*

- **DNS:** CoreDNS answers `quote-service.policy.svc.cluster.local` with the ClusterIP. Inside the same namespace the short name works.
- **EndpointSlice:** the EndpointSlice controller lists the IPs of Pods that match the selector and are Ready.
- **kube-proxy:** programs iptables, IPVS or nftables rules on every node so traffic to the ClusterIP is sent to one of those endpoints.
- **targetPort:** the port on the Pod where the app must actually be listening.

---

## 3. Check the Service and Its Endpoints

Start with the Service itself, with the wide output so the selector is visible. The outputs below are from an EKS 1.31 cluster in ap-south-1; your addresses will differ.

```bash
kubectl get svc quote-service -n policy -o wide
kubectl get endpointslices -n policy -l kubernetes.io/service-name=quote-service
```

*EndpointSlices carry the label kubernetes.io/service-name, which makes them easy to find.*

```plaintext
NAME            TYPE        CLUSTER-IP      EXTERNAL-IP   PORT(S)    AGE   SELECTOR
quote-service   ClusterIP   172.20.118.42   <none>        8080/TCP   41m   app=quote-svc

NAME                  ADDRESSTYPE   PORTS     ENDPOINTS   AGE
quote-service-7xk2p   IPv4          <unset>   <unset>     41m
```

That empty slice is the whole story of the first bug. The Service selects `app=quote-svc`. Use the selector exactly as written and compare with the real labels.

```bash
kubectl get pods -n policy -l app=quote-svc
kubectl get pods -n policy --show-labels
```

```plaintext
No resources found in policy namespace.

NAME                             READY   STATUS    RESTARTS   AGE   LABELS
quote-service-5f8c9d7b6c-4hjwq   1/1     Running   0          41m   app=quote-service,pod-template-hash=5f8c9d7b6c
quote-service-5f8c9d7b6c-9mzrt   1/1     Running   0          41m   app=quote-service,pod-template-hash=5f8c9d7b6c
quote-service-5f8c9d7b6c-xq2lp   1/1     Running   0          41m   app=quote-service,pod-template-hash=5f8c9d7b6c
```

> **Note**
> 
> A Service never complains about a selector that matches nothing. It is valid YAML, it gets a ClusterIP, and it silently has zero endpoints. Always check the EndpointSlice after creating a Service.

---

## 4. Test From Inside the Cluster

Your laptop cannot reach a ClusterIP, so test from a throwaway Pod in the same namespace.

```bash
kubectl run tmp-curl -n policy --rm -it --restart=Never --image=curlimages/curl:8.10.1 -- curl -sv --max-time 5 http://quote-service:8080/healthz
```

*--rm deletes the Pod when curl exits. --max-time stops a hang from looking like a frozen terminal.*

```plaintext
* Host quote-service:8080 was resolved.
* IPv6: (none)
* IPv4: 172.20.118.42
*   Trying 172.20.118.42:8080...
* connect to 172.20.118.42 port 8080 from 10.0.12.77 port 41268 failed: Connection refused
* Failed to connect to quote-service port 8080 after 3 ms: Could not connect to server
```

The name resolved, so DNS is fine. The refusal came in 3 milliseconds. That speed is a clue. The error type tells you which layer to check next.

| What curl says | Most likely layer | Check next |
|---|---|---|
| Could not resolve host | DNS or wrong name or namespace | nslookup from a Pod; use name.namespace |
| Connection refused, instantly | No endpoints, or nothing listening on targetPort | EndpointSlice, then the app's real port |
| Timed out after the full wait | Packets dropped: NetworkPolicy, security group, or a hung app | Policies in both namespaces, then the Pod directly |
| Works by Pod IP, fails by Service | Selector or Service port mapping | kubectl get svc -o wide and the slice |
| Works in one namespace only | Short name used across namespaces | Call quote-service.policy instead |

With kube-proxy in iptables mode, a Service with no endpoints gets a reject rule, which is why the failure is instant instead of a timeout.

---

## 5. Ports: port, targetPort and containerPort

Samar fixed the selector to `app: quote-service`. The slice filled up with three IPs. The test still failed with `Connection refused`, now from the Pod IPs. The second bug was in the ports.

```bash
kubectl get endpointslices -n policy -l kubernetes.io/service-name=quote-service
kubectl logs deploy/quote-service -n policy | grep -m1 Uvicorn
```

```plaintext
NAME                  ADDRESSTYPE   PORTS   ENDPOINTS                           AGE
quote-service-7xk2p   IPv4          8080    10.0.12.31,10.0.14.9,10.0.15.122    44m
INFO:     Uvicorn running on http://0.0.0.0:8000 (Press CTRL+C to quit)
```

The Service sent traffic to port 8080 on the Pods, but the rewritten app listened on 8000. The old Java version had used 8080, and the Service YAML still said `targetPort: 8080`.

| Field | Lives in | Meaning |
|---|---|---|
| port | Service | What clients call, for example quote-service:8080 |
| targetPort | Service | Where traffic lands on the Pod; a number or a port name |
| containerPort | Pod spec | Documentation of the app's port; it does not open or change anything |
| nodePort | Service of type NodePort | A port from 30000 to 32767 opened on every node |

The fix that stops this class of bug is a **named port**. The Service points at the name, and the Deployment owns the number.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: quote-service
  namespace: policy
spec:
  type: ClusterIP
  selector:
    app: quote-service
  ports:
    - name: http
      port: 8080
      targetPort: http
      protocol: TCP
```

*Clients keep calling 8080. targetPort: http follows whatever number the container calls http.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: quote-service
  namespace: policy
spec:
  replicas: 3
  selector:
    matchLabels:
      app: quote-service
  template:
    metadata:
      labels:
        app: quote-service
    spec:
      containers:
        - name: api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/quote-service:2.4.0
          ports:
            - name: http
              containerPort: 8000
          readinessProbe:
            httpGet:
              path: /healthz
              port: http
            periodSeconds: 5
```

*If the app ever moves to another port, only this file changes, and the probe follows the same name.*

---

## 6. Readiness and Network Policies

#### Pods that are not Ready

Only Ready Pods receive Service traffic. If every Pod fails its readiness probe, the slice lists the addresses with `ready: false` and the Service behaves as if it had no endpoints. `kubectl get pods` showing *0/1* in the READY column is the quick tell. A probe pointed at the wrong port causes exactly this.

```bash
kubectl get endpointslices -n policy -l kubernetes.io/service-name=quote-service -o jsonpath='{range .items[*].endpoints[*]}{.addresses[0]}{"\t"}{.conditions.ready}{"\n"}{end}'
```

```plaintext
10.0.12.31	true
10.0.14.9	true
10.0.15.122	true
```

#### NetworkPolicy

Policies drop packets silently, so they show up as timeouts, not refusals. Once any policy selects a Pod for Ingress, only traffic it explicitly allows gets in. Policies are enforced only when the network plugin supports them, such as Calico, Cilium, or the Amazon VPC CNI with network policy turned on.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-checkout-to-quote
  namespace: policy
spec:
  podSelector:
    matchLabels:
      app: quote-service
  policyTypes:
    - Ingress
  ingress:
    - from:
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: checkout
          podSelector:
            matchLabels:
              app: checkout
      ports:
        - protocol: TCP
          port: 8000
```

*The port here is the Pod's port, 8000, not the Service port. Policies see traffic after kube-proxy has translated it.*

---

## 7. Samar's Incident, Replayed Properly

![A five step checklist from top to bottom. Step 1: does the name resolve, checked with nslookup from a Pod. Step 2: is it the right Service and port, checked with kubectl get svc with wide output. Step 3, highlighted in yellow: are there any endpoints, meaning the EndpointSlice is not empty. Step 4, highlighted in yellow: is the Pod listening there, meaning targetPort matches the app. Step 5: does policy allow it, covering NetworkPolicy and security groups. The final black node says the Service is reachable, with 200 OK from a test Pod.](../images/kubernetes-service-not-reachable/1796029749405-281191396.png)

*Walk the checklist in order. Each step either clears a layer or names the fault.*

1. **Reproduce:** the curl test Pod showed the name resolved and the connection was refused in 3 ms.
2. **Look at endpoints:** the EndpointSlice was empty, and the selector said `quote-svc`.
3. **Fix the selector:** `app: quote-service`, and the slice filled with three Ready IPs.
4. **Test again:** still refused, so check what the app listens on. The logs said 8000.
5. **Fix the port for good:** named port `http` in the Deployment, `targetPort: http` in the Service.
6. **Verify:** the curl Pod returned `HTTP/1.1 200 OK` and checkout errors dropped to zero within a minute.

> 💡 **What changed**
> 
> Restarting Pods could never help, because nothing was broken inside them. The Service pointed at the wrong labels and the wrong port. Samar added two lines to the team's CI: a check that every Service selector matches its Deployment labels, and a post deploy step that fails if the EndpointSlice is empty.

---

## 8. Common Myths

**✅ Pros**

- Reality: Running and Ready Pods can still be unreachable if the Service points elsewhere.
- Reality: a ClusterIP is virtual; nothing listens there, so you cannot ping it reliably.
- Reality: containerPort is informational; the app decides which port it listens on.
- Reality: refused and timed out point to different layers, so read the error.

**❌ Cons**

- Myth: if the Pods are healthy, the Service must work.
- Myth: ping the ClusterIP to see if the Service is up.
- Myth: setting containerPort makes the app listen on that port.
- Myth: every connection error means the network is broken.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Selector label typo | Zero endpoints and instant refusals | Compare selector with --show-labels |
| Hard coded targetPort after an app rewrite | Traffic lands on a closed port | Use a named targetPort |
| Testing from a laptop | ClusterIPs are unreachable from outside | Use a short lived curl Pod in the cluster |
| Short name across namespaces | Could not resolve host | Use name.namespace or the full svc.cluster.local name |
| NetworkPolicy written with the Service port | Allowed traffic still dropped | Use the Pod's port in policy rules |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| A Service is not reachable. Where do you start? | Test from a Pod, then DNS, Service, endpoints, targetPort, policy in order |
| What is the difference between port and targetPort? | Service facing port versus the Pod's listening port; named ports |
| Why does a Service have no endpoints? | Selector mismatch, or no Ready Pods |
| Refused versus timeout? | Refused means reached but nothing listening or rejected; timeout means dropped |
| Can you ping a ClusterIP? | Usually no; it is a virtual IP handled by kube-proxy rules for the Service ports |

#### A weak answer and a strong one

> I would restart the Pods and check if the cluster network is working, then maybe recreate the Service.

> I run a curl Pod in the same namespace so I see the real error. If the name resolves and I get an instant refusal, I check the EndpointSlice. Once it was empty because the selector said quote-svc; after fixing that, logs showed the app on 8000 while targetPort was 8080. I switched to a named port and added a CI check for empty endpoints.

The strong answer follows layers in order, reads the error type, and closes with a guard so it does not happen again.

---

## 11. Try This Today

Break and fix a Service on a free kind cluster in about 15 minutes.

```bash
kind create cluster --name svc-lab
kubectl create deployment web --image=nginx:1.27 --replicas=2
kubectl create service clusterip web-broken --tcp=80:80
kubectl expose deployment web --name=web-wrongport --port=80 --target-port=8080
```

- **Bug one:** `kubectl create service clusterip web-broken` selects `app=web-broken`, which no Pod has. Check `kubectl get endpointslices -l kubernetes.io/service-name=web-broken`.
- **Bug two:** web-wrongport has endpoints, but nginx listens on 80, not 8080.
- **Test both:** `kubectl run t --rm -it --restart=Never --image=curlimages/curl:8.10.1 -- curl -s --max-time 5 http://web-wrongport` and see the refusal.
- **Fix:** `kubectl patch svc web-wrongport -p '{"spec":{"ports":[{"port":80,"targetPort":80}]}}'`, test again and see the nginx welcome page.
- **Clean up:** `kind delete cluster --name svc-lab`.

---

## 12. Key Takeaways

- A Service is a virtual IP plus rules; it fails at DNS, port, selector, targetPort or policy.
- An empty EndpointSlice means a selector mismatch or no Ready Pods.
- Instant refusal points to missing endpoints or a closed port; a timeout points to dropped packets.
- Use named ports so targetPort follows the app, and write NetworkPolicy rules with the Pod's port.
- Always test from a Pod inside the cluster with curl and a short timeout.
- Next up is **DNS Issues**, which digs into what happens when the very first step, turning a Service name into an IP, starts to fail.
