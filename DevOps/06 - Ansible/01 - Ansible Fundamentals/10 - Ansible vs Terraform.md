# Ansible vs Terraform

*Ansible › Ansible Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-ansible-vs-terraform

Aarav was the DevOps engineer at a logistics startup in Hyderabad whose app tracked about 2,400 delivery trucks across Telangana and Andhra Pradesh. Everything lived in one Terraform repository: the VPC, the load balancer and eight web servers on AWS. Even nginx was installed by a shell script passed in as `user_data`, with `user_data_replace_on_change = true` so that edits to the script would actually take effect.

One Tuesday the support team reported that drivers could not upload proof of delivery photos. The phones took 4 MB pictures and nginx rejected anything above 1 MB. The fix was one line: change `client_max_body_size` from 1m to 10m. Aarav edited the script and ran `terraform plan`. It said *Plan: 8 to add, 0 to change, 8 to destroy*. Aarav applied it anyway. All eight servers were destroyed together, the new ones took about 7 minutes to boot and pass health checks, and in that window around 600 deliveries could not be marked complete. A one line config change had rebuilt the whole web tier. That evening Aarav finally asked the right question: which of these jobs belongs to Terraform, and which belongs to Ansible?

![Map of this topic. At the top is Ansible vs Terraform. Below it are six parts: two questions, what exists and what runs. Previewing changes, plan versus check mode. How each works, APIs and state versus SSH. The handoff, Aarav's 8 web servers. Same servers, two files, HCL and a playbook. And interview questions, what they really ask.](../images/ansible-ansible-vs-terraform/1796031313587-672293293.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Two Tools, Two Questions

> 💡 **In one line**
> 
> Terraform answers "which infrastructure should exist?" by calling cloud APIs and recording what it built in a state file, while Ansible answers "what should be installed and configured on these machines?" by connecting to them over SSH and running ordered, idempotent tasks.

You are learning Ansible, so it helps to be honest about where it shines and where it does not. **Ansible**, from Red Hat, is a configuration management and automation tool. It logs in to servers, network devices or Windows machines and makes them look the way your playbook says. **Terraform**, from HashiCorp, is a provisioning tool. It talks to the APIs of AWS, Azure, Google Cloud and hundreds of other providers to create, change and delete resources.

Both are infrastructure as code, both are agentless, and since IBM completed its purchase of HashiCorp in 2025, both even sit under the same parent company. That is why people keep comparing them. In real teams the more useful view is that they cover two layers of the same stack, and most companies run both.

> Terraform decides which machines exist. Ansible decides what runs on them.

---

## 2. How Each One Works

The mechanics explain nearly every difference you will read about.

![Two flows side by side. On the left, Terraform: .tf files say which resources should exist, then Terraform compares the code with its state file and the real cloud, highlighted in yellow, then a provider calls the cloud API to create, update or destroy, shown in black. On the right, Ansible: a playbook with an inventory and ordered tasks, then Ansible connects over SSH to each host with no agent and no state file, highlighted in yellow, then modules run on the host to manage packages, files and services, shown in black.](../images/ansible-ansible-vs-terraform/1796031314326-949978759.png)

*Terraform talks to cloud APIs and keeps state. Ansible talks to machines and checks them live every run.*

- **Terraform:** reads your `.tf` files, compares them with `terraform.tfstate` and the real cloud, prints a plan, and on `apply` calls provider APIs. It never logs in to a server on its own.
- **Ansible:** reads an inventory and a YAML playbook, connects over SSH (or WinRM for Windows), copies small Python modules to each host, runs them in order and reports *ok*, *changed* or *failed* for every task.
- **State:** Terraform keeps a record of everything it created. Ansible keeps nothing between runs. Each task checks the live machine, which is how it stays idempotent.
- **Change style:** Terraform often replaces a resource when an argument cannot be updated in place. Ansible changes a running machine in place, which is exactly what a config tweak needs.

---

## 3. The Terraform Side: Building the Servers

This is the part of Aarav's setup that Terraform should own. It finds the latest Ubuntu 24.04 image in the Mumbai region and creates eight tagged servers. Notice what is missing: there is no nginx script any more.

```hcl
terraform {
  required_version = ">= 1.6"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

variable "subnet_id" {
  type = string
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

resource "aws_instance" "web" {
  count         = 8
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.medium"
  subnet_id     = var.subnet_id

  tags = {
    Name = "track-web-${count.index + 1}"
    Role = "web"
  }
}

output "web_private_ips" {
  value = aws_instance.web[*].private_ip
}
```

*`099720109477` is Canonical's AWS account ID. The `Role = "web"` tag is what Ansible will use to find these servers.*

Here is what the old setup printed when only the user data script changed. This is a trimmed `terraform plan` with AWS provider 6.x; your IDs and hashes will differ.

```plaintext
  # aws_instance.web[0] must be replaced
-/+ resource "aws_instance" "web" {
      ~ id                          = "i-0a3f9c2e71b45d810" -> (known after apply)
      ~ private_ip                  = "10.20.1.11" -> (known after apply)
      ~ user_data                   = "5d1c0f6a8e2b47c9a1f3d6e8b0c2a4f6e8d0b2c4" -> "9b72e4a1c3d5f7e9b1a3c5d7f9e1b3a5c7d9f1e3" # forces replacement
        # (31 unchanged attributes hidden)
    }

Plan: 8 to add, 0 to change, 8 to destroy.
```

The words *forces replacement* are the warning sign. Terraform is behaving correctly: user data only runs on first boot, so the only way to rerun it is a brand new machine. The mistake was asking a provisioning tool to manage configuration.

---

## 4. The Ansible Side: Configuring What Runs

Now the nginx part moves into a playbook. It installs nginx, sets the upload limit, and reloads nginx only when that line actually changes.

```yaml
- name: Configure track web servers
  hosts: role_web
  become: true
  serial: 2
  tasks:
    - name: Install nginx
      ansible.builtin.apt:
        name: nginx
        state: present
        update_cache: true
        cache_valid_time: 3600

    - name: Allow 10 MB delivery photos
      ansible.builtin.lineinfile:
        path: /etc/nginx/conf.d/uploads.conf
        regexp: '^client_max_body_size'
        line: client_max_body_size 10m;
        create: true
        mode: "0644"
      notify: Reload nginx

    - name: Keep nginx running
      ansible.builtin.service:
        name: nginx
        state: started
        enabled: true

  handlers:
    - name: Reload nginx
      ansible.builtin.service:
        name: nginx
        state: reloaded
```

*site.yml: `serial: 2` updates two servers at a time, so six keep serving traffic during the change.*

- **hosts: role_web:** a group built from the `Role` tag by the dynamic inventory you will see in section 7.
- **lineinfile with regexp:** replaces the old `client_max_body_size` line instead of adding a second one.
- **notify and handlers:** nginx reloads only on hosts where the file changed. A reload keeps open connections alive; a restart drops them.

---

## 5. Previewing a Change Before It Happens

Both tools let you look before you leap, but they look in different places. Terraform compares code with its state file. Ansible asks each live host what would change.

```bash
terraform plan -out=tfplan
ansible-playbook -i inventory/aws_ec2.yml site.yml --check --diff --limit 10.20.1.11
```

*`--check` runs without changing anything. `--diff` shows file content changes. `--limit` picks one host for a first look.*

On one of Aarav's servers running ansible-core 2.19, the check run looks like this:

```plaintext
PLAY [Configure track web servers] *********************************************

TASK [Gathering Facts] *********************************************************
ok: [10.20.1.11]

TASK [Install nginx] ***********************************************************
ok: [10.20.1.11]

TASK [Allow 10 MB delivery photos] *********************************************
--- before: /etc/nginx/conf.d/uploads.conf (content)
+++ after: /etc/nginx/conf.d/uploads.conf (content)
@@ -1 +1 @@
-client_max_body_size 1m;
+client_max_body_size 10m;

changed: [10.20.1.11]

TASK [Keep nginx running] ******************************************************
ok: [10.20.1.11]

RUNNING HANDLER [Reload nginx] *************************************************
changed: [10.20.1.11]

PLAY RECAP *********************************************************************
10.20.1.11                 : ok=5    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

> **Note**
> 
> Check mode is a prediction, not a guarantee. A task that depends on the result of an earlier task, such as a package that was never really installed, can behave differently in a real run. Terraform plan has a similar gap when a value is only *known after apply*.

---

## 6. Ansible and Terraform Side by Side

|  | Ansible | Terraform |
|---|---|---|
| Main job | Configure machines and run operational tasks | Create and manage infrastructure resources |
| Talks to | Hosts over SSH or WinRM, plus some APIs | Provider APIs such as AWS, Azure, GCP |
| Language | YAML playbooks with Jinja2 templates | HCL in .tf files |
| State | None, checks live hosts every run | State file, often in S3 or HCP Terraform |
| Order | Tasks run top to bottom | Dependency graph, runs in parallel |
| Preview | --check --diff | terraform plan |
| Deleting things | Needs an explicit state: absent task | Remove the code and apply |
| Licence | ansible-core is GPLv3 | Business Source License since 1.6; OpenTofu is the open source fork |
| Paid layer | Red Hat Ansible Automation Platform | HCP Terraform and Terraform Enterprise |

Ansible can create cloud resources too, with modules such as `amazon.aws.ec2_instance`, and Terraform can run scripts with provisioners. Both work for small cases. HashiCorp's own docs call provisioners a last resort, and Ansible without state will not notice a server that you simply removed from a playbook.

---

## 7. Passing Hosts From Terraform to Ansible

The handoff is the part most teams get wrong. Copying IP addresses from `terraform output` into a static inventory works on day one and breaks the first time a server is replaced. A dynamic inventory reads the cloud directly, so it always matches what Terraform built.

```yaml
plugin: amazon.aws.aws_ec2
regions:
  - ap-south-1
filters:
  tag:Role: web
  instance-state-name: running
keyed_groups:
  - key: tags.Role
    prefix: role
hostnames:
  - private-ip-address
compose:
  ansible_user: "'ubuntu'"
```

*inventory/aws_ec2.yml. The file name must end in aws_ec2.yml. It needs the amazon.aws collection plus boto3 and AWS credentials on the control node.*

```bash
ansible-inventory -i inventory/aws_ec2.yml --graph role_web
```

```plaintext
@role_web:
  |--10.20.1.11
  |--10.20.1.12
  |--10.20.1.13
  |--10.20.1.14
  |--10.20.1.15
  |--10.20.1.16
  |--10.20.1.17
  |--10.20.1.18
```

![Pipeline in two rows. First row: terraform apply creates 8 EC2 instances tagged Role=web, highlighted in yellow. The aws_ec2 dynamic inventory puts them in the group role_web. ansible-playbook with --check --diff previews the change on one host. Second row: ansible-playbook runs for real with serial 2, highlighted in yellow. nginx is reloaded and no server is replaced. The change is live in 3 minutes with zero errors, shown in black.](../images/ansible-ansible-vs-terraform/1796031315003-594645712.png)

*Terraform builds and tags. The inventory finds by tag. Ansible configures in small batches.*

---

## 8. Aarav's Change, Done Properly

A week later the support team asked for the limit to go to 15 MB for scanned invoices. This time the work was split cleanly.

1. **Remove config from Terraform:** delete the nginx script and `user_data_replace_on_change`, then run `terraform plan` until it says *No changes* for the servers.
2. **Tag for discovery:** keep `Role = "web"` on every instance so the inventory can find them.
3. **Edit one line:** change `10m` to `15m` in `site.yml` and open a pull request.
4. **Preview:** run `--check --diff --limit` on one host and confirm only that line changes.
5. **Roll out:** run the playbook with `serial: 2`; the load balancer keeps six servers in service at every moment.
6. **Verify:** run the playbook again and confirm `changed=0` on all eight hosts.

```plaintext
PLAY RECAP *********************************************************************
10.20.1.11                 : ok=5    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
10.20.1.12                 : ok=5    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
10.20.1.13                 : ok=5    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
10.20.1.14                 : ok=5    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
10.20.1.15                 : ok=5    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
10.20.1.16                 : ok=5    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
10.20.1.17                 : ok=5    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
10.20.1.18                 : ok=5    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

The rollout took about 3 minutes. No server was replaced, no IP changed, and not a single driver saw an error. The 7 minute outage from the first attempt never repeated.

> 💡 **What changed**
> 
> Aarav did not drop Terraform. Terraform still owns the VPC, the load balancer and the eight instances. What changed was the boundary: anything that lives inside a running machine now goes through Ansible, which changes it in place instead of throwing the machine away.

---

## 9. Myths and Beginner Mistakes

#### Myth vs reality

**✅ Pros**

- Reality: most teams use both, Terraform for infrastructure and Ansible for configuration.
- Reality: Ansible can create cloud resources, but without state it will not clean up what you stop declaring.
- Reality: Terraform can run scripts, but HashiCorp itself calls provisioners a last resort.
- Reality: with images baked by Packer, Ansible often runs during the image build instead of on live servers.

**❌ Cons**

- Myth: you must pick one tool and drop the other.
- Myth: Ansible cloud modules make Terraform unnecessary.
- Myth: Terraform provisioners are a full replacement for configuration management.
- Myth: in a container world, configuration tools have no job left.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting app config in user_data | Changes either do nothing or force server replacement | Keep user_data minimal and push config with Ansible |
| Both tools managing the same resource | They overwrite each other on every run | Give each resource exactly one owner |
| Static inventory copied from terraform output | Breaks when a server is replaced | Use the aws_ec2 dynamic inventory keyed on tags |
| Removing a host from a playbook to delete it | The server keeps running and billing | Delete infrastructure through Terraform |
| Skipping serial on a web tier | All servers reload or fail at once | Roll out in small batches behind the load balancer |

---

## 10. Interview Questions on This Topic

This comparison comes up in nearly every DevOps interview that mentions infrastructure as code.

| Question | What a strong answer includes |
|---|---|
| Ansible or Terraform, which is better? | Different layers: provisioning versus configuration, and most teams use both |
| Why does Terraform need state and Ansible does not? | Terraform must know what it created to plan updates and deletes; Ansible checks live hosts each run |
| How do you pass Terraform servers to Ansible? | Tags plus a dynamic inventory such as amazon.aws.aws_ec2, not copied IPs |
| What does forces replacement in a plan mean? | The argument cannot change in place, so the resource is destroyed and recreated |
| How do you preview an Ansible change? | --check --diff, usually with --limit on one host first |

#### A weak answer and a strong one

> Terraform is for AWS and Ansible is for Linux. Terraform is declarative and Ansible is procedural.

> Terraform provisions infrastructure through provider APIs and tracks it in a state file, so it can plan creates and deletes. Ansible connects to existing machines over SSH and applies idempotent tasks in place. I tag instances in Terraform and use the aws_ec2 inventory plugin so Ansible always finds the current servers. We once forced 8 server replacements by putting nginx config in user_data, and moving it to a playbook with serial 2 turned that into a 3 minute rolling change.

The strong answer explains why state matters, names the handoff mechanism and ends with a real incident. It also avoids the shaky claim that Ansible is purely procedural, since most Ansible modules are declarative about the end result.

---

## 11. Try This Today

You can feel the difference in about 30 minutes, for free, on your own laptop.

- **Set up:** install Ansible with `pipx install ansible-core` and Terraform from HashiCorp's site, or use WSL on Windows.
- **Terraform part:** use the `kreuzwerker/docker` provider to create two Ubuntu containers, then run `terraform plan` again and see *No changes*.
- **Ansible part:** write a playbook that installs nginx and sets `client_max_body_size`, using the `community.docker.docker` connection to reach the containers. Ubuntu images ship without Python, so start with an `ansible.builtin.raw` task that installs `python3`.
- **Compare:** change the size limit. Run `--check --diff` and then the playbook. Note that nothing is recreated.
- **Break it on purpose:** move the nginx install into the container's startup command in Terraform, change it, and watch the plan say *must be replaced*.

---

## 12. Key Takeaways

- Terraform decides which infrastructure exists and records it in state; Ansible decides what runs inside machines and checks them live.
- A plan line saying *forces replacement* for a config change means the job belongs in Ansible, not Terraform.
- Use tags plus the aws_ec2 dynamic inventory to hand servers from Terraform to Ansible.
- Preview with `terraform plan` on one side and `--check --diff` on the other.
- Give every resource one owner, and roll out config changes in small batches with `serial`.
- Next up is **Ansible vs Puppet**, which compares Ansible's agentless push model with Puppet's agents that pull their configuration from a central server.
