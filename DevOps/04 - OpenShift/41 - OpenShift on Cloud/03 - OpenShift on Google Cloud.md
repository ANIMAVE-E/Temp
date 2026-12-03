# OpenShift on Google Cloud

*OpenShift › OpenShift on Cloud*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openshift-on-google-cloud

Harsh ran the platform team at an edtech company in Hyderabad with 2.5 lakh paying students. Their analytics already lived in BigQuery in the Mumbai region, and the company ran OpenShift on premises for its video studio. Leadership wanted one platform everywhere, so Harsh had to build OpenShift on Google Cloud in `asia-south1`, close to the data, before the board exam season started in eight weeks.

The first install failed after 15 minutes with a quota error on `SSD_TOTAL_GB`. The project's limit was 500 GB, and seven 128 GB SSD boot disks needed 896. The second problem was money. Every evening teachers uploaded around 1,200 lecture videos, and transcoding them kept six large workers busy for four hours and idle for twenty. Then a security audit found the installer's service account key, with the Owner role, sitting in a Jenkins job. Harsh realised that knowing OpenShift was only half the job. The other half was Google Cloud.

![Map of this topic. At the top is OpenShift on Google Cloud. Below it, six parts in two rows. First row: your options, self managed versus OSD. Before you install, APIs, service account and quotas. install-config.yaml and the installer run. Second row: what it builds, VPC, Cloud NAT and load balancers. Preemptible workers, cheap batch capacity. Interview questions, what they really ask.](../images/openshift-openshift-on-google-cloud/1796028675287-31786168.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OpenShift on Google Cloud Really Means

> 💡 **In one line**
> 
> OpenShift on Google Cloud means running Red Hat OpenShift Container Platform on Compute Engine VMs in your Google Cloud project, where the installer creates the VPC, Cloud NAT, load balancers, Cloud DNS records and VMs, and operators then manage persistent disks, load balancers and machines through Google Cloud APIs.

| Option | Who builds it | Who runs it | Good fit |
|---|---|---|---|
| Self managed, installer provisioned (IPI) | openshift-install | Your team | Most self managed clusters |
| Self managed, user provisioned (UPI) | You, with Deployment Manager or Terraform | Your team | Shared VPC and strict approvals |
| OpenShift Dedicated on Google Cloud | Red Hat | Red Hat SRE team | Teams that want a managed cluster |

OpenShift Dedicated gets its own lesson later in this module. This one covers IPI, because it shows every Google Cloud piece under the cluster.

---

## 2. Before You Install: Project, APIs, Service Account and Quotas

- **A project:** one Google Cloud project for the cluster, with billing enabled.
- **APIs:** Compute Engine, Cloud DNS, IAM, Cloud Resource Manager, Service Usage, Cloud Storage and a few more. The docs list the full set.
- **A public Cloud DNS zone:** for the base domain, with the domain's NS records pointing at it.
- **A service account:** for the installer. Owner on the project is simplest for a lab; production uses the narrower role list from the docs.
- **Quotas:** regional CPUs, per family CPUs such as `N2_CPUS`, SSD disk space and IP addresses.

```bash
#!/usr/bin/env bash
set -euo pipefail
SA=ocp-installer@learnhub-prod.iam.gserviceaccount.com
gcloud iam service-accounts create ocp-installer --display-name="OpenShift installer"
gcloud projects add-iam-policy-binding learnhub-prod --member="serviceAccount:$SA" --role="roles/owner"
gcloud iam service-accounts keys create ~/.gcp/osServiceAccount.json --iam-account="$SA"
```

*The installer reads its key from `~/.gcp/osServiceAccount.json`, the `GOOGLE_CREDENTIALS` variable or your gcloud login.*

```bash
#!/usr/bin/env bash
set -euo pipefail
PROJECT=learnhub-prod
REGION=asia-south1
gcloud config set project "$PROJECT"
gcloud services enable compute.googleapis.com cloudresourcemanager.googleapis.com dns.googleapis.com iam.googleapis.com iamcredentials.googleapis.com serviceusage.googleapis.com storage-api.googleapis.com
gcloud dns managed-zones list --format="table(name,dnsName,visibility)"
gcloud compute regions describe "$REGION" --flatten=quotas --format="table(quotas.metric,quotas.limit,quotas.usage)" | grep -E "^(METRIC|CPUS|N2_CPUS|SSD_TOTAL_GB) "
```

*Enable the APIs, confirm the DNS zone, then read the quotas that matter.*

```plaintext
NAME         DNS_NAME      VISIBILITY
example-com  example.com.  public
METRIC        LIMIT   USAGE
CPUS          72.0    8.0
N2_CPUS       72.0    8.0
SSD_TOTAL_GB  500.0   0.0
```

This is how Harsh's project looked before the first install; your numbers will differ. Three control plane VMs, three workers and the temporary bootstrap VM each get a 128 GB SSD boot disk, which is 896 GB. Harsh requested 2,048 GB of SSD quota from the Quotas page, and the install went through the next day.

---

## 3. Writing install-config.yaml and Running the Installer

```yaml
apiVersion: v1
baseDomain: example.com
metadata:
  name: prod
controlPlane:
  name: master
  replicas: 3
  platform:
    gcp:
      type: n2-standard-4
      zones:
        - asia-south1-a
        - asia-south1-b
        - asia-south1-c
      osDisk:
        diskType: pd-ssd
        diskSizeGB: 128
compute:
  - name: worker
    replicas: 3
    platform:
      gcp:
        type: n2-standard-8
        zones:
          - asia-south1-a
          - asia-south1-b
          - asia-south1-c
        osDisk:
          diskType: pd-ssd
          diskSizeGB: 128
networking:
  networkType: OVNKubernetes
  machineNetwork:
    - cidr: 10.30.0.0/16
  clusterNetwork:
    - cidr: 10.128.0.0/14
      hostPrefix: 23
  serviceNetwork:
    - 172.30.0.0/16
platform:
  gcp:
    projectID: learnhub-prod
    region: asia-south1
publish: External
pullSecret: '{"auths":{"cloud.openshift.com":{"auth":"REDACTED"}}}'
sshKey: ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIExample harsh@laptop
```

*install-config.yaml for a three zone cluster in Mumbai.*

- **projectID and region:** where everything is created. `asia-south1` is Mumbai and `asia-south2` is Delhi.
- **type:** Compute Engine machine types such as `n2-standard-4`. Quota is counted per machine family, so N2 machines use `N2_CPUS`.
- **osDisk:** the boot disk type and size, which is what the SSD quota counts.
- **Existing networks:** add `network`, `controlPlaneSubnet` and `computeSubnet` under `platform.gcp`, plus `networkProjectID` for a Shared VPC.

```bash
mkdir -p prod
cp install-config.yaml prod/
openshift-install create cluster --dir prod --log-level info
```

The run takes about 35 to 45 minutes and ends with the kubeconfig path, the console URL and the kubeadmin password, just as on other clouds. The installer consumes install-config.yaml, so keep the original in Git, and keep the `prod` directory with `metadata.json` for `openshift-install destroy cluster`.

---

## 4. What the Installer Builds on Google Cloud

![Architecture from top to bottom. Cloud DNS holds the api and *.apps records and points to two parts: the API load balancers, external and internal, on port 6443, and the ingress load balancer on ports 80 and 443. The API load balancers feed 3 control plane VMs in zones a, b and c, in yellow. The ingress load balancer feeds worker VMs from MachineSets worker-a, b and c, in yellow. Both groups use Google Cloud services at the bottom, in black: persistent disks, the GCS registry bucket and Cloud NAT.](../images/openshift-openshift-on-google-cloud/1796028676126-9682767.png)

*Nodes have no public IPs. Outbound traffic leaves through Cloud NAT.*

- **VPC network:** named after the infrastructure ID, with a control plane subnet and a worker subnet, plus firewall rules between them.
- **Cloud Router and Cloud NAT:** outbound internet for nodes without public IPs.
- **Load balancers:** an external and an internal passthrough load balancer for the API, and one created by the Ingress Operator for routes.
- **Cloud DNS:** a private zone for internal names and records in your public zone.
- **GCS bucket:** storage for the internal image registry.

```bash
oc get machinesets -n openshift-machine-api
oc get machines -n openshift-machine-api -l machine.openshift.io/cluster-api-machine-role=worker
```

```plaintext
NAME                  DESIRED   CURRENT   READY   AVAILABLE   AGE
prod-x9m2k-worker-a   1         1         1       1           6d
prod-x9m2k-worker-b   1         1         1       1           6d
prod-x9m2k-worker-c   1         1         1       1           6d
NAME                        PHASE     TYPE            REGION        ZONE            AGE
prod-x9m2k-worker-a-7tq4h   Running   n2-standard-8   asia-south1   asia-south1-a   6d
prod-x9m2k-worker-b-c2m9x   Running   n2-standard-8   asia-south1   asia-south1-b   6d
prod-x9m2k-worker-c-l8v3r   Running   n2-standard-8   asia-south1   asia-south1-c   6d
```

Output from Harsh's cluster; names will differ. On Google Cloud, worker MachineSets end in the zone letter.

| Piece | AWS | Azure | Google Cloud |
|---|---|---|---|
| DNS | Route 53 | Azure DNS | Cloud DNS |
| Outbound for nodes | NAT gateways | LB outbound rules | Cloud NAT |
| Default storage class | gp3-csi | managed-csi | standard-csi |
| Registry storage | S3 | Blob Storage | Cloud Storage bucket |
| Short lived credentials | AWS STS | Entra Workload ID | Workload Identity Federation |
| Cheap interruptible VMs | Spot Instances | Spot VMs | Preemptible VMs |

---

## 5. Preemptible Workers for Batch Jobs

Transcoding was the perfect job for cheap capacity: it can restart, and nobody waits on it live. OpenShift on Google Cloud supports **preemptible VMs** through a MachineSet field. They cost much less than standard VMs, but Google can stop them at any time and they run for at most 24 hours.

![Preemptible worker flow in two rows. First row: transcode Jobs are Pending and need 6 CPUs. The cluster autoscaler scales the spot MachineSet, in yellow. A preemptible VM joins the cluster with a taint. Second row: the Jobs run because they tolerate the taint. Google preempts the VM and the termination handler drains the node, in yellow. The Job retries on a new VM, in black.](../images/openshift-openshift-on-google-cloud/1796028676865-148543616.png)

*Preemption is normal, not a failure. Jobs retry and the autoscaler brings capacity back.*

```yaml
apiVersion: machine.openshift.io/v1beta1
kind: MachineSet
metadata:
  name: prod-x9m2k-worker-spot-a
  namespace: openshift-machine-api
  labels:
    machine.openshift.io/cluster-api-cluster: prod-x9m2k
spec:
  replicas: 1
  selector:
    matchLabels:
      machine.openshift.io/cluster-api-cluster: prod-x9m2k
      machine.openshift.io/cluster-api-machineset: prod-x9m2k-worker-spot-a
  template:
    metadata:
      labels:
        machine.openshift.io/cluster-api-cluster: prod-x9m2k
        machine.openshift.io/cluster-api-machine-role: worker
        machine.openshift.io/cluster-api-machine-type: worker
        machine.openshift.io/cluster-api-machineset: prod-x9m2k-worker-spot-a
    spec:
      metadata:
        labels:
          workload: transcode
      taints:
        - key: workload
          value: transcode
          effect: NoSchedule
      providerSpec:
        value:
          apiVersion: machine.openshift.io/v1beta1
          kind: GCPMachineProviderSpec
          preemptible: true
          machineType: n2-standard-8
          region: asia-south1
          zone: asia-south1-a
          projectID: learnhub-prod
          canIPForward: false
          deletionProtection: false
          credentialsSecret:
            name: gcp-cloud-credentials
          userDataSecret:
            name: worker-user-data
          disks:
            - autoDelete: true
              boot: true
              image: projects/rhcos-cloud/global/images/rhcos-9-6-20251015-0-gcp-x86-64
              sizeGb: 128
              type: pd-ssd
          networkInterfaces:
            - network: prod-x9m2k-network
              subnetwork: prod-x9m2k-worker-subnet
          serviceAccounts:
            - email: prod-x9m2k-w@learnhub-prod.iam.gserviceaccount.com
              scopes:
                - https://www.googleapis.com/auth/cloud-platform
          tags:
            - prod-x9m2k-worker
```

*Made by copying worker-a with `oc get machineset -o yaml`. Keep the image, network and service account lines from your own MachineSet; only the name, labels, taint and preemptible line are new.*

The taint keeps normal apps off these nodes. Only pods that tolerate it, like the transcoding Jobs, land there.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: transcode-lecture-4821
  namespace: media
spec:
  backoffLimit: 4
  template:
    spec:
      restartPolicy: OnFailure
      nodeSelector:
        workload: transcode
      tolerations:
        - key: workload
          operator: Equal
          value: transcode
          effect: NoSchedule
      containers:
        - name: ffmpeg
          image: quay.io/learnhub/transcoder:2.3.1
          args: ["--input", "gs://learnhub-raw/lecture-4821.mp4", "--profiles", "1080p,720p,480p"]
          resources:
            requests:
              cpu: "6"
              memory: 8Gi
```

A MachineAutoscaler with min 1 and max 6 on the spot MachineSet lets the cluster grow to six preemptible VMs in the evening and shrink after midnight. `backoffLimit: 4` gives each Job room to survive a few preemptions.

---

## 6. Storage and Credentials Done Right

```bash
oc get storageclass
```

```plaintext
NAME                     PROVISIONER             RECLAIMPOLICY   VOLUMEBINDINGMODE      ALLOWVOLUMEEXPANSION   AGE
ssd-csi                  pd.csi.storage.gke.io   Delete          WaitForFirstConsumer   true                   6d
standard-csi (default)   pd.csi.storage.gke.io   Delete          WaitForFirstConsumer   true                   6d
```

Your list may show more classes depending on version. Persistent disks are zonal by default, like EBS on AWS. For the student progress database, Harsh used a regional persistent disk, which the GCP PD CSI driver supports and which keeps a synchronous copy in two zones of the region.

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: ssd-regional
provisioner: pd.csi.storage.gke.io
parameters:
  type: pd-ssd
  replication-type: regional-pd
volumeBindingMode: WaitForFirstConsumer
allowVolumeExpansion: true
reclaimPolicy: Delete
```

For the audit finding, the answer was **manual credentials mode with GCP Workload Identity**. The `ccoctl gcp` tool creates a workload identity pool and one service account per component, so components get short lived tokens and no long lived key sits in the cluster or in Jenkins.

> **Note**
> 
> By default on Google Cloud the Cloud Credential Operator runs in mint mode, creating a service account and key for each component from the installer's admin credentials. Workload Identity has to be chosen before install, so decide early.

---

## 7. Harsh's Platform, Done Properly

1. **Check quotas:** CPUS, N2_CPUS and SSD_TOTAL_GB, raised a week ahead.
2. **Enable APIs and the DNS zone:** from one script kept in Git.
3. **Choose credentials early:** manual mode with Workload Identity, no Owner key in CI.
4. **Install from Git:** three zones, n2 machines, SSD boot disks.
5. **Split workloads:** standard MachineSets for apps, a tainted preemptible MachineSet for transcoding.
6. **Pick storage per workload:** standard-csi for most, regional SSD for the database.

> 💡 **What changed**
> 
> Harsh did not learn new OpenShift features. Harsh learned to read the cluster as Google Cloud resources: quotas per family and disk type, preemptible capacity for batch work and Workload Identity instead of keys. Evening transcoding now finishes in under three hours on preemptible VMs, and the six always on transcoding workers are gone.

---

## 8. Common Myths

**✅ Pros**

- Reality: self managed OpenShift is fully supported on Google Cloud, alongside OpenShift Dedicated.
- Reality: disk space and machine families have their own quotas, separate from regional CPUs.
- Reality: preemptible VMs suit restartable batch work when Jobs tolerate and retry.
- Reality: Workload Identity removes long lived service account keys from the cluster.

**❌ Cons**

- Myth: on Google Cloud you can only run Kubernetes as GKE.
- Myth: if the CPU quota fits, the install will fit.
- Myth: preemptible VMs are too unreliable for any production work.
- Myth: OpenShift on Google Cloud always needs a JSON key with Owner rights.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Checking only the CPUS quota | Install fails on SSD_TOTAL_GB or N2_CPUS | Check family, disk and IP quotas first |
| Forgetting to enable APIs | Install fails early with permission or API errors | Enable the documented APIs from a script |
| Keeping the Owner key in CI | A leaked key controls the whole project | Use Workload Identity and delete old keys |
| Running apps on preemptible nodes | Customer pods restart without warning | Taint spot nodes; only batch Jobs tolerate them |
| Deleting the install directory | destroy cannot find resources; costs continue | Keep metadata.json in a vault |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does the installer create on Google Cloud? | VPC, subnets, firewall rules, Cloud NAT, API and ingress load balancers, Cloud DNS, VMs, GCS bucket |
| Install failed on SSD_TOTAL_GB. Why? | Boot disks are SSD; count all VMs including bootstrap against disk quota |
| How would you cut cost for batch workloads? | Tainted preemptible MachineSet, tolerations, Job retries, autoscaling |
| How do you avoid service account keys? | Manual mode with GCP Workload Identity via ccoctl |
| IPI vs OpenShift Dedicated on Google Cloud? | Who runs the cluster, support model, how much control you keep |

#### A weak answer and a strong one

> OpenShift on GCP is OpenShift running on Google Cloud VMs. The installer sets it up and then you deploy apps.

> With IPI on Google Cloud the installer creates a VPC, Cloud NAT, API and ingress load balancers, Cloud DNS records and Compute Engine VMs, and the registry uses a GCS bucket. Our first install failed on SSD_TOTAL_GB, so we check family and disk quotas now. We run transcoding on a tainted preemptible MachineSet and use Workload Identity so no Owner key exists.

The strong answer names real Google Cloud pieces and shows judgement about cost and security.

---

## 11. Try This Today

This takes about 30 minutes and stays inside the Google Cloud free trial or a free account.

- **Check quotas:** run the `gcloud compute regions describe asia-south1 --flatten=quotas` command above on your own project.
- **Read the schema:** download `openshift-install` and run `openshift-install explain installconfig.platform.gcp`.
- **Write the files:** write an install-config.yaml and a preemptible MachineSet like Harsh's, and lint both with yamllint.
- **Do the maths:** add up boot disks for your design and compare the total with your SSD quota.

---

## 12. Key Takeaways

- OpenShift on Google Cloud can be self managed (IPI or UPI) or managed as OpenShift Dedicated.
- Before installing, enable the APIs, create the Cloud DNS zone and check CPU, family and SSD quotas.
- The installer builds a VPC, Cloud NAT, load balancers, Cloud DNS records, VMs and a GCS registry bucket.
- Tainted preemptible MachineSets give cheap capacity for restartable batch Jobs.
- Manual mode with Workload Identity keeps long lived keys out of the cluster.
- Next up is **ROSA**, which shows how Red Hat OpenShift Service on AWS gives you a managed cluster without running the control plane yourself.
