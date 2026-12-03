# Load balancers

*OpenShift › OpenShift Installation & Setup*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-load-balancers

Arnav was the platform engineer on a four person team at a general insurance company in Pune. The company had bought OpenShift subscriptions to move 40 Java services off old WebLogic servers, and the cluster had to run in their own VMware data centre. That meant a user provisioned install: Arnav would create the virtual machines, the DNS records and the load balancers by hand. The network team owned the F5 appliance, so Arnav filed a ticket asking for "a load balancer for OpenShift on 6443 and 443".

On install night the six VMs booted, the bootstrap node came up, and then nothing happened for 70 minutes. The console of each control plane VM kept printing the same line: `GET https://api-int.ocp.example.in:22623/config/master: dial tcp 10.20.4.10:22623: connect: connection refused`. The F5 had no listener on port 22623, so the control plane nodes could never fetch their configuration. The change window closed at 4 AM and the next slot was eleven days away. Arnav promised the team that the second attempt would start with a load balancer checklist, not a guess.

![Map of this topic. A black header node reads Load balancers. It points to six parts in two rows. Two load balancers, API and ingress, in yellow. Verify before install with curl, ss and health checks, in yellow. Four ports, 6443, 22623, 443 and 80. IPI, UPI and VIPs, who builds the load balancer. HAProxy config, a real working example. Interview questions, what they really ask, in grey.](../images/openshift-load-balancers/1796027294828-436906272.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Load Balancer Does for an OpenShift Cluster

> 💡 **In one line**
> 
> An OpenShift cluster needs two layer 4 load balancers: an API load balancer that spreads Kubernetes API and machine config traffic across the control plane nodes, and an ingress load balancer that spreads application traffic across the nodes running the router pods.

A cluster has three control plane nodes and usually several workers. Clients want one stable name, not a list of nodes. The load balancer gives that name and forwards each new TCP connection to a healthy node.

Both load balancers work at **layer 4**, which means they forward raw TCP and never open the TLS. This matters for the API. The `oc` client and the kubelets log in with client certificates, and a load balancer that terminates TLS would break that handshake. So the rule is simple: TCP passthrough, no SSL offload, no HTTP rewriting.

---

## 2. Two Load Balancers and Their Four Ports

Every user provisioned install, on VMware, bare metal or any platform without a built in load balancer, needs these listeners. A lab can host both on one HAProxy machine.

| Port | Load balancer | Backends | What uses it |
|---|---|---|---|
| 6443 | API | Bootstrap, then the three control plane nodes | Kubernetes API for oc, kubelets, operators and the web console backend |
| 22623 | API (internal only) | Bootstrap, then the three control plane nodes | Machine Config Server, which hands Ignition configs to new nodes |
| 443 | Ingress | Nodes running the router pods, workers by default | HTTPS application routes and the web console |
| 80 | Ingress | Nodes running the router pods, workers by default | Plain HTTP routes, often redirected to HTTPS |

Three DNS names point at these load balancers. `api.ocp.example.in` goes to the external API listener, `api-int.ocp.example.in` goes to the internal API listener that nodes use, and the wildcard `*.apps.ocp.example.in` goes to the ingress load balancer. Port 22623 should only be reachable from inside the cluster network, because it serves node configuration that includes certificates.

---

## 3. The API Load Balancer and the Bootstrap Dance

During a user provisioned install, a temporary **bootstrap** node starts first and runs a temporary control plane. The real control plane nodes boot with a tiny Ignition file whose only job is to say "fetch the rest from api-int on port 22623". That request goes through the API load balancer, which at that moment only has one healthy backend: the bootstrap node.

![Bootstrap flow in two rows. Top row: a new control plane node boots with a tiny Ignition file, it calls the API load balancer on api-int port 22623, highlighted in yellow, and the load balancer forwards it to the bootstrap node, which serves the full machine config. Bottom row: the control plane becomes ready with etcd and the API server up, highlighted in yellow, and the final step, in black, is removing the bootstrap node from both API pools.](../images/openshift-load-balancers/1796027295835-482726629.png)

*The bootstrap node is a backend only for the first part of the install.*

Here is an HAProxy configuration for the API side, close to the example in the Red Hat installation docs. It is a fragment you add under the usual `global` and `defaults` sections.

```plaintext
listen api-server-6443
  bind *:6443
  mode tcp
  option httpchk GET /readyz HTTP/1.0
  option log-health-checks
  balance roundrobin
  server bootstrap 10.20.4.20:6443 verify none check check-ssl inter 10s fall 2 rise 3 backup
  server master0 10.20.4.21:6443 weight 1 verify none check check-ssl inter 10s fall 2 rise 3
  server master1 10.20.4.22:6443 weight 1 verify none check check-ssl inter 10s fall 2 rise 3
  server master2 10.20.4.23:6443 weight 1 verify none check check-ssl inter 10s fall 2 rise 3

listen machine-config-server-22623
  bind *:22623
  mode tcp
  server bootstrap 10.20.4.20:22623 check inter 1s backup
  server master0 10.20.4.21:22623 check inter 1s
  server master1 10.20.4.22:22623 check inter 1s
  server master2 10.20.4.23:22623 check inter 1s
```

*/etc/haproxy/haproxy.cfg on a RHEL 9 load balancer VM, API part.*

- **mode tcp:** forward raw TCP. TLS stays end to end between the client and the API server.
- **option httpchk GET /readyz:** the health check opens TLS to each API server and asks `/readyz`. When an API server starts shutting down it fails this check first, so the load balancer drains it before connections break.
- **check-ssl verify none:** run that check over HTTPS without verifying the internal certificate, which the load balancer does not trust.
- **backup:** the bootstrap node only gets traffic while no control plane node is healthy, which is exactly the early install phase.
- **inter 10s fall 2 rise 3:** check every 10 seconds, mark a node down after 2 failures and up after 3 passes.

Red Hat asks that an API server is pulled from the pool within 30 seconds of `/readyz` failing. A 10 second interval with 2 failures keeps you inside that limit. The API needs no session persistence; any healthy node can answer any request.

---

## 4. The Ingress Load Balancer and the Routers

Application traffic is a different path. The default IngressController runs router pods, which are HAProxy instances managed by OpenShift. They read the Host header and send the request to the right Route. Your external load balancer only needs to reach those router pods on 443 and 80.

![Ingress request flow from top to bottom. A user browser opens https://shop.apps.ocp.example.in. Wildcard DNS for star dot apps points to the ingress load balancer. The ingress load balancer on TCP 443 and 80, highlighted in yellow, forwards to router pods on the worker nodes, also yellow, which read the Host header. The router sends the request to application pods behind a Service, shown in black.](../images/openshift-load-balancers/1796027296885-264021437.png)

*The outer load balancer picks a node. The router inside the cluster picks the app.*

```plaintext
listen ingress-router-443
  bind *:443
  mode tcp
  balance source
  server worker0 10.20.4.31:443 check inter 1s
  server worker1 10.20.4.32:443 check inter 1s
  server worker2 10.20.4.33:443 check inter 1s

listen ingress-router-80
  bind *:80
  mode tcp
  balance source
  server worker0 10.20.4.31:80 check inter 1s
  server worker1 10.20.4.32:80 check inter 1s
  server worker2 10.20.4.33:80 check inter 1s
```

*Ingress part of the same haproxy.cfg.*

`balance source` hashes the client IP, so one user keeps landing on the same router. Red Hat recommends this kind of connection or session persistence for ingress. The router pods run on only two workers by default, because the default IngressController has two replicas. Listing all workers is fine, since the health check marks nodes without a router as down.

On a RHEL load balancer with SELinux enforcing, HAProxy is not allowed to bind ports like 6443 and 22623 until you allow it.

```bash
sudo setsebool -P haproxy_connect_any=1
sudo systemctl enable --now haproxy
sudo ss -tlnp | grep haproxy
```

*Allow HAProxy to use any port, start it, then list its listening sockets.*

```plaintext
LISTEN 0      3000         0.0.0.0:22623      0.0.0.0:*    users:(("haproxy",pid=2214,fd=8))
LISTEN 0      3000         0.0.0.0:6443       0.0.0.0:*    users:(("haproxy",pid=2214,fd=7))
LISTEN 0      3000         0.0.0.0:443        0.0.0.0:*    users:(("haproxy",pid=2214,fd=9))
LISTEN 0      3000         0.0.0.0:80         0.0.0.0:*    users:(("haproxy",pid=2214,fd=10))
```

---

## 5. Checking the Load Balancers Before and After Install

Before install you can prove the listeners and firewall rules. After install you can prove the whole path. These outputs are from a 4.19 cluster on VMware; your versions will differ.

#### Is the API reachable through the load balancer?

```bash
curl -sk https://api.ocp.example.in:6443/version
```

*The /version endpoint answers without a login.*

```plaintext
{
  "major": "1",
  "minor": "32",
  "gitVersion": "v1.32.5",
  "gitTreeState": "clean",
  "goVersion": "go1.23.6",
  "compiler": "gc",
  "platform": "linux/amd64"
}
```

#### Can nodes reach the Machine Config Server?

```bash
curl -skI https://api-int.ocp.example.in:22623/config/master
```

*Run this from a machine on the node network, not from your laptop.*

```plaintext
HTTP/1.1 200 OK
Content-Length: 213504
Content-Type: application/json
```

#### Do application routes work?

```bash
curl -skI https://console-openshift-console.apps.ocp.example.in
```

*The console is itself a Route, so it tests the ingress path end to end.*

```plaintext
HTTP/1.1 200 OK
content-type: text/html; charset=utf-8
strict-transport-security: max-age=31536000; includeSubDomains; preload
```

---

## 6. Who Builds the Load Balancer: IPI, UPI and On Cluster VIPs

| Install type | API load balancer | Ingress load balancer |
|---|---|---|
| IPI on AWS | Installer creates Network Load Balancers, one external and one internal | Ingress Operator creates a cloud load balancer for the router-default Service |
| IPI on Azure or GCP | Installer creates the cloud load balancers | Ingress Operator creates one through a LoadBalancer Service |
| IPI on bare metal or vSphere | keepalived and HAProxy on the nodes share an apiVIPs address | keepalived moves an ingressVIPs address to a node with a router |
| UPI or platform none | You build it: HAProxy, F5, NetScaler or similar | You build it the same way |

For IPI on bare metal and vSphere, you give two free IP addresses in `install-config.yaml`.

```yaml
platform:
  vsphere:
    apiVIPs:
      - 10.20.4.100
    ingressVIPs:
      - 10.20.4.101
```

*Part of install-config.yaml for an IPI vSphere install. Both addresses must be free and on the machine network.*

On a cloud IPI cluster, `oc get svc router-default -n openshift-ingress` shows the load balancer the Ingress Operator created.

---

## 7. Arnav's Install, Done Properly

For the second attempt Arnav skipped the vague ticket and sent the network team a table with every listener, backend and health check. The install finished in 52 minutes.

1. **Listeners first:** 6443 and 22623 on the API virtual server, 443 and 80 on the ingress virtual server, all as TCP passthrough.
2. **Health checks:** HTTPS `GET /readyz` on 6443 every 10 seconds, TCP checks on the others.
3. **DNS:** api and api-int to the API address, `*.apps` to the ingress address, all resolving before any VM boots.
4. **Firewall:** 22623 open only from the 10.20.4.0/24 node network.
5. **Pre check:** `ss` and `curl` from a test VM on the node network showed every port open.
6. **Bootstrap removal:** after `openshift-install wait-for bootstrap-complete` said it was safe, the bootstrap node came out of both API pools.

```bash
openshift-install wait-for bootstrap-complete --dir ocp-install --log-level=info
```

*Waits for the bootstrap phase and tells you when the bootstrap node can go.*

```plaintext
INFO Waiting up to 20m0s (until 2:41AM IST) for the Kubernetes API at https://api.ocp.example.in:6443...
INFO API v1.32.5 up
INFO Waiting up to 45m0s (until 3:08AM IST) for bootstrapping to complete...
INFO It is now safe to remove the bootstrap resources
INFO Time elapsed: 24m37s
```

> 💡 **What changed**
> 
> The F5 was the same box and the VMs were the same VMs. What changed was treating the load balancer as part of the install, with all four ports, real health checks and a test from the node network before anything booted.

---

## 8. Common Myths

**✅ Pros**

- Reality: user provisioned installs need four listeners, and 22623 is the one most often forgotten.
- Reality: both load balancers must be layer 4 TCP passthrough; TLS termination breaks certificate logins.
- Reality: IPI on bare metal and vSphere needs no external load balancer, only two free VIPs.
- Reality: the bootstrap node must leave the pools once bootstrap completes.

**❌ Cons**

- Myth: 6443 and 443 are all an OpenShift cluster needs.
- Myth: an HTTPS load balancer with SSL offload is more secure for the API.
- Myth: every OpenShift install needs a hardware load balancer.
- Myth: the bootstrap backend can stay forever as a harmless extra.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No listener on 22623 | Control plane nodes loop on connection refused and never join | Add 22623 to the API load balancer, internal only |
| Plain TCP check on 6443 | A draining API server keeps getting traffic and calls fail | Use an HTTPS check on /readyz |
| Terminating TLS on the API | oc and kubelets fail certificate authentication | Use TCP passthrough |
| Ingress pool pointing at control plane nodes | Console and routes time out because routers run on workers | Point ingress at nodes that run router pods |
| Leaving the bootstrap backend in | Requests hit a powered off node or a stale API | Remove it after bootstrap-complete |
| Exposing 22623 to the internet | Node configs with certificates can leak | Allow 22623 only from the node network |

---

## 10. Interview Questions on This Topic

Load balancer questions come up for platform and OpenShift admin roles, often as a broken install scenario.

| Question | What a strong answer includes |
|---|---|
| Which load balancers does a UPI install need? | API on 6443 and 22623, ingress on 443 and 80, all layer 4 |
| What is port 22623 for? | Machine Config Server serving Ignition configs, internal only |
| Why not terminate TLS on the API load balancer? | Client certificate authentication needs end to end TLS |
| How should the API health check work? | HTTPS GET /readyz, remove a node within 30 seconds of failing |
| How does IPI on bare metal handle this? | keepalived and HAProxy on the nodes with apiVIPs and ingressVIPs |

#### A weak answer and a strong one

> You need a load balancer in front of the masters on port 6443 and in front of the workers on 443.

> A UPI install needs an API load balancer on 6443 and 22623, with the bootstrap node as a backup backend until bootstrap completes, and an ingress load balancer on 443 and 80 pointing at the router nodes. Both are TCP passthrough. I check 6443 with HTTPS GET /readyz so a draining API server leaves the pool quickly, and I keep 22623 reachable only from the node network. On our VMware install a missing 22623 listener kept the masters from fetching Ignition, so now I test every port before the VMs boot.

The strong answer covers all four ports, health checks, security and a real failure.

---

## 11. Try This Today

You can practise the whole load balancer setup for free on your laptop, no cluster required.

- **Get a VM:** start a free RHEL 9 VM with a Red Hat Developer subscription, or use Rocky Linux 9 in Multipass or VirtualBox.
- **Install HAProxy:** run `sudo dnf install -y haproxy` and copy the API and ingress sections from this lesson into `/etc/haproxy/haproxy.cfg`.
- **Check the config:** run `haproxy -c -f /etc/haproxy/haproxy.cfg` until it prints *Configuration file is valid*.
- **Start and inspect:** set the SELinux boolean, start HAProxy and confirm all four ports with `ss -tlnp`. Every backend will show as down, which is expected without nodes.

---

## 12. Key Takeaways

- OpenShift needs an API load balancer and an ingress load balancer, both layer 4 TCP passthrough.
- The API side serves 6443 for the Kubernetes API and 22623 for the Machine Config Server.
- The ingress side serves 443 and 80 and points at nodes running the router pods.
- Health check the API with HTTPS GET /readyz and remove the bootstrap node after bootstrap completes.
- IPI on clouds builds load balancers for you; IPI on bare metal and vSphere uses apiVIPs and ingressVIPs instead.
- Next up is **Infrastructure requirements**, which covers the machines, CPU, memory, storage and network a cluster needs before you install it.
