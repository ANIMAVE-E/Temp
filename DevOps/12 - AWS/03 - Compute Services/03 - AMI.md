# AMI

*AWS › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-ami

Samar was an SRE at an insurance technology company in Chennai. Every year, 31 March is the busiest day for the policy renewal API, because thousands of customers renew at the last minute. The API ran in an Auto Scaling group that launched plain Amazon Linux instances. A 140 line user data script then installed Java, the CloudWatch agent and a security agent, pulled a 380 MB JAR from S3 and started the service. Each new instance took about 11 minutes to pass its health check.

At 10:05 AM on 31 March traffic tripled. Auto Scaling reacted within two minutes, but the new instances were still installing packages when the old ones started timing out. For 25 minutes about 6% of renewals failed, and the call centre in Guindy took over 1,400 complaints. The week before, a package mirror had been slow for an hour, and every instance launched in that hour failed its user data and was replaced again and again. Samar wrote one sentence in the post incident review: "We are building servers at the worst possible moment."

![Map of this topic. At the top is a black header node, AMI, pointing to six parts. What an AMI is, a server template. Golden AMIs, bake rather than bootstrap. What is inside, snapshots and settings. Build your own with create-image and Packer. Finding the right one with SSM parameters and describe-images. And share and clean up, copy and deregister.](../images/aws-ami/1796033404102-612084679.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an AMI Actually Is

> 💡 **In one line**
> 
> An Amazon Machine Image (AMI) is a template for launching EC2 instances: snapshots of one or more disks plus the settings that say how to boot them, so every instance launched from it starts with the same operating system and software.

Think of an AMI as a frozen copy of a server's disk at one moment, with a label on it. When you launch an instance, EC2 creates fresh EBS volumes from the AMI's snapshots and boots from the root volume. Ten instances launched from one AMI start identical.

Every AMI has an ID like `ami-0c4d2a9e7f1b3c582`, and that ID belongs to one Region. The same Amazon Linux release has a different ID in Mumbai (`ap-south-1`) and in Hyderabad (`ap-south-2`). This trips up almost everyone who copies a Terraform file from one Region to another.

> An instance is a running server. An AMI is the recipe and the ingredients, already cooked, waiting to be served.

---

## 2. What Is Inside an AMI and Where It Comes From

| Part | What it holds | Why it matters |
|---|---|---|
| Root volume snapshot | The OS, packages and files on the boot disk | Decides what is installed at first boot |
| Block device mapping | Which volumes to create, their size and type | Sets the default disk sizes, for example 8 GiB gp3 |
| Architecture | x86_64 or arm64 | An arm64 AMI only runs on Graviton types |
| Boot mode and virtualization | UEFI or legacy BIOS, HVM | Modern AMIs are HVM; newer ones often use UEFI |
| Launch permissions | Private, shared with accounts, or public | Controls who can launch it |

Almost all AMIs you will use today are **EBS backed**, meaning the root disk is an EBS volume that survives a stop. Older instance store backed AMIs still exist but are rare.

- **AWS provided:** Amazon Linux 2023, Windows Server and others, published by Amazon and kept patched.
- **Vendor published:** Ubuntu by Canonical, Red Hat Enterprise Linux, SUSE and others.
- **AWS Marketplace:** AMIs with software preinstalled, sometimes with an hourly licence fee added.
- **Community AMIs:** public AMIs from anyone. Use them only if you trust the publisher.
- **Your own:** images you build from your own instances, usually called golden AMIs.

---

## 3. Finding the Right AMI

Never hard code an AMI ID you copied from a blog. AWS publishes the latest IDs as public SSM parameters, which are the cleanest source of truth.

```bash
aws ssm get-parameter \
  --name /aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64 \
  --query Parameter.Value --output text --region ap-south-1
```

*Canonical publishes Ubuntu IDs the same way under /aws/service/canonical/.*

```plaintext
ami-0c4d2a9e7f1b3c582
```

You can also search with `describe-images`. Always filter by owner, because anyone can publish an AMI with a familiar looking name.

```bash
aws ec2 describe-images --owners amazon --region ap-south-1 \
  --filters 'Name=name,Values=al2023-ami-2023.*-x86_64' 'Name=state,Values=available' \
  --query 'sort_by(Images,&CreationDate)[-1].[ImageId,Name,CreationDate]' \
  --output text
```

The output looks like this; the ID, version and date will differ on the day you run it.

```plaintext
ami-0c4d2a9e7f1b3c582	al2023-ami-2023.9.20261117.0-kernel-6.1-x86_64	2026-11-18T02:41:09.000Z
```

---

## 4. Baking Versus Bootstrapping

There are two ways to get software onto a server. **Bootstrapping** installs everything at launch through user data. **Baking** installs everything ahead of time into a **golden AMI**, so launch only adds small environment settings.

|  | Bootstrap at launch | Bake into a golden AMI |
|---|---|---|
| Time to healthy | Minutes, sometimes 10 or more | Often under 2 minutes |
| Depends on outside repos at launch | Yes, every launch | No, only at build time |
| Every instance identical | Not guaranteed, packages can change | Yes, same snapshot every time |
| Effort to change software | Edit a script | Rebuild the image, roll a new template version |
| Good for | Small, rarely scaled servers | Auto Scaling groups and anything that must scale fast |

![Golden AMI pipeline in two rows. Top row from left to right: the base AMI, Amazon Linux 2023. A temporary builder instance launched by Packer. Install and harden, adding Java, agents and the app, highlighted in yellow. Bottom row from left to right: create image, which snapshots the root disk, highlighted in yellow. A new AMI ID such as policy-api-4.2.0. Finally the launch template, shown in black, which the Auto Scaling group uses.](../images/aws-ami/1796033405504-627903249.png)

*The slow work happens once in the pipeline, not on every launch.*

Most teams use a mix: bake the heavy, slow, stable parts into the AMI, and keep user data for small things like reading the environment name or fetching config from Parameter Store.

---

## 5. Building Your Own AMI

#### From a running instance with the CLI

```bash
IMAGE_ID=$(aws ec2 create-image \
  --instance-id i-0a12b34c56d78e901 \
  --name "policy-api-4.2.0-manual" \
  --description "Policy API 4.2.0 on AL2023" \
  --tag-specifications 'ResourceType=image,Tags=[{Key=App,Value=policy-api}]' \
  --query ImageId --output text)

aws ec2 wait image-available --image-ids "$IMAGE_ID"

aws ec2 describe-images --image-ids "$IMAGE_ID" \
  --query 'Images[0].[ImageId,State,Architecture,BlockDeviceMappings[0].Ebs.SnapshotId]' \
  --output text
```

*By default EC2 shuts the instance down for a moment so the disk snapshot is consistent.*

```plaintext
ami-07e3b91c2d4f5a6b8	available	x86_64	snap-0f2a3b4c5d6e7f809
```

> **Note**
> 
> create-image has a --no-reboot flag. It avoids downtime, but files being written at that moment may be half saved in the snapshot. Use it only when you know the disk is quiet.

#### Repeatably with Packer

Clicking create-image on a hand built server does not scale. HashiCorp Packer launches a temporary instance, runs your provisioners, creates the AMI and terminates the builder, all from one file you keep in Git.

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
  type    = string
  default = "4.2.0"
}

