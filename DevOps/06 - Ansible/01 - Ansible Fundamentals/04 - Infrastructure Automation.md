# Infrastructure Automation

*Ansible › Ansible Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-infrastructure-automation

Esha was the only platform engineer at a logistics startup in Pune that tracked shipments for online sellers. Three weeks before the Diwali sale season, the sales team warned that traffic would be about four times normal. Esha needed six new web servers on AWS, and the only guide was a wiki page with 42 manual steps: launch the instance, pick the subnet, install nginx, copy the site config, tune timeouts, open the firewall, add it to the load balancer.

It took Esha two full days of clicking and typing. On the first evening of the sale, one server in six started timing out. Server web-5 had the default 60 second proxy timeout because step 31 was skipped at 11 PM. For 35 minutes about 17% of requests failed and close to 4,000 shipment updates were delayed. Nobody had done anything wrong on purpose. The process itself was the problem, and that is exactly what infrastructure automation fixes.

![Map of this topic. At the top is Infrastructure Automation. Below it, inside a dashed box, are six parts. First row: four layers, provision to orchestrate. Provisioning, Terraform makes servers. Configuring, Ansible playbooks. Second row: idempotency, safe to run again. One pipeline, the festive sale fix. And interview questions, what they ask.](../images/ansible-infrastructure-automation/1796031283938-570737474.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Infrastructure Automation Means

> 💡 **In one line**
> 
> Infrastructure automation means describing servers, networks, software and settings as code that a tool can apply again and again, so every environment is built the same way without a person repeating manual steps.

Before automation, servers were built from runbooks, memory and SSH sessions. Each server slowly became a little different, a problem people call **configuration drift**. With automation, the runbook becomes a file in Git. A tool reads the file and makes the real servers match it.

Infrastructure automation is a goal, not one tool. Real teams combine two or three tools, each strong at one layer. **Ansible**, the subject of this course, is strongest at configuring servers and deploying applications onto them. Knowing where it fits saves you from forcing it to do jobs other tools do better.

> If you have to do it twice, write it down. If you have to do it ten times, write it as code.

---

## 2. The Four Layers of Automation

Most automation work falls into four layers. Each layer hands its result to the next one.

![The layers of infrastructure automation from top to bottom. Code in Git, holding HCL, playbooks and pipeline files. Provision, where Terraform creates VMs and networks, highlighted in yellow. Configure, where Ansible installs packages and config, highlighted in yellow. Deploy, which ships the app version. Orchestrate, which handles order, health checks and rolling batches. At the bottom is the running service, with every server built the same way.](../images/ansible-infrastructure-automation/1796031284911-828957759.png)

*Each layer starts from what the previous layer produced.*

| Layer | What it does | Common tools | Example |
|---|---|---|---|
| Provisioning | Creates compute, network and storage | Terraform, OpenTofu, AWS CloudFormation, Pulumi | Six EC2 instances in ap-south-1 |
| Configuration | Sets up the operating system and packages | Ansible, Puppet, Chef, Salt | Install nginx, write its config, open port 80 |
| Deployment | Puts a specific app version on servers | Ansible, CI/CD pipelines, Argo CD for Kubernetes | Copy release 2.14.0 and restart the service |
| Orchestration | Coordinates order across many servers | Ansible rolling updates, Kubernetes | Update two servers at a time behind the load balancer |

Ansible can technically create cloud resources too, through collections like `amazon.aws`. Many small teams do that happily. Larger teams usually let Terraform own provisioning, because Terraform keeps a **state file** that tracks what exists and can plan deletions safely.

---

## 3. Provisioning Servers With Code

Here is how Esha now describes the six web servers in Terraform. This file replaces the first 12 steps of the old wiki page.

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

variable "ami_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

resource "aws_instance" "web" {
  count         = 6
  ami           = var.ami_id
  instance_type = "t3.medium"
  subnet_id     = var.subnet_id

  tags = {
    Name = "web-${count.index + 1}"
    Role = "web"
    Env  = "prod"
  }
}

output "web_private_ips" {
  value = aws_instance.web[*].private_ip
}
```

*`count = 6` creates six identical instances. The `Role` and `Env` tags matter later, because Ansible uses them to find these servers.*

- **required_providers:** pins the AWS provider to the 6.x series so a surprise major upgrade cannot change behaviour.
- **variable blocks:** keep the AMI and subnet out of the code, so the same file works for staging and production.
- **output:** prints the private IPs after apply, which is handy for a quick check.

```bash
terraform init
terraform plan -out=web.plan
terraform apply web.plan
```

*`plan` shows exactly what will change before anything happens. Applying a saved plan file guarantees you apply what you reviewed.*

The end of the apply output looks like this; your IPs will differ.

```plaintext
Apply complete! Resources: 6 added, 0 changed, 0 destroyed.

Outputs:

web_private_ips = [
  "10.0.1.11",
  "10.0.1.12",
  "10.0.1.13",
  "10.0.1.14",
  "10.0.1.15",
  "10.0.1.16",
]
```

---

## 4. Configuring Servers With Ansible

Terraform gives Esha six empty Ubuntu machines. Ansible now turns them into web servers. First it needs to know which hosts to talk to. Instead of typing IPs into a file, a **dynamic inventory** asks AWS for every running instance with the right tags.

```yaml
plugin: amazon.aws.aws_ec2
regions:
  - ap-south-1
filters:
  tag:Env: prod
  instance-state-name: running
keyed_groups:
  - key: tags.Role
    prefix: role
hostnames:
  - private-ip-address
```

*Save this as `aws_ec2.yml`. The file name must end in `aws_ec2.yml` or `aws_ec2.yaml` for the plugin to pick it up. `keyed_groups` turns the tag Role=web into a group called `role_web`.*

```bash
ansible-galaxy collection install amazon.aws
ansible-inventory -i aws_ec2.yml --graph
```

*The plugin needs the `boto3` and `botocore` Python libraries on the control node and normal AWS credentials.*

```plaintext
@all:
  |--@ungrouped:
  |--@aws_ec2:
  |  |--10.0.1.11
  |  |--10.0.1.12
  |  |--10.0.1.13
  |  |--10.0.1.14
  |  |--10.0.1.15
  |  |--10.0.1.16
  |--@role_web:
  |  |--10.0.1.11
  |  |--10.0.1.12
  |  |--10.0.1.13
  |  |--10.0.1.14
  |  |--10.0.1.15
  |  |--10.0.1.16
```

Next comes the playbook. Each task describes a *state*, not a command: nginx should be present, this file should have this content, the service should be running.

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

    - name: Deploy the shipments site config
      ansible.builtin.template:
        src: templates/shipments.conf.j2
        dest: /etc/nginx/sites-available/shipments.conf
        mode: "0644"
      notify: Reload nginx

    - name: Enable the site
      ansible.builtin.file:
        src: /etc/nginx/sites-available/shipments.conf
        dest: /etc/nginx/sites-enabled/shipments.conf
        state: link
      notify: Reload nginx

    - name: Make sure nginx is running and starts on boot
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

*`become: true` runs tasks with sudo. The template holds the timeout settings that were missed on web-5, so now every server gets them.*

- **hosts: role_web:** targets the group the dynamic inventory built from the tags.
- **template:** renders a Jinja2 file with variables, so one template serves staging and production.
- **notify and handlers:** reload nginx only when the config actually changed, and only once at the end of the play.

```bash
ansible-playbook -i aws_ec2.yml web.yml
```

The recap at the end of the first run looks like this.

```plaintext
PLAY RECAP *********************************************************************
10.0.1.11                  : ok=6    changed=4    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
10.0.1.12                  : ok=6    changed=4    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
10.0.1.13                  : ok=6    changed=4    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
10.0.1.14                  : ok=6    changed=4    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
10.0.1.15                  : ok=6    changed=4    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
10.0.1.16                  : ok=6    changed=4    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

Six tasks ran per host: fact gathering, the four tasks and the handler. Four of them changed something: the package install, the template, the link and the reload. The service task reported ok because Ubuntu starts nginx right after installing it.

---

## 5. Idempotency: Why Running It Twice Is Safe

Run the same playbook again without changing anything.

```plaintext
PLAY RECAP *********************************************************************
10.0.1.11                  : ok=5    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
10.0.1.12                  : ok=5    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

Now `changed=0`, and the handler did not run, so ok drops to 5. Each module checked the current state, found it already correct and did nothing. That property is called **idempotency**. It is the reason you can run a playbook every night, or after every merge, without fear.

> 💡 **Why this matters for drift**
> 
> A shell script that says `echo 'proxy_read_timeout 120s;' >> nginx.conf` adds the line again on every run. A playbook that says this file should look like this template keeps the server correct forever. If someone edits a server by hand, the next run shows changed=1 for that host, which is a free drift alarm.

You can also preview changes without applying them by adding `--check --diff`. Ansible reports what it *would* change and shows line by line differences for files.

---

## 6. Wiring It Together in a Pipeline

Two commands on a laptop are already far better than 42 manual steps. The final step is to run them from a pipeline, so the same thing happens on every merge and nobody depends on one person's laptop.

![Pipeline flow in two rows. First row: a git push with a change in the infra or ansible folder, then a CI runner inside the VPC, then terraform apply creating six EC2 instances, highlighted in yellow. Second row: the aws_ec2 inventory finds hosts by tag, then ansible-playbook installs nginx and the site config, highlighted in yellow, and the result is six servers ready, identical and tested.](../images/ansible-infrastructure-automation/1796031285800-989586798.png)

*Terraform hands over to Ansible through tags, not through hand copied IP lists.*

```yaml
name: provision-and-configure

on:
  push:
    branches: [main]
    paths: ["infra/**", "ansible/**"]

permissions:
  id-token: write
  contents: read

jobs:
  infra:
    runs-on: [self-hosted, linux]
    env:
      ANSIBLE_HOST_KEY_CHECKING: "False"
    steps:
      - uses: actions/checkout@v4

      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: ${{ secrets.AWS_DEPLOY_ROLE_ARN }}
          aws-region: ap-south-1

      - name: Provision servers
        working-directory: infra
        run: |
          terraform init -input=false
          terraform apply -auto-approve -input=false

      - name: Configure servers
        working-directory: ansible
        run: |
          ansible-galaxy collection install amazon.aws
          ansible-playbook -i aws_ec2.yml web.yml
```

*A GitHub Actions workflow on a self hosted runner inside the VPC, so it can reach private IPs over SSH. OIDC with `id-token: write` means no long lived AWS keys are stored in GitHub.*

> **Note**
> 
> Host key checking is turned off here because brand new instances have host keys nobody has seen yet. That is a common trade off inside a private network. In stricter setups, teams collect host keys at boot or use SSH certificates instead.

In real teams the apply step usually needs an approval for production, and the Terraform state lives in a remote backend such as an S3 bucket with locking. Those details come later in the course. The shape stays the same: Git is the single source of truth, and tools apply it.

---

## 7. Esha's Festive Sale, Replayed Properly

A year later the next sale arrives with an even bigger forecast. This time Esha needs ten servers, not six.

1. **Change one number:** `count = 6` becomes `count = 10` in a pull request.
2. **Review the plan:** a teammate checks that the plan says 4 to add, 0 to change, 0 to destroy.
3. **Merge:** the pipeline runs `terraform apply` and creates four instances in about 3 minutes.
4. **Configure:** the inventory finds all ten by tag, and the playbook changes only the four new ones.
5. **Verify:** the six old servers report `changed=0`, proving none of them had drifted.
6. **Join the load balancer:** a target group attachment in Terraform adds them, and health checks turn green.

Total time from pull request to serving traffic: 14 minutes. Every server has the 120 second timeout, because it lives in one template instead of in someone's memory. The sale passes with an error rate under 0.1%.

---

## 8. Common Myths

**✅ Pros**

- Reality: small teams gain the most, because one person cannot afford two days of manual setup.
- Reality: tools are combined; Terraform provisions and Ansible configures in most real stacks.
- Reality: code needs review and testing, but each fix lands on every server at once.
- Reality: you can start by automating one painful runbook and grow from there.

**❌ Cons**

- Myth: automation is only worth it for companies with hundreds of servers.
- Myth: you must pick one tool that does everything.
- Myth: automated infrastructure never breaks.
- Myth: you have to automate everything before you see any benefit.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Automating provisioning but configuring by hand | Servers still drift and step 31 still gets missed | Automate the configuration layer too |
| Using shell commands for everything | Scripts append duplicate lines and are not idempotent | Use modules like apt, template and service |
| Hardcoding IPs in the inventory | New servers are missed and dead ones cause failures | Use a dynamic inventory driven by tags |
| Running apply without reading the plan | A typo can destroy a production database | Review terraform plan in every pull request |
| Fixing a server by SSH and moving on | The next playbook run undoes the fix | Put the fix in the playbook and rerun |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to check whether you see the whole picture or only one tool.

| Question | What a strong answer includes |
|---|---|
| What is infrastructure automation? | Infrastructure described as code, applied by tools, repeatable, reviewed in Git |
| Provisioning vs configuration management? | Creating resources versus setting up what runs inside them, with tool examples |
| Why not use Ansible for everything? | It can provision, but Terraform state and plans handle lifecycle and deletion better |
| What is idempotency? | Running the same code again gives the same result and changes nothing if already correct |
| How does Ansible find new servers? | Dynamic inventory plugins such as amazon.aws.aws_ec2 grouping by tags |

#### A weak answer and a strong one

> Infrastructure automation is when we use tools like Ansible and Terraform to automate infrastructure.

> It means describing servers, networks and their configuration as code in Git and letting tools apply it. In my setup Terraform provisions EC2 instances with tags, and Ansible finds them through the aws_ec2 inventory plugin and configures nginx idempotently. A second run shows changed=0, which also tells me nobody edited a server by hand.

The strong answer separates the layers, names a real handover between tools and shows the candidate understands idempotency from actual output.

---

## 11. Try This Today

You can practise the configuration layer for free in about 30 minutes.

- **Get a target:** launch a free tier Ubuntu instance on AWS, or run `multipass launch --name web1` on your laptop.
- **Install Ansible:** on your machine run `pipx install --include-deps ansible`, then check `ansible --version`.
- **Write an inventory:** a file `hosts.ini` with one line holding the server IP and `ansible_user=ubuntu`.
- **Run the playbook:** use the playbook from section 4 with a tiny template, run it twice, and compare the changed counts.
- **Break it on purpose:** SSH in, edit the nginx config by hand, run the playbook again and watch it put things back.

---

## 12. Key Takeaways

- Infrastructure automation turns manual runbooks into code that tools apply the same way every time.
- The work splits into provisioning, configuration, deployment and orchestration, and teams pick a tool for each.
- Terraform usually creates resources; Ansible configures them and deploys apps onto them.
- Tags plus a dynamic inventory let Ansible find new servers without hand copied IP lists.
- Idempotent modules make reruns safe and turn every run into a drift check.
- Next up is **Agentless Architecture**, which explains how Ansible manages servers over plain SSH without installing anything permanent on them.
