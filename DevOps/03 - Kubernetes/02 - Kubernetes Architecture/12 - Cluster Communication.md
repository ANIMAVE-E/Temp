# Cluster Communication

*Kubernetes › Kubernetes Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-cluster-communication

Advik worked as a DevOps engineer at a payments company in Mumbai. The company ran a kubeadm cluster on AWS with 3 control plane nodes and 22 workers, and every night a reconciliation job matched about 1.8 lakh UPI transactions against bank files. Ahead of a compliance audit, the security team tightened the security groups and removed every inbound rule that "nobody had used in months".

At 11:20 PM the reconciliation job got stuck. Advik ran `kubectl get pods` and it worked fine. Then `kubectl logs` hung for 30 seconds and failed. `kubectl exec` failed the same way. The API server was clearly up, so for 40 minutes Advik chased the wrong things: kubeconfig files, RBAC, even the VPN. The settlement report reached the finance team two hours late.

The cause was one deleted rule: port 10250 from the control plane to the workers. Advik did not yet know that `get` and `logs` travel completely different paths. This lesson draws those paths so you never lose 40 minutes the same way.

![Map of this topic. A black header node, Cluster Communication, points to six parts. Hub and spoke, everything meets the API server. Ports that matter, 6443, 2379 and 10250. Node to control plane, kubelets and pods. Control plane to node, logs and exec on port 10250. Debugging connectivity, with readyz, nc and ss. And interview questions, what they really ask.](../images/kubernetes-cluster-communication/1796028558097-324694081.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cluster Communication Means

> 💡 **In one line**
> 
> Cluster communication is the set of network paths between Kubernetes components, and almost all of them go through the kube-apiserver, which authenticates and authorises every request over TLS.

Kubernetes uses a **hub and spoke** design. The API server is the hub. The scheduler, the controller manager, every kubelet, kubectl and even your own pods talk to it. They almost never talk to each other directly, and only the API server talks to etcd.

There are two directions to keep in mind. **Node to control plane** traffic is the common case: kubelets and pods calling the API server on port 6443. **Control plane to node** traffic is rarer but critical: the API server calling the kubelet on port 10250 for logs, exec, attach and port forwarding. Advik's cluster had broken only the second direction.

> If two Kubernetes components need to talk, the first question is: does this go through the API server, and in which direction?

---

## 2. The Hub: Everything Meets the API Server

![Hub and spoke diagram. Top row: kubectl, used by you and CI; kube-scheduler, which watches pods; and the controller manager, which watches all objects. All three connect down to kube-apiserver on port 6443 as clients over TLS, and the API server is highlighted yellow as the hub. Next to it, the API server points to etcd, in black, on port 2379, which only the API server talks to. Bottom row, linked to the API server by a two way arrow labelled watch, status and Lease: the kubelet on worker node 1, the kubelet on worker node 2, and pods using kubernetes.default.svc.](../images/kubernetes-cluster-communication/1796028558825-791640291.png)

*Every component is a client of the API server. Only the API server reads and writes etcd.*

- **Watch, not poll:** the scheduler, controllers and kubelets open long lived *watch* connections. When a pod is created, the API server pushes the change to everyone watching, which is why Kubernetes reacts in milliseconds.
- **Mutual TLS:** each client presents a certificate or token. The kubelet uses its node certificate, the scheduler and controller manager use kubeconfig files in `/etc/kubernetes/`, and pods use a ServiceAccount token.
- **One source of truth:** because every write goes through one API, admission checks, RBAC and audit logs apply to everyone equally.

---

## 3. The Ports That Matter

Firewalls and security groups must allow these paths. The list is for a kubeadm cluster; managed services open most of them for you.

| Port | Who listens | Who connects | Used for |
|---|---|---|---|
| 6443/TCP | kube-apiserver | Everyone: kubelets, pods, kubectl, CI | The Kubernetes API |
| 2379 to 2380/TCP | etcd | kube-apiserver; etcd peers on 2380 | Cluster state and etcd replication |
| 10250/TCP | kubelet | kube-apiserver, metrics-server | Logs, exec, attach, port-forward, metrics |
| 10257/TCP | kube-controller-manager | Local health checks | Secure health and metrics endpoint |
| 10259/TCP | kube-scheduler | Local health checks | Secure health and metrics endpoint |
| 10256/TCP | kube-proxy | Load balancer health checks | kube-proxy health |
| 30000 to 32767/TCP | kube-proxy rules on nodes | External clients | NodePort Services |

Your CNI plugin adds its own ports, for example VXLAN overlay traffic on a UDP port or BGP on 179 for Calico in BGP mode. Check its documentation whenever you write node firewall rules.

---

## 4. Node to Control Plane: Kubelets and Pods

Every kubelet keeps a connection to the API server to watch for pods assigned to its node, update pod status and renew its Lease. Pods reach the API server through a built in Service called `kubernetes` in the `default` namespace, usually on `10.96.0.1:443` in kubeadm clusters.

```bash
kubectl get svc kubernetes -n default
kubectl get endpointslices -n default -l kubernetes.io/service-name=kubernetes
```

```plaintext
NAME         TYPE        CLUSTER-IP   EXTERNAL-IP   PORT(S)   AGE
kubernetes   ClusterIP   10.96.0.1    <none>        443/TCP   212d

NAME         ADDRESSTYPE   PORTS   ENDPOINTS                         AGE
kubernetes   IPv4          6443    10.0.1.10,10.0.1.11,10.0.1.12     212d
```

*On a three node kubeadm control plane; your addresses will differ. The Service on 443 forwards to every API server on 6443.*

A pod authenticates with its ServiceAccount token, mounted at `/var/run/secrets/kubernetes.io/serviceaccount/`, and RBAC decides what it may do. Here is a small client that can read pods in its own namespace and nothing else:

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: recon-reader
  namespace: payments
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: pod-reader
  namespace: payments
rules:
  - apiGroups: [""]
    resources: ["pods"]
    verbs: ["get", "list"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: recon-reader-pods
  namespace: payments
subjects:
  - kind: ServiceAccount
    name: recon-reader
    namespace: payments
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: pod-reader
---
apiVersion: v1
kind: Pod
metadata:
  name: api-client
  namespace: payments
spec:
  serviceAccountName: recon-reader
  containers:
    - name: curl
      image: curlimages/curl:8.11.1
      command: ["sleep", "3600"]
```

*api-client.yaml. Passes kubeconform and yamllint.*

```bash
kubectl exec -n payments api-client -- sh -c 'SA=/var/run/secrets/kubernetes.io/serviceaccount; for r in pods secrets; do curl -s -o /dev/null -w "%{http_code}\n" --cacert $SA/ca.crt -H "Authorization: Bearer $(cat $SA/token)" https://kubernetes.default.svc/api/v1/namespaces/payments/$r; done'
```

*Calls the API from inside the pod, once for pods and once for secrets, and prints only the HTTP status.*

```plaintext
200
403
```

*Pods are allowed by the Role; secrets are forbidden. The network path is fine in both cases, RBAC makes the difference.*

---

## 5. Control Plane to Node: Logs, Exec and Port 10250

`kubectl get pods` reads data the API server already has in etcd, so it only needs port 6443. `kubectl logs`, `exec`, `attach` and `port-forward` need live data from the node, so the API server opens a new connection to the kubelet.

![kubectl exec path in two rows. Top row: kubectl exec from your laptop goes to kube-apiserver, highlighted yellow, which does the authentication and RBAC check, then connects to the kubelet on port 10250, also yellow, on the pod's node. Bottom row: the kubelet makes a CRI exec call to the container runtime, the shell process starts in the container, and the output streams back to your terminal, shown in black.](../images/kubernetes-cluster-communication/1796028559472-747223633.png)

*kubectl never connects to the node itself. The API server makes that hop for you, on port 10250.*

This is the exact error Advik saw. Read it slowly and it tells you everything: the API server is answering, but it cannot reach the node IP on 10250.

```plaintext
Error from server: Get "https://10.0.2.37:10250/containerLogs/payments/recon-29012460-x7k2p/recon": dial tcp 10.0.2.37:10250: i/o timeout
```

This path is secured too. The API server presents the `apiserver-kubelet-client` certificate, and the kubelet should have anonymous access disabled and use *webhook* authentication and authorisation, so it asks the API server whether the caller is allowed.

> 💡 **Error from server means the hop after the API server**
> 
> When kubectl prints Error from server, your laptop reached the API server fine. The failure happened on the next hop, from the API server to the kubelet, etcd or a webhook. Look at the address in the message and test that path, not your kubeconfig.

Managed services such as GKE and AKS often run an agent like `konnectivity-agent` on the nodes. It opens an outbound tunnel to the control plane, so logs and exec work without inbound rules to the nodes. If those agent pods are unhealthy, you see the same symptoms Advik saw.

---

## 6. Hands On: Debugging Connectivity

Work from the hub outwards. These checks take under two minutes.

#### Is the API server healthy, including its etcd connection?

```bash
kubectl get --raw='/readyz?verbose' | grep -E 'etcd|passed'
```

```plaintext
[+]etcd ok
[+]etcd-readiness ok
readyz check passed
```

#### Can the API server reach a kubelet?

```bash
kubectl get --raw /api/v1/nodes/ip-10-0-2-37/proxy/healthz
```

*This goes from the API server to the kubelet on 10250. It needs the nodes/proxy permission, so run it as an admin.*

```plaintext
Error from server (InternalError): an error on the server ("") has prevented the request from succeeding
```

*What Advik would have seen that night. On a healthy node the reply is simply ok.*

#### Test the port directly from a control plane node

```bash
nc -vz -w 3 10.0.2.37 10250
sudo ss -tlnp | grep -E ':(6443|2379|2380|10250|10257|10259) '
```

*nc tests the path; ss shows what is listening on this control plane node.*

```plaintext
nc: connect to 10.0.2.37 port 10250 (tcp) timed out: Operation now in progress

LISTEN 0      4096       10.0.1.10:2379       0.0.0.0:*    users:(("etcd",pid=2050,fd=9))
LISTEN 0      4096       10.0.1.10:2380       0.0.0.0:*    users:(("etcd",pid=2050,fd=7))
LISTEN 0      4096       127.0.0.1:10257      0.0.0.0:*    users:(("kube-controller",pid=2211,fd=3))
LISTEN 0      4096       127.0.0.1:10259      0.0.0.0:*    users:(("kube-scheduler",pid=2190,fd=3))
LISTEN 0      4096               *:6443             *:*    users:(("kube-apiserver",pid=2302,fd=3))
LISTEN 0      4096               *:10250            *:*    users:(("kubelet",pid=1702,fd=21))
```

*From an Ubuntu 24.04 control plane node; your PIDs and IPs will differ. kubeadm binds the scheduler and controller manager to 127.0.0.1 by default.*

#### Are the certificates still valid?

```bash
sudo kubeadm certs check-expiration | head -6
```

```plaintext
CERTIFICATE                EXPIRES                  RESIDUAL TIME   CERTIFICATE AUTHORITY   EXTERNALLY MANAGED
admin.conf                 Oct 21, 2027 06:12 UTC   325d            ca                      no
apiserver                  Oct 21, 2027 06:12 UTC   325d            ca                      no
apiserver-etcd-client      Oct 21, 2027 06:12 UTC   325d            etcd-ca                 no
apiserver-kubelet-client   Oct 21, 2027 06:12 UTC   325d            ca                      no
controller-manager.conf    Oct 21, 2027 06:12 UTC   325d            ca                      no
```

> **Note**
> 
> Expired certificates break communication just like a firewall does. kubeadm renews them during cluster upgrades, so a cluster that is never upgraded will hit this after a year.

---

## 7. Advik's Fix, Done Properly

1. **Read the error:** the address `10.0.2.37:10250` points straight at the control plane to kubelet path.
2. **Confirm:** `nc -vz -w 3 10.0.2.37 10250` from a control plane node times out.
3. **Restore the rule in code:** add the kubelet rule back in Terraform with a clear description, so the next audit knows why it exists.
4. **Verify:** `kubectl get --raw /api/v1/nodes/ip-10-0-2-37/proxy/healthz` returns ok, and `kubectl logs` works again.
5. **Prevent repeats:** a nightly check runs `kubectl logs` against one pod per node and alerts if any fails.

```hcl
resource "aws_vpc_security_group_ingress_rule" "apiserver_from_workers" {
  security_group_id            = aws_security_group.control_plane.id
  referenced_security_group_id = aws_security_group.workers.id
  ip_protocol                  = "tcp"
  from_port                    = 6443
  to_port                      = 6443
  description                  = "kubelets and pods to kube-apiserver"
}

resource "aws_vpc_security_group_ingress_rule" "kubelet_from_control_plane" {
  security_group_id            = aws_security_group.workers.id
  referenced_security_group_id = aws_security_group.control_plane.id
  ip_protocol                  = "tcp"
  from_port                    = 10250
  to_port                      = 10250
  description                  = "kube-apiserver to kubelet for logs, exec and port-forward"
}
```

*Both directions as separate rules. The security groups are defined elsewhere in the module; this passes terraform fmt and terraform validate.*

The rule went back in 4 minutes. The descriptions now explain each port, and the audit team signed off on them. The next night the reconciliation job finished on time, and the nightly check has caught two broken nodes since.

---

## 8. Common Myths

**✅ Pros**

- Reality: components talk through the API server, not directly to each other.
- Reality: kubectl get and kubectl logs take different network paths.
- Reality: only the API server should ever connect to etcd.
- Reality: inbound 10250 from the control plane is needed unless a tunnel like Konnectivity replaces it.

**❌ Cons**

- Myth: the scheduler tells the kubelet directly where to run a pod.
- Myth: if kubectl get works, every kubectl command will work.
- Myth: controllers and tools can read etcd directly to go faster.
- Myth: worker nodes never need any inbound ports.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Blocking 10250 from the control plane | logs, exec and metrics fail while get still works | Allow 10250 from the control plane security group only |
| Opening 10250 to the whole internet | Anyone can probe the kubelet API | Restrict to the control plane and metrics-server sources |
| Exposing etcd 2379 beyond the control plane | Cluster state, including Secrets, is at risk | Allow 2379 only from API servers, 2380 only between etcd peers |
| Debugging kubeconfig for an Error from server message | Time lost on the wrong hop | Test the address named in the error |
| Never upgrading the cluster | Certificates expire after a year and components lose contact | Upgrade regularly or renew with kubeadm certs renew |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to see whether you can debug a cluster, not just deploy to one.

| Question | What a strong answer includes |
|---|---|
| How do Kubernetes components communicate? | Hub and spoke through kube-apiserver on 6443, TLS and watches; only the API server talks to etcd |
| Why can kubectl get work while kubectl logs fails? | get reads from the API server; logs needs API server to kubelet on 10250 |
| How does a pod call the Kubernetes API? | kubernetes.default.svc, ServiceAccount token and CA, RBAC decides access |
| Which ports must be open on a kubeadm cluster? | 6443, 2379 to 2380, 10250, NodePort range, plus CNI ports |
| What is Konnectivity? | An agent based tunnel so the control plane reaches nodes without inbound access |

#### A weak answer and a strong one

> All the components talk to each other over the network using HTTPS, and the master controls the nodes.

> Kubernetes is hub and spoke. The scheduler, controllers, kubelets and pods are all clients of kube-apiserver on 6443, using watches over TLS, and only the API server talks to etcd. The one reverse path is the API server calling the kubelet on 10250 for logs, exec and port forwarding. I once saw get work while logs timed out after a security group cleanup removed 10250, and the error message named the node IP and port directly.

The strong answer names both directions and the ports, and the real story proves the candidate has debugged it, not just read about it.

---

## 11. Try This Today

Reproduce Advik's incident on your laptop for free in about 20 minutes.

- **Create a cluster:** run `kind create cluster` and `kubectl run web --image=nginx`.
- **Check the paths:** run `kubectl get --raw='/readyz?verbose'` and `kubectl get --raw /api/v1/nodes/kind-control-plane/proxy/healthz`.
- **Call the API from a pod:** apply the api-client manifest above in a `payments` namespace and confirm you get 200 for pods and 403 for secrets.
- **Look at the listeners:** run `docker exec kind-control-plane ss -tlnp` and find 6443, 2379 and 10250.
- **Explain it:** write three lines on which path `kubectl get`, `kubectl logs` and your curl call each take.

---

## 12. Key Takeaways

- Kubernetes is hub and spoke: every component talks to kube-apiserver on 6443, and only the API server talks to etcd.
- Logs, exec, attach and port-forward add a second hop from the API server to the kubelet on 10250.
- Pods reach the API through kubernetes.default.svc with a ServiceAccount token, and RBAC decides what they may do.
- Error from server means your laptop reached the API server; test the next hop named in the message.
- Firewall rules, certificates and tunnel agents can all break communication, so check each one.
- Next up is **What is a Pod?**, which moves from the cluster's plumbing to the smallest unit you actually deploy and explains why Kubernetes runs pods instead of bare containers.
