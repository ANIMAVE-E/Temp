# ClusterIP

*OpenShift › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-clusterip

Vanya ran the OpenShift platform for a general insurance company in Pune. Every night at 1 AM a reconciliation job matched about 2.1 lakh claim payments against the ledger service, and by 6 AM the finance team expected a clean report. One night the job failed at 1:15 AM with `Connection refused` while calling `http://ledger-api`.

Vanya logged in, found the Service's ClusterIP, `172.30.84.17`, and pinged it. 100% packet loss. For the next 50 minutes Vanya treated it as a cluster networking outage, restarted DNS pods and checked node health. The cluster was fine. Ping never works against a ClusterIP, and the real cause was one number: the ledger team's new image listened on port 8443, while the Service still sent traffic to 8080. The report reached finance two hours late. This lesson is the knowledge that would have closed the incident in ten minutes.

![Map of this topic. A black header node named ClusterIP points to six parts: a virtual IP that is private to the cluster, testing it right with curl and not ping, where the IP comes from in the service network, useful options such as affinity, headless and traffic policy, how OVN builds it with load balancers on each node, and interview questions.](../images/openshift-clusterip/1796025659769-188705040.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a ClusterIP Is

> 💡 **In one line**
> 
> ClusterIP is the default Service type: it gives the Service a virtual IP that is reachable only from inside the cluster, and every connection to that IP and port is forwarded to one of the Service's ready pods.

If you create a Service and do not set `type`, you get a ClusterIP Service. It is the workhorse of OpenShift networking. App to app calls use it, Routes point at it, and the other Service types are built on top of it. A NodePort Service still has a ClusterIP, and so does a LoadBalancer Service.

The word **virtual** matters. No pod, node or network card owns `172.30.84.17`. The address only means something to the cluster network plugin, which recognises it and swaps it for a real pod IP. That is why it behaves differently from a normal server IP.

---

## 2. Where the IP Comes From

ClusterIPs come from the **service network**, a range chosen at install time that never overlaps the pod network or your company network. On a default OpenShift 4 install it is `172.30.0.0/16`, which allows about 65,000 Services.

```bash
oc get network.config cluster -o jsonpath='{.spec.serviceNetwork}{"\n"}'
oc get svc -n default kubernetes
oc get svc -n openshift-dns dns-default
```

*Read the service range, then look at two Services every cluster has.*

On a default OpenShift 4.18 install the output looks like this; ages will differ.

```plaintext
["172.30.0.0/16"]
NAME         TYPE        CLUSTER-IP   EXTERNAL-IP   PORT(S)   AGE
kubernetes   ClusterIP   172.30.0.1   <none>        443/TCP   212d
NAME          TYPE        CLUSTER-IP    EXTERNAL-IP   PORT(S)                  AGE
dns-default   ClusterIP   172.30.0.10   <none>        53/UDP,53/TCP,9154/TCP   212d
```

- **172.30.0.1:** the first address goes to the `kubernetes` Service, so pods can reach the API server.
- **172.30.0.10:** the cluster DNS Service run by the DNS Operator. Pods use it as their nameserver.
- **Everything else:** the API server hands out a free address when a Service is created and keeps it until the Service is deleted.

The service network cannot be changed casually after install, so check it does not clash with any office or VPN range before the cluster is built.

---

## 3. How OVN-Kubernetes Builds a ClusterIP

OpenShift 4 uses OVN-Kubernetes as its network plugin. Instead of kube-proxy writing iptables rules, an `ovnkube-controller` on each node watches Services and EndpointSlices and turns every ClusterIP into an OVN load balancer. Open vSwitch then handles the translation in its flow tables on the node where the connection starts.

![Top to bottom chain: the Service and its EndpointSlices are stored in the API server. ovnkube-controller watches them on every node. It creates an OVN load balancer with the VIP 172.30.84.17 port 80, highlighted in yellow. That becomes Open vSwitch flows on br-int of each node. The final step, in black, is the packet DNAT to the pod address 10.129.2.31 port 8080.](../images/openshift-clusterip/1796025660420-120710804.png)

*A ClusterIP is a load balancer rule inside Open vSwitch on every node, not a machine.*

You rarely need to look this deep, but on a stubborn incident you can see the load balancer OVN built for a Service. Each node's `ovnkube-node` pod has an `nbdb` container holding that node's OVN database.

```bash
oc get pods -n openshift-ovn-kubernetes -l app=ovnkube-node -o wide | head -3
oc exec -n openshift-ovn-kubernetes ovnkube-node-7hq2d -c nbdb -- ovn-nbctl lb-list | grep ledger-api
```

*Read only commands. Pick the ovnkube-node pod on the node where the client pod runs.*

The output looks roughly like this; the exact columns and names can vary between versions.

```plaintext
NAME                 READY   STATUS    RESTARTS   AGE   IP          NODE       NOMINATED NODE   READINESS GATES
ovnkube-node-7hq2d   8/8     Running   0          12d   10.0.1.21   worker-1   <none>           <none>
ovnkube-node-k9w4c   8/8     Running   0          12d   10.0.1.22   worker-2   <none>           <none>
3f1c2a9e-5b7d-4c11-9e0a-2d8f6b1c4a77    Service_claims/l    tcp        172.30.84.17:80       10.129.2.31:8080,10.130.0.18:8080
```

The VIP column is the ClusterIP and port. The IPs column is the list of ready pods on their targetPort. If a pod becomes unready, it disappears from this list within seconds.

---

## 4. Testing a ClusterIP the Right Way

A Service is defined as an IP plus a port for TCP, UDP or SCTP. ICMP is not part of that contract, so `ping` to a ClusterIP usually gets no reply even when everything is healthy. Always test the actual port, from inside the cluster.

```bash
oc run nettest -n claims --rm -it --restart=Never \
  --image=registry.access.redhat.com/ubi9/ubi -- \
  curl -s -o /dev/null -w '%{http_code}\n' --max-time 3 http://ledger-api/health
```

*A throwaway pod in the same project. --rm deletes it when curl exits.*

On Vanya's broken night the test printed `000`, which is curl's way of saying no HTTP response came back at all, and it came back instantly. A fast refusal is a useful clue: something answered, but nothing was listening on the port the packet arrived at.

```plaintext
000
pod "nettest" deleted
pod claims/nettest terminated (Error)
```

To split the problem in half, curl a pod IP directly on the targetPort, then on the port the app really uses.

```bash
oc get endpointslices -n claims -l kubernetes.io/service-name=ledger-api
oc logs deploy/ledger-api -n claims | grep -i listening
```

```plaintext
NAME               ADDRESSTYPE   PORTS   ENDPOINTS                 AGE
ledger-api-q8m2v   IPv4          8080    10.129.2.31,10.130.0.18   41d
INFO  Server listening on 0.0.0.0:8443
```

Endpoints existed, so labels and readiness were fine. The Service sent traffic to 8080, but the app listened on 8443. That mismatch was the whole incident.

![Debug flow from top to bottom. The start, in black, is a call to the ClusterIP failing when tested with curl from a pod. Next, in yellow, read the Endpoints line with oc describe svc. If it is empty, fix labels or readiness using oc get pods --show-labels. If it has pod IPs, curl one pod IP on the targetPort, also in yellow. If that is refused, fix the targetPort to match the listening port. If it works, check the Service port and NetworkPolicies.](../images/openshift-clusterip/1796025661013-152554635.png)

*Two checks, endpoints first and then a direct pod call, find most ClusterIP problems.*

---

## 5. Useful ClusterIP Options

Most Services need only a selector and ports. These options solve specific problems.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: ledger-api
  namespace: claims
spec:
  type: ClusterIP
  selector:
    app: ledger-api
  ports:
    - name: https
      port: 443
      targetPort: https
    - name: metrics
      port: 9090
      targetPort: metrics
  sessionAffinity: ClientIP
  sessionAffinityConfig:
    clientIP:
      timeoutSeconds: 1800
  internalTrafficPolicy: Cluster
---
apiVersion: v1
kind: Service
metadata:
  name: postgres-headless
  namespace: claims
spec:
  clusterIP: None
  selector:
    app: postgres
  ports:
    - name: postgres
      port: 5432
      targetPort: 5432
```

*ledger-services.yaml: a multi port ClusterIP with session affinity, and a headless Service for a database StatefulSet.*

| Field | Default | When to change it |
|---|---|---|
| ports (more than one) | One port | App serves traffic and metrics on different ports; each needs a name |
| sessionAffinity: ClientIP | None | Legacy apps that keep session state in memory; timeout defaults to 10800 seconds |
| internalTrafficPolicy: Local | Cluster | Node level agents, so pods only reach the copy on their own node |
| clusterIP: a fixed address | Picked automatically | Rarely; it must be free and inside the service network |
| clusterIP: None (headless) | A virtual IP is assigned | StatefulSets where clients need each pod's own DNS name |

A **headless** Service gets no virtual IP and no OVN load balancer. DNS returns the pod IPs directly, and a StatefulSet that names it in `serviceName` gives each pod a stable record such as `postgres-0.postgres-headless.claims.svc.cluster.local`. Clients like database drivers then choose which pod to talk to.

> **Note**
> 
> Session affinity is based on the source IP the Service sees. Behind a Route, the router pod is the client, so affinity on the Service will not pin end users. Use the router's cookie based stickiness for that.

---

## 6. Vanya's Night, Replayed Properly

Here is how the same 1:15 AM failure goes with this knowledge.

1. **Skip ping:** run the throwaway curl pod against `http://ledger-api/health` and see the refusal.
2. **Read endpoints:** `oc get endpointslices` shows two ready pods on 8080, so the selector is fine.
3. **Check the app:** the logs say it listens on 8443.
4. **Fix the Service:** point targetPort at a named port, `https`, which the Deployment maps to 8443.
5. **Verify:** the curl pod prints 200 and the reconciliation job is rerun.
6. **Prevent it:** add a CI check that fails if a Service targetPort is a number instead of a name.

```bash
oc patch svc ledger-api -n claims --type=json \
  -p '[{"op":"replace","path":"/spec/ports/0/targetPort","value":"https"}]'
```

*Switch the first port's targetPort to the named container port. The Deployment must declare a port named https on 8443.*

```plaintext
service/ledger-api patched
```

> 💡 **Why named ports fix this for good**
> 
> With targetPort set to a name, the Service asks each pod which number that name maps to. When the ledger team moves from 8080 to 8443 in their Deployment, the Service follows without anyone editing it.

The rerun finished at 1:32 AM. Total time from page to fix: 17 minutes, and finance got its report before 6 AM.

---

## 7. Common Myths

**✅ Pros**

- Reality: ping often fails on a healthy ClusterIP; test the port with curl or nc.
- Reality: the ClusterIP is virtual; OVN-Kubernetes rewrites it on the client's node.
- Reality: a ClusterIP is reachable only inside the cluster unless a Route or other type exposes it.
- Reality: the IP stays for the Service's life, but a deleted and recreated Service gets a new one.

**❌ Cons**

- Myth: if ping to the ClusterIP fails, the Service is down.
- Myth: a ClusterIP belongs to some proxy pod you can find and log into.
- Myth: you can reach a ClusterIP from your laptop over the VPN.
- Myth: a ClusterIP never changes, so hard coding it is safe.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using ping to test a Service | Healthy Services look dead | curl the port from a pod in the cluster |
| Numeric targetPort that drifts | App moves port and calls are refused | Use named ports in the pod and Service |
| Expecting Service affinity to pin end users | Users behind a Route still bounce between pods | Use Route cookie stickiness or shared sessions |
| Picking a fixed clusterIP by hand | Clashes or falls outside the service range | Let the API server allocate it |
| Headless Service with a normal client | Client gets several IPs and may only use the first | Use headless only when clients pick pods themselves |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a ClusterIP? | Default Service type, virtual IP from the service network, internal only |
| Why does ping to a ClusterIP fail? | Services are IP plus TCP, UDP or SCTP port; ICMP is not load balanced |
| Who implements ClusterIPs on OpenShift 4? | OVN-Kubernetes load balancers in Open vSwitch, not kube-proxy iptables |
| What is a headless Service? | clusterIP: None, DNS returns pod IPs, used with StatefulSets |
| Calls to a Service are refused. Your steps? | Endpoints first, then curl a pod IP on targetPort, then check the app's real port |

#### A weak answer and a strong one

> ClusterIP is an internal IP for a Service. If it does not work I would ping it and check the pods.

> ClusterIP is the default Service type. It gets a virtual IP from the service network, 172.30.0.0/16 by default on OpenShift, and OVN-Kubernetes turns it into load balancer rules on every node. I never ping it, because ICMP is not part of a Service. I curl it from a pod, read the endpoints, then curl a pod IP on the targetPort. Once that showed me an app listening on 8443 while the Service pointed at 8080.

The strong answer shows the candidate understands the IP is virtual, knows the OpenShift specifics and has a repeatable debugging order.

---

## 10. Try This Today

Use the free Red Hat Developer Sandbox or OpenShift Local.

- **Deploy:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24` and `oc expose deployment/web --port=80 --target-port=8080`.
- **Test right:** run the throwaway `nettest` curl pod from section 4 against `http://web` and note the 200.
- **Break the port:** `oc patch svc web --type=json -p '[{"op":"replace","path":"/spec/ports/0/targetPort","value":9999}]'` and test again.
- **Debug it:** follow the flow in this lesson: endpoints, then a direct pod call, then fix the targetPort back to 8080.

---

## 11. Key Takeaways

- ClusterIP is the default Service type: a virtual, internal only IP from the service network.
- On OpenShift 4, OVN-Kubernetes builds each ClusterIP as a load balancer in Open vSwitch on every node.
- Never test a ClusterIP with ping; curl the port from a pod inside the cluster.
- Read endpoints first, then call a pod IP on the targetPort, and most problems show themselves.
- Named ports, headless Services and session affinity solve specific problems; use them on purpose.
- Next up is **NodePort**, which opens a Service on a port of every node so traffic from outside the cluster can reach it.
