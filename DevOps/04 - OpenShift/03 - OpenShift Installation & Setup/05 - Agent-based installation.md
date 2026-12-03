# Agent-based installation

*OpenShift › OpenShift Installation & Setup*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-agent-based-installation

Yuvan worked on the OT platform team of a power distribution company in Vadodara. The company wanted a small OpenShift cluster inside every substation control room to run meter analytics and alarm processing next to the SCADA systems. The first site had three Dell servers in a rack, a switch, and a firm rule from the cyber security cell: the OT network never touches the internet. Not through a proxy, not for an hour, not even for installation.

Yuvan tried two methods and both hit a wall. The Assisted Installer needed the hosts to talk to `console.redhat.com`, which was forbidden. A user provisioned install needed a fourth machine for bootstrap, a load balancer, a PXE server and several DNS changes, and the site was a three hour drive from the office. After two visits and ₹12,000 in travel claims, the cluster still did not exist, and eleven more substations were waiting. Then a colleague at a telecom company mentioned that their edge sites were all installed from a single ISO with no internet. That was the agent-based installer.

![Map of this topic. A black header node named Agent-based installation points to six parts. What it is, one ISO and no internet needed. How it works, the rendezvous host. When to choose it, versus Assisted and UPI. agent-config.yaml, hosts, IPs and the rendezvous IP. Build, boot and watch, create image and wait-for. Interview questions, what they really ask.](../images/openshift-agent-based-installation/1796032959797-420727873.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Agent-Based Installation Is

> 💡 **In one line**
> 
> Agent-based installation is an OpenShift install method where openshift-install builds one bootable ISO from your install-config.yaml and agent-config.yaml, and the machines that boot it validate themselves and install the cluster with no bootstrap machine, no PXE server and no connection to Red Hat's hosted services.

It arrived in OpenShift 4.12 and is now a standard way to install on bare metal, especially in disconnected sites. Under the hood it runs the same **assisted-service** code that powers the hosted Assisted Installer, but that service runs *temporarily on one of your own hosts* instead of on `console.redhat.com`.

You get the friendly part of the Assisted Installer, which is pre flight checks on every host, together with the offline part of UPI, which is that nothing outside your network is involved. It supports single node, compact three node and full high availability clusters.

---

## 2. How It Works: The Rendezvous Host

![Agent-based install flow in three rows. First row: two config files, install-config and agent-config, lead to agent create image, highlighted yellow, which builds one bootable ISO. Second row: boot every host from USB or BMC virtual media, then the agents validate disk, NTP, DNS and network, highlighted yellow. Third row: RHCOS is written to disk and hosts reboot and join, leading to the final black node, a running cluster with the kubeconfig in the auth folder.](../images/openshift-agent-based-installation/1796032960909-713824485.png)

*From two YAML files to a running cluster, with no machine outside the cluster involved.*

Every host boots the same ISO. One of them, chosen by the `rendezvousIP` you set, becomes the **rendezvous host**. It starts the assisted-service, and the agents on the other hosts register with it and report their hardware. Once all expected hosts have registered and passed validation, the install begins.

![Rendezvous host in a compact cluster. cp2 and cp3 each run an agent that registers with cp1, the rendezvous host, highlighted yellow, which runs a temporary assisted service. cp1 then acts as bootstrap while cp2 and cp3 install first. Finally cp1 reboots last, shown in black, and joins as a control plane node.](../images/openshift-agent-based-installation/1796032962662-62586760.png)

*The rendezvous host does the job of the bootstrap machine, then becomes a normal control plane node.*

- **No separate bootstrap:** the rendezvous host runs the temporary bootstrap control plane, so a three server site really needs only three servers.
- **Expected host count:** the replica counts in `install-config.yaml` tell the service how many hosts to wait for. It will not start with fewer.
- **Reboot order:** the other hosts write RHCOS to disk and reboot first. The rendezvous host installs and reboots last.

---

## 3. When to Choose It

|  | Agent-based | Assisted Installer | UPI |
|---|---|---|---|
| Needs internet during install | No, works fully disconnected with a mirror | Yes, hosts talk to console.redhat.com | No |
| Extra bootstrap machine | No, rendezvous host does it | No | Yes |
| Pre flight host validation | Yes | Yes | No |
| Driven from | openshift-install on a jump box | Web console or REST API | openshift-install plus your own tooling |
| External load balancer | Optional, VIPs can live in cluster | Optional | Required |
| Repeatable for many sites | Very, same YAML with new IPs | Yes, through the API | Hard |

Pick agent-based for disconnected or restricted sites, edge locations, and any time you want an install that is fully described in Git as two YAML files. Pick the hosted Assisted Installer when internet is allowed and you prefer a web console.

---

## 4. What You Prepare Before Building the ISO

- **Hosts:** 3 servers for a compact cluster, each with at least 4 vCPU, 16 GB RAM and 120 GB disk (more in practice, because these nodes also run apps), plus their MAC addresses and disk names.
- **Two VIPs:** one for the API and one for ingress, on the machine network. Keepalived inside the cluster holds them.
- **DNS:** `api` and `api-int` pointing at the API VIP, and `*.apps` pointing at the ingress VIP.
- **A mirror registry:** for disconnected sites, filled with the release images by `oc-mirror` on a connected machine and carried in.
- **A jump box:** RHEL or Fedora with `openshift-install` extracted for your release and the `nmstate` package, which the installer needs to check static network settings.

> **Note**
> 
> Use the openshift-install binary that matches your mirrored release. A binary from a different version builds an ISO that asks for images your mirror does not have.

---

## 5. The Two Config Files

#### install-config.yaml

This is the normal cluster definition with a `baremetal` platform for VIPs and two mirror entries. Here is Yuvan's for the first substation.

```yaml
apiVersion: v1
baseDomain: grid.internal
metadata:
  name: scada
compute:
  - name: worker
    replicas: 0
controlPlane:
  name: master
  replicas: 3
networking:
  networkType: OVNKubernetes
  clusterNetwork:
    - cidr: 10.128.0.0/14
      hostPrefix: 23
  serviceNetwork:
    - 172.30.0.0/16
  machineNetwork:
    - cidr: 10.50.0.0/24
platform:
  baremetal:
    apiVIPs:
      - 10.50.0.10
    ingressVIPs:
      - 10.50.0.11
imageDigestSources:
  - mirrors:
      - mirror.grid.internal:8443/ocp/openshift/release
    source: quay.io/openshift-release-dev/ocp-v4.0-art-dev
  - mirrors:
      - mirror.grid.internal:8443/ocp/openshift/release-images
    source: quay.io/openshift-release-dev/ocp-release
additionalTrustBundle: |
  -----BEGIN CERTIFICATE-----
  MIIDdzCCAl+gAwIBAgIUQm9vdHN0cmFwTWlycm9yQ0EwDQYJKoZIhvcNAQELBQAw
  -----END CERTIFICATE-----
pullSecret: '{"auths": {"mirror.grid.internal:8443": {"auth": "eXV2YW46..."}}}'
sshKey: 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAI... yuvan@jumpbox'
```

*Compact cluster: 3 control plane nodes and 0 workers, so control plane nodes also run apps. imageDigestSources points image pulls at the local mirror.*

#### agent-config.yaml

This file is what makes it agent-based. It names the rendezvous host and describes each host's role, disk and static network in NMState format.

```yaml
apiVersion: v1beta1
kind: AgentConfig
metadata:
  name: scada
rendezvousIP: 10.50.0.21
hosts:
  - hostname: cp1
    role: master
    interfaces:
      - name: eno1
        macAddress: "b8:ca:3a:6e:10:21"
    rootDeviceHints:
      deviceName: /dev/sda
    networkConfig:
      interfaces:
        - name: eno1
          type: ethernet
          state: up
          mac-address: "b8:ca:3a:6e:10:21"
          ipv4:
            enabled: true
            dhcp: false
            address:
              - ip: 10.50.0.21
                prefix-length: 24
      dns-resolver:
        config:
          server:
            - 10.50.0.2
      routes:
        config:
          - destination: 0.0.0.0/0
            next-hop-address: 10.50.0.1
            next-hop-interface: eno1
  - hostname: cp2
    role: master
    interfaces:
      - name: eno1
        macAddress: "b8:ca:3a:6e:10:22"
    rootDeviceHints:
      deviceName: /dev/sda
    networkConfig:
      interfaces:
        - name: eno1
          type: ethernet
          state: up
          mac-address: "b8:ca:3a:6e:10:22"
          ipv4:
            enabled: true
            dhcp: false
            address:
              - ip: 10.50.0.22
                prefix-length: 24
      dns-resolver:
        config:
          server:
            - 10.50.0.2
      routes:
        config:
          - destination: 0.0.0.0/0
            next-hop-address: 10.50.0.1
            next-hop-interface: eno1
  - hostname: cp3
    role: master
    interfaces:
      - name: eno1
        macAddress: "b8:ca:3a:6e:10:23"
    rootDeviceHints:
      deviceName: /dev/sda
    networkConfig:
      interfaces:
        - name: eno1
          type: ethernet
          state: up
          mac-address: "b8:ca:3a:6e:10:23"
          ipv4:
            enabled: true
            dhcp: false
            address:
              - ip: 10.50.0.23
                prefix-length: 24
      dns-resolver:
        config:
          server:
            - 10.50.0.2
      routes:
        config:
          - destination: 0.0.0.0/0
            next-hop-address: 10.50.0.1
            next-hop-interface: eno1
```

*Each host is matched by MAC address. rendezvousIP must be the IP of one of the control plane hosts.*

- **rendezvousIP:** the host that runs the temporary assisted-service. It must be a control plane node.
- **rootDeviceHints:** which disk to install on. Without it the installer picks one, which can wipe the wrong disk on servers with several.
- **networkConfig:** NMState YAML for static IPs, bonds or VLANs. Leave it out if the hosts get addresses from DHCP.

---

## 6. Building, Booting and Watching

```bash
#!/usr/bin/env bash
set -euo pipefail

mkdir -p ~/abi ~/abi-backup
cp install-config.yaml agent-config.yaml ~/abi/
cp install-config.yaml agent-config.yaml ~/abi-backup/
openshift-install agent create image --dir ~/abi --log-level=info
ls -lh ~/abi
```

*Keep a copy of both files: the installer consumes them while building the ISO.*

On Yuvan's jump box the build printed this; paths and times on yours will differ.

```plaintext
INFO Configuration has 3 master replicas and 0 worker replicas
INFO The rendezvous host IP (node0 IP) is 10.50.0.21
INFO Extracting base ISO from release payload
INFO Base ISO obtained from release and cached at [/home/yuvan/.cache/agent/image_cache/coreos-x86_64.iso]
INFO Consuming Install Config from target directory
INFO Consuming Agent Config from target directory
total 1.2G
-rw-r--r--. 1 yuvan yuvan 1.2G Nov 27 09:14 agent.x86_64.iso
drwxr-x---. 2 yuvan yuvan 4.0K Nov 27 09:14 auth
-rw-r--r--. 1 yuvan yuvan   11 Nov 27 09:14 rendezvousIP
```

Attach the ISO through each server's BMC virtual media (iDRAC, iLO) or write it to a USB stick with `sudo dd if=agent.x86_64.iso of=/dev/sdb bs=4M status=progress conv=fsync`, and boot all three hosts. Then watch from the jump box.

```bash
openshift-install agent wait-for bootstrap-complete --dir ~/abi --log-level=info
openshift-install agent wait-for install-complete --dir ~/abi
```

```plaintext
INFO Bootstrap Kube API Initialized
INFO Bootstrap configMap status is complete
INFO cluster bootstrap is complete
INFO Cluster is installed
INFO Install complete!
INFO To access the cluster as the system:admin user when using 'oc', run
INFO     export KUBECONFIG=/home/yuvan/abi/auth/kubeconfig
INFO Access the OpenShift web-console here: https://console-openshift-console.apps.scada.grid.internal
```

If a host fails validation, the wait-for output names the host and the check. For problems outside the hosts, such as a missing DNS record or an NTP source that cannot be reached, fixing them is enough: the checks run again and the install continues. A wrong MAC or IP inside agent-config needs a new ISO.

---

## 7. Yuvan's Substation, Done Properly

1. **At the office**, mirror the 4.20 release with `oc-mirror` and load it into the substation's mirror registry.
2. **Ask the network team** for two VIPs and the api, api-int and *.apps records, and check them with `dig`.
3. **Write the two YAML files** with MAC addresses and IPs from the asset sheet, and commit them to Git.
4. **Build the ISO** on the jump box and copy it to a USB stick.
5. **At the site**, boot all three servers from the ISO and run `wait-for install-complete`.
6. **Verify** with `oc get nodes` and `oc get clusteroperators`.

> 💡 **What changed**
> 
> Yuvan stopped needing anything from outside the rack. The two YAML files described the whole cluster, the rendezvous host replaced the bootstrap machine, and the in cluster VIPs replaced the external load balancer. The install took 70 minutes on one visit.

For the next eleven substations Yuvan copied the folder in Git, changed the cluster name, MACs and IPs, and built a fresh ISO per site.

---

## 8. Common Myths

**✅ Pros**

- Reality: agent-based installs work fully offline when a mirror registry holds the release images.
- Reality: no extra bootstrap machine is needed; the rendezvous host plays that role.
- Reality: it installs single node, compact and full HA clusters.
- Reality: it reuses assisted-service code, but that service runs on your own host.

**❌ Cons**

- Myth: agent-based means the hosts must reach Red Hat's cloud.
- Myth: you still need a fourth server for bootstrap.
- Myth: it is only for single node edge clusters.
- Myth: it is just the hosted Assisted Installer with another name.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| rendezvousIP set to a worker | Validation rejects it or the control plane never forms | Use the IP of a control plane host |
| No rootDeviceHints on multi disk servers | RHCOS lands on the wrong disk | Set deviceName or serialNumber for each host |
| Replica counts that do not match the hosts | The install waits forever for a missing host | Match replicas to the hosts in agent-config |
| Installer version differs from the mirror | Hosts cannot pull release images | Extract openshift-install from the mirrored release |
| nmstate missing on the jump box | Static network config cannot be validated | Install the nmstate package first |
| No copy of the YAML files | The installer consumes them and you cannot rebuild | Keep them in Git and copy before each build |

---

## 10. Interview Questions on This Topic

Expect these in roles that run OpenShift at the edge, in factories, telecom sites or regulated data centres.

| Question | What a strong answer includes |
|---|---|
| What is the agent-based installer? | One ISO from install-config and agent-config, offline friendly, pre flight validation |
| What is the rendezvous host? | The host that runs the temporary assisted-service and bootstrap, then reboots last |
| How is it different from the Assisted Installer? | Assisted is hosted on console.redhat.com; agent-based runs the service locally |
| How do you install it disconnected? | Mirror with oc-mirror, imageDigestSources and additionalTrustBundle in install-config |
| How do you set static IPs? | NMState networkConfig per host in agent-config.yaml, matched by MAC |

#### A weak answer and a strong one

> The agent-based installer installs OpenShift using agents on the nodes.

> It builds one ISO with openshift-install agent create image from install-config.yaml and agent-config.yaml. One control plane host, set by rendezvousIP, runs a local assisted-service and acts as bootstrap, so no extra machine or internet is needed. Agents validate disks, DNS and NTP before anything is written. I used it for an air gapped three node cluster with a local mirror, static IPs in NMState and in cluster VIPs.

The strong answer names both files, explains the rendezvous host and connects the method to a real disconnected use case.

---

## 11. Try This Today

You can build a real agent ISO for free with a Red Hat developer account and test it on a laptop.

- **Get the tools:** download `openshift-install` and your pull secret from `console.redhat.com` on a Linux machine and install `nmstate`.
- **Write the files:** copy the two YAML files above, change them to a single node with `controlPlane.replicas: 1`, `platform: none` and one host.
- **Build:** run `openshift-install agent create image` and read every INFO line.
- **Boot it:** if you have 16 GB RAM and 8 vCPU to spare, boot the ISO in a KVM or VirtualBox VM and watch with `agent wait-for`.

---

## 12. Key Takeaways

- The agent-based installer builds one bootable ISO from install-config.yaml and agent-config.yaml.
- The rendezvous host runs a local assisted-service, acts as bootstrap and reboots last.
- No bootstrap machine, no PXE and no internet are needed when a mirror holds the images.
- Agents validate every host before installing, and wait-for commands show progress.
- Two YAML files in Git make the install repeatable across many sites.
- Next up is **Single Node OpenShift**, which shrinks the whole cluster onto one server for edge sites like Yuvan's substations.
