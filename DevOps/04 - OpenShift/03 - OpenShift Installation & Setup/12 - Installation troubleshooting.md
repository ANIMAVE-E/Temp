# Installation troubleshooting

*OpenShift › OpenShift Installation & Setup*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-installation-troubleshooting

Kartik was the only OpenShift person on the platform team of a logistics company in Pune. The company tracked about 9,000 delivery vans, and leadership wanted the tracking APIs moved off old virtual machines and onto OpenShift 4.18 before the Diwali rush. The plan was simple on paper: seven VMware virtual machines in the company data centre, one bootstrap node, three control plane nodes and three workers, installed with user provisioned infrastructure.

The first attempt hung at *Waiting for bootstrapping to complete* and failed after about 50 minutes. Kartik wiped the VMs and tried again. Same result. On the third try a colleague suggested a newer installer build, which changed nothing. Two working days were gone, the vendor partner was charging ₹18,000 a day for an engineer who was waiting around, and nobody had actually opened a single log. This lesson is the method Kartik should have followed from the first failure.

![Map of this topic. A black header node reads Installation troubleshooting and points to six parts. Find the failed phase, which wait timed out. DNS and load balancer, api, api-int and apps. After bootstrap, CSRs and operators. Logs that matter, the journal and the log bundle. Kartik's lost days, three failed attempts. Interview questions, what they really ask.](../images/openshift-installation-troubleshooting/1796032695594-574910406.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Installation Troubleshooting Really Means

> 💡 **In one line**
> 
> Installation troubleshooting is working out which phase of the OpenShift install failed, reading the logs that belong to that phase, and fixing the underlying infrastructure problem, usually DNS, load balancing, networking, time or certificates, instead of retrying blindly.

An OpenShift install is not one long step. It is a chain of handoffs, and each handoff depends on something outside OpenShift: a DNS record, a load balancer port, a firewall rule, a clock that is correct. When an install fails, OpenShift itself is rarely broken. Something it depends on is missing or wrong.

The installer, `openshift-install`, helps you more than it seems. It writes a detailed log to `.openshift_install.log` inside the install directory, prints which phase timed out, and can collect logs from the bootstrap and control plane nodes in one command. The skill is knowing where to look first.

> Retrying an install without reading a log is not troubleshooting. It is hoping.

---

## 2. The Phases Where Installs Fail

Every install method, whether installer provisioned, user provisioned or agent based, walks through roughly the same phases. Knowing them tells you which machine to look at.

![The OpenShift install phases in two rows. Top row, left to right: Ignition configs, made by the installer. Bootstrap node, which runs a temporary control plane. Control plane, highlighted in yellow, whose nodes fetch their Ignition on port 22623. Bottom row, left to right: Bootstrap complete, highlighted in yellow, after which you remove it from the load balancer. Workers join once their CSRs are approved. The final black node is Install complete, where all operators are Available.](../images/openshift-installation-troubleshooting/1796032697220-62742644.png)

*Each arrow is a handoff, and each handoff depends on DNS, the load balancer or the network.*

- **Ignition configs:** the installer turns `install-config.yaml` into `bootstrap.ign`, `master.ign` and `worker.ign`. These carry certificates that expire after 24 hours, so stale configs from an old attempt cause strange failures.
- **Bootstrap:** the bootstrap node boots, starts a temporary control plane and serves the Machine Config Server on port 22623.
- **Control plane:** the three control plane nodes fetch their full config from `api-int` on port 22623, form etcd and take over the API.
- **Bootstrap complete:** the installer reports that the bootstrap node is no longer needed. You remove it from the load balancer and can delete it.
- **Workers and operators:** workers join, their certificate signing requests are approved, and every cluster operator must become Available.

---

## 3. Reading the Installer Output First

For user provisioned installs you start the waits yourself. The `--log-level=debug` flag prints far more detail to the screen, and the full debug log always lands in `.openshift_install.log` anyway.

```bash
openshift-install wait-for bootstrap-complete --dir ocp-install --log-level=info
openshift-install wait-for install-complete --dir ocp-install
grep -E 'level=(error|warning)' ocp-install/.openshift_install.log | tail -20
```

*Wait for the bootstrap phase, then for the whole install, and pull warnings and errors out of the log file.*

This is what Kartik saw on every attempt. The output is from an OpenShift 4.18 installer; the cluster name and times are from the story, and yours will differ.

```plaintext
INFO Waiting up to 20m0s (until 10:52AM IST) for the Kubernetes API at https://api.ocp4.trackfast.in:6443...
INFO API v1.31.6 up
INFO Waiting up to 30m0s (until 11:03AM IST) for bootstrapping to complete...
ERROR Bootstrap failed to complete: timed out waiting for the condition
ERROR Failed to wait for bootstrapping to complete. This error usually happens when there is a problem with control plane hosts that prevents the control plane operators from creating the control plane.
INFO Use the following commands to gather logs from the cluster
INFO openshift-install gather bootstrap --help
```

Read it carefully. *API up* means the bootstrap node, DNS for `api` and the load balancer on 6443 all work. The failure came after that, while waiting for the control plane nodes. So the problem sits between the control plane nodes and the bootstrap node, and the installer even says so.

![Decision tree for a stuck install. The black start node asks which wait timed out. Three branches: API never comes up during the first 20 minute wait, leading to check api DNS and the load balancer on port 6443 and the bootstrap journal. Bootstrap never completes because masters are not joining, leading to check api-int and port 22623, then gather bootstrap. Install never completes because operators are not Available, leading to check nodes and CSRs, then oc get co.](../images/openshift-installation-troubleshooting/1796032698401-27234497.png)

*The phase that timed out tells you where to look first.*

---

## 4. Logs From the Bootstrap and Control Plane Nodes

Red Hat Enterprise Linux CoreOS nodes accept SSH only as the `core` user with the key you put in `sshKey` in `install-config.yaml`. If you forgot that key, you lose this whole section, so always set it.

#### Watch the bootstrap node live

```bash
ssh core@10.20.0.9
journalctl -b -f -u release-image.service -u bootkube.service
```

*release-image pulls the release payload and bootkube.service drives the temporary control plane. Errors pulling images or talking to etcd show up here.*

#### Look at a control plane node console

When a control plane node cannot fetch its Ignition config, it never gets far enough for SSH. Open its VM console instead. Kartik finally did this on day three and saw this, repeating every few seconds.

```plaintext
ignition[812]: GET https://api-int.ocp4.trackfast.in:22623/config/master: attempt #47
ignition[812]: GET error: Get "https://api-int.ocp4.trackfast.in:22623/config/master": dial tcp: lookup api-int.ocp4.trackfast.in on 10.20.0.2:53: no such host
```

*no such host* is a DNS failure. The `api` record existed, which is why the API came up, but nobody had created `api-int`. The control plane nodes could never fetch their config, so bootstrapping could never complete.

#### Collect everything in one bundle

```bash
openshift-install gather bootstrap --dir ocp-install \
  --bootstrap 10.20.0.9 \
  --master 10.20.0.10 --master 10.20.0.11 --master 10.20.0.12
```

*Collects journals, container logs and rendered assets from the bootstrap and each control plane node into one archive.*

```plaintext
INFO Pulling debug logs from the bootstrap machine
INFO Bootstrap gather logs captured here "/home/kartik/ocp-install/log-bundle-20261124110412.tar.gz"
```

Unpack the bundle and look at the bootstrap journals and the folder for each control plane node. This bundle is also exactly what Red Hat support asks for when you open a case about a failed install.

---

## 5. DNS and Load Balancer Checks Before You Retry

Most failed user provisioned installs come down to these records and ports. Check them from a machine on the same network as the nodes, not from your laptop on VPN.

| Record or port | Points to | Used for |
|---|---|---|
| api.CLUSTER.DOMAIN | API load balancer | oc, the console and the installer reach the API |
| api-int.CLUSTER.DOMAIN | Internal API load balancer | Nodes reach the API and fetch Ignition |
| *.apps.CLUSTER.DOMAIN | Ingress load balancer | Routes, including console and OAuth |
| Port 6443 | Bootstrap and control plane nodes | Kubernetes API |
| Port 22623 | Bootstrap and control plane nodes | Machine Config Server, Ignition for nodes |
| Ports 443 and 80 | Nodes running the router, usually workers | Application and console traffic |
| Reverse DNS (PTR) | Each node IP to its hostname | Nodes get correct hostnames on boot |

Kartik turned the checks into a small script that runs in a few seconds before every attempt.

```bash
#!/usr/bin/env bash
set -euo pipefail

CLUSTER="ocp4.trackfast.in"
LB="10.20.0.5"
NODES="10.20.0.9 10.20.0.10 10.20.0.11 10.20.0.12"

for name in api api-int test.apps; do
  ip=$(dig +short "${name}.${CLUSTER}")
  if [ -z "${ip}" ]; then
    echo "FAIL ${name}.${CLUSTER} does not resolve"
  else
    echo "OK   ${name}.${CLUSTER} -> ${ip}"
  fi
done

for node in ${NODES}; do
  host=$(dig +short -x "${node}")
  echo "PTR  ${node} -> ${host:-MISSING}"
done

for port in 6443 22623 443 80; do
  if nc -z -w 3 "${LB}" "${port}"; then
    echo "OK   ${LB}:${port} is listening"
  else
    echo "FAIL ${LB}:${port} is not listening"
  fi
done
```

*preflight.sh checks forward DNS, reverse DNS and load balancer ports. It passes shellcheck cleanly.*

```plaintext
OK   api.ocp4.trackfast.in -> 10.20.0.5
FAIL api-int.ocp4.trackfast.in does not resolve
OK   test.apps.ocp4.trackfast.in -> 10.20.0.6
PTR  10.20.0.9 -> bootstrap.ocp4.trackfast.in.
PTR  10.20.0.10 -> master-0.ocp4.trackfast.in.
PTR  10.20.0.11 -> master-1.ocp4.trackfast.in.
PTR  10.20.0.12 -> master-2.ocp4.trackfast.in.
OK   10.20.0.5:6443 is listening
FAIL 10.20.0.5:22623 is not listening
OK   10.20.0.5:443 is listening
OK   10.20.0.5:80 is listening
```

Two failures, and both block the control plane: no `api-int` record and no load balancer frontend on 22623. Once the bootstrap node is up you can also test the Machine Config Server directly with `curl -k https://api-int.ocp4.trackfast.in:22623/config/master`; a large JSON Ignition document means it works.

> **Note**
> 
> A load balancer that is listening only proves the frontend exists. It still needs health checks that send traffic to the bootstrap node during install and stop once you remove it.

---

## 6. After Bootstrap: Nodes, CSRs and Cluster Operators

If `wait-for install-complete` times out, the cluster is already running, so use `oc` with the admin kubeconfig the installer wrote.

```bash
export KUBECONFIG=ocp-install/auth/kubeconfig
oc get nodes
oc get csr
oc get clusteroperators
```

*Nodes that have joined, pending certificate requests, and the health of every cluster operator.*

```plaintext
NAME                         STATUS   ROLES                  AGE   VERSION
master-0.ocp4.trackfast.in   Ready    control-plane,master   41m   v1.31.6
master-1.ocp4.trackfast.in   Ready    control-plane,master   41m   v1.31.6
master-2.ocp4.trackfast.in   Ready    control-plane,master   40m   v1.31.6

NAME        AGE   SIGNERNAME                                    REQUESTOR                                                                   REQUESTEDDURATION   CONDITION
csr-4kq7m   12m   kubernetes.io/kube-apiserver-client-kubelet   system:serviceaccount:openshift-machine-config-operator:node-bootstrapper   <none>              Pending
csr-9xbtd   11m   kubernetes.io/kube-apiserver-client-kubelet   system:serviceaccount:openshift-machine-config-operator:node-bootstrapper   <none>              Pending
csr-r2wlp   11m   kubernetes.io/kube-apiserver-client-kubelet   system:serviceaccount:openshift-machine-config-operator:node-bootstrapper   <none>              Pending

NAME             VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
authentication   4.18.12   False       True          True       33m     OAuthServerRouteEndpointAccessibleControllerAvailable: ...
console          4.18.12   False       True          False      30m     DeploymentAvailable: 0 replicas available for console deployment
ingress                    False       True          True       35m     The "default" ingress controller reports Available=False ...
```

Only the three control plane nodes are Ready, and three worker CSRs are Pending. On user provisioned infrastructure nobody approves worker CSRs automatically, so the workers never join. With no workers, the router pods have nowhere to run, so ingress fails, and authentication and console fail because they depend on routes. One root cause, three unhappy operators.

```bash
oc get csr -o go-template='{{range .items}}{{if not .status}}{{.metadata.name}}{{"\n"}}{{end}}{{end}}' | xargs oc adm certificate approve
```

*Approves every pending CSR. Run it again a minute later, because each worker then sends a second, kubelet serving CSR.*

Approve only CSRs you expect, from nodes you built. On a running cluster an unknown CSR deserves a question, not an approval. After both rounds, `oc get nodes` shows six Ready nodes and the operators turn Available one by one. `oc describe clusteroperator NAME` and `oc adm must-gather` are your next tools if one stays degraded.

---

## 7. Kartik's Install, Replayed Properly

Here is the same install once Kartik works by phase instead of by retry. It finished in about 1 hour 40 minutes.

1. **Start clean:** generate fresh Ignition configs from a saved copy of `install-config.yaml`, because the installer consumes the original and the old configs were days old.
2. **Preflight:** run `preflight.sh`. The network team adds the `api-int` record and a 22623 frontend on the load balancer.
3. **Boot in order:** bootstrap first, then the three control plane nodes, then workers, while watching `journalctl` on the bootstrap node.
4. **Wait for bootstrap:** `wait-for bootstrap-complete` finishes in 24 minutes. Remove the bootstrap node from the load balancer pools.
5. **Approve CSRs:** two rounds of approvals, and all three workers become Ready.
6. **Finish:** `wait-for install-complete` prints the console URL and the kubeadmin password location.

> 💡 **What changed**
> 
> Kartik used the same VMs, the same installer and the same network team. The difference was reading the line that said where the failure was, then checking the one dependency that phase needed. Three blind retries took two days; one targeted fix took under two hours.

---

## 8. Common Myths

**✅ Pros**

- Reality: most install failures are DNS, load balancer, firewall or time problems outside OpenShift.
- Reality: the installer prints the failed phase and writes a full debug log in the install directory.
- Reality: worker CSRs on user provisioned installs must be approved by you.
- Reality: a fresh retry with old Ignition configs can fail on expired certificates.

**❌ Cons**

- Myth: a failed install means the OpenShift release is buggy.
- Myth: the installer gives no useful information, so you must guess.
- Myth: workers join a new cluster on their own on every platform.
- Myth: you can reuse the same install directory and configs for days.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Retrying without reading logs | The same failure repeats and days are lost | Read the timed out phase and the matching logs first |
| Missing the api-int record | Control plane nodes never fetch Ignition | Create api, api-int and *.apps before you start |
| No sshKey in install-config.yaml | You cannot log in to nodes to debug | Always set sshKey and keep the private key safe |
| Reusing Ignition configs older than 24 hours | Certificate errors during bootstrap | Regenerate configs from a saved install-config.yaml |
| Clocks out of sync on nodes | TLS and etcd errors that look random | Point every node at a working NTP source with chrony |
| Approving every CSR without checking | An unknown machine could join the cluster | Approve only CSRs from nodes you built |

---

## 10. Interview Questions on This Topic

Platform and OpenShift admin roles often ask about a failed install, because it shows whether a candidate understands how the cluster is put together.

| Question | What a strong answer includes |
|---|---|
| An install timed out at bootstrap. What do you do? | Read the phase, check api-int and 22623, journalctl on bootstrap, gather bootstrap |
| What is the bootstrap node for? | Temporary control plane and Machine Config Server, removed after bootstrap completes |
| Which DNS records does OpenShift need? | api, api-int, *.apps and reverse records for nodes |
| Why are workers not joining after install? | Pending CSRs on user provisioned infrastructure, approve with oc adm certificate approve |
| Where are the installer logs? | .openshift_install.log in the install directory, plus the gather bootstrap bundle |

#### A weak answer and a strong one

> If the install fails I destroy the cluster and run the installer again, maybe with a newer version.

> First I check which wait timed out. If the API came up but bootstrap never completed, the control plane nodes probably could not reach api-int on 22623, so I look at their consoles, run journalctl on the bootstrap node and collect a bundle with openshift-install gather bootstrap. On one install the cause was a missing api-int DNS record, and after that I added a preflight script for DNS and load balancer ports.

The strong answer follows the phases, names real commands and ports, and ends with a lesson the candidate turned into a habit.

---

## 11. Try This Today

You do not need a data centre to practise the troubleshooting habits. This takes about 30 minutes.

- **Get the installer:** download `openshift-install` for Linux or macOS from the Red Hat Hybrid Cloud Console with a free Red Hat developer account, and run `openshift-install version`.
- **Generate configs offline:** write an `install-config.yaml` with `platform: none: {}`, save a copy, then run `openshift-install create ignition-configs --dir lab` and note that the original file is gone.
- **Read the log:** open `lab/.openshift_install.log` and find the debug lines the installer wrote.
- **Run the preflight:** adapt `preflight.sh` to a domain you control or to your home lab DNS, and run `shellcheck` on it.

---

## 12. Key Takeaways

- Find the phase that failed first: API up, bootstrap complete or install complete.
- Bootstrap failures usually mean control plane nodes cannot reach api-int on port 22623.
- journalctl on the bootstrap node and openshift-install gather bootstrap give you the real errors.
- After bootstrap, check oc get nodes, oc get csr and oc get clusteroperators in that order.
- Keep a copy of install-config.yaml and never reuse Ignition configs older than 24 hours.
- Next up is **oc login**, which shows how to sign in to your new cluster with the kubeadmin user, tokens and identity providers.
