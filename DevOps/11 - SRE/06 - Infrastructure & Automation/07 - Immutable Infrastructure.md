# Immutable Infrastructure

*SRE › Infrastructure & Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-immutable-infrastructure

Manav was an SRE at an edtech company in Bengaluru. The live class API ran on 40 EC2 servers that had been patched in place for three years. Some had an uptime of over 900 days. Every Monday an Ansible job ran `apt-get upgrade` across the fleet, and every Monday the team hoped for the best.

One Monday the job started at 6:30 PM, just before the 7 PM peak when students join evening revision classes. It upgraded a system Python library on 31 servers. On the other 9, the upgrade stopped halfway because `unattended-upgrades` was holding the package lock. The fleet was now split into three different states. The new library broke a call the API depended on, and for 52 minutes about 1.2 lakh students saw a frozen class screen. Rolling back was the worst part. Nobody knew the exact package versions each server had before, so the team downgraded packages by hand, server by server. Manav wrote one question at the top of the postmortem: "Why are we repairing servers we could simply replace?"

![Map of this topic. A black header node reads Immutable Infrastructure and points to six parts. Replace, never patch, the core idea. Mutable versus immutable, pets and cattle. Baking images, Packer builds the AMI. Instance refresh, roll out and roll back. Manav's Monday patch, 40 servers and 52 minutes. And interview questions, what they really ask.](../images/sre-immutable-infrastructure/1796025726416-542951361.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Immutable Infrastructure Actually Is

> 💡 **In one line**
> 
> Immutable infrastructure means a server is never changed after it is launched: every update, from an OS patch to a new app version, is baked into a new machine image, new servers are launched from it, and the old servers are thrown away.

In a **mutable** setup you log in, or run a tool, and change a live server: install a package, edit a file, deploy new code on top of old code. In an **immutable** setup the server is treated like a sealed box. If anything needs to change, you build a new box and swap it in.

- **Image:** a complete, versioned snapshot of a server: OS, patches, runtime and your app. On AWS this is an AMI. For containers it is a container image.
- **Bake:** build the image ahead of time, in a pipeline, with everything already installed.
- **Replace:** launch new instances from the new image and terminate the old ones, usually in rolling batches.
- **Rollback:** launch instances from the previous image again. You never undo changes on a live server.

---

## 2. Mutable Versus Immutable

The last topic used configuration management to fight drift. Immutable infrastructure goes one step further: it removes drift by never letting a server live long enough, or be touched enough, to drift.

|  | Mutable (patch in place) | Immutable (replace) |
|---|---|---|
| How updates happen | apt upgrade or Ansible on live servers | New image, new servers, old ones terminated |
| Fleet consistency | Drifts over time, partial failures leave mixed states | Every server from one image is identical |
| Rollback | Undo changes, often by hand | Launch the previous image |
| Testing | Production gets changes staging may not have seen | The exact image tested in staging goes to production |
| SSH access | Needed and used often | Usually disabled, debugging is read only |
| Where it fits | Long lived databases, legacy apps | Stateless web and API tiers, containers |

You may hear this as **pets versus cattle**. Pets have names, get nursed back to health and are irreplaceable. Cattle are numbered and replaced when sick. An immutable fleet is cattle. That is exactly what Manav's 900 day old servers were not.

---

## 3. Baking the Image With Packer

HashiCorp Packer builds machine images from a template. It launches a temporary instance, runs your provisioning steps, snapshots it into an AMI and cleans up. Here is Manav's template, `live-api.pkr.hcl`.

```hcl
packer {
  required_plugins {
    amazon = {
      version = ">= 1.3.0"
      source  = "github.com/hashicorp/amazon"
    }
  }
}

variable "app_version" {
  type = string
}

locals {
  stamp = formatdate("YYYYMMDDhhmm", timestamp())
}

source "amazon-ebs" "live_api" {
  region        = "ap-south-1"
  instance_type = "t3.medium"
  ssh_username  = "ubuntu"
  ami_name      = "live-api-${var.app_version}-${local.stamp}"

  source_ami_filter {
    filters = {
      name                = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }
    owners      = ["099720109477"]
    most_recent = true
  }

  tags = {
    Service    = "live-api"
    AppVersion = var.app_version
  }
}

build {
  sources = ["source.amazon-ebs.live_api"]

  provisioner "shell" {
    inline = [
      "sudo apt-get update",
      "sudo DEBIAN_FRONTEND=noninteractive apt-get -y upgrade",
      "sudo apt-get install -y nginx python3-venv",
    ]
  }

  provisioner "file" {
    source      = "dist/live-api-${var.app_version}.tar.gz"
    destination = "/tmp/live-api.tar.gz"
  }

  provisioner "shell" {
    script = "scripts/install.sh"
  }
}
```

*The patches and the app are installed once, at build time, never on a running production server.*

- **`source_ami_filter`:** starts from the newest official Ubuntu 24.04 AMI. 099720109477 is Canonical's AWS account ID.
- **`apt-get -y upgrade`:** patching still happens, but here, in a throwaway build instance. If it fails halfway, the build fails and production never sees it.
- **`tags`:** the AppVersion tag lets Terraform find the right AMI later.
- **Provisioners:** shell and file here. The Ansible playbook from the last topic can also run as a provisioner, so your config code is reused at bake time.

The install script copies the app in, sets up its service and switches SSH off for the final image.

```bash
#!/usr/bin/env bash
set -euo pipefail

sudo mkdir -p /opt/live-api
sudo tar -xzf /tmp/live-api.tar.gz -C /opt/live-api
sudo python3 -m venv /opt/live-api/venv
sudo /opt/live-api/venv/bin/pip install --no-cache-dir -r /opt/live-api/requirements.txt
sudo cp /opt/live-api/deploy/live-api.service /etc/systemd/system/live-api.service
sudo systemctl enable live-api.service
sudo systemctl disable ssh.service ssh.socket
```

*scripts/install.sh. Ubuntu 24.04 starts SSH through ssh.socket, so both units are disabled.*

```bash
packer init .
packer validate -var app_version=2.15.0 .
packer build -var app_version=2.15.0 .
```

```plaintext
==> Wait completed after 9 minutes 41 seconds

==> Builds finished. The artifacts of successful builds are:
--> amazon-ebs.live_api: AMIs were created:
ap-south-1: ami-0c4f2a9e81d7b3561
```

These are the last lines of a build in Manav's CI pipeline; your AMI ID and time will differ.

---

## 4. Rolling Out New Servers

The AMI is only half the story. An Auto Scaling group launches instances from a launch template, and an **instance refresh** replaces running instances in batches whenever the template changes.

![Two rows showing an immutable release. Top row from left to right: code merged or the weekly patch day. Then Packer bakes a fresh AMI with the app inside, highlighted in yellow. Then the AMI is tagged AppVersion 2.15.0. An arrow drops to the second row: the launch template gets a new version with the new AMI. Then instance refresh, pausing at 25 percent, highlighted in yellow. Then a black node, old instances gone and the fleet runs one image.](../images/sre-immutable-infrastructure/1796025727484-668953162.png)

*A new image becomes a new launch template version, and the instance refresh swaps servers in batches.*

```hcl
data "aws_ami" "live_api" {
  most_recent = true
  owners      = ["self"]

  filter {
    name   = "tag:AppVersion"
    values = [var.app_version]
  }
}

resource "aws_launch_template" "live_api" {
  name_prefix            = "live-api-"
  image_id               = data.aws_ami.live_api.id
  instance_type          = "c6i.large"
  vpc_security_group_ids = [var.app_sg_id]

  iam_instance_profile {
    name = "live-api-ssm"
  }

  metadata_options {
    http_tokens = "required"
  }
}

resource "aws_autoscaling_group" "live_api" {
  name                      = "live-api"
  min_size                  = 40
  max_size                  = 60
  desired_capacity          = 40
  vpc_zone_identifier       = var.private_subnet_ids
  target_group_arns         = [var.target_group_arn]
  health_check_type         = "ELB"
  health_check_grace_period = 120

  launch_template {
    id      = aws_launch_template.live_api.id
    version = aws_launch_template.live_api.latest_version
  }

  instance_refresh {
    strategy = "Rolling"
    preferences {
      min_healthy_percentage = 90
      instance_warmup        = "120"
      checkpoint_percentages = [25, 100]
      checkpoint_delay       = "600"
      auto_rollback          = true
    }
  }
}
```

*Variable declarations are left out. Changing app_version creates a new launch template version, which starts an instance refresh.*

- **`health_check_type = "ELB"`:** an instance counts as healthy only when the load balancer says so, not just when EC2 says it is running.
- **`min_healthy_percentage = 90`:** at most 10% of capacity is being replaced at any moment.
- **`checkpoint_percentages` and `checkpoint_delay`:** the refresh pauses for 600 seconds after 25% of instances are replaced, giving people and alarms time to spot trouble.
- **`auto_rollback = true`:** if the refresh fails, for example because new instances never pass health checks, AWS goes back to the previous launch template version on its own.
- **`http_tokens = "required"`:** forces IMDSv2 on every instance, a security baseline you get for free when every server comes from code.

---

## 5. Rolling Back in Minutes

Rollback in an immutable world is just another replacement, this time to the old image. During a refresh you can watch progress and reverse it with the AWS CLI.

```bash
aws autoscaling describe-instance-refreshes --auto-scaling-group-name live-api --max-records 1 --query 'InstanceRefreshes[0].[Status,PercentageComplete]' --output text
```

```plaintext
InProgress	25
```

```bash
aws autoscaling rollback-instance-refresh --auto-scaling-group-name live-api
```

```plaintext
{
    "InstanceRefreshId": "0e7c3d1a-5b6f-4a28-9c41-7f2e8d5b0a93"
}
```

The first output shows the refresh paused at the 25% checkpoint; the second is the JSON the rollback call returns. Your IDs will differ. AWS then replaces the new instances with fresh ones from the previous launch template version.

![Two rows showing a rollback. Top row from left to right: checkpoint, 25 percent replaced. Then errors rise because the new AMI is bad, highlighted in yellow. Then roll back, the refresh is reversed, in yellow. An arrow drops to the second row: previous version, launch template v13. Then fresh instances from the old AMI. Then a black node, fleet stable in minutes.](../images/sre-immutable-infrastructure/1796025728320-725863527.png)

*Rollback never repairs a server. It launches clean ones from the image that worked.*

> **Note**
> 
> Immutable servers must be stateless. Sessions go to ElastiCache or the database, uploads go to S3, data lives in RDS and logs ship to CloudWatch Logs or another central store. If something important exists only on an instance's disk, replacing that instance loses it.

Debugging without SSH feels strange at first. Teams use AWS Systems Manager Session Manager for read only investigation, for example `aws ssm start-session --target i-0a12b34c56d78e901`, which needs the SSM Agent (preinstalled on official Ubuntu AMIs) and the instance profile. Any fix found that way goes into the Packer template, never onto the live box.

---

## 6. Manav's Monday, Replayed Properly

Two months after the outage, Monday patching looked completely different.

1. **Bake:** at 10 AM a scheduled pipeline runs `packer build`, which applies the week's patches inside a throwaway instance.
2. **Test:** the new AMI goes to staging first, and the smoke tests run against the exact image production will get.
3. **Release:** at 2 PM, well before the evening peak, Terraform updates `app_version` and the instance refresh begins.
4. **Pause and look:** at 25% the refresh waits 10 minutes while Manav watches the error rate and p99 latency for the new instances.
5. **Finish or reverse:** healthy refreshes complete in about 40 minutes. Unhealthy ones are rolled back with one command.
6. **Clean up:** AMIs older than the last five versions are deregistered and their snapshots deleted, so storage cost stays small.

In January a patched AMI shipped with an nginx package update that changed a default the API relied on. At the 25% checkpoint, 5xx errors on the new instances rose to 3%. Manav ran `rollback-instance-refresh`, and within about 8 minutes all 40 servers were back on the previous AMI. No class froze. The team fixed the template, baked a new image and released it the next day.

> 💡 **What changed**
> 
> Before, a bad patch meant guessing what each server used to look like. After, there was nothing to guess. The previous state was an AMI with an ID, and going back to it was the same routine operation as going forward.

---

## 7. Common Myths

**✅ Pros**

- Reality: you still patch, you just patch the image every week instead of the live servers.
- Reality: an image build takes minutes and the refresh runs while you do other work.
- Reality: databases and other stateful systems often stay mutable or use managed services.
- Reality: containers on Kubernetes are the same idea, an image tag replaced, never patched inside.

**❌ Cons**

- Myth: immutable servers mean you can never apply security patches.
- Myth: rebuilding images for every change is far too slow to be practical.
- Myth: everything, including the database, must be immutable or it does not count.
- Myth: immutable infrastructure is only about virtual machines and AMIs.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping SSH open and hot fixing | Servers drift and stop matching the image | Disable SSH, fix the template, rebake |
| Storing data on instance disks | Replacing an instance loses uploads or sessions | Use S3, RDS, ElastiCache and central logs |
| Baking secrets into the AMI | Anyone with the image has the passwords | Fetch secrets at boot from Secrets Manager or Parameter Store |
| Never deleting old AMIs | Snapshot storage bills keep growing | Keep the last few versions, deregister the rest |
| Refreshing at 100% with no checkpoint | A bad image reaches the whole fleet | Use min healthy percentage and checkpoints |
| Using latest as the launch template version | Rollback target is unclear and auto rollback is not supported | Pin a numbered template version |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is immutable infrastructure? | Never change live servers, bake images, replace instances, roll back to old images |
| How do you patch immutable servers? | Patch at bake time with Packer, test the image, roll it out with a refresh |
| How does it compare with configuration management? | Config management fixes drift, immutability prevents it, both can share the same playbooks |
| What has to change in the app? | Stateless servers, external sessions, data and logs, secrets fetched at boot |
| How do you debug without SSH? | Central logs and metrics, Session Manager for read only checks, fixes go into the image |

#### A weak answer and a strong one

> Immutable infrastructure means servers cannot be changed, so it is more secure.

> We never modify live servers. Packer bakes a patched AMI with the app inside, it is tested in staging, and an Auto Scaling instance refresh replaces servers in batches with a 25% checkpoint and auto rollback. The servers are stateless, so data is in RDS and S3. When a patched image raised errors to 3% at the checkpoint, one rollback command put 40 servers back on the previous AMI in about 8 minutes.

The strong answer covers how images are built, how they roll out, what must be true of the app and a real rollback with numbers.

---

## 10. Try This Today

Feel the difference between patching and replacing in about 20 minutes, on your laptop with Docker, for free.

- **Build version 1:** write a Dockerfile based on `nginx:1.27-alpine` that copies an `index.html` saying v1, then run `docker build -t lab-web:1 .` and `docker run -d --name web -p 8080:80 lab-web:1`.
- **Patch it the mutable way:** `docker exec web sh -c 'echo hotfix | tee /usr/share/nginx/html/index.html'`, then reload the page.
- **Replace it:** `docker rm -f web` and run `lab-web:1` again. The hotfix is gone, because it was never in the image.
- **Release and roll back:** build `lab-web:2` with a new page, replace the container with it, then go back to `lab-web:1` and time how long each swap takes.

---

## 11. Key Takeaways

- Immutable infrastructure replaces servers instead of changing them, so drift has no time to build up.
- Packer bakes patches and the app into a versioned AMI in a throwaway build instance.
- Launch templates plus instance refresh roll out new images in batches with checkpoints and auto rollback.
- Rollback is launching the previous image, which takes minutes and needs no guesswork.
- Servers must be stateless, with data, sessions, logs and secrets kept outside the instance.
- Next up is **Kubernetes Basics**, where every pod is started from an immutable container image and replaced rather than repaired.
