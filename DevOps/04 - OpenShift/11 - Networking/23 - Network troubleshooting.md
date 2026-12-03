# Network troubleshooting

*OpenShift › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-network-troubleshooting

Viraj was a platform engineer at a health insurance company in Pune. The claims team ran on an OpenShift 4.16 cluster with 9 worker nodes, and on a Tuesday evening the security team rolled out a new baseline: a `default-deny-all` NetworkPolicy in every namespace that held data. Within two minutes the claims API started failing. Every request that needed the policy database hung for 30 seconds and then died. By 7:40 PM there were 12,000 claims stuck in the queue and the hospital partner portal showed a red banner.

Viraj did what most people do at first. Restarted the claims pods. Restarted the database pod. Checked whether the database password had changed. Scaled the deployment from 4 to 8 replicas. Nothing helped, and 38 minutes went by. The problem was never the app. It was one missing allow rule, and three commands in the right order would have found it in under five minutes. This lesson is that order.

![Map of this topic. A black header node reads Network troubleshooting and points to six parts. The packet path through the pod, DNS, Service and policy. Read the error first, meaning timeout, refused or NXDOMAIN. Checks with oc using endpoints, getent and curl. Fixing NetworkPolicy by allowing only what is needed. Node level tools such as oc debug and tcpdump. And interview questions, what they really ask.](../images/openshift-network-troubleshooting/1796025394215-995839293.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Network Troubleshooting Means in OpenShift

> 💡 **In one line**
> 
> Network troubleshooting in OpenShift is the habit of following a request layer by layer, from the client pod through DNS, the Service, its endpoints, NetworkPolicy and the router, until you find the exact layer where it stops.

OpenShift 4 uses **OVN-Kubernetes** as its default network plugin. Every pod gets an IP from the cluster network (by default `10.128.0.0/14`), every Service gets a virtual IP from the service network (by default `172.30.0.0/16`), and NetworkPolicies are turned into access control rules inside Open vSwitch on each node. Traffic from outside comes in through the **router**, the HAProxy pods in the `openshift-ingress` namespace.

That is a lot of moving parts, and the good news is that each part can be tested on its own. You do not need to be a networking expert. You need a fixed order of checks and the discipline to not restart things before you know which layer is broken.

> Restarting pods is not troubleshooting. It is hoping.

---

## 2. The Path a Request Takes

When the claims API connects to `policy-db.data.svc:5432`, the request goes through these steps. A failure at any one of them looks the same to the app: the connection does not work.

![Path of a request inside the cluster. First row: the client pod, claims-api in the claims namespace, does a DNS lookup through CoreDNS in openshift-dns and gets the Service IP 172.30.84.19 on port 5432, highlighted in yellow. Second row: OVN-Kubernetes, highlighted in yellow, load balances to a pod and applies NetworkPolicy ACLs, and the packet reaches the target pod, policy-db on port 5432, shown in black.](../images/openshift-network-troubleshooting/1796025394965-438944857.png)

*Each box is a separate place where a request can fail, and each one has its own check.*

- **DNS:** the name must resolve to the Service IP. The DNS Operator runs CoreDNS pods in `openshift-dns`.
- **Service:** the Service selector must match the labels on ready pods, or the Service has no endpoints.
- **OVN-Kubernetes:** translates the Service IP to a pod IP and enforces NetworkPolicy before the packet is delivered.
- **Target pod:** the app must actually listen on the port the Service points to.

---

## 3. Read the Error Before You Touch Anything

The exact error message tells you which layer to look at. This is the single most useful skill in network debugging, and most beginners skip it.

![Decision guide. A black header node says read the exact error, it points to one layer, and leads to four boxes. NXDOMAIN or unknown host means check DNS and the name. Connection refused means wrong port or the app is not listening. Connection timed out, highlighted in yellow, means a NetworkPolicy or firewall is dropping packets. A router 503 page, highlighted in yellow, means the Service has no ready endpoints.](../images/openshift-network-troubleshooting/1796025395715-602692971.png)

*Refused means someone answered and said no. Timed out means nobody answered at all.*

| Symptom | Most likely layer | First command |
|---|---|---|
| `Could not resolve host` or NXDOMAIN | DNS name, namespace or search path | `getent hosts NAME` from the pod |
| `Connection refused` | Wrong targetPort or app not listening | `oc get svc NAME -o yaml` |
| `Connection timed out` | NetworkPolicy, egress rules or an external firewall | `oc get networkpolicy -n NS` |
| Router page "Application is not available" (503) | Service has no ready endpoints | `oc get endpointslices -n NS` |
| Works from one pod, fails from another | Policy selects pods by label or namespace | Compare labels with `oc get pods --show-labels` |

Viraj's app logs said `connect timeout after 30000ms`. A timeout, not a refusal. That alone should have pointed straight at NetworkPolicy, which had changed two minutes before the outage.

---

## 4. Step by Step Checks With oc

These checks run from your laptop with the `oc` CLI and normal project access. The outputs are from an OpenShift 4.16 cluster; your names and IPs will differ.

#### Which network plugin is this cluster using?

```bash
oc get network.config/cluster -o jsonpath='{.status.networkType}{"\n"}'
```

```plaintext
OVNKubernetes
```

#### Is the target pod running and ready?

```bash
oc get pods -n data -l app=policy-db -o wide
```

```plaintext
NAME          READY   STATUS    RESTARTS   AGE   IP            NODE       NOMINATED NODE   READINESS GATES
policy-db-0   1/1     Running   0          41d   10.131.0.17   worker-4   <none>           <none>
```

#### Does the Service have endpoints?

```bash
oc get svc policy-db -n data
oc get endpointslices -n data -l kubernetes.io/service-name=policy-db
```

*An empty ENDPOINTS column means the selector does not match any ready pod.*

```plaintext
NAME        TYPE        CLUSTER-IP     EXTERNAL-IP   PORT(S)    AGE
policy-db   ClusterIP   172.30.84.19   <none>        5432/TCP   41d
NAME              ADDRESSTYPE   PORTS   ENDPOINTS     AGE
policy-db-7h2kx   IPv4          5432    10.131.0.17   41d
```

#### Does DNS resolve from the client pod?

```bash
oc exec -n claims deploy/claims-api -- getent hosts policy-db.data.svc.cluster.local
```

*`getent` uses the same resolver as the app, so it is a fair test.*

```plaintext
172.30.84.19    policy-db.data.svc.cluster.local
```

#### Can the client open a TCP connection?

```bash
oc exec -n claims deploy/claims-api -- curl -sv --connect-timeout 5 telnet://policy-db.data.svc:5432
oc exec -n claims deploy/claims-api -- curl -sv --connect-timeout 5 telnet://10.131.0.17:5432
```

*The first line tests through the Service. The second skips the Service and goes straight to the pod IP.*

```plaintext
*   Trying 172.30.84.19:5432...
* Connection timed out after 5001 milliseconds
curl: (28) Connection timed out after 5001 milliseconds
*   Trying 10.131.0.17:5432...
* Connection timed out after 5002 milliseconds
curl: (28) Connection timed out after 5002 milliseconds
```

DNS works, the Service has an endpoint, and even the direct pod IP times out. The Service is not the problem. Something is dropping packets before they reach the pod, so the next stop is NetworkPolicy.

```bash
oc get networkpolicy -n data
oc describe networkpolicy default-deny-all -n data
```

```plaintext
NAME               POD-SELECTOR   AGE
default-deny-all   <none>         52m
Name:         default-deny-all
Namespace:    data
Spec:
  PodSelector:     <none> (Allowing the specific traffic to all pods in this namespace)
  Allowing ingress traffic:
    <none> (Selected pods are isolated for ingress connectivity)
  Not affecting egress traffic
  Policy Types: Ingress
```

---

## 5. Fixing the NetworkPolicy the Right Way

The wrong fix is deleting the deny policy. The security team added it for a good reason. The right fix is a second policy that allows exactly one flow: claims API pods in the `claims` namespace to the database pods on port 5432.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-claims-to-policy-db
  namespace: data
spec:
  podSelector:
    matchLabels:
      app: policy-db
  policyTypes:
    - Ingress
  ingress:
    - from:
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: claims
          podSelector:
            matchLabels:
              app: claims-api
      ports:
        - protocol: TCP
          port: 5432
```

*Policies add up. The deny policy blocks everything, and this one opens a single path on top of it.*

Notice that `namespaceSelector` and `podSelector` sit in the **same** list item. That means both must match: the pod must be labelled `app: claims-api` and live in `claims`. If you put a dash before `podSelector`, they become two separate rules joined by OR, and you open the database to every pod labelled `app: claims-api` in any namespace.

```bash
oc apply -f allow-claims-to-policy-db.yaml
oc exec -n claims deploy/claims-api -- curl -sv --connect-timeout 5 telnet://policy-db.data.svc:5432
```

```plaintext
networkpolicy.networking.k8s.io/allow-claims-to-policy-db created
*   Trying 172.30.84.19:5432...
* Connected to policy-db.data.svc (172.30.84.19) port 5432
```

> **Note**
> 
> A deny all policy on a namespace that serves a Route also blocks the router. Add a policy whose `from` uses a `namespaceSelector` matching the label `policy-group.network.openshift.io/ingress: ""`, as the OpenShift documentation shows, or every Route in that namespace returns errors.

---

## 6. Going Deeper: Node Level Tools

Most problems are solved with the checks above. When they are not, cluster admins have stronger tools.

| Tool | What it shows | Who can use it |
|---|---|---|
| `oc debug node/NODE` | A privileged shell on the node, with `chroot /host` for the host file system | Cluster admins |
| `tcpdump` in the node debug pod | Whether packets leave and whether replies come back | Cluster admins |
| `oc get podnetworkconnectivitycheck -n openshift-network-diagnostics` | Results of the built in checks between nodes and the API | Cluster admins |
| `oc adm must-gather -- gather_network_logs` | Network logs and OVN data bundled for Red Hat support | Cluster admins |
| Network Observability Operator | Flow records and drop reasons in the web console | Admins, and viewers they allow |

```bash
oc debug node/worker-4
tcpdump -nn -i any host 10.128.2.41 and port 5432 -c 4
```

*Run tcpdump inside the debug pod while the client retries. Here 10.128.2.41 is the claims-api pod.*

```plaintext
listening on any, link-type LINUX_SLL2 (Linux cooked v2), snapshot length 262144 bytes
19:52:11.204117 genev_sys_6081 In  IP 10.128.2.41.48712 > 10.131.0.17.5432: Flags [S], seq 2871736001, win 65280, length 0
19:52:12.231904 genev_sys_6081 In  IP 10.128.2.41.48712 > 10.131.0.17.5432: Flags [S], seq 2871736001, win 65280, length 0
19:52:14.279866 genev_sys_6081 In  IP 10.128.2.41.48712 > 10.131.0.17.5432: Flags [S], seq 2871736001, win 65280, length 0
19:52:18.375911 genev_sys_6081 In  IP 10.128.2.41.48712 > 10.131.0.17.5432: Flags [S], seq 2871736001, win 65280, length 0
```

The SYN packets arrive at the node over the Geneve tunnel and are retried again and again, but no SYN ACK ever goes back. The packets reach the node and die before the pod. That is exactly what a policy drop looks like.

> 💡 **The one question that saves hours**
> 
> Before every check, ask: did the packet reach this layer, and did a reply come back? Once you can answer that for DNS, the Service, the pod IP and the node, the broken layer is the first one where the answer turns into no.

---

## 7. Viraj's Incident, Replayed Properly

Here is the same Tuesday evening, done in order. It takes about five minutes.

1. **Read the error:** the app log says connect timeout, so think policy or firewall, not credentials.
2. **Ask what changed:** a `default-deny-all` policy landed in `data` two minutes before the alerts.
3. **Check the target:** `oc get pods -n data -o wide` shows the database running and ready.
4. **Check the Service:** `oc get endpointslices -n data` shows one endpoint, so the selector is fine.
5. **Test from the client:** `getent hosts` works, curl to the Service IP and to the pod IP both time out.
6. **Fix narrowly:** apply `allow-claims-to-policy-db` and confirm the curl now connects.
7. **Prevent it:** ask the security team to ship allow policies together with every deny policy, and to test with curl in a staging namespace first.

The 12,000 queued claims drained in about 9 minutes once the connection opened. In the review, Viraj did not blame the security team. The fix was a checklist in the change template that names every flow a namespace needs.

---

## 8. Common Myths

**✅ Pros**

- Reality: a timeout and a refusal point to different layers, so the error text is your first clue.
- Reality: most cluster network problems are labels, selectors, ports and policies, not the SDN itself.
- Reality: project level users can find most issues with oc get, oc describe and curl from a pod.
- Reality: NetworkPolicies add up, so a narrow allow policy is the safe fix for a deny all.

**❌ Cons**

- Myth: if the app cannot connect, the database or its password must be wrong.
- Myth: when networking breaks, OVN-Kubernetes is probably broken.
- Myth: only cluster admins with node access can debug networking.
- Myth: deleting the deny policy is a fine quick fix.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Restarting pods first | The evidence disappears and the problem stays | Read the error and test each layer |
| Testing only by Service name | You cannot tell DNS, Service and policy apart | Test the name, the Service IP and the pod IP separately |
| Mixing up port and targetPort | Service forwards to a port nothing listens on, so connections are refused | Match targetPort to the container port |
| Splitting namespaceSelector and podSelector into two list items | The rule becomes OR and opens far more than intended | Keep both in one `from` item for AND |
| Forgetting the router in deny all setups | Every Route in the namespace fails | Allow the ingress policy group namespace |

---

## 10. Interview Questions on This Topic

Networking questions are where interviewers separate people who have run OpenShift from people who have only read about it.

| Question | What a strong answer includes |
|---|---|
| A pod cannot reach a Service. How do you debug it? | Pod readiness, endpoints, DNS with getent, curl to Service IP and pod IP, then NetworkPolicy |
| Connection refused vs timed out? | Refused means reached but nothing listening; timed out means dropped on the way |
| A Route shows Application is not available. Why? | The Service behind it has no ready endpoints, or policy blocks the router |
| How are NetworkPolicies combined? | They add up as allow rules; a pod selected by any policy only gets what some policy allows |
| How would you capture packets on a node? | oc debug node, tcpdump on the right interface, look for SYN without SYN ACK |

#### A weak answer and a strong one

> I would check the logs, restart the pods and if it still fails I would raise it with the network team.

> I read the error first. A timeout points at policy or a firewall, refused points at ports. Then I check the target pod is ready, the Service has endpoints, DNS resolves with getent from the client, and curl works to both the Service IP and the pod IP. In one incident the pod IP timed out, which pointed at a new deny all policy, and a narrow allow policy fixed it in minutes.

The strong answer has an order, explains why each check exists and ends with a real incident. That is what an interviewer is listening for.

---

## 11. Try This Today

You can practise this for free in about 30 minutes on the Red Hat Developer Sandbox or on OpenShift Local on your laptop.

- **Deploy two apps:** `oc new-app --name=web registry.access.redhat.com/ubi9/httpd-24` and a second client deployment from the same image.
- **Test the path:** from the client, run `getent hosts web` and `curl -sv --connect-timeout 5 http://web:8080`, and note what works.
- **Break it:** apply a deny all ingress policy with `podSelector: {}` and repeat the curl. Write down the exact error.
- **Fix it:** add a policy that allows only the client pod on port 8080 and confirm the curl works again.
- **Break it differently:** edit the Service so `targetPort` is 9090 and compare the new error with the timeout you saw before.

---

## 12. Key Takeaways

- Follow the request layer by layer: pod, DNS, Service endpoints, NetworkPolicy, router.
- The error text points to the layer: NXDOMAIN is DNS, refused is ports, timed out is a drop, a router 503 is missing endpoints.
- Test the Service name, the Service IP and the pod IP separately to isolate the broken layer.
- Fix deny all policies with narrow allow policies, never by deleting the deny policy.
- oc debug node and tcpdump show whether packets arrive and whether replies go back.
- Next up is **Why Routes**, which explains why OpenShift has its own way to expose apps outside the cluster and what problems it solves.
