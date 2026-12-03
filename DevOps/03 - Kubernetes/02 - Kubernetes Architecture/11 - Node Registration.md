# Node Registration

*Kubernetes › Kubernetes Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-node-registration

Saanvi ran the Kubernetes platform at an edtech company in Hyderabad. Every Sunday morning about 40,000 students sat a national mock test on the platform, and the cluster grew from 10 worker nodes to 18 for those three hours. The cluster was self managed with kubeadm on AWS. An Auto Scaling group launched the extra EC2 instances, and a `kubeadm join` command sat inside the launch template user data.

That Sunday at 9:05 AM, eight new instances came up and none of them joined. `kubectl get nodes` still showed 10. The test service ran at full CPU, page loads crossed 6 seconds, and the support inbox filled with 1,200 complaints in half an hour. It took Saanvi 35 minutes to find the cause in the instance logs: the bootstrap token in the user data had been created weeks earlier, and kubeadm tokens expire after 24 hours by default.

Joining had always felt like magic: paste one command and a node appears. This lesson opens that magic up, so you know what a node needs to register, what can break on the way, and how Saanvi made scaling safe for every Sunday after that.

![Map of this topic. A black header node, Node Registration, points to six parts. What registration is, a machine becomes a Node. Bootstrap tokens, kubeadm join explained. TLS bootstrapping, CSRs and certificates. Labels and taints, what the kubelet registers. Heartbeats and leases, staying Ready. And interview questions, what they really ask.](../images/kubernetes-node-registration/1796028330530-722210812.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Node Registration Actually Is

> 💡 **In one line**
> 
> Node registration is the process where the kubelet on a new machine proves its identity to the API server, gets its own certificate, creates a Node object for itself and then keeps that object alive with regular heartbeats.

A machine with Linux, a container runtime and a kubelet is still just a machine. It becomes part of the cluster only when a **Node** object with its name exists in the API server and its *Ready* condition is True. Only then will the scheduler place pods on it.

By default the kubelet registers itself, because `registerNode` is true. It needs three things: the API server address, a way to trust that server, and a credential the server accepts. How a cluster provides those depends on who runs it.

| Cluster type | How a new node proves who it is | What you manage |
|---|---|---|
| kubeadm (self managed) | Bootstrap token, then a certificate signing request | Tokens, join commands, CA hash |
| Amazon EKS | Node IAM role mapped through an access entry or the older aws-auth ConfigMap | IAM role and access entry |
| AKS and GKE | The provider builds node pools and handles credentials | Node pool settings only |

Managed services hide the details, but the steps underneath are the same ideas. This lesson uses kubeadm because there you can see every step.

---

## 2. The Join Flow, Step by Step

![Join flow in two rows. Top row: kubeadm join, carrying a token and CA hash. Then Discovery, reading the cluster-info ConfigMap. Then Bootstrap kubeconfig, highlighted yellow, where the token is used as identity. Bottom row: CSR approved, highlighted yellow, where the controller manager signs. Then kubelet.conf, holding a real client certificate. Finally the Node object, in black, created in the API.](../images/kubernetes-node-registration/1796028331502-933832246.png)

*The token is used only once, to get a proper certificate. After that the node never needs the token again.*

1. **Discovery:** kubeadm reads the `cluster-info` ConfigMap in the `kube-public` namespace and checks the cluster CA against the hash you passed, so it cannot be tricked by a fake API server.
2. **Bootstrap kubeconfig:** kubeadm writes `/etc/kubernetes/bootstrap-kubelet.conf`, which uses the token as a temporary identity in the `system:bootstrappers` group.
3. **CSR:** the kubelet generates a private key and sends a CertificateSigningRequest to the API server.
4. **Approval:** the CSR approver in kube-controller-manager approves it automatically, because kubeadm set up RBAC that allows bootstrap tokens to request node client certificates. The signer issues the certificate.
5. **Real identity:** the kubelet saves the certificate under `/var/lib/kubelet/pki/`, writes `/etc/kubernetes/kubelet.conf` and from now on talks as `system:node:<node name>`.
6. **Register:** the kubelet creates its Node object with labels, capacity and conditions, and starts heartbeats.

---

## 3. Bootstrap Tokens and kubeadm join

A bootstrap token has the form `[a-z0-9]{6}.[a-z0-9]{16}`. The first part is a public ID, the second part is the secret. kubeadm stores each one as a Secret named `bootstrap-token-<id>` in `kube-system`. Run these on a control plane node:

```bash
kubeadm token list
kubeadm token create --ttl 24h --print-join-command
```

*list shows existing tokens and when they expire. create makes a new token and prints a ready to use join command.*

```plaintext
TOKEN                     TTL         EXPIRES                USAGES                   DESCRIPTION   EXTRA GROUPS
7f3k2a.9x8w7v6u5t4s3r2q   23h         2026-12-01T03:35:12Z   authentication,signing   <none>        system:bootstrappers:kubeadm:default-node-token

kubeadm join 10.0.1.10:6443 --token 7f3k2a.9x8w7v6u5t4s3r2q --discovery-token-ca-cert-hash sha256:4c2f8e1b9d7a6c5e3f0b2a1d9c8e7f6a5b4c3d2e1f0a9b8c7d6e5f4a3b2c1d0e
```

*Output on a kubeadm control plane node; your token, address and hash will differ.*

If you only have the token, you can compute the CA hash yourself from the cluster CA certificate:

```bash
openssl x509 -pubkey -in /etc/kubernetes/pki/ca.crt | openssl rsa -pubin -outform der 2>/dev/null | openssl dgst -sha256 -hex | sed 's/^.* //'
```

This is the error Saanvi found in `/var/log/cloud-init-output.log` on every new instance. It means the token ID no longer exists, usually because it expired:

```plaintext
[preflight] Running pre-flight checks
error execution phase preflight: couldn't validate the identity of the API Server: could not find a JWS signature in the cluster-info ConfigMap for token ID "x9p4lm"
To see the stack trace of this error execute with --v=5 or higher
```

> **Note**
> 
> Never create tokens with --ttl 0 just to make autoscaling work. A token that never expires is a permanent key that lets anyone who finds it request a node certificate for your cluster.

---

## 4. TLS Bootstrapping and CSRs

You can watch the certificate requests while a node joins:

```bash
kubectl get csr
```

```plaintext
NAME        AGE   SIGNERNAME                                    REQUESTOR                  REQUESTEDDURATION   CONDITION
csr-8kq2m   14s   kubernetes.io/kube-apiserver-client-kubelet   system:bootstrap:7f3k2a    <none>              Approved,Issued
csr-v4tnx   11s   kubernetes.io/kubelet-serving                 system:node:ip-10-0-2-37   <none>              Pending
```

*From a kubeadm cluster where the kubelet has serverTLSBootstrap: true; your names will differ.*

- **kube-apiserver-client-kubelet:** the client certificate the kubelet uses to talk to the API server. Approved automatically.
- **kubelet-serving:** the certificate the kubelet presents on port 10250 when the API server calls it for logs and exec. Kubernetes does *not* auto approve these, because the cluster cannot verify that the requested IPs and hostnames really belong to the node.

A pending serving CSR is why `kubectl logs` or metrics-server can fail on a brand new node. Check it is the node you expect, then approve it, or run an approver that validates requests for you:

```bash
kubectl certificate approve csr-v4tnx
```

Client certificates rotate on their own before they expire, because kubeadm enables `rotateCertificates` in the kubelet config. `kubelet-client-current.pem` is a symlink that always points to the newest one.

---

## 5. What the Kubelet Registers

When the Node object is created, the kubelet fills in its name, addresses, capacity (CPU, memory, pods), the OS and runtime versions, and a set of labels such as `kubernetes.io/hostname`, `kubernetes.io/os` and `kubernetes.io/arch`. You can add your own labels and taints at registration time with a kubeadm JoinConfiguration:

```yaml
apiVersion: kubeadm.k8s.io/v1beta4
kind: JoinConfiguration
discovery:
  bootstrapToken:
    apiServerEndpoint: 10.0.1.10:6443
    token: 7f3k2a.9x8w7v6u5t4s3r2q
    caCertHashes:
      - sha256:4c2f8e1b9d7a6c5e3f0b2a1d9c8e7f6a5b4c3d2e1f0a9b8c7d6e5f4a3b2c1d0e
nodeRegistration:
  criSocket: unix:///run/containerd/containerd.sock
  taints:
    - key: dedicated
      value: exam
      effect: NoSchedule
  kubeletExtraArgs:
    - name: node-labels
      value: workload=exam,team=assessments
```

*join.yaml, used with kubeadm join --config join.yaml. The taint keeps ordinary pods away so only exam pods with a matching toleration land here.*

There is one rule that catches many people. The **NodeRestriction** admission plugin limits what a kubelet may change, and the kubelet refuses to start if you ask it to set reserved labels such as `node-role.kubernetes.io/worker`. Set role labels with kubectl from an admin account instead:

```bash
kubectl label node ip-10-0-2-37 node-role.kubernetes.io/worker=
kubectl get nodes -L workload
```

```plaintext
NAME           STATUS   ROLES           AGE   VERSION   WORKLOAD
ip-10-0-1-10   Ready    control-plane   41d   v1.34.2   
ip-10-0-2-37   Ready    worker          3m    v1.34.2   exam
```

---

## 6. Heartbeats and the Node Lifecycle

Registration is not a one time event. The kubelet must keep proving it is alive. It does this through a small **Lease** object in the `kube-node-lease` namespace, renewed every 10 seconds by default. Full node status is sent less often, when something changes or about every five minutes, which keeps load on the API server low.

```bash
kubectl get leases -n kube-node-lease
kubectl describe node ip-10-0-2-37 | sed -n '/Conditions:/,/Addresses:/p'
```

```plaintext
NAME           HOLDER         AGE
ip-10-0-1-10   ip-10-0-1-10   41d
ip-10-0-2-37   ip-10-0-2-37   3m

Conditions:
  Type             Status  LastHeartbeatTime                 Reason                       Message
  ----             ------  -----------------                 ------                       -------
  MemoryPressure   False   Mon, 30 Nov 2026 09:41:03 +0530   KubeletHasSufficientMemory   kubelet has sufficient memory available
  DiskPressure     False   Mon, 30 Nov 2026 09:41:03 +0530   KubeletHasNoDiskPressure     kubelet has no disk pressure
  PIDPressure      False   Mon, 30 Nov 2026 09:41:03 +0530   KubeletHasSufficientPID      kubelet has sufficient PID available
  Ready            True    Mon, 30 Nov 2026 09:41:03 +0530   KubeletReady                 kubelet is posting ready status
Addresses:
```

*Output trimmed for width; your times and names will differ.*

![Node lifecycle in two rows. Top row: the kubelet renews its Lease every 10 seconds. Then Lease stops, highlighted yellow, because the node is down. Then the grace period ends and Ready is Unknown. Bottom row: Taint added, highlighted yellow, the unreachable taint. Then the 300 second toleration, while pods wait. Finally Pods evicted, in black, and then rescheduled.](../images/kubernetes-node-registration/1796028332316-161466180.png)

*The node lifecycle controller in kube-controller-manager watches every Lease and acts when one goes stale.*

If a Lease is not renewed within the node monitor grace period (about 40 to 50 seconds depending on your version), the controller marks the node Unknown and adds the `node.kubernetes.io/unreachable` taint. Pods get a default toleration of 300 seconds for that taint, so they are evicted about five minutes later.

> 💡 **Ready is a promise, not a fact**
> 
> A Ready node is one whose kubelet renewed its Lease recently. It says nothing about whether the apps on it are healthy. That is why you still need readiness probes on pods and alerts on node conditions.

---

## 7. Saanvi's Fix for Sunday Scaling

The real problem was a long lived secret baked into a launch template. Saanvi replaced it with a fresh token that is always valid and never stored in plain text.

1. **Refresh tokens on a schedule:** a systemd timer on a control plane node runs the script below every 12 hours, so the stored join command is always less than a day old.
2. **Store it safely:** the join command goes into AWS Systems Manager Parameter Store as a SecureString, readable only by the node IAM role.
3. **Read it at boot:** user data fetches the current command instead of carrying a copy.
4. **Pre label exam nodes:** a JoinConfiguration adds the `workload=exam` label and taint, so exam pods land on the new capacity first.
5. **Alert on drift:** an alert fires if the Auto Scaling group has more running instances than `kubectl get nodes` shows for ten minutes.

```bash
#!/usr/bin/env bash
set -euo pipefail
JOIN_CMD="$(kubeadm token create --ttl 24h --description "asg join $(date +%F)" --print-join-command)"
aws ssm put-parameter --name /k8s/prod/join-command --type SecureString --value "$JOIN_CMD" --overwrite
```

*refresh-join.sh on the control plane. It passes shellcheck.*

```bash
#!/usr/bin/env bash
set -euo pipefail
JOIN_CMD="$(aws ssm get-parameter --name /k8s/prod/join-command --with-decryption --query Parameter.Value --output text)"
read -r -a JOIN_ARGS <<< "$JOIN_CMD"
"${JOIN_ARGS[@]}" --cri-socket unix:///run/containerd/containerd.sock
```

*Launch template user data. It passes shellcheck.*

The next Sunday all eight instances joined within 3 minutes of launch, and page loads stayed under one second through the whole test.

---

## 8. Common Myths

**✅ Pros**

- Reality: the token is used once to get a certificate; the node then uses its own certificate.
- Reality: Ready only means the kubelet is checking in; apps on the node can still be broken.
- Reality: kubelet serving certificate requests are not auto approved and need a decision.
- Reality: managed clusters still register nodes; the provider just handles the credentials.

**❌ Cons**

- Myth: a node uses its join token for the rest of its life.
- Myth: a Ready node means everything on it is healthy.
- Myth: every node CSR is approved automatically.
- Myth: EKS, AKS and GKE nodes do not register at all.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Baking a token into an image or template | It expires after 24 hours and new nodes fail to join | Fetch a fresh join command at boot |
| Using --ttl 0 tokens | A permanent secret that can add nodes forever | Short tokens refreshed on a schedule |
| Setting node-role labels with --node-labels | The kubelet refuses to start | Label roles later with kubectl |
| Ignoring pending kubelet-serving CSRs | kubectl logs and metrics fail on new nodes | Review and approve, or run a validating approver |
| Cloning a VM that already joined | Duplicate hostnames and machine IDs confuse the cluster | Run kubeadm reset or build from a clean image |

---

## 10. Interview Questions on This Topic

Node registration questions test whether you understand Kubernetes security and not just kubectl.

| Question | What a strong answer includes |
|---|---|
| How does a new node join a kubeadm cluster? | Discovery with CA hash, bootstrap token, CSR, auto approval, kubelet.conf, Node object |
| What is TLS bootstrapping? | Kubelet starts with a temporary token and obtains its own client certificate through a CSR |
| How does Kubernetes know a node is alive? | Lease renewals in kube-node-lease, grace period, Ready Unknown, unreachable taint |
| What happens to pods when a node dies? | Unreachable taint, 300 second default toleration, eviction and rescheduling by controllers |
| What does NodeRestriction do? | Limits a kubelet to its own Node and pods and blocks reserved labels |

#### A weak answer and a strong one

> You run the kubeadm join command on the worker and it connects to the master and becomes a node.

> kubeadm join first verifies the API server using the CA hash and the cluster-info ConfigMap. The kubelet then uses the bootstrap token only to send a CSR, which the controller manager approves and signs. With that certificate it registers its Node object and renews a Lease every 10 seconds. I once had autoscaled nodes fail because the token in user data had expired, so we now refresh a 24 hour token into Parameter Store every 12 hours.

The strong answer walks through identity, not just commands, and shows a real failure the candidate understood and fixed.

---

## 11. Try This Today

You can watch registration happen for free on your laptop in about 20 minutes.

- **Create a cluster:** write a kind config with one control plane and two workers and run `kind create cluster --config kind.yaml`.
- **Watch CSRs:** run `kubectl get csr` and match each requestor to a node.
- **Look at Leases:** run `kubectl get leases -n kube-node-lease -w` and watch the renew times change.
- **Break a node:** run `docker stop kind-worker`, then watch `kubectl get nodes -w` until the node turns NotReady, and `kubectl describe node kind-worker` to see the taint.
- **Bring it back:** run `docker start kind-worker` and watch it return to Ready without joining again.

---

## 12. Key Takeaways

- A node is registered when its kubelet creates a Node object and keeps it Ready with heartbeats.
- kubeadm join verifies the API server with a CA hash, then uses a short lived bootstrap token to get a real certificate.
- Client CSRs are auto approved; kubelet serving CSRs are not.
- Leases in kube-node-lease are the heartbeat; a stale Lease leads to an unreachable taint and pod eviction.
- Never bake tokens into images; fetch a fresh join command at boot.
- Next up is **Cluster Communication**, which explains which component talks to which, over which ports, and why every path goes through the API server.
