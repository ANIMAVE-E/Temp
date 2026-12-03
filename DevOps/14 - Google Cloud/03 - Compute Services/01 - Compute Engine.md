# Compute Engine

*Google Cloud › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-compute-engine

Zara was one of two engineers at a direct to consumer ethnic wear brand in Jaipur. The whole store, an order API and an admin panel, ran on one dedicated server rented from a hosting company for ₹14,000 a month. Adding RAM meant raising a ticket and waiting three days. Backups were a cron job that copied a database dump to the same disk.

On the first morning of the Diwali sale, traffic jumped to about five times normal. CPU sat at 100%, the API started timing out, and the site was down for 35 minutes at peak. The founders later worked out that roughly ₹3.2 lakh of orders had been lost. The next week Zara was asked to move the store to Google Cloud before the wedding season sale in January, without blowing the budget. The first service to learn was the most basic one: **Compute Engine**.

![Map of this topic. At the top is Compute Engine. Below it are six parts: what a VM is, where you run the operating system. Anatomy of a VM, its disk, network and identity. Create and boot with gcloud and a startup script. Secure SSH with IAP and OS Login. Lifecycle and pricing, covering stop, resize and Spot VMs. And interview questions, what they really ask.](../images/gcp-compute-engine/1796026748996-49139212.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Compute Engine Is

> 💡 **In one line**
> 
> Compute Engine is Google Cloud's infrastructure as a service: it gives you virtual machines running on Google's servers, where you pick the CPU, memory, disk, operating system and network, and you manage everything from the operating system up.

A VM on Compute Engine behaves like a normal Linux or Windows server. You can SSH in, install packages, run Docker and read logs. The difference is everything around it: you create it in about a minute, pay per second after the first minute, resize it without calling anyone, and throw it away when you are done.

Compute Engine sits at the bottom of Google Cloud's compute options. Cloud Run and GKE run your containers on infrastructure Google manages more of. Compute Engine gives you the most control and the most responsibility. Patching the OS, hardening SSH and keeping the app running are your job.

---

## 2. Anatomy of a VM

A VM is not one thing. It is a small set of resources wired together, and knowing the parts makes every later topic easier.

![Parts of a Compute Engine VM in two rows. First row: an image from the debian-12 family is used to build a 20 GB pd-balanced boot disk, which is attached to the VM web-1, an e2-medium in zone asia-south1-a, shown in yellow. Second row: the VM's network interface has an internal and an external IP. A firewall rule, in yellow, allows port 80 to instances tagged http-server. Finally shoppers, in black, reach nginx.](../images/gcp-compute-engine/1796026749673-885974966.png)

*An image becomes a disk, the disk boots a VM, and the network and firewall decide who can reach it.*

- **Zone:** every VM lives in exactly one zone, such as `asia-south1-a` in Mumbai. If that zone has a problem, the VM is affected.
- **Machine type:** the vCPU and memory shape, such as `e2-medium` with 2 vCPUs and 4 GB. The next topic covers the families in detail.
- **Boot disk:** a persistent disk created from an image. It is a separate resource, so it can outlive the VM.
- **Network interface:** a NIC in a VPC subnet with an internal IP and an optional external IP.
- **Service account:** the identity the VM's code uses to call Google APIs, with no key file needed.
- **Metadata:** key value settings, such as a startup script or `enable-oslogin`, read from the metadata server at `169.254.169.254`.

---

## 3. Creating Your First VM

First, a startup script. Compute Engine runs it as root on every boot, which makes a fresh VM ready without anyone logging in.

```bash
#!/bin/bash
set -euo pipefail
apt-get update
apt-get install -y nginx
systemctl enable --now nginx
echo "web-1 ready" > /var/www/html/index.html
```

*Saved as `startup.sh`. It installs nginx and writes a test page.*

Then the VM itself. Each flag maps to a part from the diagram above.

```bash
gcloud compute instances create web-1 \
  --zone=asia-south1-a \
  --machine-type=e2-medium \
  --image-family=debian-12 \
  --image-project=debian-cloud \
  --boot-disk-size=20GB \
  --boot-disk-type=pd-balanced \
  --tags=http-server \
  --service-account=web-vm@jaipur-shop-prod.iam.gserviceaccount.com \
  --scopes=cloud-platform \
  --metadata=enable-oslogin=TRUE \
  --metadata-from-file=startup-script=startup.sh \
  --shielded-secure-boot
```

*`--image-family` always picks the latest image in the family. The dedicated service account replaces the default compute service account, and IAM roles, not scopes, then limit what it can do.*

```plaintext
Created [https://www.googleapis.com/compute/v1/projects/jaipur-shop-prod/zones/asia-south1-a/instances/web-1].
NAME   ZONE           MACHINE_TYPE  PREEMPTIBLE  INTERNAL_IP  EXTERNAL_IP   STATUS
web-1  asia-south1-a  e2-medium                  10.160.0.2   34.93.112.45  RUNNING
```

That is how the output looks on a project using the default network; your IPs will differ. The tag does nothing on its own. A firewall rule has to allow traffic to instances that carry it:

```bash
gcloud compute firewall-rules create allow-http \
  --network=default \
  --direction=INGRESS \
  --allow=tcp:80 \
  --target-tags=http-server \
  --source-ranges=0.0.0.0/0
```

![What happens when a VM is created, in two rows. First row: the instances create API call goes to the zone. A host is chosen and the boot disk is built from the image. The VM boots and the guest agent starts, shown in yellow. Second row: the metadata server, in yellow, provides the startup script and the service account token. The script runs as root and installs nginx. The VM, shown in black, is RUNNING and serving traffic.](../images/gcp-compute-engine/1796026750465-939166559.png)

*From one API call to a serving VM, usually in under a minute.*

To check that the startup script worked, read its log on the VM:

```bash
sudo journalctl -u google-startup-scripts.service --no-pager | tail -2
```

```plaintext
Nov 30 09:12:41 web-1 google_metadata_script_runner[612]: startup-script exit status 0
Nov 30 09:12:41 web-1 google_metadata_script_runner[612]: Finished running startup scripts.
```

---

## 4. Connecting Securely

Opening port 22 to the whole internet invites constant brute force attempts. Two features remove the need for that.

- **OS Login:** ties SSH access to IAM. Users with `roles/compute.osLogin` can log in, and removing the role removes access. No SSH keys are copied around by hand.
- **IAP TCP forwarding:** Identity Aware Proxy tunnels SSH from your laptop through Google, so the VM only needs to accept port 22 from Google's IAP range `35.235.240.0/20`. Users need `roles/iap.tunnelResourceAccessor`.

```bash
gcloud compute firewall-rules create allow-iap-ssh \
  --network=default \
  --direction=INGRESS \
  --allow=tcp:22 \
  --source-ranges=35.235.240.0/20

gcloud compute ssh web-1 --zone=asia-south1-a --tunnel-through-iap
```

*The first command lets only IAP reach port 22. The second opens the SSH session through the tunnel.*

> **Note**
> 
> Delete the `default-allow-ssh` rule that the default network creates. It allows port 22 from 0.0.0.0/0, which defeats the point of IAP.

---

## 5. Lifecycle, Resizing and Paying Less

A VM moves through a few states, and billing depends on which one it is in.

| State | What it means | What you pay for |
|---|---|---|
| PROVISIONING, STAGING | Resources are being reserved and the VM prepared | Nothing for vCPU and memory yet |
| RUNNING | The VM is booted and working | vCPU, memory, disks, external IP |
| STOPPING, TERMINATED | Shut down; TERMINATED is how a stopped VM appears | Disks and any reserved static IP only |
| SUSPENDED | Memory saved to storage, like closing a laptop lid | Disks plus the saved memory state |

Changing the machine type needs a stop and start, which for a small VM takes a minute or two:

```bash
gcloud compute instances stop web-1 --zone=asia-south1-a
gcloud compute instances set-machine-type web-1 --zone=asia-south1-a --machine-type=e2-standard-4
gcloud compute instances start web-1 --zone=asia-south1-a
```

Ways to pay less, from no effort to most commitment:

| Option | How it works | Good for |
|---|---|---|
| Free tier | One e2-micro a month in us-west1, us-central1 or us-east1 with 30 GB standard disk | Learning and tiny side projects |
| Sustained use discounts | Automatic for some families such as N1 and N2 when a VM runs most of the month; E2 does not get them | Steady servers on those families |
| Committed use discounts | Commit to 1 or 3 years of usage for a lower rate | Baseline load that will not go away |
| Spot VMs | Spare capacity at a large discount, but Google can stop them at any time with about 30 seconds of notice | Batch jobs, CI runners, fault tolerant workers |

Compute Engine also **live migrates** most VMs to another host during Google's maintenance, so a standard VM usually keeps running without a reboot. Spot VMs and some VMs with GPUs are stopped instead.

---

## 6. Protecting the Disk and Writing It as Code

The boot disk holds everything Zara installed, so it needs regular snapshots. A snapshot schedule takes them automatically:

```bash
gcloud compute resource-policies create snapshot-schedule daily-7d \
  --region=asia-south1 \
  --daily-schedule \
  --start-time=20:30 \
  --max-retention-days=7

gcloud compute disks add-resource-policies web-1 \
  --zone=asia-south1-a \
  --resource-policies=daily-7d
```

*The start time is in UTC, so 20:30 is 2 AM IST. The boot disk has the same name as the VM by default.*

Clicking through the console works once. For a VM you will rebuild, describe it in Terraform:

```hcl
resource "google_compute_instance" "web" {
  name         = "web-1"
  machine_type = "e2-medium"
  zone         = "asia-south1-a"
  tags         = ["http-server"]

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
      size  = 20
      type  = "pd-balanced"
    }
  }

  network_interface {
    network = "default"
    access_config {}
  }

  metadata = {
    enable-oslogin = "TRUE"
  }

  metadata_startup_script = file("startup.sh")

  service_account {
    email  = "web-vm@jaipur-shop-prod.iam.gserviceaccount.com"
    scopes = ["cloud-platform"]
  }

  shielded_instance_config {
    enable_secure_boot = true
  }
}
```

*The empty `access_config` block asks for an ephemeral external IP. Leave it out for internal only VMs.*

---

## 7. Zara's Migration, Done Properly

1. **Create** a dedicated service account with only the roles the app needs, following the least privilege topic.
2. **Launch** `web-1` in `asia-south1-a` with the startup script, OS Login and Shielded VM secure boot.
3. **Lock down SSH** to the IAP range and delete `default-allow-ssh`.
4. **Attach** a daily snapshot schedule kept for 7 days.
5. **Load test** with five times normal traffic and find that `e2-medium` tops out, while `e2-standard-4` holds at 55% CPU.
6. **Resize** to `e2-standard-4` the night before the sale and back to `e2-medium` afterwards.

> 💡 **What changed**
> 
> During the January sale, traffic again hit five times normal. The bigger VM ran at about 60% CPU and the site stayed up all day. Resizing took two minutes instead of three days, and the monthly bill for a normal month came in below the old ₹14,000 server.

---

## 8. Common Myths

**✅ Pros**

- Reality: a stopped VM still bills for its disks and any reserved static IP.
- Reality: a VM lives in one zone, so high availability needs several VMs across zones.
- Reality: IAP and OS Login give SSH without opening port 22 to the world.
- Reality: Spot VMs are ideal for work that can restart, like CI runners and batch jobs.

**❌ Cons**

- Myth: stopping a VM makes it completely free.
- Myth: a single cloud VM is automatically highly available.
- Myth: SSH needs port 22 open to 0.0.0.0/0.
- Myth: Spot VMs are too unreliable to be useful anywhere.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping default-allow-ssh open | Bots hammer port 22 all day | Allow 22 only from 35.235.240.0/20 and use IAP |
| Using the default compute service account | On older projects it may hold Editor | Attach a dedicated least privilege service account |
| Creating VMs far from users | Indian users pay 200 ms or more per request | Use asia-south1 or asia-south2 for Indian traffic |
| No snapshots | One bad command loses the whole disk | Attach a snapshot schedule on day one |
| Forgetting test VMs | Idle VMs and disks keep billing | Label VMs and delete what you are not using |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Compute Engine? | IaaS VMs; you choose machine type, disk, image and network and manage the OS |
| What do you pay for when a VM is stopped? | Disks and reserved static IPs, not vCPU and memory |
| How do you SSH without a public port 22? | IAP TCP forwarding with the 35.235.240.0/20 firewall rule plus OS Login |
| When would you use Spot VMs? | Fault tolerant work; they can be stopped any time with short notice |
| How do you configure a VM at boot? | A startup script in metadata, logged by google-startup-scripts.service |

#### A weak answer and a strong one

> Compute Engine is where you create virtual machines in Google Cloud.

> Compute Engine is Google Cloud's IaaS. A VM lives in one zone and combines a machine type, a boot disk built from an image, a NIC in a VPC subnet and an attached service account. I configure it with a startup script, reach it over IAP with OS Login instead of opening port 22, and protect the disk with a snapshot schedule. For a sale I resize with set-machine-type, and for batch work I use Spot VMs. I moved a retail API from a rented server this way and it handled five times normal traffic.

The strong answer names the parts, the security choices and the cost levers, then ends with something real.

---

## 11. Try This Today

Use the free tier or the free trial credits. Choose `us-central1` and an `e2-micro` to stay within the free tier.

- **Create:** launch an e2-micro with the startup script from section 3 and the `http-server` tag.
- **Expose:** add the `allow-http` firewall rule and open the external IP in your browser.
- **Connect:** add the IAP rule, then run `gcloud compute ssh` with `--tunnel-through-iap` and read the startup script log.
- **Clean up:** run `gcloud compute instances delete` so nothing keeps billing.

---

## 12. Key Takeaways

- Compute Engine gives you VMs with full control, and you own everything from the OS up.
- A VM combines a zone, machine type, boot disk, network interface, service account and metadata.
- Startup scripts configure a VM at boot; IAP and OS Login give SSH without exposing port 22.
- Stopped VMs still bill for disks; Spot and committed use discounts cut costs for the right work.
- Snapshot schedules and Terraform make a VM safe to lose and easy to rebuild.
- Next up is **Machine Types**, which explains the E2, N, C and other families and how to choose the right shape for a workload.
