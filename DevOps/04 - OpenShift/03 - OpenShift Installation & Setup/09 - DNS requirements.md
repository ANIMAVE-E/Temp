# DNS requirements

*OpenShift › OpenShift Installation & Setup*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-dns-requirements

Samar worked for an IT services company in Chennai and was leading an OpenShift install for a co-operative bank client. It was a user provisioned install on VMware: six virtual machines, two F5 load balancers and DNS records that the bank's own DNS team would create from a ticket. The bank gave Samar one change window, Saturday 9 PM to Sunday 5 AM. Samar raised the DNS ticket with the A records listed and received a reply two days later: done.

At 9:20 PM the VMs powered on. All three control plane nodes came up with the hostname `localhost`, and the bootstrap stalled for over two hours. The DNS team had created the A records but no reverse PTR records, so the nodes could not learn their own names. Samar got the PTR records added at midnight, the bootstrap finished, and then the install hung again for 40 minutes with the console and authentication operators degraded. There was no wildcard record for `*.apps`. At 5 AM the window closed with a half built cluster, and the bank moved the go live by a week.

Nothing was wrong with OpenShift, VMware or the load balancers. Two kinds of DNS record were missing, and this lesson shows how to make sure that never happens to you.

![Map of this topic. A black header node, DNS requirements, points to six parts. The required records, api, api-int and *.apps. Checking before install, dig and a script. Reverse DNS, why nodes need PTR. Samar's bank install, done properly. Cloud and on premises, who creates what. And interview questions, what they really ask.](../images/openshift-dns-requirements/1796033002983-672075243.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Why OpenShift Is So Strict About DNS

> 💡 **In one line**
> 
> OpenShift needs a fixed set of DNS names under ., mainly api, api-int and a wildcard *.apps, plus forward and reverse records for every node in user provisioned installs, and the install fails or hangs if any of them is missing or wrong.

Almost every component in OpenShift finds every other component by name. Nodes find the control plane through `api-int`. Your laptop finds the cluster through `api`. The web console, the OAuth login page and every application route live under `*.apps`. Certificates are issued for these names too, so an IP address is never a substitute.

All names hang off one cluster domain, built from install-config.yaml: `metadata.name` plus `baseDomain`. In Samar's case that was `ocp4` plus `bank.example.in`, giving `ocp4.bank.example.in`.

> If an OpenShift install hangs and nobody knows why, check DNS first. It is the cause more often than anything else.

---

## 2. The Records Every Cluster Needs

For a user provisioned install you create all of these yourself. The names below use Samar's cluster domain.

| Record | Type | Points to | Who uses it |
|---|---|---|---|
| api.ocp4.bank.example.in | A or AAAA, plus PTR | API load balancer | oc, CI tools, admins, nodes |
| api-int.ocp4.bank.example.in | A or AAAA, plus PTR | API load balancer, internal side | All nodes, for Ignition on 22623 and the API on 6443 |
| *.apps.ocp4.bank.example.in | Wildcard A or AAAA | Ingress load balancer | Console, OAuth, every route |
| bootstrap.ocp4.bank.example.in | A or AAAA, plus PTR | Bootstrap machine | Only during install |
| master0 to master2 | A or AAAA, plus PTR | Each control plane node | Hostnames, certificates, API to kubelet calls |
| worker0, worker1 and so on | A or AAAA, plus PTR | Each compute node | Hostnames, oc logs and oc exec |

![Three rows showing who uses each name. Row one: oc, CI and admins outside the cluster use api.ocp4 on port 6443, which points to the API load balancer at 10.20.4.10. Row two: every node, booting or running, uses api-int.ocp4 on ports 6443 and 22623, which points to the same API load balancer on its internal side. Row three: browsers and apps for the console, OAuth and routes use *.apps.ocp4 on ports 443 and 80, which points to the ingress load balancer at 10.20.4.11. The names are yellow and the load balancers black.](../images/openshift-dns-requirements/1796033003978-411313417.png)

*Three names carry almost all traffic. api and api-int can share one load balancer; *.apps always goes to the ingress load balancer.*

- **api versus api-int:** `api` must resolve for clients outside the cluster. `api-int` must resolve from inside the cluster network. In many on premises setups both point to the same load balancer; in private clouds they often differ.
- **The wildcard:** `*.apps` means any name under apps, such as `console-openshift-console.apps.ocp4.bank.example.in`, resolves to the ingress load balancer.
- **No etcd SRV records:** OpenShift 4.4 and later do not need the etcd SRV records that old guides mention.

> **Note**
> 
> The API server must be able to resolve every node name that Kubernetes records. If worker names do not resolve, the install may finish but `oc logs` and `oc exec` fail, because those calls go from the API server to the kubelet by name.

---

## 3. Reverse DNS and How Nodes Get Their Names

Red Hat Enterprise Linux CoreOS nodes need a real hostname before the kubelet can register. A node gets it from DHCP if DHCP hands one out. If not, the node looks up its own IP in reverse DNS. With neither, the hostname stays `localhost`, and three masters called localhost cannot form a cluster.

![Boot sequence of a node in two rows. Row one: the node boots and gets an IP from DHCP, then a reverse lookup where the PTR record gives the hostname, in yellow, then it resolves api-int and fetches Ignition on port 22623, also yellow. Row two: the kubelet joins through api-int on port 6443, the operators start and create the console and OAuth routes, and finally *.apps answers and the install completes, shown in black.](../images/openshift-dns-requirements/1796033005020-464074814.png)

*Every step in this chain depends on a DNS answer. A missing record stops the chain at that step.*

This is what Samar saw on the first night when connecting to a master over SSH. Ignition had worked, so SSH did too, but the node had no name:

```bash
ssh core@10.20.4.51 hostname
```

```plaintext
localhost
```

A missing `api-int` record fails earlier and harder. The node never finishes its first boot, so SSH does not work at all, and the VM console keeps printing lines like these:

```plaintext
ignition[812]: GET https://api-int.ocp4.bank.example.in:22623/config/master: attempt #14
ignition[812]: GET error: Get "https://api-int.ocp4.bank.example.in:22623/config/master": dial tcp: lookup api-int.ocp4.bank.example.in on 10.20.4.5:53: no such host
```

Memorise the phrase `no such host`. In an Ignition log it always means a DNS record is missing or the node is asking the wrong DNS server.

---

## 4. Writing the Records in BIND

Many banks and enterprises still run BIND or Windows DNS. Here is the forward zone Samar handed to the DNS team the second time, as a complete file rather than a ticket description.

```plaintext
$TTL 1W
$ORIGIN bank.example.in.
@               IN  SOA  ns1.bank.example.in. hostmaster.bank.example.in. (2026113001 3H 30M 2W 1W)
@               IN  NS   ns1.bank.example.in.
ns1             IN  A    10.20.4.5
api.ocp4        IN  A    10.20.4.10
api-int.ocp4    IN  A    10.20.4.10
*.apps.ocp4     IN  A    10.20.4.11
bootstrap.ocp4  IN  A    10.20.4.50
master0.ocp4    IN  A    10.20.4.51
master1.ocp4    IN  A    10.20.4.52
master2.ocp4    IN  A    10.20.4.53
worker0.ocp4    IN  A    10.20.4.61
worker1.ocp4    IN  A    10.20.4.62
```

*Forward zone. Names without a trailing dot get bank.example.in. added automatically.*

```plaintext
$TTL 1W
$ORIGIN 4.20.10.in-addr.arpa.
@   IN  SOA  ns1.bank.example.in. hostmaster.bank.example.in. (2026113001 3H 30M 2W 1W)
@   IN  NS   ns1.bank.example.in.
10  IN  PTR  api.ocp4.bank.example.in.
10  IN  PTR  api-int.ocp4.bank.example.in.
50  IN  PTR  bootstrap.ocp4.bank.example.in.
51  IN  PTR  master0.ocp4.bank.example.in.
52  IN  PTR  master1.ocp4.bank.example.in.
53  IN  PTR  master2.ocp4.bank.example.in.
61  IN  PTR  worker0.ocp4.bank.example.in.
62  IN  PTR  worker1.ocp4.bank.example.in.
```

*Reverse zone for 10.20.4.0/24. PTR names must be fully qualified and end with a dot.*

Keep the wildcard narrow. A wildcard at `*.ocp4.bank.example.in` would make every typo resolve to the ingress load balancer and hide a missing `api-int` record until much later. After the install, remove the bootstrap records along with the bootstrap machine.

---

## 5. Cloud and On Premises: Who Creates What

| Install type | What you provide | What the installer creates |
|---|---|---|
| AWS installer provisioned | A public Route 53 hosted zone for the base domain, delegated from your registrar | Public api and *.apps records, plus a private hosted zone with api-int |
| Azure installer provisioned | A public Azure DNS zone and its resource group | The api and *.apps records |
| Google Cloud installer provisioned | A public Cloud DNS managed zone | Public and private records for the cluster |
| vSphere or bare metal with VIPs | api and *.apps records pointing to apiVIPs and ingressVIPs | Keepalived for the VIPs and on node DNS for internal names |
| User provisioned anywhere | Every record in the table above, forward and reverse | Nothing in DNS |

On a cloud install the most common DNS failure is delegation. The Route 53 zone exists, but the registrar still points to old name servers, so the outside world never sees the records the installer creates.

---

## 6. Proving DNS Works Before Install

Run these from the bastion and from the network where the nodes will live, because split DNS can give different answers in different places.

```bash
dig +short api.ocp4.bank.example.in
dig +short api-int.ocp4.bank.example.in
dig +short anything-test.apps.ocp4.bank.example.in
dig +short -x 10.20.4.51
```

*The random name under apps proves the wildcard works, not just one specific record.*

```plaintext
10.20.4.10
10.20.4.10
10.20.4.11
master0.ocp4.bank.example.in.
```

Samar then wrote a script that checks every forward and reverse record against the plan:

```bash
#!/usr/bin/env bash
set -euo pipefail

CLUSTER="${1:-ocp4.bank.example.in}"
DNS_SERVER="${2:-10.20.4.5}"
INGRESS_IP="${3:-10.20.4.11}"
fail=0

check_a() {
  local name="$1" want="$2" got
  got=$(dig +short "@${DNS_SERVER}" "$name" A | tail -1)
  if [ "$got" = "$want" ]; then
    echo "ok    A   $name -> $got"
  else
    echo "FAIL  A   $name -> ${got:-nothing}, expected $want"
    fail=1
  fi
}

check_ptr() {
  local ip="$1" want="$2"
  if dig +short "@${DNS_SERVER}" -x "$ip" | grep -qFx "${want}."; then
    echo "ok    PTR $ip -> $want"
  else
    echo "FAIL  PTR $ip -> no ${want}"
    fail=1
  fi
}

while read -r host ip; do
  check_a "${host}.${CLUSTER}" "$ip"
  check_ptr "$ip" "${host}.${CLUSTER}"
done <<'EOF'
api 10.20.4.10
api-int 10.20.4.10
bootstrap 10.20.4.50
master0 10.20.4.51
master1 10.20.4.52
master2 10.20.4.53
worker0 10.20.4.61
worker1 10.20.4.62
EOF

check_a "check-${RANDOM}.apps.${CLUSTER}" "$INGRESS_IP"
exit "$fail"
```

*check-dns.sh: exits non zero if any record is missing, so it can gate a pipeline or a change ticket.*

Run against the bank's DNS as it was on the first night, the script would have shown the problem in two seconds. Output trimmed:

```plaintext
ok    A   api.ocp4.bank.example.in -> 10.20.4.10
ok    PTR 10.20.4.10 -> api.ocp4.bank.example.in
ok    A   api-int.ocp4.bank.example.in -> 10.20.4.10
ok    PTR 10.20.4.10 -> api-int.ocp4.bank.example.in
ok    A   bootstrap.ocp4.bank.example.in -> 10.20.4.50
FAIL  PTR 10.20.4.50 -> no bootstrap.ocp4.bank.example.in
ok    A   master0.ocp4.bank.example.in -> 10.20.4.51
FAIL  PTR 10.20.4.51 -> no master0.ocp4.bank.example.in
FAIL  A   check-21877.apps.ocp4.bank.example.in -> nothing, expected 10.20.4.11
```

---

## 7. DNS Inside the Cluster After Install

Once the cluster runs, the DNS Operator manages CoreDNS pods in the `openshift-dns` namespace. Pods resolve Service names like `payments.prod.svc.cluster.local` through CoreDNS, and anything outside the cluster is forwarded to the upstream servers in each node's `/etc/resolv.conf`. So the corporate DNS must stay reachable from every node, not just during install.

If one internal zone should go to specific servers, you add a forwarding rule to the DNS Operator instead of editing CoreDNS by hand:

```yaml
apiVersion: operator.openshift.io/v1
kind: DNS
metadata:
  name: default
spec:
  servers:
    - name: corp-dns
      zones:
        - corp.bank.example.in
      forwardPlugin:
        upstreams:
          - 10.20.1.53
          - 10.20.1.54
```

*Apply with oc apply -f. Queries for corp.bank.example.in now go to the two bank DNS servers.*

---

## 8. Samar's Install, Done Properly

1. **Send zone files, not descriptions:** the DNS team got both zone files above and copied them almost line for line.
2. **Check from two places:** Samar ran check-dns.sh from the bastion and from a test VM on the node VLAN.
3. **Gate the change:** the bank's change ticket required a clean script run attached before VMs could power on.
4. **Test the wildcard with a random name:** not just console, which someone might have added by hand.
5. **Clean up:** removed the bootstrap A and PTR records the morning after.

In the next window the script printed only `ok` lines on the Wednesday before. On Saturday the nodes came up with the right names, the bootstrap finished in 22 minutes and the full install completed in 64 minutes.

> 💡 **What changed**
> 
> Samar stopped treating DNS as someone else's ticket and started treating it as part of the install, with a written spec and an automated check.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: user provisioned installs need PTR records for the nodes and the API names.
- Reality: api-int must resolve from the nodes, which may use a different DNS view than your laptop.
- Reality: a wildcard needs testing with a random name, because a single record can hide a missing wildcard.
- Reality: on cloud installs, a hosted zone is useless until the registrar delegates to it.

**❌ Cons**

- Myth: only forward A records matter.
- Myth: if dig works on my laptop, the nodes will see the same thing.
- Myth: if the console URL resolves, the wildcard is fine.
- Myth: creating the Route 53 zone is all the DNS work on AWS.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No PTR records and no DHCP hostnames | Nodes come up as localhost and bootstrap stalls | Create PTR records for every node, or hand out names via DHCP |
| Missing *.apps wildcard | Console and authentication operators degrade, install times out | Add the wildcard and test with a random name |
| api-int only in public DNS | Nodes on a private network cannot fetch Ignition | Make api-int resolvable from the node network |
| Wildcard one level too high | Typos resolve and hide missing records | Wildcard only under apps |
| Worker names not resolvable by the API server | oc logs and oc exec fail after install | Forward records for every node, checked before install |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Which DNS records does OpenShift need? | api, api-int, *.apps, plus bootstrap and node A and PTR records for UPI |
| What is the difference between api and api-int? | External clients versus nodes; api-int also serves the Machine Config Server on 22623 |
| Why are PTR records needed? | Nodes take their hostname from reverse DNS when DHCP does not provide one |
| The install hangs with no such host in Ignition logs. What next? | dig the name from the node network, check the DNS server in resolv.conf, check the zone |
| What DNS does the installer create on AWS? | Records in the public hosted zone plus a private zone with api-int |

#### A weak answer and a strong one

> OpenShift needs DNS for the API and the apps so users can reach the cluster.

> OpenShift needs api for clients, api-int for nodes including the Machine Config Server on 22623, and a wildcard under apps for the console, OAuth and routes. On UPI every node also needs A and PTR records, because nodes take their hostname from reverse DNS. I check all of it with dig from the node network before power on, and I test the wildcard with a random name. On one bank install missing PTR records left the masters named localhost, so I now gate installs on a DNS check script.

The strong answer names each record, says who uses it, explains reverse DNS and shows a habit learned from a real failure.

---

## 11. Try This Today

Practise all of this on any Linux or macOS machine for free, with no cluster needed.

- **Query real DNS:** run `dig +short -x 8.8.8.8` and `dig +short www.redhat.com` to see reverse and forward lookups.
- **Run a local DNS server:** install dnsmasq in a free tier Ubuntu instance or a local VM, and add `address=/apps.ocp4.lab.test/192.168.56.11` to create a wildcard.
- **Add the rest:** add `host-record` lines for api, api-int and three masters, then point dig at `@127.0.0.1`.
- **Test:** adapt check-dns.sh to your lab names and make it pass, then delete one record and watch it fail.

---

## 12. Key Takeaways

- Every cluster needs api, api-int and a wildcard *.apps under the cluster domain.
- User provisioned installs also need A and PTR records for the bootstrap, masters and workers.
- Without PTR records or DHCP hostnames, nodes boot as localhost and the install stalls.
- Check DNS from the node network with dig and a script before any machine powers on.
- On cloud installs you provide the delegated zone and the installer creates the records.
- Next up is **Load balancers**, which builds the two load balancers these DNS names point to and the four ports behind them.
