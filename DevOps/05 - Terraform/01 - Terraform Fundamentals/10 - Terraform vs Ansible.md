# Terraform vs Ansible

*Terraform › Terraform Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-vs-ansible

Samar was the only DevOps engineer at an edtech startup in Pune that ran live coding classes for about 40,000 students. When the team moved from a single big server to AWS, there was a long argument in the Slack channel. One senior developer said Ansible could do everything, so why learn Terraform. Samar went with Ansible alone and wrote playbooks that created EC2 instances with the `amazon.aws.ec2_instance` module and then installed nginx on them.

It worked for two months. Then the team cut the web tier from nine servers to three after exams ended. Samar deleted six hosts from the playbook and ran it again. Nothing happened to those six servers, because a playbook only does what its tasks say, and there was no task telling AWS to remove them. They kept running quietly for 47 days and added about ₹17,000 a month to the bill before the finance team asked about it. That bill is how Samar learned the real difference between the two tools, and it is what this lesson is about.

![Map of this topic. At the top is Terraform vs Ansible. Below it are six parts: two different jobs, provision vs configure. State and deletes, what each tool remembers. How each one works, cloud APIs vs SSH. Using both together, Samar's 3 server rollout. The same job twice, HCL and a playbook. And interview questions, what they really ask.](../images/terraform-terraform-vs-ansible/1796029769641-957737247.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Two Tools, Two Different Jobs

> 💡 **In one line**
> 
> Terraform provisions infrastructure, the servers, networks and databases themselves, and remembers them in a state file; Ansible configures what runs on those machines by connecting over SSH and running ordered, idempotent tasks.

Both tools are infrastructure as code, both are agentless and both are free to start with, so people compare them constantly. But they were built for different layers. **Terraform**, from HashiCorp (now part of IBM), talks to cloud APIs and answers the question "what infrastructure should exist?". **Ansible**, from Red Hat, logs in to machines and answers "what should be installed and configured on them?".

A simple way to remember it: Terraform builds the house, Ansible furnishes it. You can drag furniture with a crane or pour a foundation with a screwdriver, but it is slow and painful, and that is exactly what happens when one tool is forced to do the other's job.

> Terraform decides which machines exist. Ansible decides what is on them.

---

## 2. How Each Tool Works

The mechanics explain almost every difference you will read about later.

![Two side by side flows. On the left, Terraform: HCL files describe the desired infrastructure, then Terraform plans against its state by comparing code, state and the real cloud, highlighted in yellow, then a provider calls the cloud API to create, update or destroy, shown in black. On the right, Ansible: a playbook with an inventory and ordered tasks, then Ansible connects over SSH to each host with no agent installed, highlighted in yellow, then modules run on the host to manage packages, files and services, shown in black.](../images/terraform-terraform-vs-ansible/1796029775953-140263795.png)

*Terraform talks to cloud APIs and keeps state. Ansible talks to machines over SSH and keeps none.*

- **Terraform:** reads your `.tf` files, compares them with the `terraform.tfstate` file and the real cloud, prints a plan, and on `apply` calls provider APIs such as the AWS API to close the gap. It never logs in to a server.
- **Ansible:** reads an inventory of hosts and a YAML playbook, connects to each host over SSH (WinRM or SSH for Windows), copies small Python modules across, runs them in order and reports *ok*, *changed* or *failed* for every task.

Notice the word that only appears on the left side: **state**. Terraform keeps a record of every resource it created. Ansible does not keep any record between runs. That single difference is why Samar's six servers survived.

---

## 3. The Same Job, Written Twice

Here is the part of Samar's setup that each tool should own. First, Terraform creates three Ubuntu 24.04 web servers in Mumbai (`ap-south-1`) and tags them.

```hcl
terraform {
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

variable "private_subnet_id" {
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
  count         = 3
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.medium"
  subnet_id     = var.private_subnet_id

  tags = {
    Name = "web-${count.index + 1}"
    Role = "web"
  }
}

output "web_private_ips" {
  value = aws_instance.web[*].private_ip
}
```

*main.tf: the data source finds the latest Ubuntu 24.04 image from Canonical (owner 099720109477), and `count = 3` asks for three identical servers tagged Role=web.*

Then Ansible configures what runs on them. The play targets a group called `role_web`, which you will see the inventory build in section 6.

```yaml
- name: Configure web servers
  hosts: role_web
  become: true
  tasks:
    - name: Install nginx
      ansible.builtin.apt:
        name: nginx
        state: present
        update_cache: true

    - name: Deploy the app site config
      ansible.builtin.template:
        src: templates/app.conf.j2
        dest: /etc/nginx/sites-available/app.conf
        mode: "0644"
      notify: Reload nginx

    - name: Enable the site
      ansible.builtin.file:
        src: /etc/nginx/sites-available/app.conf
        dest: /etc/nginx/sites-enabled/app.conf
        state: link
      notify: Reload nginx

  handlers:
    - name: Reload nginx
      ansible.builtin.service:
        name: nginx
        state: reloaded
```

*site.yml: `become: true` runs tasks with sudo, and the handler reloads nginx only when the config actually changed.*

The Terraform file says *what should exist*. The playbook says *what to do, in order*, but each module checks before acting, so running it twice is safe. On the first run against three fresh servers, the recap at the end looks like this; your IPs will differ.

```plaintext
PLAY RECAP *********************************************************************
10.0.1.15                  : ok=5    changed=4    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
10.0.1.37                  : ok=5    changed=4    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
10.0.2.48                  : ok=5    changed=4    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

Five tasks ran on each host: fact gathering, the three tasks and the handler. Four of them changed something. Run the same playbook again and you get `ok=4 changed=0`, because nginx is already installed, the file is already there and the handler has nothing to reload.

---

## 4. State, Drift and Deleting Things

Now replay Samar's expensive moment with Terraform. Change `count = 3` to `count = 2` and run a plan. The output below is trimmed from a real plan; the AMI ID in yours will differ.

```bash
terraform plan
```

*Terraform compares the code (2 servers) with the state file (3 servers) and works out the difference.*

```plaintext
aws_instance.web[2]: Refreshing state... [id=i-0a7c3f19e42b8d561]

Terraform will perform the following actions:

  # aws_instance.web[2] will be destroyed
  # (because index [2] is out of range for count)
  - resource "aws_instance" "web" {
      - ami           = "ami-0f58b397bc5c1f2e8" -> null
      - instance_type = "t3.medium" -> null
      - tags          = {
          - "Name" = "web-3"
          - "Role" = "web"
        } -> null
    }

Plan: 0 to add, 0 to change, 1 to destroy.
```

Removing code removes infrastructure, because the state file remembers that `web[2]` exists. With Ansible, removing a host from a playbook does nothing to that host. You must write an explicit task that asks for the opposite:

```yaml
- name: Remove the old exam season servers
  amazon.aws.ec2_instance:
    region: ap-south-1
    state: absent
    filters:
      "tag:Role": web-exam
```

*In Ansible, deleting is a task you write, not something the tool works out for you.*

The same idea applies to **drift**, when someone changes things by hand. `terraform plan` shows when a security group was edited in the AWS console. Ansible finds drift only on the machines and settings that a playbook describes, using `ansible-playbook site.yml --check --diff`, which reports what would change without changing it.

---

## 5. Terraform and Ansible Side by Side

|  | Terraform | Ansible |
|---|---|---|
| Main job | Provision cloud and platform resources | Configure servers and deploy software |
| Language | HCL, declarative | YAML playbooks, ordered tasks |
| Talks to | Cloud and SaaS APIs through providers | Hosts over SSH, Windows over WinRM or SSH |
| Memory between runs | State file, local or remote (S3, HCP Terraform) | None, checks the host every run |
| Removing something | Delete the code, plan shows a destroy | Write a task with state: absent |
| Preview | terraform plan | ansible-playbook --check --diff |
| Typical targets | VPCs, EC2, RDS, IAM, DNS, Kubernetes clusters | Packages, users, config files, services, patches |
| Licence | Business Source License; OpenTofu is the open source fork | GPLv3 for ansible-core |

Both tools can stretch into the other's area. Terraform has `user_data` and provisioners such as `remote-exec`, and Ansible has cloud collections like `amazon.aws`. HashiCorp's own documentation calls provisioners a last resort, and Ansible's cloud modules have no plan and no state, so in most teams each tool sticks to its own layer.

---

## 6. Using Both Together

The clean pattern is a hand off. Terraform creates and tags the servers, and Ansible finds them by tag. No IP addresses are copied by hand.

![Pipeline in two rows. Top row: a Git push with an infra and playbook change, then terraform apply creates 3 EC2 instances with the tag Role=web, highlighted in yellow, then the aws_ec2 inventory plugin finds the hosts by tag. Bottom row: ansible-playbook installs nginx, the config and the service, highlighted in yellow, then a second run shows changed=0 everywhere, and finally the servers are live, built and configured, shown in black.](../images/terraform-terraform-vs-ansible/1796029777542-694033432.png)

*Terraform hands over through tags, so Ansible always configures exactly the servers that exist.*

The hand off is the dynamic inventory plugin from the `amazon.aws` collection. The file name must end in `aws_ec2.yml`.

```yaml
plugin: amazon.aws.aws_ec2
regions:
  - ap-south-1
filters:
  "tag:Role": web
  instance-state-name: running
keyed_groups:
  - key: tags.Role
    prefix: role
hostnames:
  - private-ip-address
```

*inventory/prod.aws_ec2.yml: ask AWS for running instances tagged Role=web and group them as role_web.*

```bash
ansible-galaxy collection install amazon.aws
ansible-inventory -i inventory/prod.aws_ec2.yml --graph
```

*The plugin needs AWS credentials, the same ones your pipeline already uses for Terraform.*

```plaintext
@all:
  |--@ungrouped:
  |--@aws_ec2:
  |  |--10.0.1.15
  |  |--10.0.1.37
  |  |--10.0.2.48
  |--@role_web:
  |  |--10.0.1.15
  |  |--10.0.1.37
  |  |--10.0.2.48
```

In CI the two steps simply run one after the other: `terraform apply` with a saved plan, then `ansible-playbook -i inventory/prod.aws_ec2.yml site.yml`. If Terraform removes a server, the next inventory lookup no longer returns it, so nothing goes stale.

> 💡 **Where the line sits**
> 
> If the thing has an API and a lifecycle of its own (create, resize, delete), Terraform owns it. If it lives inside an operating system (a package, a file, a user, a service), Ansible owns it. Baking a machine image with Packer is a third option when you want servers that never change after boot.

---

## 7. Samar's Rollout, Done Properly

After the ₹17,000 surprise, Samar split the work. The next scale down after the following exam season took one line and about 12 minutes from pull request to finish.

1. **Import the stray servers:** the three servers that were still needed were brought under Terraform with `import` blocks, and the six orphans were terminated after a check that nothing was using them.
2. **One owner per layer:** VPC, security groups and EC2 live in Terraform; nginx, the app user and log rotation live in Ansible.
3. **Tags as the contract:** every server gets `Role` and `Env` tags, and the aws_ec2 inventory groups by them.
4. **Plan before apply:** the pipeline posts `terraform plan` on the pull request, so a destroy is visible before anyone approves it.
5. **Configure after apply:** the same pipeline runs `ansible-playbook` right after a successful apply.
6. **Prove idempotency:** a second playbook run must show `changed=0`; if it does not, a task is badly written.

Scaling from three to five servers before the next batch of classes became a two character change in `count`. Scaling back down actually removed servers, and the monthly bill showed it.

---

## 8. Common Myths

**✅ Pros**

- Reality: most mature teams use both, Terraform for infrastructure and Ansible for configuration.
- Reality: Ansible tasks are idempotent too; the difference is that Ansible keeps no state between runs.
- Reality: Terraform has no SSH based configuration model, and provisioners are a documented last resort.
- Reality: both are agentless; Terraform uses APIs and Ansible uses SSH or WinRM.

**❌ Cons**

- Myth: you must choose one tool and drop the other.
- Myth: Terraform is declarative so Ansible must be unsafe to run twice.
- Myth: Terraform can replace configuration management completely.
- Myth: Ansible needs an agent installed on every server.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Creating cloud servers only with Ansible | Removed hosts keep running and billing | Let Terraform own the lifecycle |
| Long remote-exec scripts in Terraform | Failures leave tainted, half built servers | Use Ansible, user_data or Packer images |
| Copying IPs into a static inventory | New servers are missed, old ones are hit | Use the aws_ec2 dynamic inventory by tag |
| Using shell tasks for everything | Playbooks report changed on every run | Use proper modules like apt and template |
| Two tools managing the same thing | They fight and undo each other's changes | Give each resource exactly one owner |

---

## 10. Interview Questions on This Topic

Interviewers ask this to see whether you understand layers, not whether you can recite features.

| Question | What a strong answer includes |
|---|---|
| Terraform or Ansible, which is better? | Different layers: provisioning versus configuration, and most teams use both |
| Why does Terraform need a state file? | To map code to real resources, plan changes and destroy what was removed |
| Is Ansible idempotent? | Its modules are, if you avoid raw shell; it checks the host each run |
| How do you pass servers from Terraform to Ansible? | Tags plus a dynamic inventory plugin, or Terraform outputs |
| When would you use Terraform provisioners? | Rarely, as a last resort; prefer user_data, Ansible or baked images |

#### A weak answer and a strong one

> Terraform is declarative and Ansible is procedural, so Terraform is better for infrastructure.

> Terraform provisions infrastructure through cloud APIs and keeps a state file, so removing code destroys the resource and plan shows drift. Ansible configures machines over SSH with idempotent modules but keeps no state. In my last project Terraform created EC2 instances tagged Role=web and Ansible's aws_ec2 inventory picked them up by tag to install nginx, with a second run showing changed=0.

The strong answer names the real mechanism, state, explains what it changes in practice and shows how the two tools connect.

---

## 11. Try This Today

You can feel the hand off on your own laptop in about 15 minutes with no cloud account. Terraform's `local` provider writes the inventory file, and Ansible runs against your own machine.

```hcl
terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

resource "local_file" "inventory" {
  filename = "${path.module}/inventory.ini"
  content  = "[lab]\nlocalhost ansible_connection=local\n"
}
```

*lab/main.tf: Terraform creates a file instead of a server, which is enough to see state in action.*

- **Step 1:** run `terraform init` and `terraform apply`, then open `inventory.ini` and `terraform.tfstate`.
- **Step 2:** run `ansible -i inventory.ini lab -m ansible.builtin.ping` and look for `"ping": "pong"`.
- **Step 3:** delete the `local_file` block and run `terraform plan`. It plans *1 to destroy*.
- **Step 4:** now remove `localhost` from a hand written inventory and rerun Ansible. Nothing gets cleaned up, and you have just seen the core difference yourself.

---

## 12. Key Takeaways

- Terraform provisions infrastructure through APIs; Ansible configures machines over SSH.
- Terraform keeps a state file, so deleting code destroys resources and plan reveals drift.
- Ansible keeps no state; its modules are idempotent, and deletes must be written as tasks.
- The clean hand off is tags plus the aws_ec2 dynamic inventory, never copied IPs.
- Give every resource one owner, and avoid long provisioner scripts in Terraform.
- Next up is **Providers**, which explains the plugins Terraform uses to talk to AWS, Azure, GCP and hundreds of other APIs.