locals {
  stamp = formatdate("YYYYMMDDhhmm", timestamp())
}

source "amazon-ebs" "policy_api" {
  region        = "ap-south-1"
  instance_type = "t3.medium"
  ssh_username  = "ec2-user"
  ami_name      = "policy-api-${var.app_version}-${local.stamp}"

  source_ami_filter {
    filters = {
      name                = "al2023-ami-2023.*-x86_64"
      virtualization-type = "hvm"
      root-device-type    = "ebs"
    }
    owners      = ["amazon"]
    most_recent = true
  }

  tags = {
    App        = "policy-api"
    AppVersion = var.app_version
  }
}

build {
  sources = ["source.amazon-ebs.policy_api"]

  provisioner "file" {
    source      = "build/"
    destination = "/tmp"
  }

  provisioner "shell" {
    inline = [
      "sudo dnf install -y java-21-amazon-corretto-headless amazon-cloudwatch-agent",
      "sudo mkdir -p /opt/policy-api",
      "sudo mv /tmp/policy-api.jar /opt/policy-api/app.jar",
      "sudo mv /tmp/policy-api.service /etc/systemd/system/policy-api.service",
      "sudo systemctl enable policy-api",
      "sudo dnf clean all",
    ]
  }
}
```

*policy-api.pkr.hcl. The build folder holds the JAR and the systemd unit file.*

- **source_ami_filter:** picks the newest Amazon owned AL2023 AMI at build time, so each bake starts from a patched base.
- **file provisioner:** copies the JAR and the service file onto the builder instance.
- **shell provisioner:** installs Java 21 and the CloudWatch agent, places the app and enables the service so it starts on boot.

```bash
packer init .
packer validate .
packer build -var 'app_version=4.2.0' .
```

The last lines of a successful build look like this; your AMI ID will differ.

```plaintext
==> Builds finished. The artifacts of successful builds are:
--> amazon-ebs.policy_api: AMIs were created:
ap-south-1: ami-0e5f6a7b8c9d0e1f2
```

If you prefer a fully managed service, **EC2 Image Builder** does the same job inside AWS with recipes, components and schedules.

---

## 6. Sharing, Copying and Cleaning Up

![AMI lifecycle in two rows. Top row from left to right: build, with Packer every week. Copy and share to other Regions and accounts. Use, through a launch template version, highlighted in yellow. Bottom row from left to right: deprecate, so the image is hidden from searches. Deregister, so no new launches are possible, highlighted in yellow. Finally delete snapshots, shown in black, so the storage bill stops.](../images/aws-ami/1796033407825-937944030.png)

*An AMI has a life: build, use, retire, delete.*

#### Copy to another Region and share with another account

```bash
aws ec2 copy-image --source-region ap-south-1 \
  --source-image-id ami-0e5f6a7b8c9d0e1f2 \
  --name policy-api-4.2.0-dr --region ap-south-2

