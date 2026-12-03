# User-provisioned infrastructure

*OpenShift › OpenShift Installation & Setup*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-user-provisioned-infrastructure

Aadhya was the platform lead at a stock broking firm in Mumbai. The firm ran its trading back office in its own data centre in Navi Mumbai, and the regulator's audit team had one firm rule: nothing gets cloud credentials or admin access to the data centre. The firm wanted OpenShift for 40 internal services that settle about 3 lakh trades a day. Aadhya first tried the installer provisioned route, where the installer creates machines and load balancers by itself. The security team rejected it in one meeting, because the installer would need vCenter admin rights and would create network objects nobody had approved.

So Aadhya went the other way, with seven bare metal servers and a ticket to the network team for DNS and the F5 load balancer. The first attempt burned two weeks. The change request for DNS took five working days, and by the time it was approved, the Ignition files on the web server were 4 days old and their certificates had expired. The second attempt sat at *Waiting for bootstrapping to complete* for 40 minutes and failed, because nobody had created the `api-int` record. This topic is everything Aadhya wished someone had written down first.

![Map of this topic. A black header node named User-provisioned infrastructure points to six parts. What UPI means, you build and the installer configures. What you must provide, machines, DNS and a load balancer. UPI versus IPI, when each one fits. Ignition and RHCOS, booting every machine. Finishing the install, bootstrap, CSRs and operators. Interview questions, what they really ask.](../images/openshift-user-provisioned-infrastructure/1796032777170-599555192.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What User-Provisioned Infrastructure Means

> 💡 **In one line**
> 
> User-provisioned infrastructure (UPI) is the OpenShift install method where you create and own every machine, DNS record, load balancer and network path yourself, and the openshift-install program only generates the configuration that turns those machines into a cluster.

In an **installer-provisioned infrastructure** (IPI) install, you give `openshift-install` cloud or vCenter credentials and it builds everything: virtual machines, load balancers, DNS entries and security groups. In a UPI install, the installer never touches your infrastructure. It turns your `install-config.yaml` into manifests and three **Ignition** files. You boot Red Hat Enterprise Linux CoreOS (RHCOS) on your own machines with those files, and the machines assemble themselves into a cluster.

UPI is supported on bare metal, vSphere, the major clouds, IBM Z and IBM Power. The most common real use is an enterprise data centre where separate teams own compute, network and DNS, exactly like Aadhya's firm.

---

## 2. What You Must Provide Before You Start

Every item below is your job in UPI. Missing any one of them is the most common reason installs hang.

| What | Minimum for a standard cluster | Why it is needed |
|---|---|---|
| Bootstrap machine | 1 machine, 4 vCPU, 16 GB RAM, 100 GB disk | Runs a temporary control plane that builds the real one, then is removed |
| Control plane machines | 3 machines, 4 vCPU, 16 GB RAM, 100 GB disk each | Run the API server, etcd and the Machine Config Server |
| Compute (worker) machines | At least 2, 2 vCPU, 8 GB RAM, 100 GB disk each | Run the router pods and your applications |
| DNS records | api, api-int, *.apps, plus A and PTR records for each node | Nodes and clients find the API and apps by name |
| Load balancer | Ports 6443, 22623, 443 and 80 | Spreads API, Machine Config and app traffic across nodes |
| HTTP server | Any web server the machines can reach | Serves the Ignition files during first boot |
| Network access | Internet or a mirror registry, plus NTP | Nodes pull release images and need correct time |

For DNS, the cluster name and base domain build every name. With `metadata.name: prod` and `baseDomain: nm.tradeco.internal`, Aadhya needed these records. The zone below is the one the network team finally loaded.

```plaintext
api.prod.nm.tradeco.internal.       IN A  10.40.0.5
api-int.prod.nm.tradeco.internal.   IN A  10.40.0.5
*.apps.prod.nm.tradeco.internal.    IN A  10.40.0.5
bootstrap.prod.nm.tradeco.internal. IN A  10.40.0.20
cp1.prod.nm.tradeco.internal.       IN A  10.40.0.21
cp2.prod.nm.tradeco.internal.       IN A  10.40.0.22
cp3.prod.nm.tradeco.internal.       IN A  10.40.0.23
w1.prod.nm.tradeco.internal.        IN A  10.40.0.31
w2.prod.nm.tradeco.internal.        IN A  10.40.0.32
w3.prod.nm.tradeco.internal.        IN A  10.40.0.33
```

*All three cluster names point at the load balancer VIP 10.40.0.5. Reverse PTR records for every node are strongly recommended, because RHCOS can take its hostname from reverse DNS.*

---

## 3. How the Pieces Connect

The load balancer is the heart of a UPI cluster. It has four listeners, and each one sends traffic to a different group of machines.

![UPI network layout from top to bottom. Your DNS with the api, api-int and wildcard apps records points to your load balancer, highlighted in yellow, which listens on ports 6443, 22623, 443 and 80. The load balancer has three targets in one row. The bootstrap machine, shown in grey, receives ports 6443 and 22623 and is temporary. The three control plane machines, highlighted in yellow, receive ports 6443 and 22623. The workers receive ports 443 and 80 for apps. The control plane and the workers both lead to the final black node, a running cluster on machines you own.](../images/openshift-user-provisioned-infrastructure/1796032778016-341073601.png)

*The load balancer sends API and Machine Config traffic to the control plane and app traffic to the workers.*

- **Port 6443:** the Kubernetes API. External clients use `api`, nodes use `api-int`. Health check on `/readyz`.
- **Port 22623:** the Machine Config Server. New nodes fetch their full configuration from it on first boot. It should only be reachable inside the cluster network.
- **Ports 443 and 80:** application ingress. They go to whichever nodes run the default IngressController's router pods, which are the workers in a standard cluster.

Aadhya's team used HAProxy for the lab cluster before the F5 rules were ready. This is the configuration that matches the DNS zone above.

```plaintext
frontend api
    bind *:6443
    mode tcp
    default_backend api
backend api
    mode tcp
    balance roundrobin
    option httpchk GET /readyz HTTP/1.0
    http-check expect status 200
    server bootstrap 10.40.0.20:6443 check check-ssl verify none
    server cp1 10.40.0.21:6443 check check-ssl verify none
    server cp2 10.40.0.22:6443 check check-ssl verify none
    server cp3 10.40.0.23:6443 check check-ssl verify none

frontend machine-config
    bind *:22623
    mode tcp
    default_backend machine-config
backend machine-config
    mode tcp
    balance roundrobin
    server bootstrap 10.40.0.20:22623 check
    server cp1 10.40.0.21:22623 check
    server cp2 10.40.0.22:22623 check
    server cp3 10.40.0.23:22623 check

frontend ingress-https
    bind *:443
    mode tcp
    default_backend ingress-https
backend ingress-https
    mode tcp
    balance source
    server w1 10.40.0.31:443 check
    server w2 10.40.0.32:443 check
    server w3 10.40.0.33:443 check

frontend ingress-http
    bind *:80
    mode tcp
    default_backend ingress-http
backend ingress-http
    mode tcp
    balance source
    server w1 10.40.0.31:80 check
    server w2 10.40.0.32:80 check
    server w3 10.40.0.33:80 check
```

*haproxy.cfg on the load balancer host. Every listener is plain TCP because TLS ends on the cluster, not on the load balancer.*

---

## 4. UPI Compared With IPI and Agent-Based Installs

|  | IPI | UPI | Agent-based or Assisted |
|---|---|---|---|
| Who creates machines | The installer | You | You |
| Who creates DNS and load balancer | The installer on clouds | You | You for DNS, VIPs can be in cluster |
| Credentials the installer needs | Cloud or vCenter admin rights | None | None |
| Bootstrap machine | Created and deleted for you | You create and remove it | Not needed, a host takes the role |
| Machine API scaling later | Yes on supported platforms | Usually no, you add nodes by hand | Depends on platform |
| Effort | Low | Highest | Medium |

UPI gives full control and works where no other method is allowed, but it is the most manual path. Many teams now use the Assisted Installer or the agent-based installer for bare metal, and keep UPI for cases where security rules or an unusual network layout demand it.

---

## 5. Preparing install-config.yaml and Ignition Files

Everything starts from a jump box with `openshift-install` and `oc` downloaded from the Red Hat console, plus your pull secret. This is Aadhya's `install-config.yaml`.

```yaml
apiVersion: v1
baseDomain: nm.tradeco.internal
metadata:
  name: prod
compute:
  - name: worker
    hyperthreading: Enabled
    replicas: 0
controlPlane:
  name: master
  hyperthreading: Enabled
  replicas: 3
networking:
  networkType: OVNKubernetes
  clusterNetwork:
    - cidr: 10.128.0.0/14
      hostPrefix: 23
  serviceNetwork:
    - 172.30.0.0/16
  machineNetwork:
    - cidr: 10.40.0.0/24
platform:
  none: {}
fips: false
pullSecret: '{"auths": {"cloud.openshift.com": {"auth": "b3Blbn...", "email": "aadhya@tradeco.internal"}}}'
sshKey: 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAI... aadhya@jumpbox'
```

*`platform: none` means bare metal UPI with no platform integration. `compute.replicas: 0` because you boot workers yourself.*

- **compute.replicas: 0:** the installer cannot create workers in UPI, so you set zero and add them by booting machines with `worker.ign`.
- **networkType: OVNKubernetes:** the default and only supported network plugin for new clusters.
- **pullSecret and sshKey:** the pull secret from the Red Hat console and your public key, so you can SSH as `core` to debug.

Back up this file before the next step, because the installer consumes and deletes it.

```bash
#!/usr/bin/env bash
set -euo pipefail

mkdir -p ~/ocp-prod
cp install-config.yaml ~/ocp-prod/
cd ~/ocp-prod

openshift-install create manifests --dir .
sed -i 's/mastersSchedulable: true/mastersSchedulable: false/' manifests/cluster-scheduler-02-config.yml
openshift-install create ignition-configs --dir .

sudo cp ./*.ign /var/www/html/ignition/
sudo chmod 644 /var/www/html/ignition/*.ign
ls -l /var/www/html/ignition/
```

*Create manifests, keep control plane nodes free of app pods, generate Ignition files and publish them on the HTTP server.*

```plaintext
-rw-r--r--. 1 root root  288751 Nov 28 10:41 bootstrap.ign
-rw-r--r--. 1 root root    1721 Nov 28 10:41 master.ign
-rw-r--r--. 1 root root    1721 Nov 28 10:41 worker.ign
```

Notice the sizes. `bootstrap.ign` is large because it carries everything the temporary control plane needs. `master.ign` and `worker.ign` are tiny pointer files that tell each node to fetch its real config from `https://api-int...:22623`, which is why port 22623 and the `api-int` record matter so much.

> **Note**
> 
> The certificates inside the Ignition files expire after 24 hours. If your change requests take days, finish DNS and the load balancer first, and run `create ignition-configs` only on the day you boot the machines.

---

## 6. Booting Machines and Finishing the Install

![UPI install flow in three rows and a final step. First row: install-config.yaml with platform none and zero workers, then create manifests so workers only run apps. Second row: create ignition-configs, highlighted yellow as valid for 24 hours, then boot RHCOS on the bootstrap, masters and workers. Third row: bootstrap-complete, highlighted yellow, after which you remove the bootstrap, then approve CSRs so workers join the cluster. Last comes the black node install-complete with the console and kubeconfig.](../images/openshift-user-provisioned-infrastructure/1796032778843-252650923.png)

*The UPI flow. Two waiting points, two manual actions in between.*

Boot each machine from the RHCOS live ISO and install to disk with the right Ignition file. On a control plane node it looks like this.

```bash
sudo coreos-installer install /dev/sda \
  --ignition-url=http://10.40.0.8:8080/ignition/master.ign \
  --insecure-ignition
sudo reboot
```

*Use bootstrap.ign on the bootstrap machine and worker.ign on workers. `--insecure-ignition` is only acceptable on a trusted internal network; otherwise pass `--ignition-hash=sha512-...`.*

Then wait for the bootstrap phase from the jump box. These outputs are from Aadhya's 4.20 install; your times will differ.

```bash
openshift-install --dir ~/ocp-prod wait-for bootstrap-complete --log-level=info
```

```plaintext
INFO Waiting up to 20m0s for the Kubernetes API at https://api.prod.nm.tradeco.internal:6443...
INFO API v1.33.5 up
INFO Waiting up to 30m0s for bootstrapping to complete...
INFO It is now safe to remove the bootstrap resources
INFO Time elapsed: 23m11s
```

Now remove the bootstrap server lines from the 6443 and 22623 backends and power the machine off. Workers then ask to join, and in UPI nobody approves their certificate signing requests for you.

```bash
export KUBECONFIG=~/ocp-prod/auth/kubeconfig

oc get csr -o go-template='{{range .items}}{{if not .status}}{{.metadata.name}}{{"\n"}}{{end}}{{end}}' \
  | xargs --no-run-if-empty oc adm certificate approve
```

*Run it twice: client CSRs first, serving CSRs a few minutes later.*

```plaintext
certificatesigningrequest.certificates.k8s.io/csr-4kq8d approved
certificatesigningrequest.certificates.k8s.io/csr-7xw2n approved
certificatesigningrequest.certificates.k8s.io/csr-r9mzt approved
```

```bash
openshift-install --dir ~/ocp-prod wait-for install-complete
oc get nodes
```

```plaintext
INFO Install complete!
INFO To access the cluster as the system:admin user when using 'oc', run 'export KUBECONFIG=/home/aadhya/ocp-prod/auth/kubeconfig'
INFO Access the OpenShift web-console here: https://console-openshift-console.apps.prod.nm.tradeco.internal
NAME   STATUS   ROLES                  AGE   VERSION
cp1    Ready    control-plane,master   52m   v1.33.5
cp2    Ready    control-plane,master   52m   v1.33.5
cp3    Ready    control-plane,master   52m   v1.33.5
w1     Ready    worker                 21m   v1.33.5
w2     Ready    worker                 21m   v1.33.5
w3     Ready    worker                 21m   v1.33.5
```

One more UPI detail on bare metal: the internal image registry starts as `Removed` because there is no default storage. Give it a PersistentVolumeClaim or, for a lab only, `emptyDir` with `oc patch configs.imageregistry.operator.openshift.io cluster --type merge -p '{"spec":{"managementState":"Managed"}}'` plus a storage setting.

---

## 7. Aadhya's Install, Done Properly

The third attempt took one working day. The difference was order, not tools.

1. **Raise DNS and load balancer tickets first** and test them with `dig api-int.prod.nm.tradeco.internal +short` and `nc -zv 10.40.0.5 22623` for each of the four ports before generating anything.
2. **Prepare the PXE and HTTP server** and check that every server can reach it.
3. **Generate Ignition files the same morning** and copy them to the HTTP server.
4. **Boot bootstrap and control plane**, then wait for `bootstrap-complete`.
5. **Remove the bootstrap** from the load balancer and boot the workers.
6. **Approve CSRs twice** and wait for `install-complete`.
7. **Configure registry storage** and check `oc get clusteroperators` shows every operator Available.

> 💡 **What changed**
> 
> Aadhya stopped treating the Ignition files as the first step. In UPI the installer is the last piece. DNS, load balancer and network are the real install, and the 24 hour clock should only start when they are proven to work.

The cluster went live with 3 control plane nodes and 3 workers, passed the audit because no tool ever held data centre admin rights, and the 40 services moved over in the next quarter.

---

## 8. Common Myths

**✅ Pros**

- Reality: UPI is fully supported by Red Hat on many platforms, including bare metal and vSphere.
- Reality: the installer still generates all cluster config; you only own the infrastructure.
- Reality: the bootstrap machine is needed only during install and is removed afterwards.
- Reality: worker CSRs need manual approval in UPI because nothing else approves them.

**❌ Cons**

- Myth: UPI is an unsupported do it yourself hack.
- Myth: in UPI you install Kubernetes components by hand on each node.
- Myth: the bootstrap machine stays as a permanent fourth control plane node.
- Myth: workers join a UPI cluster on their own once they boot.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Generating Ignition files days early | Certificates expire after 24 hours and nodes cannot join | Generate them on the day you boot the machines |
| Forgetting the api-int record | Nodes cannot reach the Machine Config Server, bootstrap hangs | Create api, api-int and *.apps and test with dig |
| Sending 443 and 80 to control plane nodes | Routes time out because router pods run on workers | Point ingress backends at the nodes running routers |
| Leaving the bootstrap in the load balancer | API calls randomly fail after it is shut down | Remove it right after bootstrap-complete |
| Not approving pending CSRs | Workers stay NotReady or never appear | Approve with oc adm certificate approve, twice |
| Not backing up install-config.yaml | The installer deletes it and you cannot repeat the install | Copy it before running create manifests |

---

## 10. Interview Questions on This Topic

UPI questions come up in platform and OpenShift admin interviews, especially for banking and telecom roles that run their own data centres.

| Question | What a strong answer includes |
|---|---|
| What is the difference between IPI and UPI? | Who creates machines, DNS and load balancers, and what credentials the installer needs |
| Which ports does the UPI load balancer need? | 6443 API, 22623 Machine Config Server, 443 and 80 for ingress |
| What does the bootstrap machine do? | Runs a temporary control plane, helps masters form etcd, then is removed |
| Why might a UPI install hang at bootstrap? | Missing api-int DNS, bad load balancer health checks, expired Ignition certificates |
| Why are CSRs pending after workers boot? | UPI has no machine approver for manually added nodes, so you approve them |

#### A weak answer and a strong one

> UPI is when the user installs OpenShift manually instead of automatically.

> In UPI I own the infrastructure: bootstrap, three control plane and the worker machines, DNS for api, api-int and *.apps, and a TCP load balancer on 6443, 22623, 443 and 80. openshift-install only creates manifests and Ignition files. I boot RHCOS with those files, wait for bootstrap-complete, remove the bootstrap, approve worker CSRs and wait for install-complete. On my last project the install hung because api-int was missing, and dig found it in a minute.

The strong answer lists exactly what the user owns, walks the flow in order and ends with a real failure the candidate debugged.

---

## 11. Try This Today

You can practise the UPI preparation steps for free without any servers.

- **Get the tools:** create a free Red Hat developer account, then download `openshift-install`, `oc` and your pull secret from `console.redhat.com`.
- **Write the config:** create the `install-config.yaml` from this lesson with your own cluster name and a fake base domain.
- **Generate files:** run `openshift-install create manifests` and `create ignition-configs` in a test folder and look inside `master.ign` with `jq .` to find the 22623 URL.
- **Plan the network:** write the DNS zone and HAProxy config for a 3 plus 2 cluster, then compare with section 3.

---

## 12. Key Takeaways

- In UPI you build machines, DNS, load balancer and network; openshift-install only generates manifests and Ignition files.
- You need api, api-int and *.apps records and a TCP load balancer on 6443, 22623, 443 and 80.
- Ignition certificates expire after 24 hours, so generate them on boot day.
- Remove the bootstrap after bootstrap-complete and approve worker CSRs by hand.
- UPI fits strict data centres where the installer may not hold admin credentials.
- Next up is **Assisted Installer**, which replaces most of this manual work with a discovery ISO and pre flight checks run from a web console.
