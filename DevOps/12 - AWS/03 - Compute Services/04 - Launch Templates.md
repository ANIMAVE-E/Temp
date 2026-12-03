# Launch Templates

*AWS › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-launch-templates

Vanya was the only DevOps engineer at a test preparation company in Jaipur. Every Sunday at 9 AM the company ran a national mock test for about 40,000 students, and the exam platform ran on eleven EC2 instances. Each of those servers had been launched by hand from the AWS console by whoever was on duty, following a 23 step page on the team wiki: pick this AMI, pick this instance type, attach this security group, attach this IAM role, make the disk 30 GB, add these tags.

One Saturday night Vanya added four extra servers for a bigger test. At 9:12 AM on Sunday, about one student in four started seeing "Could not load question paper". It took 35 minutes to find the cause. Two of the new servers had been launched as `t3.medium` instead of `c6i.xlarge` and were choking on CPU, and one had no IAM role at all, so it could not read question papers from S3. Nobody had made a big mistake. Someone had simply clicked the wrong thing at step 14 at 11:40 PM. Around 9,000 students had to retake the test, and the support team spent two days answering angry emails.

![Map of this topic. At the top is a black header node, Launch Templates, pointing to six parts. What a template holds, AMI, instance type, role and disk. Versions, which let you change safely and roll back. Create it with the CLI using one JSON file. The same in Terraform with aws_launch_template. Where it gets used, EC2, Auto Scaling and EC2 Fleet. And interview questions, what they really ask.](../images/aws-launch-templates/1796032707422-387429530.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Launch Template Actually Is

> 💡 **In one line**
> 
> A launch template is a saved, versioned set of EC2 launch settings, such as the AMI, instance type, security groups, IAM role, disks, metadata options and tags, that you can launch instances from again and again without typing those settings each time.

Think of it as the recipe for a server. The AMI from the previous topic is the main ingredient, the disk image. The launch template wraps everything else around it: how big the machine is, which firewall rules apply, which permissions it gets, how its disks look and how it is labelled. Once the recipe is saved, every launch from it comes out the same.

Launch templates are regional and have no cost of their own. You pay only for the instances and volumes you launch from them. Auto Scaling groups, EC2 Fleet and plain `run-instances` calls can all use them.

|  | Manual console launch | Launch configuration (old) | Launch template |
|---|---|---|---|
| Repeatable | Only if nobody misclicks | Yes | Yes |
| Can change it later | Nothing to change | No, you create a new one | Yes, through new versions |
| Keeps history | No | No | Yes, every version is kept |
| Newer instance types and features | Yes | No, frozen in time | Yes |
| Mixed Spot and On-Demand in one group | No | No | Yes, with Auto Scaling |
| Status today | Fine for experiments | Deprecated by AWS, avoid | The standard choice |

If you find *launch configurations* in an older account, treat them as legacy. AWS has deprecated them, they do not support newer instance types, and AWS provides a migration path to launch templates.

---

## 2. What Goes Inside a Template

Almost every field you see on the console launch page can be stored in a template. Every field is optional, but a production template usually sets these:

| Field | What it controls | Vanya's value |
|---|---|---|
| ImageId | The AMI to boot from | ami-0c7d9a1b2e3f45678 (the team's golden AMI) |
| InstanceType | CPU and memory size | c6i.xlarge |
| IamInstanceProfile | The IAM role the server runs as | mocktest-web-profile, can read the papers bucket |
| SecurityGroupIds | Firewall rules | sg-0a1b2c3d4e5f60718, port 8080 from the load balancer only |
| BlockDeviceMappings | Root and extra disks | 30 GB gp3, encrypted |
| MetadataOptions | Instance metadata service rules | IMDSv2 required |
| TagSpecifications | Tags added at launch | Name and team tags |
| UserData | A boot script, base64 encoded | Covered in the next topic |

Notice what is missing: the subnet. A template usually leaves the subnet out, because the Auto Scaling group or the launch command decides where in the VPC each instance goes. One template can then serve instances in three Availability Zones.

---

## 3. Creating Your First Template With the CLI

Keep the settings in a JSON file in Git, so changes are reviewed like code. This is Vanya's `lt-data.json`:

```json
{
  "ImageId": "ami-0c7d9a1b2e3f45678",
  "InstanceType": "c6i.xlarge",
  "IamInstanceProfile": { "Name": "mocktest-web-profile" },
  "SecurityGroupIds": ["sg-0a1b2c3d4e5f60718"],
  "MetadataOptions": {
    "HttpTokens": "required",
    "HttpEndpoint": "enabled",
    "HttpPutResponseHopLimit": 2
  },
  "BlockDeviceMappings": [
    {
      "DeviceName": "/dev/xvda",
      "Ebs": {
        "VolumeSize": 30,
        "VolumeType": "gp3",
        "Encrypted": true,
        "DeleteOnTermination": true
      }
    }
  ],
  "TagSpecifications": [
    {
      "ResourceType": "instance",
      "Tags": [
        { "Key": "Name", "Value": "mocktest-web" },
        { "Key": "team", "Value": "platform" }
      ]
    }
  ]
}
```

*`HttpTokens: required` forces IMDSv2. A hop limit of 2 lets containers on the host reach the metadata service. `/dev/xvda` is the root device name on Amazon Linux 2023.*

```bash
aws ec2 create-launch-template \
  --launch-template-name mocktest-web \
  --version-description "c6i.xlarge, golden AMI 2026-11-20" \
  --launch-template-data file://lt-data.json
```

*Creates the template and its version 1. The version description is your changelog, so write something useful.*

The CLI returns JSON like this; your IDs and account number will differ:

```plaintext
{
    "LaunchTemplate": {
        "LaunchTemplateId": "lt-07f3c2a9d1e6b4a20",
        "LaunchTemplateName": "mocktest-web",
        "CreateTime": "2026-11-28T16:42:10+00:00",
        "CreatedBy": "arn:aws:iam::123456789012:user/vanya",
        "DefaultVersionNumber": 1,
        "LatestVersionNumber": 1
    }
}
```

Now a launch needs one line instead of 23 steps. Settings you pass on the command line override the template, which is how the subnet gets chosen here:

```bash
aws ec2 run-instances \
  --launch-template LaunchTemplateName=mocktest-web,Version=1 \
  --subnet-id subnet-0d4e5f6a7b8c9d0e1 \
  --count 2 \
  --query 'Instances[].[InstanceId,InstanceType]' \
  --output text
```

*Launches two identical instances into one subnet and prints their IDs and types.*

```plaintext
i-0a8f3c1d2e4b56789	c6i.xlarge
i-0b9e4d2c3f5a67890	c6i.xlarge
```

---

## 4. Versions: Change Safely, Roll Back Fast

A version can never be edited. To change anything you create a new version, usually by copying an old one and changing only the fields you need. Every template has two moving pointers: `$Latest`, the newest version, and `$Default`, the version you have marked as the approved one.

```bash
aws ec2 create-launch-template-version \
  --launch-template-name mocktest-web \
  --source-version 1 \
  --version-description "golden AMI 2026-11-27, patched JDK" \
  --launch-template-data '{"ImageId":"ami-0e2b4d6f8a1c35790"}'
```

*Version 2 copies everything from version 1 and swaps only the AMI.*

```bash
aws ec2 describe-launch-template-versions \
  --launch-template-name mocktest-web \
  --query 'LaunchTemplateVersions[].[VersionNumber,DefaultVersion,LaunchTemplateData.ImageId,LaunchTemplateData.InstanceType]' \
  --output table
```

*Shows every version, which one is the default, and its AMI and type.*

```plaintext
---------------------------------------------------------
|            DescribeLaunchTemplateVersions             |
+----+--------+-------------------------+---------------+
|  2 |  False |  ami-0e2b4d6f8a1c35790  |  c6i.xlarge   |
|  1 |  True  |  ami-0c7d9a1b2e3f45678  |  c6i.xlarge   |
+----+--------+-------------------------+---------------+
```

Vanya launches one test instance on version 2, checks the app, and only then promotes it:

```bash
aws ec2 modify-launch-template \
  --launch-template-name mocktest-web \
  --default-version 2
```

*From now on anything that asks for $Default gets version 2. If the new AMI misbehaves, setting the default back to 1 is the rollback.*

![Versioned rollout in two rows. Top row from left to right: version 1, the current default. Version 2, copied from version 1 with a new AMI, highlighted in yellow. Test launch, one instance on version 2. Bottom row: make version 2 the default with modify-launch-template, highlighted in yellow. New launches pick up version 2. Rollback ready, because version 1 still exists, shown as the black final node.](../images/aws-launch-templates/1796032709920-437736.png)

*New versions never touch old ones, so rolling back is just moving the default pointer.*

> **Note**
> 
> Which version should an Auto Scaling group use? Pin a number or use $Default in production. $Latest means anyone who creates a version, even a half tested one, changes what the next scale out launches.

---

## 5. Where a Template Gets Used

A template is useful on its own, but its real job is to feed services that launch instances without a human watching.

![A black launch template node, mocktest-web with versions 1 to 3, points to a yellow node, the version picked, which can be a number, $Default or $Latest. That version feeds three consumers in one row: run-instances for one off launches, an Auto Scaling group for launches at scale, and EC2 Fleet for a Spot and On-Demand mix. All three lead to a black final node, identical instances with the same AMI, role, disk and tags.](../images/aws-launch-templates/1796032708689-387398749.png)

*One template, many launchers, and every instance comes out the same.*

- **run-instances and the console:** for one off servers and quick tests. The console's Launch instance from template option fills every field for you.
- **Auto Scaling groups:** the main user, covered two topics from now. The group calls the template every time it needs a new instance.
- **EC2 Fleet and Spot:** a template can be combined with overrides for several instance types, so a fleet can mix Spot and On-Demand capacity.

You can also point `ImageId` at a Systems Manager parameter, such as `resolve:ssm:/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64`. Each launch then picks up the AMI ID stored in that parameter. That is convenient for labs, but in production teams often prefer a fixed, tested AMI ID per version, so they know exactly what will boot.

---

## 6. The Same Template in Terraform

Most teams manage templates with infrastructure as code. In Terraform the resource is `aws_launch_template`, and every `terraform apply` that changes it creates a new version.

```hcl
variable "ami_id" {
  type = string
}

variable "web_sg_id" {
  type = string
}

resource "aws_launch_template" "web" {
  name                   = "mocktest-web"
  description            = "Mock test web servers"
  image_id               = var.ami_id
  instance_type          = "c6i.xlarge"
  vpc_security_group_ids = [var.web_sg_id]
  update_default_version = true

  iam_instance_profile {
    name = "mocktest-web-profile"
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size           = 30
      volume_type           = "gp3"
      encrypted             = true
      delete_on_termination = true
    }
  }

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "mocktest-web"
      team = "platform"
    }
  }
}

output "latest_version" {
  value = aws_launch_template.web.latest_version
}
```

*`update_default_version = true` moves the default to each new version Terraform creates. Leave it out if you want to promote versions by hand.*

Changing `var.ami_id` and running `terraform plan` shows an in place update of the template, not a replacement. Running instances are not touched; only future launches change.

---

## 7. Vanya's Sunday, Done Properly

Two weeks after the bad Sunday, Vanya rebuilt the process around one template. The next big test needed six extra servers, and this is how Saturday night went:

1. **Settings in Git:** the template lives in Terraform, so the instance type and IAM role are reviewed in a pull request, not typed at midnight.
2. **New AMI as a new version:** the patched golden AMI went into version 4, copied from version 3.
3. **One test instance:** launched on version 4, health endpoint checked, a sample question paper loaded from S3.
4. **Promote:** version 4 became the default.
5. **Launch:** one `run-instances` call with `--count 6` across the three subnets, two per subnet.
6. **Verify:** a `describe-instances` query confirmed all six were `c6i.xlarge` with the right instance profile.

> 💡 **What changed**
> 
> The servers were the same and so was Vanya. What changed was that the 23 decisions were made once, reviewed once and saved, instead of being remade by a tired person every Saturday night. The Sunday test ran for 41,200 students with zero paper load errors, and the whole launch took 6 minutes.

---

## 8. Common Myths

**✅ Pros**

- Reality: a new version never changes running instances; only future launches use it.
- Reality: almost every field is optional, and values passed at launch time override the template.
- Reality: launch templates are useful even for single servers, not only for Auto Scaling.
- Reality: launch configurations are deprecated; new work should always use launch templates.

**❌ Cons**

- Myth: editing a template updates every server launched from it.
- Myth: a template locks you into one subnet and one instance type forever.
- Myth: templates only matter once you have Auto Scaling.
- Myth: launch configurations and launch templates are just two names for the same thing.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pointing production at $Latest | A half tested version goes live on the next scale out | Pin a version number or use $Default |
| Hardcoding a subnet in the template | Every instance lands in one AZ | Let the Auto Scaling group or launch call choose subnets |
| Passing plain text UserData in launch template data | The API rejects it or the script never runs | Base64 encode it, or use base64encode() in Terraform |
| Forgetting the IAM instance profile | The app cannot read S3 or write logs | Always set IamInstanceProfile and test one launch |
| Leaving IMDSv1 allowed | Weaker protection against credential theft through SSRF | Set HttpTokens to required |
| Empty version descriptions | Nobody knows what version 7 changed | Describe the change in every version |

---

## 10. Interview Questions on This Topic

Launch templates usually come up as part of an Auto Scaling or EC2 discussion.

| Question | What a strong answer includes |
|---|---|
| What is a launch template? | Saved, versioned EC2 launch settings: AMI, type, role, security groups, disks, metadata, tags |
| Launch template vs launch configuration? | Templates are versioned and support new features; configurations are immutable and deprecated |
| What do $Latest and $Default mean? | Newest version vs the version marked as approved; prefer $Default or a number in production |
| How do you roll out a new AMI? | New version from the old one, test one instance, promote to default, then refresh instances |
| Does changing a template affect running instances? | No, only future launches; existing instances need replacing |

#### A weak answer and a strong one

> A launch template is a template used to launch EC2 instances. It has the AMI and instance type.

> A launch template stores everything needed to launch an instance, such as the AMI, instance type, IAM role, security groups, encrypted gp3 disks, IMDSv2 and tags, and it is versioned. I create a new version for each AMI change, test one instance, then promote it to default, and the Auto Scaling group uses $Default. At my last company that replaced a 23 step manual runbook and removed misconfigured launches completely.

The strong answer shows the full list of settings, explains versioning and default pointers, and ties it to a real result.

---

## 11. Try This Today

This exercise stays inside the AWS free tier if you use a free tier eligible instance type such as `t3.micro` and clean up after.

- **Create:** a template from a small JSON file with an Amazon Linux 2023 AMI, `t3.micro`, IMDSv2 required and a Name tag.
- **Launch:** one instance with `run-instances --launch-template` and confirm its type and tags in the console.
- **Version:** create version 2 with `--source-version 1` that only changes a tag, then list versions as a table.
- **Promote and roll back:** set version 2 as default, then set version 1 back as default.
- **Clean up:** terminate the instance and run `aws ec2 delete-launch-template --launch-template-name` with your template name.

---

## 12. Key Takeaways

- A launch template saves every launch setting once, so every instance comes out the same.
- Versions are immutable; changes create new versions and old ones stay available for rollback.
- $Default is the approved version and $Latest is the newest; production should use $Default or a pinned number.
- Leave the subnet out so one template works across Availability Zones.
- Launch configurations are deprecated; launch templates are the standard for EC2, Auto Scaling and EC2 Fleet.
- Next up is **User Data**, which shows how to run a script on first boot so each instance configures itself the moment it starts.