aws ec2 modify-image-attribute --image-id ami-0e5f6a7b8c9d0e1f2 \
  --launch-permission 'Add=[{UserId=123456789012}]'
```

*The copy gets a brand new AMI ID in Hyderabad. Sharing an AMI with encrypted snapshots also needs access to the KMS key.*

#### Retire old images

```bash
aws ec2 enable-image-deprecation --image-id ami-07e3b91c2d4f5a6b8 \
  --deprecate-at 2027-01-31T00:00:00Z

SNAP_IDS=$(aws ec2 describe-images --image-ids ami-07e3b91c2d4f5a6b8 \
  --query 'Images[0].BlockDeviceMappings[].Ebs.SnapshotId' --output text)

aws ec2 deregister-image --image-id ami-07e3b91c2d4f5a6b8

for snap in $SNAP_IDS; do
  aws ec2 delete-snapshot --snapshot-id "$snap"
done
```

*Read the snapshot IDs first, because they are hard to find once the AMI is gone.*

Deregistering an AMI stops new launches from it. It does not touch instances that are already running, and it does not delete the snapshots behind it. Those snapshots keep billing every month until you delete them. Recent AWS CLI versions also offer a `--delete-associated-snapshots` option on `deregister-image` that does both in one call.

---

## 7. Samar's Renewal Day, Rebuilt

1. **Split the script:** everything slow and stable (Java, agents, the JAR) moved into a Packer template in Git.
2. **Bake in the pipeline:** every merge to main and every Monday morning, CI runs `packer build`, so OS patches land weekly.
3. **Test the image:** CI launches one instance from the new AMI and calls the health endpoint before promoting it.
4. **Roll it out:** a new launch template version points at the new AMI, and an instance refresh replaces old instances gradually.
5. **Keep user data tiny:** only the environment name and a Parameter Store lookup remain, about 12 lines.
6. **Clean up:** AMIs older than the last five are deprecated, then deregistered with their snapshots deleted.

New instances now pass their health check in about 90 seconds. The next 31 March, traffic tripled again at 10 AM, Auto Scaling added nine instances, and the error rate stayed under 0.1%. A mirror outage two months later went unnoticed, because nothing downloaded packages at launch any more.

> 💡 **Why it worked**
> 
> Samar moved the risky, slow work from launch time to build time. If a bake fails, a pipeline goes red on a quiet Monday. If a launch fails, customers notice on the busiest day of the year.

---

## 8. Common Myths

**✅ Pros**

- Reality: AMI IDs are per Region; copy the image and use the new ID in each Region.
- Reality: deregistering leaves the snapshots, and they keep billing until deleted.
- Reality: running instances keep working after their AMI is deregistered.
- Reality: golden AMIs still need rebuilding regularly so OS patches are included.

**❌ Cons**

- Myth: an AMI ID works in every Region.
- Myth: deregistering an AMI removes all of its storage costs.
- Myth: deregistering an AMI breaks the instances launched from it.
- Myth: once you have a golden AMI, it is good forever.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hard coding AMI IDs from a blog | Old, unpatched or wrong Region images | Use SSM public parameters or a filtered lookup |
| Using community AMIs without checking the owner | Unknown software on your servers | Filter by owner, prefer AWS or verified vendors |
| Baking secrets or SSH keys into the AMI | Everyone who can launch it gets the secret | Fetch secrets at boot from Secrets Manager |
| Deregistering without deleting snapshots | Snapshot storage bills grow quietly | Delete snapshots or use the combined option |
| create-image with --no-reboot on a busy database | Corrupt or half written files in the image | Allow the reboot or stop writes first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an AMI? | Snapshots plus launch settings, Region specific ID, launch permissions |
| Golden AMI versus user data? | Speed, consistency, fewer launch time dependencies, rebuild cadence |
| How do you use an AMI in another Region? | copy-image creates a new ID; KMS keys for encrypted snapshots |
| What happens when you deregister an AMI? | No new launches, running instances fine, snapshots remain |
| How do you keep golden AMIs patched? | Scheduled Packer or Image Builder builds, test, roll via launch templates |

#### A weak answer and a strong one

> An AMI is an image of a server. You can create one from an instance and launch more servers from it.

> An AMI is a Region specific template made of EBS snapshots and launch settings. We bake Java, agents and the app with Packer every week from the latest Amazon owned AL2023 base, test one instance in CI, then roll a launch template version with an instance refresh. User data only sets the environment. That took our boot to healthy time from 11 minutes to about 90 seconds. Old AMIs get deprecated, then deregistered with their snapshots deleted.

---

## 11. Try This Today

About 30 minutes on a free tier eligible instance. Snapshot storage for a small image costs very little, and you will delete it at the end.

- **Find:** the latest AL2023 AMI ID in ap-south-1 with the SSM command from section 3.
- **Customise:** launch an instance from it, install nginx with `sudo dnf install -y nginx` and run `sudo systemctl enable nginx`.
- **Bake:** create an AMI with `aws ec2 create-image` and wait until it is available.
- **Prove it:** launch a second instance from your AMI with no user data and open its public IP; nginx should already be serving.
- **Clean up:** terminate both instances, note the snapshot ID, deregister the AMI and delete the snapshot.

---

## 12. Key Takeaways

- An AMI is a template of disk snapshots plus launch settings, and its ID belongs to one Region.
- Find current AWS images through SSM public parameters, and always filter searches by owner.
- Golden AMIs move slow installs from launch time to build time, making scaling fast and predictable.
- Build images repeatably with Packer or EC2 Image Builder, and rebuild them on a schedule.
- Deregistering stops new launches but leaves snapshots, which must be deleted separately.
- Next up is **Launch Templates**, which packages an AMI, instance type, security groups and more into one versioned launch configuration.
