# Why Provisioners are Discouraged

*Terraform › Provisioners (Interview Concept)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-why-provisioners-are-discouraged

Saanvi was the only platform engineer at an edtech startup in Pune that hosted online exam results for coaching institutes. The results API ran on six EC2 instances, and every one of them was set up by a `remote-exec` provisioner inside the Terraform code. It installed nginx, downloaded the app and started it. It had worked for a year, so nobody questioned it.

Then came results day for a large entrance test. Around 60,000 students were expected between 10 AM and noon. A developer had added one line to the provisioner the week before to set a cache timeout of 30 seconds. `terraform plan` said *No changes*, the pipeline went green, and not a single server got the new setting. At 10:04 AM the database hit 100% CPU because every request skipped the cache. Saanvi tried to add three more servers, but the GitHub Actions runner could not reach port 22 and the apply failed after 5 minutes, leaving three half built instances that Terraform marked for replacement. Results were slow for 47 minutes, and the institute held back ₹1.8 lakh from that month's invoice.

That evening Saanvi opened the HashiCorp documentation and found the line that explained everything: provisioners are a last resort. This lesson explains why, and what Saanvi built instead.

![Map of this topic. A black header node, Why Provisioners are Discouraged, points to six parts. Invisible to plan, scripts are a black box. Better options, Packer, cloud-init and Ansible. Run once, then drift, edits never reach servers. Saanvi's fix, results day done properly. Failures and access, taint, SSH keys and port 22. Interview questions, what they really ask.](../images/terraform-why-provisioners-are-discouraged/1796030644088-280958267.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Discouraged Really Means

> 💡 **In one line**
> 
> Provisioners are discouraged because they run imperative scripts that Terraform cannot plan, track or repeat, so they break the declarative model that makes Terraform safe, and HashiCorp's own documentation calls them a last resort.

Terraform works by comparing what your code says with what the state file records, then showing you the exact difference before it changes anything. A provisioner steps outside that loop. It is a list of commands that runs once on a machine, and Terraform only learns whether the last command exited with code 0.

Discouraged does not mean removed. The `local-exec`, `remote-exec` and `file` provisioners still exist in Terraform 1.x. It means that for almost every job people reach for them, there is a tool that does the job in a way you can plan, review and repeat.

> A provisioner is a shell script wearing a resource block as a costume.

---

## 2. Terraform Cannot Plan What a Script Does

Here is the kind of code Saanvi inherited. It looks tidy, and that is part of the problem.

```hcl
resource "aws_instance" "web" {
  count                  = 6
  ami                    = var.ubuntu_ami_id
  instance_type          = "t3.medium"
  subnet_id              = var.public_subnet_id
  vpc_security_group_ids = [aws_security_group.web.id]
  key_name               = "exam-portal"

  connection {
    type        = "ssh"
    host        = self.public_ip
    user        = "ubuntu"
    private_key = file("~/.ssh/exam-portal.pem")
    timeout     = "5m"
  }

  provisioner "remote-exec" {
    inline = [
      "sudo apt-get update -y",
      "sudo apt-get install -y nginx",
      "curl -fsSL https://artifacts.examportal.internal/results-api-v41.tar.gz | sudo tar -xz -C /opt",
      "sudo /opt/results-api/install.sh",
    ]
  }
}
```

*Six web servers configured over SSH right after they are created.*

When you run `terraform plan`, you see the instance type, the AMI, the subnet and the tags. You do not see which nginx version apt will pick today, whether the artifact URL is reachable, or what `install.sh` does. None of that is in the plan, and none of it is written to state.

![What terraform plan can see. Your .tf files, containing resources plus a provisioner, feed terraform plan, highlighted in yellow, which compares code with state. On one side plan shows resource arguments as add, change or destroy. On the other side the provisioner script is not shown and not tracked, in grey. From the script Terraform only receives the exit code, shown in black: 0 means success, anything else marks the resource tainted.](../images/terraform-why-provisioners-are-discouraged/1796030662650-559126176.png)

*Plan reviews arguments. A provisioner hands Terraform nothing but an exit code.*

So a reviewer approving the pull request is approving half the change. The other half is a script that runs blind on a live machine.

---

## 3. Provisioners Run Once, Then the Server Drifts

A creation time provisioner runs only when the resource is created. Change the script later, and Terraform does not consider that a change to the resource, because provisioner blocks are not part of the resource's attributes. This is exactly what bit Saanvi's team.

```bash
terraform plan
```

*Run after adding a line that writes RESULT_CACHE_TTL=30 to the inline list. Output from Terraform 1.17 against the live stack.*

```plaintext
aws_security_group.web: Refreshing state... [id=sg-04b9e1c7a2d35f810]
aws_instance.web[0]: Refreshing state... [id=i-0a7c31e95d2f4b806]
aws_instance.web[1]: Refreshing state... [id=i-0d52e8a1c4b9f3726]
...

No changes. Your infrastructure matches the configuration.

Terraform has compared your real infrastructure against your configuration
and found no differences, so no changes are needed.
```

The only ways to rerun the script are to replace the server with `terraform apply -replace='aws_instance.web[0]'`, or to hang the provisioner on a `terraform_data` resource with `triggers_replace`. Both mean recreating something just to run a few commands. Meanwhile, anything a person fixes by hand on one server never reaches the other five. After a few months every server is slightly different, and nobody knows which one is right.

---

## 4. A Failed Script Taints a Real Resource

When a creation time provisioner fails, the cloud resource already exists. Terraform cannot know how far the script got, so it marks the resource **tainted**. The server keeps running and keeps costing money, but the next apply will destroy it and build a fresh one.

```plaintext
aws_instance.web[6]: Still creating... [05m10s elapsed]

Error: remote-exec provisioner error

  with aws_instance.web[6],
  on main.tf line 17, in resource "aws_instance" "web":
  17:   provisioner "remote-exec" {

timeout - last error: dial tcp 13.233.87.41:22: i/o timeout
```

*What Saanvi's pipeline printed on results day. The security group allowed SSH only from the office IP, not from the runner.*

```bash
terraform state show 'aws_instance.web[6]' | head -3
```

```plaintext
# aws_instance.web[6]: (tainted)
resource "aws_instance" "web" {
    ami                                  = "ami-0f58b397bc5c1f2e8"
```

You can clear the mark with `terraform untaint` if you are sure the server is fine, but that is a guess. You can also set `on_failure = continue`, which is worse, because a broken server then looks healthy to Terraform.

---

## 5. SSH Keys, Open Ports and Fragile Destroy Steps

A `remote-exec` provisioner needs a direct network path from wherever Terraform runs to the new machine, plus a private key or password. In practice that means opening port 22 to CI runners and storing an SSH key as a pipeline secret. Both widen your attack surface for a job that runs once.

- **Autoscaling never runs them:** instances launched by an Auto Scaling group or a Kubernetes node group are not Terraform resources, so a provisioner never touches them. Saanvi's extra servers on results day would have come up empty even if SSH had worked.
- **Destroy time provisioners skip quietly:** a `when = destroy` provisioner does not run if the resource is tainted, and it disappears with the resource block if someone deletes the block from the code.
- **Order is hidden:** a script that waits for a database or a DNS record creates a dependency that Terraform's graph does not know about.
- **Logs vanish:** the output goes to the terminal or CI log of that one run. There is no history on the server itself.

---

## 6. The Better Options, Side by Side

Every common provisioner job has a better home. Use this table as a quick reference.

| Job you wanted a provisioner for | Better tool | Why it is better |
|---|---|---|
| Install packages and the app | Packer image (AMI) | Built and tested once, every server boots identical |
| Set per environment values at boot | user_data with cloud-init | Part of the resource, shows in plan, works with autoscaling |
| Change config on running servers | Ansible, Chef or SSM Run Command | Repeatable, idempotent, runs any time |
| Copy a file to a server | Bake it into the image or pull it from S3 at boot | No SSH needed from the runner |
| Call an API after creating something | A provider resource for that API | Tracked in state with a real diff |
| Truly no other option | local-exec on terraform_data with triggers_replace | At least the rerun rule is explicit |

![Decision flow for configuring servers, from top to bottom. First question in yellow: software every server needs? If yes, bake an image, Packer builds the AMI. If not, next question: values per environment? If yes, use user_data, cloud-init at first boot. If not, next question: changes after launch? If yes, use config management, Ansible or SSM Run Command. Only when nothing else fits, the last resort in black: a provisioner on terraform_data.](../images/terraform-why-provisioners-are-discouraged/1796030664016-528976715.png)

*Walk down the questions. A provisioner is the last box, not the first.*

---

## 7. Saanvi's Fix, Step by Step

Saanvi rebuilt the stack in one sprint. First, Packer bakes the app into an image. Packer also has provisioners, but they run once at image build time, inside a throwaway build instance, and a failure simply means no image is published.

```hcl
packer {
  required_plugins {
    amazon = {
      version = ">= 1.3.0"
      source  = "github.com/hashicorp/amazon"
    }
  }
}

locals {
  stamp = formatdate("YYYYMMDDhhmm", timestamp())
}

source "amazon-ebs" "results_api" {
  region        = "ap-south-1"
  instance_type = "t3.medium"
  ssh_username  = "ubuntu"
  ami_name      = "results-api-v41-${local.stamp}"

  source_ami_filter {
    filters = {
      name                = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
      virtualization-type = "hvm"
    }
    owners      = ["099720109477"]
    most_recent = true
  }
}

build {
  sources = ["source.amazon-ebs.results_api"]

  provisioner "shell" {
    inline = [
      "sudo apt-get update -y",
      "sudo apt-get install -y nginx",
      "curl -fsSL https://artifacts.examportal.internal/results-api-v41.tar.gz | sudo tar -xz -C /opt",
      "sudo /opt/results-api/install.sh",
    ]
  }
}
```

*results-api.pkr.hcl. 099720109477 is Canonical's AWS account, so the base is an official Ubuntu 24.04 image.*

Then Terraform only describes infrastructure. The image comes from a data source, per environment values go through cloud-init, and an Auto Scaling group replaces the six fixed instances.

```hcl
data "aws_ami" "results_api" {
  most_recent = true
  owners      = ["self"]

  filter {
    name   = "name"
    values = ["results-api-v41-*"]
  }
}

resource "aws_launch_template" "web" {
  name_prefix            = "results-api-"
  image_id               = data.aws_ami.results_api.id
  instance_type          = "t3.medium"
  vpc_security_group_ids = [aws_security_group.web.id]

  iam_instance_profile {
    name = aws_iam_instance_profile.web.name
  }

  user_data = base64encode(templatefile("${path.module}/cloud-init.yaml", {
    cache_ttl = var.result_cache_ttl
  }))
}

resource "aws_autoscaling_group" "web" {
  name_prefix         = "results-api-"
  min_size            = 4
  max_size            = 16
  vpc_zone_identifier = var.private_subnet_ids
  target_group_arns   = [aws_lb_target_group.web.arn]

  launch_template {
    id      = aws_launch_template.web.id
    version = aws_launch_template.web.latest_version
  }

  instance_refresh {
    strategy = "Rolling"
    preferences {
      min_healthy_percentage = 75
    }
  }
}
```

*A new template version starts a rolling instance refresh, so config changes really reach every server.*

```yaml
#cloud-config
write_files:
  - path: /etc/results-api.env
    content: |
      RESULT_CACHE_TTL=${cache_ttl}
runcmd:
  - systemctl restart results-api
```

*cloud-init.yaml, filled in by templatefile before it reaches the instance.*

Now the cache timeout change shows up where it belongs. The plan output below is trimmed; your IDs will differ.

```plaintext
  # aws_launch_template.web will be updated in-place
  ~ resource "aws_launch_template" "web" {
        id             = "lt-0a3f9c2d71b84e615"
      ~ latest_version = 3 -> (known after apply)
      ~ user_data      = "I2Nsb3VkLWNvbmZpZwp3cml0ZV9m..." -> "I2Nsb3VkLWNvbmZpZwp3cml0ZV9m..."
        # (11 unchanged attributes hidden)
    }

Plan: 0 to add, 2 to change, 0 to destroy.
```

1. **Build the image:** `packer build results-api.pkr.hcl` in CI whenever the app version changes.
2. **Plan:** the new AMI and any user_data change appear in `terraform plan` for review.
3. **Apply:** Terraform creates a new launch template version.
4. **Roll:** the instance refresh swaps servers while keeping 75% healthy.
5. **Scale:** new instances from autoscaling boot from the same image and the same cloud-init, with no SSH from anyone.
6. **Close port 22:** debugging happens through SSM Session Manager instead.

> 💡 **What changed**
> 
> The commands that install nginx and the app did not change at all. They simply moved from a blind step inside Terraform to an image build that runs once, fails safely and produces something every server can boot from.

Three weeks later the next results day went past without a page. The group scaled from 4 to 13 servers on its own, the database stayed under 40% CPU, and the pipeline dropped from 22 minutes to 6.

---

## 8. Common Myths

**✅ Pros**

- Reality: provisioners still work, but HashiCorp's own docs call them a last resort.
- Reality: editing a provisioner changes nothing on existing servers; plan says No changes.
- Reality: user_data appears in plan and runs on every instance, including autoscaled ones.
- Reality: Packer provisioners are fine because they run at image build time, outside your Terraform state.

**❌ Cons**

- Myth: provisioners are deprecated and will stop working soon.
- Myth: change the inline script and Terraform will update the servers.
- Myth: user_data is just a provisioner with a different name.
- Myth: if provisioners are bad, Packer's provisioner block must be bad too.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Configuring app servers with remote-exec | Plan cannot show the setup and servers drift | Bake an image with Packer and use user_data for values |
| Opening port 22 to the CI runner | A permanent hole for a one time job | Pull config at boot; use SSM Session Manager to debug |
| Setting on_failure = continue | Half configured servers look healthy | Let it fail, fix the script, then replace |
| Running untaint without checking | A broken server stays in service | Inspect the server or replace it with -replace |
| Expecting autoscaled instances to get provisioners | New instances boot empty | Put setup in the launch template and image |

---

## 10. Interview Questions on This Topic

Interviewers ask this to see if you understand the declarative model, not just the syntax.

| Question | What a strong answer includes |
|---|---|
| Why are provisioners a last resort? | Not in plan or state, run only at create, need network access and credentials, failures taint |
| What happens when remote-exec fails? | Resource exists but is tainted, next apply replaces it, untaint or -replace as manual options |
| How do you configure servers without provisioners? | Packer images, user_data with cloud-init, Ansible or SSM for later changes |
| Does editing a provisioner rerun it? | No, plan shows no changes; use -replace or terraform_data with triggers_replace |
| When would you still use one? | Rare glue with no provider support, using local-exec on terraform_data |

#### A weak answer and a strong one

> Provisioners are not recommended because they are old and HashiCorp prefers other tools.

> Terraform is declarative, and provisioners are imperative scripts it cannot plan or track. They run only at creation, so later edits never reach servers, a failure taints a resource that is already running, and remote-exec needs SSH from the runner. We moved our setup into a Packer AMI with cloud-init for per environment values, put the servers in an Auto Scaling group, and closed port 22 completely.

The strong answer names the model, lists concrete failure modes and ends with a real replacement, which is what an interviewer wants to probe next.

---

## 11. Try This Today

See the drift problem yourself in 10 minutes, with no cloud account. Create an empty folder with this `main.tf`.

```hcl
resource "terraform_data" "setup" {
  input = "v1"

  provisioner "local-exec" {
    command = "echo setting up ${self.input} > setup.txt"
  }
}
```

- **Apply:** run `terraform init` and `terraform apply`, then `cat setup.txt`.
- **Edit the script:** change the command to write `setup v2` and run `terraform plan`. Note that it says No changes.
- **Force a rerun:** run `terraform apply -replace=terraform_data.setup` and check the file again.
- **Break it:** add `exit 1` to the command, apply with `-replace`, then run `terraform state show terraform_data.setup` and find the tainted mark.

---

## 12. Key Takeaways

- Provisioners run imperative scripts that Terraform cannot show in plan or record in state.
- Creation time provisioners run once, so edits never reach existing servers and drift builds up.
- A failed provisioner taints a resource that is already running and billing.
- remote-exec needs SSH from the runner and never runs on autoscaled instances.
- Use Packer images, user_data with cloud-init, and Ansible or SSM instead; keep provisioners for rare glue.
- Next up is **What are Workspaces?**, which shows how one configuration can keep several separate states for different environments.
