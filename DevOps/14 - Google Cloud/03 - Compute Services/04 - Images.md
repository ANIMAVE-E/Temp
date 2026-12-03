# Images

*Google Cloud › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-images

Kartik was the only DevOps engineer at a payroll software company in Hyderabad. On the first working day of every month, about 40,000 employees of client companies log in to download salary slips. The web tier ran in a managed instance group that usually had 8 VMs, and the autoscaler was set to grow it to 40.

On 1 October the autoscaler did its job and asked for 32 more VMs within three minutes. The problem was what happened next. Every new VM booted plain Ubuntu, then a startup script ran `apt-get update`, installed Java and nginx, and downloaded a 600 MB application bundle. Each VM took about 11 minutes to become healthy. For nine of those minutes the load balancer returned 502 errors, and the support team received around 1,800 complaints before lunch. Kartik's manager asked one question: why does a new server take longer to start than a cup of tea? The honest answer was that the team was building every server from scratch, every time. Images fix exactly that.

![Map of this topic. A black header node, Images, points to six parts. What an image is: a boot disk blueprint. Golden images: built with Packer. Public images and image families. Deprecate and roll back: the family moves for you. Custom images from a disk or snapshot. Interview questions: what they really ask.](../images/gcp-images/1796034547270-609244220.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Image Is

> 💡 **In one line**
> 
> A Compute Engine image is a saved copy of a boot disk, with the operating system and anything else installed on it, that Compute Engine uses as the starting point for the boot disk of every new VM.

When you create a VM, Compute Engine does not install an operating system. It copies an image onto a new persistent disk and boots from it. So whatever is inside the image is already there on the first second of boot: the OS, packages, agents, your app and its config files.

- **Public images:** maintained by Google and OS vendors, such as Debian, Ubuntu, Rocky Linux, RHEL, Windows Server and Container Optimized OS. They are free to use, though some OS images such as RHEL and Windows carry a licence charge.
- **Custom images:** images you create in your own project from a disk, a snapshot, another image or a file in Cloud Storage. You pay a small storage charge for them.
- **Image families:** a name that always points to the newest usable image in a group, such as `debian-12` or your own `payroll-web`.

Images are global resources. A single image can boot VMs in any region, even though its bytes are stored in a location you choose.

---

## 2. Public Images and Image Families

Public images live in vendor projects such as `debian-cloud`, `ubuntu-os-cloud`, `rocky-linux-cloud`, `rhel-cloud`, `windows-cloud` and `cos-cloud`. List the ones you care about with a filter.

```bash
gcloud compute images list --filter="family~ubuntu-2404"
```

*Lists images whose family matches ubuntu-2404. Public images are included by default.*

Run in late 2026, the output looks like this; the date in each image name changes as vendors publish patched builds.

```plaintext
NAME                               PROJECT          FAMILY                 DEPRECATED  STATUS
ubuntu-2404-noble-amd64-v20261118  ubuntu-os-cloud  ubuntu-2404-lts-amd64              READY
ubuntu-2404-noble-arm64-v20261118  ubuntu-os-cloud  ubuntu-2404-lts-arm64              READY
```

Notice the two names. The **image name** ends with a date and never changes. The **family** name stays the same while the image it points to moves forward. Ask which image a family points to right now:

```bash
gcloud compute images describe-from-family debian-12 \
  --project=debian-cloud \
  --format="value(name,diskSizeGb)"
```

```plaintext
debian-12-bookworm-v20261111	10
```

Using a family in a VM or template means you get patched builds automatically. Using an exact image name means you get the same bytes every time, which is better when you need exact repeatability for an audit.

---

## 3. Creating a Custom Image From a Disk

The simplest custom image comes from a VM you set up by hand. Stop the VM first, so the disk is in a clean state, then create the image from its boot disk.

```bash
gcloud compute instances stop payroll-build --zone=asia-south1-a
gcloud compute images create payroll-web-20261130 \
  --source-disk=payroll-build \
  --source-disk-zone=asia-south1-a \
  --family=payroll-web \
  --storage-location=asia-south1 \
  --description="Payroll web 1.42.0 on Ubuntu 24.04"
```

- **--source-disk:** the boot disk to copy. You can instead use `--source-snapshot`, `--source-image` or `--source-uri` for a disk file in Cloud Storage.
- **--family:** adds the image to a family. Your templates will use the family, not this exact name.
- **--storage-location:** where the image bytes are kept. Keeping them in the same region as your VMs, here Mumbai, also helps with data residency rules.

On a project named `payroll-prod` the output looks like this:

```plaintext
Created [https://www.googleapis.com/compute/v1/projects/payroll-prod/global/images/payroll-web-20261130].
NAME                  PROJECT       FAMILY       DEPRECATED  STATUS
payroll-web-20261130  payroll-prod  payroll-web              READY
```

> **Note**
> 
> gcloud has a `--force` flag that creates an image from the disk of a running VM. Avoid it for production images. Files that were being written at that moment can end up half written inside the image.

---

## 4. Building Golden Images With Packer

A hand built VM is hard to repeat. Six months later nobody remembers which packages were installed. A **golden image** is a custom image built by an automated, versioned recipe, and the common tool for that is HashiCorp Packer with its `googlecompute` plugin.

![Golden image pipeline in two rows. Top row: a public base image, ubuntu-2404-lts-amd64, then a temporary VM that Packer starts, then provisioning where install.sh runs, highlighted in yellow. Bottom row: create image payroll-web-20261130, highlighted in yellow, add it to the image family payroll-web, and finally new VMs boot ready in 90 seconds, shown in black.](../images/gcp-images/1796034548008-155664190.png)

*Packer builds the VM once, so production VMs never have to.*

First, the script that does the installing. It is the same work the old startup script did, now run once at build time.

```bash
#!/usr/bin/env bash
set -euo pipefail

sudo apt-get update
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y nginx openjdk-21-jre-headless
sudo mkdir -p /opt/payroll
sudo gcloud storage cp gs://payroll-artifacts/payroll-web-1.42.0.jar /opt/payroll/app.jar

sudo tee /etc/systemd/system/payroll.service > /dev/null <<'UNIT'
[Unit]
Description=Payroll web app
After=network-online.target

[Service]
ExecStart=/usr/bin/java -Xmx3g -jar /opt/payroll/app.jar
Restart=always
User=www-data

[Install]
WantedBy=multi-user.target
UNIT

sudo systemctl enable nginx payroll
sudo apt-get clean
```

*install.sh installs nginx and Java, copies the app jar from Cloud Storage and enables both services. The temporary VM's service account needs read access to the bucket.*

Then the Packer template that tells Packer what to start from and what to produce.

```hcl
packer {
  required_plugins {
    googlecompute = {
      source  = "github.com/hashicorp/googlecompute"
      version = ">= 1.1.0"
    }
  }
}

variable "project_id" {
  type = string
}

variable "build_id" {
  type = string
}

source "googlecompute" "payroll" {
  project_id              = var.project_id
  zone                    = "asia-south1-a"
  source_image_family     = "ubuntu-2404-lts-amd64"
  source_image_project_id = ["ubuntu-os-cloud"]
  machine_type            = "e2-standard-2"
  disk_size               = 20
  ssh_username            = "packer"
  image_name              = "payroll-web-${var.build_id}"
  image_family            = "payroll-web"
  image_storage_locations = ["asia-south1"]
  image_description       = "Payroll web 1.42.0 on Ubuntu 24.04"
}

build {
  sources = ["source.googlecompute.payroll"]

  provisioner "shell" {
    script = "install.sh"
  }
}
```

*payroll.pkr.hcl. Each build creates a new dated image and adds it to the payroll-web family.*

- **source_image_family:** the public base. Every build starts from the newest patched Ubuntu 24.04.
- **image_name:** must be unique, so it carries a build id such as the date or a CI run number.
- **image_family:** the name your instance templates use.

```bash
packer init .
packer validate .
packer build -var project_id=payroll-prod -var build_id=20261130 .
```

*init downloads the plugin, validate checks the template, build does the work.*

The end of a successful build looks like this; timings depend on what install.sh does.

```plaintext
==> googlecompute.payroll: Creating image...
==> googlecompute.payroll: Deleting disk...
Build 'googlecompute.payroll' finished after 6 minutes 12 seconds.

==> Builds finished. The artifacts of successful builds are:
--> googlecompute.payroll: A disk image was created in the 'payroll-prod' project: payroll-web-20261130
```

Packer deletes its temporary VM and disk when it finishes, so the only thing left behind is the image.

---

## 5. Using, Sharing and Rolling Back

A template can point at a family, but the family is resolved each time a VM is created from it. In a managed instance group that means a scale out right after a new build could boot the new image while older VMs still run the old one. The safer pattern for production is to resolve the family once, then pin that exact image in a new template.

```bash
IMAGE=$(gcloud compute images describe-from-family payroll-web \
  --project=payroll-prod --format="value(name)")
gcloud compute instance-templates create "payroll-web-tpl-${IMAGE#payroll-web-}" \
  --machine-type=e2-standard-2 \
  --image="$IMAGE" \
  --image-project=payroll-prod
```

*The pipeline asks the family for the newest image, then creates a template named after that build, here payroll-web-tpl-20261130. A rolling update moves the group to it.*

Many teams keep images in one shared project and let other projects use them. That needs the `roles/compute.imageUser` role on the image or the project. For a managed instance group in another project, grant it to that project's Google APIs service agent, `PROJECT_NUMBER@cloudservices.gserviceaccount.com`.

```bash
gcloud compute images add-iam-policy-binding payroll-web-20261130 \
  --project=payroll-prod \
  --member="group:platform-team@example.com" \
  --role="roles/compute.imageUser"
```

#### Deprecation states

An image can be `ACTIVE`, `DEPRECATED`, `OBSOLETE` or `DELETED`. A family always points to the newest image that is not deprecated. That gives you a one command rollback when a new image is bad.

![Image family lookup from top to bottom. The pipeline asks the image family payroll-web for its image. The family lookup, highlighted in yellow, picks the newest image that is not deprecated. A dotted arrow marked skipped goes to payroll-web-20261130 in state DEPRECATED, shown in grey. A solid arrow marked chosen goes to payroll-web-20261115 in state ACTIVE. That leads to the final black node: a new template is created and the MIG rolls to the last known good build.](../images/gcp-images/1796034548640-125292850.png)

*Deprecating the newest image makes the family fall back to the one before it.*

```bash
gcloud compute images deprecate payroll-web-20261130 \
  --state=DEPRECATED \
  --replacement=payroll-web-20261115
```

*The family now resolves to payroll-web-20261115. Run the same template step again and roll the group to it.*

| State | Can new VMs use it? | Typical use |
|---|---|---|
| ACTIVE | Yes | Current image |
| DEPRECATED | Yes by exact name, with a warning; skipped by the family | Rollback or soft retirement |
| OBSOLETE | No | Old builds you keep for audit |
| DELETED | No | Marked for clean up |

---

## 6. Images, Snapshots and Machine Images

These three are easy to mix up in interviews. They copy different things for different jobs.

|  | Image | Snapshot | Machine image |
|---|---|---|---|
| Copies | One disk, meant for booting | One disk at a point in time | A whole VM: all disks plus config |
| Main job | Template for many new VMs | Backup and restore of data | Clone or back up a full VM |
| Families and deprecation | Yes | No | No |
| Incremental | No, full copy | Yes, after the first one | Yes, for disk data |
| Typical owner | Platform team, CI pipeline | Backup schedule | Ops team before risky changes |

---

## 7. Kartik's Fix, Done Properly

1. **Moved the setup into install.sh** and kept only environment specific settings in the startup script, which now reads them from instance metadata.
2. **Wrote the Packer template** and ran it from Cloud Build on every release, so each version of the app has its own dated image.
3. **Tested the image** by booting one VM from it and checking `systemctl status payroll` and the health check URL.
4. **Pinned each build in its own template** by resolving the family once, then rolled the managed instance group to it.
5. **Set a retention rule:** keep the last five images ACTIVE or DEPRECATED, mark older ones OBSOLETE, then delete them after 90 days.

On 1 November the autoscaler again added 32 VMs. Each one was healthy in about 90 seconds instead of 11 minutes, and the load balancer did not return a single 502. When a later build shipped a bad nginx config, Kartik deprecated that image, created a new template and was back on the previous build within 15 minutes.

> 💡 **What changed**
> 
> The work of installing software did not disappear. Kartik moved it from boot time, when users are waiting, to build time, when nobody is. That is the whole idea behind golden images.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: bake slow, stable things into the image and keep per environment settings in metadata or Secret Manager.
- Reality: a family is resolved at every VM creation, so production templates pin the exact image the family returned.
- Reality: an image stores one boot disk; a machine image stores a whole VM.
- Reality: old images keep costing storage until you delete them.

**❌ Cons**

- Myth: put everything in the image, including passwords and API keys.
- Myth: a template on a family keeps every VM in a group on the same build.
- Myth: an image and a machine image are the same thing.
- Myth: images are free once created.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Baking secrets into the image | Anyone with imageUser access can read them | Fetch secrets at boot from Secret Manager |
| Imaging a running VM with --force | Half written files end up in every new VM | Stop the VM or let Packer handle it |
| Building images but never rolling the group | Old VMs run an old build for months | Create a template per build and run a rolling update |
| Never rebuilding the golden image | Months of missing security patches | Rebuild on every release and at least monthly |
| Keeping every image forever | Storage bills grow and the list gets confusing | Mark old images OBSOLETE, then delete |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an image in Compute Engine? | A boot disk copy used to create new VM disks; public or custom; global resource |
| What is an image family? | A name that resolves to the newest non deprecated image at VM creation time |
| How do you build golden images? | Packer from a public base, versioned names, a family, run in CI |
| How do you roll back a bad image? | Deprecate it so the family falls back, create a template, roll the MIG |
| Image vs snapshot vs machine image? | Boot template vs disk backup vs whole VM copy |

#### A weak answer and a strong one

> An image is like a backup of a VM that you can use to create more VMs.

> An image is a copy of a boot disk that Compute Engine uses to create new VM disks. I build golden images with Packer from the Ubuntu 24.04 family, give each a dated name and add it to a family. The pipeline resolves the family, pins that image in a new template and rolls the group. If a build is bad, I deprecate it, the family falls back to the previous image, and I roll again. Moving installs into the image cut our boot time from 11 minutes to 90 seconds.

The weak answer confuses images with backups. The strong one names the mechanism, the tooling, the rollback path and a real result.

---

## 10. Try This Today

About 30 minutes, inside the free trial credit or for a few rupees.

- **Explore:** run `gcloud compute images list --filter="family~debian-12"` and `describe-from-family` to see what the family points to.
- **Build by hand:** create a small `e2-micro` VM from `debian-12`, install nginx, then stop it.
- **Capture:** create an image from its disk with `--family=lab-web`, then create a second VM with `--image-family=lab-web` and confirm nginx is already running.
- **Roll back:** create another image in the same family, deprecate it and run `describe-from-family` to watch the family fall back.
- **Clean up:** delete both VMs and the images with `gcloud compute images delete`.

---

## 11. Key Takeaways

- An image is a boot disk copy that every new VM starts from.
- Public images come from vendor projects; custom images come from your disks, snapshots or files.
- Image families point to the newest non deprecated image; pipelines resolve the family once and pin that image in a new template.
- Golden images built with Packer move slow installs from boot time to build time.
- Deprecating a bad image makes the family fall back, which gives a quick rollback.
- Next up is **Instance Templates**, which explains how an image, a machine type, disks and network settings combine into one reusable recipe for VMs.
