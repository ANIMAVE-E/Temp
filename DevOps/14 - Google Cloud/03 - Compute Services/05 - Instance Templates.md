# Instance Templates

*Google Cloud › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-instance-templates

Kriti was the only DevOps engineer at an edtech company in Pune that ran mock tests for engineering entrance exams. The results service lived on 12 Compute Engine VMs in the Mumbai region. Every one of them had been created by hand in the Cloud Console over eight months, by four different people. Some were e2-standard-2, two were n2-standard-2, one still ran Debian 11, and nobody remembered why.

On result day, traffic jumped to about eight times normal. Kriti had to add six more VMs fast. Clicking through the console form six times took 50 minutes, and in the rush two VMs were created without the `http-server` network tag. The firewall blocked them, the load balancer marked them unhealthy, and for about 20 minutes roughly 18% of students saw an error page instead of their score. The fix did not need more servers. It needed one saved recipe for a server, and Google Cloud calls that an instance template.

![Map of this topic. At the top is Instance Templates in a black box. Below it are six parts: what a template is, a saved VM recipe. What goes inside, machine, disk and network. Create and launch, gcloud in one command. Versioning, templates never change. Templates as code, Terraform with name_prefix. And interview questions, what they really ask.](../images/gcp-instance-templates/1796026480254-381581019.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Instance Template Is

> 💡 **In one line**
> 
> An instance template is a saved, read only description of a Compute Engine VM (machine type, boot disk image, network, tags, metadata, service account and labels) that you use to create identical VMs and that managed instance groups use to create and replace VMs for you.

Think of it as the recipe card, not the dish. A template does not run anything and costs nothing on its own. You pay only for the VMs created from it. The same template can create one VM today and fifty next month, and every one comes out with the same settings.

Templates matter for three reasons. They remove the human from repeated VM creation, so tags and images stop drifting. They are the input that **managed instance groups** need for autoscaling and autohealing. And because a template cannot be edited, each one is a clear version you can roll forward or back to.

> If two VMs in the same tier look different, nobody used a template.

---

## 2. What Goes Inside a Template

A template holds almost everything you would fill in on the Create instance form. The one thing it usually leaves out is the zone, because the zone is chosen when a VM is actually created.

![A black box for the instance template named web-template-v1 points to a dashed group of four white boxes: machine, e2-medium and whether it is Spot; boot disk, debian-12 and 20 GB balanced; network, VPC, subnet and tags; and metadata and identity, startup script and service account. The group points to a yellow box: identical VMs, the same recipe every time.](../images/gcp-instance-templates/1796026481113-643206534.png)

*Every VM created from a template gets the same machine, disk, network and metadata settings.*

- **Machine configuration:** machine type such as `e2-medium`, Spot or standard provisioning, and GPUs if any.
- **Boot disk:** the image or image family, disk size and disk type such as `pd-balanced`.
- **Networking:** VPC network, subnet, whether to give an external IP, and network tags that firewall rules match on.
- **Metadata:** key value pairs, including `startup-script`, which runs when each VM boots.
- **Identity:** the service account the VM runs as and its access scopes.
- **Labels:** tags like `app=results` and `env=prod` that show up in billing reports.

> **Note**
> 
> If the template points at an image family such as debian-12, each new VM gets whatever image is newest in that family at creation time. For strict repeatability, point at a specific image name instead, often a custom image your team builds.

---

## 3. Creating Your First Template with gcloud

Here is the template Kriti should have had from day one. Run it in Cloud Shell or any machine with the gcloud CLI and a project selected.

```bash
gcloud compute instance-templates create web-template-v1 \
  --machine-type=e2-medium \
  --image-family=debian-12 \
  --image-project=debian-cloud \
  --boot-disk-size=20GB \
  --boot-disk-type=pd-balanced \
  --network=default \
  --tags=http-server \
  --labels=app=results,env=prod \
  --service-account=results-web@exam-prod.iam.gserviceaccount.com \
  --scopes=cloud-platform \
  --metadata-from-file=startup-script=startup.sh
```

*Every flag here is something a person used to pick by hand in the console.*

`--tags=http-server` is the line that would have saved result day. The `--metadata-from-file` flag reads a local `startup.sh` and stores it in the template, so each VM installs its software on boot. The service account gives the VM its own identity instead of the broad default Compute Engine account. On a project named exam-prod the output looks like this; your timestamp will differ.

```plaintext
Created [https://www.googleapis.com/compute/v1/projects/exam-prod/global/instanceTemplates/web-template-v1].
NAME             MACHINE_TYPE  PREEMPTIBLE  CREATION_TIMESTAMP
web-template-v1  e2-medium                  2026-11-30T09:14:22.481-08:00
```

Notice `global` in the URL. A template created without a region is a global resource, usable from any region. To check what is inside, use `describe` with a format filter so you do not drown in YAML.

```bash
gcloud compute instance-templates list
gcloud compute instance-templates describe web-template-v1 \
  --format="yaml(properties.machineType,properties.tags)"
```

```plaintext
NAME             MACHINE_TYPE  PREEMPTIBLE  CREATION_TIMESTAMP
web-template-v1  e2-medium                  2026-11-30T09:14:22.481-08:00
properties:
  machineType: e2-medium
  tags:
    items:
    - http-server
```

If a hand built VM is already working well, you can capture its settings instead of typing flags: `gcloud compute instance-templates create web-template-v1 --source-instance=web-3 --source-instance-zone=asia-south1-a`. Review the result with `describe`, because it copies any odd settings that VM had too.

---

## 4. Launching VMs from a Template

Creating one VM from the template takes a single flag. The zone is chosen here, not in the template.

```bash
gcloud compute instances create results-13 \
  --source-instance-template=web-template-v1 \
  --zone=asia-south1-a
```

```plaintext
Created [https://www.googleapis.com/compute/v1/projects/exam-prod/zones/asia-south1-a/instances/results-13].
NAME        ZONE           MACHINE_TYPE  PREEMPTIBLE  INTERNAL_IP  EXTERNAL_IP   STATUS
results-13  asia-south1-a  e2-medium                  10.160.0.21  34.93.41.207  RUNNING
```

Need six at once? `bulk create` takes a name pattern where each `#` becomes a number.

```bash
gcloud compute instances bulk create \
  --name-pattern="results-2##" \
  --count=6 \
  --source-instance-template=web-template-v1 \
  --zone=asia-south1-a
```

*Creates results-201 to results-206 in one call.*

You can override a template value at create time, for example `--machine-type=e2-standard-4` for one bigger debugging VM. Use overrides rarely. Every override is a small step back towards the hand built mess Kriti started with.

---

## 5. Templates Never Change: Versioning

You cannot edit an instance template. There is no update command, by design. To change anything, even one label, you create a new template and move your VMs or groups to it.

![Top row from left to right: web-template-v1 running on all VMs, then a grey box, need a change, bigger machine type, then a yellow box, create web-template-v2 while v1 stays untouched. Second row: a yellow box, point the group to v2 with a rolling update, then a black box, all VMs on v2 with v1 kept for rollback.](../images/gcp-instance-templates/1796026481904-295684046.png)

*A change means a new template version. The old one stays as your rollback point.*

This feels annoying for a week and then becomes the best part. If v2 has a bad startup script, you point the group back at v1 and the old, known good recipe is still there exactly as it was. Good naming makes this painless.

| Naming style | Example | Verdict |
|---|---|---|
| Version number | results-web-v7 | Simple and clear, good for small teams |
| Date stamp | results-web-20261130 | Easy to sort, shows age at a glance |
| Git commit | results-web-a1b2c3d | Best for pipelines, ties template to code |
| Generic name | results-web-final | Avoid, you will need a final2 next week |

Clean up old versions, but keep at least the previous one. A template that a managed instance group still uses cannot be deleted, which protects you from removing a live recipe.

---

## 6. Templates Compared with Images and Machine Images

Three Compute Engine features sound alike and do different jobs. Interviewers love mixing them up.

|  | Instance template | Custom image | Machine image |
|---|---|---|---|
| What it stores | VM settings only, no disk data | Contents of one boot disk | Settings plus data of all disks |
| Typical use | Creating many identical VMs, MIGs | A pre baked OS with your software | Backup or cloning one whole VM |
| Can be edited | No, create a new one | No, create a new image | No, create a new one |
| Used by MIGs | Yes, required | Yes, referenced inside a template | No |
| Cost | Free | Storage cost for the image | Storage cost for the snapshot data |

They work together. A mature team bakes a custom image with Packer, then writes a template that points at that image, then gives the template to a managed instance group. There is one more choice: **global** or **regional** templates. A global template can be used anywhere. A regional template, created with `--instance-template-region=asia-south1`, lives in one region, which suits teams that want each region's resources kept and managed separately.

---

## 7. Templates as Code with Terraform

Clicking or even typing gcloud commands still leaves no history. Most teams define templates in Terraform so every change goes through a pull request.

```hcl
resource "google_compute_instance_template" "web" {
  name_prefix  = "results-web-"
  machine_type = "e2-medium"
  tags         = ["http-server"]

  labels = {
    app = "results"
    env = "prod"
  }

  disk {
    source_image = "debian-cloud/debian-12"
    disk_size_gb = 20
    disk_type    = "pd-balanced"
    boot         = true
    auto_delete  = true
  }

  network_interface {
    network = "default"
  }

  metadata = {
    startup-script = file("${path.module}/startup.sh")
  }

  service_account {
    email  = "results-web@exam-prod.iam.gserviceaccount.com"
    scopes = ["cloud-platform"]
  }

  lifecycle {
    create_before_destroy = true
  }
}
```

*Passes terraform fmt and terraform validate with the hashicorp/google provider.*

Two lines do the heavy lifting. `name_prefix` lets Terraform add a unique suffix, because two templates cannot share a name and every change creates a new one. `create_before_destroy` makes Terraform build the new template before deleting the old one, so a group that uses it is never left pointing at nothing. Without both, a simple machine type change fails with a name conflict or a resource in use error.

---

## 8. Kriti's Result Day, Replayed Properly

Next term, Kriti prepared a week before results. This is the whole playbook.

1. **Capture the good VM:** created `results-web-v1` from the healthiest existing VM, then read it with `describe` and fixed the image to Debian 12.
2. **Move it into Terraform:** wrote the template resource with `name_prefix` and `create_before_destroy`, reviewed in a pull request.
3. **Test one VM:** launched one VM from the template in asia-south1-a and checked nginx answered on port 80 within three minutes.
4. **Replace the 12 snowflakes:** created 12 fresh VMs from the template and removed the hand built ones from the load balancer, one batch at a time.
5. **Scale on the day:** when traffic jumped, ran one `bulk create` command for six more VMs. All six were serving in under four minutes.
6. **Keep a rollback:** a later change to `e2-standard-2` became v2, with v1 kept until v2 had run cleanly for a week.

> 💡 **What changed**
> 
> Kriti did not get faster at clicking. The decisions about machine type, image, tags and service account were made once, reviewed once and stored in a template. On result day the only decision left was how many VMs to create, and nobody can forget a network tag that is already written down.

The 18% error rate from last term became zero. The cost did not change, because the template itself is free and the VMs were the same size.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: templates are free; you pay only for the VMs created from them.
- Reality: templates are read only, so a change always means a new version.
- Reality: a template stores settings, not disk contents; data lives in images or disks.
- Reality: templates are useful even for a single VM, and required for managed instance groups.

**❌ Cons**

- Myth: every template you create adds to your monthly bill.
- Myth: you can edit a template and running VMs will pick up the change.
- Myth: a template is a backup of your server and its files.
- Myth: templates only matter once you have hundreds of servers.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting network tags | Firewall rules do not match, health checks fail | Put tags in the template and test one VM first |
| Fixed name in Terraform | Next change fails because the name already exists | Use name_prefix with create_before_destroy |
| Using the default service account | VMs get far more access than they need | Create a small service account per app |
| Image family in prod with no testing | A new base image arrives silently on new VMs | Pin an image name or test each family update |
| Deleting the old version at once | No quick rollback when v2 misbehaves | Keep the previous template until v2 is proven |

---

## 10. Interview Questions on This Topic

Instance templates come up in almost every GCP compute discussion, usually right before managed instance groups.

| Question | What a strong answer includes |
|---|---|
| What is an instance template? | Read only VM recipe: machine, disk, network, metadata, service account, labels |
| How do you update a template? | You cannot; create a new one and roll the group to it |
| Template vs custom image vs machine image? | Settings only vs one disk's contents vs settings plus all disk data |
| Why name_prefix in Terraform? | Templates are immutable and names must be unique, so each change needs a new name |
| Global vs regional template? | Global usable in any region; regional lives in one region for isolation |

#### A weak answer and a strong one

> An instance template is like a template for creating VMs. You can use it to make VMs quickly.

> An instance template is a read only recipe for a Compute Engine VM: machine type, boot image, network and tags, metadata such as a startup script, and the service account. Managed instance groups need one to create and heal VMs. Because templates cannot be edited, I version them, define them in Terraform with name_prefix and create_before_destroy, and roll groups forward with a rolling update while keeping the previous version for rollback.

The strong answer explains what is inside, links the template to managed instance groups and shows real habits around immutability. That invites follow up questions about rolling updates, which is exactly where a prepared candidate wants the interview to go.

---

## 11. Try This Today

This takes about 20 minutes and stays inside the Google Cloud free tier if you use one e2-micro VM in us-central1 and delete it afterwards.

- **Create:** a template with `--machine-type=e2-micro`, the debian-12 image family, `--boot-disk-type=pd-standard`, the `http-server` tag and a startup script that installs nginx.
- **Launch:** one VM from it in us-central1-a with `--source-instance-template`, then open its external IP in a browser.
- **Change:** create a second template with a different label, and try to edit the first one in the console to see that you cannot.
- **Clean up:** delete the VM with `gcloud compute instances delete`, then delete both templates with `gcloud compute instance-templates delete`.

---

## 12. Key Takeaways

- An instance template is a free, read only recipe for a Compute Engine VM.
- It stores machine type, boot disk, network and tags, metadata and the service account, but not disk data.
- Templates cannot be edited, so every change is a new version and the old one is your rollback.
- In Terraform, use name_prefix and create_before_destroy for templates.
- Managed instance groups need a template, which is why every serious GCP setup has them.
- Next up is **Startup Scripts**, which shows how the script stored in a template turns a blank VM into a working server on every boot.
