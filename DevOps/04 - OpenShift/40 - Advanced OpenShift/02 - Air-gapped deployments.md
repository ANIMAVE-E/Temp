# Air-gapped deployments

*OpenShift › Advanced OpenShift*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-air-gapped-deployments

Aarav was a platform engineer at a state power transmission utility, based at its grid control centre in Vadodara. The utility wanted to run a new grid analytics platform on OpenShift: a compact 3 node cluster next to the control systems. That network had no cable, no Wi-Fi and no firewall rule leading anywhere outside. The only way in was a hardened USB drive, scanned at a kiosk and logged by the security officer. Each transfer needed a written request and took 4 working days to approve.

The first attempt went badly. Aarav carried in the OpenShift release images and the operators, but not the app's Helm chart dependencies. The chart's init container wanted `docker.io/library/busybox`. Then the GitOps operator needed images nobody had listed. Then the nodes' clocks drifted because nobody had planned an internal NTP source. Five transfers and almost three weeks later, the platform was still not running, and the project review meeting was not friendly.

![Map of this topic. A black header node, Air-gapped deployments, points to six parts in two rows of three. What air gapped means, no network path at all. Bill of materials, every image in one list. Crossing the gap, archive, checksum and verify. Install with the agent ISO, no PXE and no internet. Apps inside the gap, Gitea and Argo CD. Interview questions, what they really ask.](../images/openshift-air-gapped-deployments/1796028952888-837835864.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Air-Gapped Deployment Is

> 💡 **In one line**
> 
> An air-gapped deployment is an OpenShift cluster on a network with no connection of any kind to the outside, so every image, binary, chart and update is carried in on approved media, checked, and served from services inside the gap.

A merely disconnected cluster can often reach a bastion that has internet access. An air-gapped one cannot. Power grids, defence projects, nuclear facilities and some government and banking systems in India run this way on purpose, so a compromise on the internet cannot reach the control systems.

People describe the two sides with simple words. The **low side** is the connected world where you download things. The **high side** is the protected network. Everything you do is a plan for moving the right bytes from low to high, as rarely as possible.

|  | Low side | High side |
|---|---|---|
| Network | Internet allowed | No external path at all |
| Main job | Download, filter, package, checksum | Verify, push, install, operate |
| Tools | oc-mirror, helm, skopeo, sha256sum | oc-mirror, openshift-install, oc, mirror registry |
| Who signs off | The engineer preparing the transfer | The security officer at the kiosk |

---

## 2. How Bytes Cross the Gap

![The air gap transfer in two rows. First row on the low side: a bastion with internet allowed, then oc-mirror to disk producing one archive, highlighted in yellow, then a SHA256SUMS checksum file. Second row on the high side: approved media that is scanned and logged, then the high side bastion which verifies and then pushes, highlighted in yellow, then the mirror registry which serves the cluster, shown in black.](../images/openshift-air-gapped-deployments/1796028954121-202421688.png)

*Bytes cross once, as files, with checksums made on one side and checked on the other.*

The media differs by organisation: encrypted USB drives, write once discs, or a **data diode**, a hardware link that lets data flow in only one direction. The rules stay the same. Files are scanned, the transfer is logged, and nothing travels back out.

> **Note**
> 
> Plan the high side bastion early. It needs the same oc, oc-mirror and openshift-install versions as the low side, so those binaries travel in the first transfer too.

---

## 3. Building a Complete Bill of Materials

Aarav's real failure was not technical. It was an incomplete list. The fix is a **bill of materials**: every image the cluster and its apps will ever pull, written into one ImageSetConfiguration. Start by asking the Helm charts what they actually use.

```bash
helm template scada-analytics /data/charts/scada-analytics-2.3.0.tgz \
  | grep -E '^[[:space:]]+image:' | sort -u
```

*Renders the chart locally with default values and lists every image line. No cluster or internet needed.*

On the low side bastion the output for this chart looked like this:

```plaintext
          image: "docker.io/library/busybox:1.36"
          image: "harbor.low.grid.internal/scada/analytics-api:2.3.0"
          image: "harbor.low.grid.internal/scada/analytics-ui:2.3.0"
```

The two app images come from the vendor's low side Harbor, and busybox was the surprise that cost a full transfer last time. Now it goes into the list, along with the platform, operators and the chart itself.

```yaml
kind: ImageSetConfiguration
apiVersion: mirror.openshift.io/v2alpha1
mirror:
  platform:
    channels:
      - name: stable-4.20
        minVersion: 4.20.8
        maxVersion: 4.20.8
  operators:
    - catalog: registry.redhat.io/redhat/redhat-operator-index:v4.20
      packages:
        - name: openshift-gitops-operator
        - name: cluster-logging
        - name: loki-operator
  helm:
    local:
      - name: scada-analytics
        path: /data/charts/scada-analytics-2.3.0.tgz
  additionalImages:
    - name: registry.redhat.io/ubi9/ubi-minimal:latest
    - name: docker.io/library/busybox:1.36
    - name: docker.io/gitea/gitea:1.22
```

*imageset-config.yaml. One exact release, three operators, the local chart and the extra images. oc-mirror also mirrors the images it finds inside the chart.*

- **Pin exact versions:** minVersion and maxVersion both 4.20.8. An air gap is no place for surprises.
- **Operators by package:** only what the platform uses. oc-mirror pulls each operator's related images too.
- **Charts and their images:** the `helm` section carries the chart, and the grep above catches what the chart pulls.
- **Your own images:** app images and tools like Gitea go in `additionalImages`.

---

## 4. Packing and Carrying the Archive

On the low side, mirror to disk and write checksums before anything touches the USB drive.

```bash
oc mirror -c imageset-config.yaml file:///data/airgap --v2
cd /data/airgap || exit 1
sha256sum mirror_*.tar > SHA256SUMS
ls -lh
```

*Run on the low side bastion. The app images need a login for the low side Harbor in the same auth file as the Red Hat pull secret.*

```plaintext
total 74G
-rw-r--r--. 1 aarav aarav  158 Nov 26 18:02 SHA256SUMS
-rw-r--r--. 1 aarav aarav  74G Nov 26 17:58 mirror_000001.tar
drwxr-xr-x. 5 aarav aarav 4.0K Nov 26 17:58 working-dir
```

Copy the whole `/data/airgap` folder, together with the image set file and the binaries, to the approved drive. After the kiosk scan, on the high side bastion:

```bash
cd /media/transfer/airgap || exit 1
sha256sum -c SHA256SUMS
oc mirror -c imageset-config.yaml --from file:///media/transfer/airgap docker://mirror.grid.internal:8443 --v2
```

*Verify first. Push only if every file says OK.*

```plaintext
mirror_000001.tar: OK
```

A failed checksum means a bad copy, not a bad day. Do not push a corrupted archive and spend hours debugging strange pull errors later.

---

## 5. Installing With the Agent-Based Installer

Bare metal in an air gap usually has no PXE server and no DHCP you control. The **Agent-based Installer** fits well: `openshift-install` builds one bootable ISO with everything the hosts need, and you mount it through each server's BMC as virtual media. No internet and no separate bootstrap machine.

You need two files. `install-config.yaml` is the usual one, with `imageDigestSources` pointing at the mirror and the mirror CA in `additionalTrustBundle`, as in the restricted networks topic. `agent-config.yaml` describes the hosts:

```yaml
apiVersion: v1beta1
kind: AgentConfig
metadata:
  name: scada
rendezvousIP: 10.40.0.11
additionalNTPSources:
  - 10.40.0.2
hosts:
  - hostname: cp-0
    role: master
    interfaces:
      - name: eno1
        macAddress: 3c:ec:ef:10:22:01
    networkConfig:
      interfaces:
        - name: eno1
          type: ethernet
          state: up
          mac-address: 3c:ec:ef:10:22:01
          ipv4:
            enabled: true
            dhcp: false
            address:
              - ip: 10.40.0.11
                prefix-length: 24
      dns-resolver:
        config:
          server:
            - 10.40.0.2
      routes:
        config:
          - destination: 0.0.0.0/0
            next-hop-address: 10.40.0.1
            next-hop-interface: eno1
            table-id: 254
```

*agent-config.yaml for host cp-0. cp-1 and cp-2 follow the same pattern with their own MAC and IP. The rendezvous host coordinates the install. additionalNTPSources fixes the clock problem from the first attempt.*

```bash
openshift-install agent create image --dir ./grid
```

*Run on the high side bastion with the installer extracted from the mirrored release.*

```plaintext
INFO Configuration has 3 master replicas and 0 worker replicas
INFO The rendezvous host IP (node0 IP) is 10.40.0.11
INFO Extracting base ISO from release payload
INFO Consuming Install Config from target directory
INFO Consuming Agent Config from target directory
INFO Generated ISO at grid/agent.x86_64.iso.
```

![Agent based install in the air gap, in two rows. First row: build the agent ISO on the high side, boot the 3 hosts through BMC virtual media, then the rendezvous host runs the assisted service, highlighted in yellow. Second row: the nodes pull images from the mirror only, highlighted in yellow, then the cluster is installed and wait-for reports complete, and finally the apps come from Gitea and are synced by Argo CD, shown in black.](../images/openshift-air-gapped-deployments/1796028955433-901536943.png)

*One ISO, three hosts, and every image from the mirror. The internet never enters the picture.*

```bash
openshift-install agent wait-for install-complete --dir ./grid
```

```plaintext
INFO Cluster is installed
INFO Install complete!
INFO To access the cluster as the system:admin user when using 'oc', run
INFO     export KUBECONFIG=/home/aarav/grid/auth/kubeconfig
INFO Access the OpenShift web-console here: https://console-openshift-console.apps.scada.grid.internal
```

---

## 6. Services the High Side Must Provide

In a connected cluster you never notice these. In an air gap you must run every one of them yourself, or something breaks quietly.

| Service | Why the cluster needs it | Aarav's choice |
|---|---|---|
| DNS | api, api-int and *.apps records for the cluster | Two BIND servers at 10.40.0.2 and 10.40.0.3 |
| NTP | Certificates and etcd need correct time on every node | chrony on the same servers, synced to a GPS clock |
| Mirror registry | Every image the nodes pull | mirror registry for Red Hat OpenShift on port 8443 |
| Git server | GitOps source for apps and config | Gitea, carried in as an image |
| PKI | Certificates for the registry, Git and ingress | The utility's internal CA |

---

## 7. Running Apps Inside the Gap

After install, apply the IDMS, ITMS and CatalogSource files that oc-mirror wrote, disable the default OperatorHub sources, and install OpenShift GitOps from the mirrored catalog. Apps then come from the internal Gitea, never from a developer laptop.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: scada-analytics
  namespace: openshift-gitops
spec:
  project: default
  source:
    repoURL: https://gitea.grid.internal/platform/scada-deploy.git
    targetRevision: main
    path: charts/scada-analytics
    helm:
      valueFiles:
        - values-airgap.yaml
  destination:
    server: https://kubernetes.default.svc
    namespace: scada-analytics
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
    syncOptions:
      - CreateNamespace=true
```

*An Argo CD Application. The chart's values-airgap.yaml points every image at mirror.grid.internal:8443.*

```bash
oc get applications.argoproj.io -n openshift-gitops
```

```plaintext
NAME              SYNC STATUS   HEALTH STATUS
scada-analytics   Synced        Healthy
```

Updates follow the same path as the first install. Aarav agreed a fixed rhythm with the security team: one planned transfer each quarter carrying the next OpenShift z stream, operator updates and new app versions, plus an emergency transfer only for critical security fixes.

---

## 8. Aarav's Deployment, Done Properly

1. **Agree the process:** media type, scan steps, approval time and a quarterly transfer calendar with the security officer.
2. **Build the bill of materials:** helm template and grep on every chart, then one ImageSetConfiguration.
3. **Pack on the low side:** oc-mirror to disk, SHA256SUMS, binaries and config files in one folder.
4. **Prepare the high side:** DNS, NTP, PKI and the mirror registry running before the drive arrives.
5. **Verify and push:** sha256sum -c, then disk to mirror.
6. **Install and deploy:** agent ISO through BMC virtual media, cluster resources applied, apps synced by Argo CD from Gitea.

The second attempt needed exactly one transfer of 74 GB. The install took 2 hours and 50 minutes from the first boot to a healthy cluster, and the analytics app was Synced and Healthy the same evening. No second request form was needed.

> 💡 **What changed**
> 
> Aarav stopped treating each missing image as bad luck and started treating the air gap as a packing list. Once every image, binary and service was named before the trip, one trip was enough.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: OpenShift supports fully air-gapped installs, upgrades and operators with Red Hat tooling.
- Reality: a careful bill of materials makes one transfer enough.
- Reality: an air gap reduces risk but still needs patching, scanning and access control inside.
- Reality: the Agent-based Installer needs no PXE and no internet, only an ISO and BMC access.

**❌ Cons**

- Myth: OpenShift cannot run on a network with no internet at all.
- Myth: you always need several transfers to get everything in.
- Myth: an air-gapped cluster is secure, so updates can wait for years.
- Myth: bare metal installs in an air gap need a PXE boot server.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Listing images from memory | Chart and operator dependencies are missed | Render charts with helm template and use oc-mirror for operators |
| No checksums | A corrupted archive fails halfway through the push | Write SHA256SUMS on the low side, check on the high side |
| Forgetting NTP | Certificate errors and unhappy etcd | Set additionalNTPSources to an internal clock |
| Different tool versions on each side | Archive format or flags do not match | Carry the same oc and oc-mirror binaries across |
| Using latest tags in the image set | Two transfers carry different images under one name | Pin versions and record digests |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Disconnected versus air-gapped? | Air gapped has no path at all, so mirror to disk and carry media; low side and high side |
| How do you make sure nothing is missing? | Bill of materials, helm template for charts, operator packages, pinned versions |
| How do you install on bare metal with no PXE? | Agent-based Installer, agent-config.yaml, rendezvous host, ISO through BMC |
| What must exist inside the gap? | DNS, NTP, mirror registry, Git, PKI |
| How do you keep it updated? | Planned transfer cadence, same oc-mirror flow, checksums, emergency process |

#### A weak answer and a strong one

> We download all the images on a pen drive and copy them inside, then install OpenShift.

> I build a bill of materials first: one pinned release, the operator packages we use, every Helm chart rendered with helm template so I catch hidden images, and our own images. On the low side oc-mirror v2 writes it to disk and I record SHA256 checksums. On the high side I verify, push to the mirror registry, and install bare metal with the Agent-based Installer through BMC virtual media, with internal DNS and NTP ready. Apps come from an internal Gitea through Argo CD. At a power utility this took us from five transfers to one.

The strong answer shows a process, names the tools on each side and proves it with a result.

---

## 11. Try This Today

Rehearse a full low side to high side trip on one laptop for free, with a free Red Hat Developer account for the pull secret.

- **Find hidden images:** run `helm template` on any public chart you know and grep for `image:` lines.
- **Pack:** write an ImageSetConfiguration with two small `additionalImages`, then run `oc mirror -c isc.yaml file:///tmp/low --v2` and create SHA256SUMS.
- **Carry:** copy `/tmp/low` to `/tmp/high`, verify with `sha256sum -c`, then break one byte in a copy and watch the check fail.
- **Push:** start `podman run -d -p 5000:5000 docker.io/library/registry:2` and run disk to mirror into `docker://localhost:5000` with `--dest-tls-verify=false`.

---

## 12. Key Takeaways

- An air-gapped cluster has no network path out, so every byte crosses on approved media from the low side to the high side.
- The bill of materials is the real work: pinned release, operator packages, charts and every image they pull.
- Mirror to disk, checksum, carry, verify, then push to the mirror registry.
- The Agent-based Installer installs bare metal from one ISO with no PXE and no internet.
- DNS, NTP, the mirror registry, Git and PKI must all run inside the gap before the install.
- Next up is **Private registries**, which covers trusting, logging in to and restricting the registries your cluster pulls from.
