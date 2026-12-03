# Configure EC2

*Ansible › Ansible with AWS (Concept)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-configure-ec2

Esha ran the platform team at a payroll software company in Chennai. About 1,400 businesses use the product, and on the last working day of each month their HR teams generate payslips for nearly 2 lakh employees between 9 AM and noon. To handle that, Terraform scaled the app tier from 4 to 12 EC2 instances at 8:30 AM, and a CI job ran the Ansible configuration playbook the moment Terraform finished.

One month it went badly. Of the 8 new servers, 5 came back `UNREACHABLE` because SSH was not up yet. Another 3 failed with `Could not get lock /var/lib/dpkg/lock-frontend`, because cloud-init was still running its own package update. The 4 old servers were fine, but even they wrote payslip timestamps in UTC, five and a half hours behind India. Esha spent 1 hour 50 minutes rerunning the playbook host by host while payslip jobs queued up. None of the playbook's tasks were wrong. The playbook simply treated a server that had existed for 40 seconds like one that had been running for a month.

![Map of this topic. At the top is a black header node, Configure EC2, pointing to a dashed box with six parts. Same Ansible, a few EC2 details. Launch to ready, what happens at boot. Reaching the host, with inventory, users and a bastion. Waiting properly, SSH then cloud-init. Metadata as facts, IMDSv2 and ec2_metadata_facts. And Esha's payroll Monday, 12 servers and 0 failures.](../images/ansible-configure-ec2/1796032594519-796257635.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Configuring EC2 Means

> 💡 **In one line**
> 
> Configuring EC2 with Ansible is ordinary configuration management over SSH, plus three EC2 specific habits: find hosts through the aws_ec2 inventory, wait until a fresh instance is truly ready, and read instance details from the metadata service.

An EC2 instance is a Linux server. Once you can SSH into it, every module you already know works: `apt`, `user`, `template`, `service`, roles, handlers. You do not need special modules to install nginx on EC2.

What is different is the edge of the server's life. It may be seconds old, it may sit in a private subnet you cannot reach directly, its login user depends on the AMI, and facts like its availability zone come from AWS rather than from the OS. This lesson is about those edges.

---

## 2. From Launch to Ready: What Happens at Boot

When EC2 reports an instance as `running`, the virtual machine has started. That does not mean it is ready for Ansible.

![Path from launch to ready, in two rows. First row: instance launched in pending state, then state running while the OS is still booting, then sshd answers, which wait_for_connection detects, highlighted in yellow. Second row: cloud-init done, shown by the boot-finished file, highlighted in yellow, then facts gathered with setup plus metadata, then the black final step, configured with packages, users and config.](../images/ansible-configure-ec2/1796032596127-777617593.png)

*Running is not ready. SSH comes first, cloud-init finishes later.*

- **pending to running:** AWS has placed the instance and started the VM. This usually takes under a minute.
- **sshd answers:** the OS has booted far enough to accept logins. Until then you get connection refused or timeouts.
- **cloud-init runs:** on Ubuntu and Amazon Linux it injects your SSH key, runs user data and may update packages. While it holds the package lock, your `apt` task fails.
- **boot-finished:** cloud-init writes `/var/lib/cloud/instance/boot-finished` when its final stage completes. That file is a simple, reliable signal.

Esha's 5 unreachable servers failed at the third step and the 3 lock errors failed at the fourth. Both are timing problems, not configuration problems.

---

## 3. Reaching the Instance

#### Find hosts with the aws_ec2 inventory

Instance IPs change every time a server is replaced, so a hand written hosts file is always out of date. The inventory plugin from the dynamic inventory topic asks AWS at the start of each run.

```yaml
plugin: amazon.aws.aws_ec2
regions:
  - ap-south-1
filters:
  instance-state-name: running
  tag:Env: prod
hostnames:
  - instance-id
keyed_groups:
  - key: tags.Role
    prefix: role
compose:
  ansible_host: private_ip_address
```

*aws_ec2.yml: running prod instances, named by instance ID, grouped by their Role tag, reached on their private IP.*

```bash
ansible-inventory -i aws_ec2.yml --graph
```

With credentials for the account, the output looks like this, trimmed to three hosts; your IDs will differ.

```plaintext
@all:
  |--@ungrouped:
  |--@aws_ec2:
  |  |--i-0b7e2c4f19a3d5e68
  |  |--i-05c9d1a7e3f48b260
  |  |--i-0d41f8a2c6b97e315
  |--@role_app:
  |  |--i-0b7e2c4f19a3d5e68
  |  |--i-05c9d1a7e3f48b260
  |--@role_bastion:
  |  |--i-0d41f8a2c6b97e315
```

#### Log in as the right user

Each AMI family creates a different default user, and that user receives the key pair you chose at launch.

| AMI family | Default SSH user | Package manager |
|---|---|---|
| Ubuntu | ubuntu | apt |
| Amazon Linux 2023 | ec2-user | dnf |
| Red Hat Enterprise Linux | ec2-user | dnf |
| Debian | admin | apt |
| SUSE Linux Enterprise Server | ec2-user | zypper |

#### Get through the bastion and accept new host keys

```yaml
ansible_user: ubuntu
ansible_ssh_common_args: >-
  -o StrictHostKeyChecking=accept-new
  -o ProxyJump=ubuntu@bastion.payroll.example.in
```

*group_vars/role_app.yml: user, first time host keys and a jump host for private subnets.*

- **StrictHostKeyChecking=accept-new:** accepts the key of a host you have never seen, but still refuses if a known host's key changes. That is safer than switching host key checking off completely.
- **ProxyJump:** routes SSH through the bastion, because app servers sit in private subnets with no public IP.
- **No SSH at all:** the `amazon.aws.aws_ssm` connection plugin runs tasks through AWS Systems Manager Session Manager instead. It needs the SSM agent, an instance role and an S3 bucket for file transfer, and it removes the need for open port 22.

---

## 4. Waiting Properly: SSH, Then cloud-init

Two built in modules fix both of Esha's timing failures. They go at the very top of the play, before any fact gathering.

- **wait_for_connection:** keeps trying to connect and run a tiny module until it works or `timeout` runs out. `delay: 10` gives the instance a head start before the first try.
- **wait_for with path:** waits until `boot-finished` exists, so cloud-init is no longer holding the package lock.
- **gather_facts: false, then setup:** automatic fact gathering would try to connect before the wait, so the play turns it off and runs `setup` after the host is ready.
- **lock_timeout on apt:** even after boot, the `apt-daily` timers can hold the lock briefly. `lock_timeout: 300` waits up to five minutes instead of failing at once.

> **Note**
> 
> If you want to watch cloud-init yourself, SSH in and run `cloud-init status --wait`. It blocks until cloud-init finishes and then prints `status: done`.

---

## 5. The Configuration Playbook

Here is the playbook Esha's CI job runs after every scale out. Apart from the wait steps and the metadata task, it would work on any Ubuntu server.

```yaml
---
- name: Configure new app servers
  hosts: role_app
  gather_facts: false
  become: true
  tasks:
    - name: Wait until SSH answers
      ansible.builtin.wait_for_connection:
        delay: 10
        timeout: 300

    - name: Wait until cloud-init has finished
      ansible.builtin.wait_for:
        path: /var/lib/cloud/instance/boot-finished
        timeout: 600

    - name: Gather facts now that the host is ready
      ansible.builtin.setup:

    - name: Read EC2 instance metadata
      amazon.aws.ec2_metadata_facts:

    - name: Set the hostname from the Name tag
      ansible.builtin.hostname:
        name: "{{ tags.Name }}-{{ instance_id[-6:] }}"

    - name: Use Indian Standard Time
      community.general.timezone:
        name: Asia/Kolkata

    - name: Install base packages
      ansible.builtin.apt:
        name:
          - openjdk-21-jre-headless
          - nginx
          - unzip
        state: present
        update_cache: true
        cache_valid_time: 3600
        lock_timeout: 300

    - name: Create the deploy user
      ansible.builtin.user:
        name: deploy
        shell: /bin/bash
        create_home: true

    - name: Create the config directory
      ansible.builtin.file:
        path: /etc/payroll
        state: directory
        mode: "0755"

    - name: Write the instance details file
      ansible.builtin.template:
        src: instance.env.j2
        dest: /etc/payroll/instance.env
        owner: root
        group: root
        mode: "0644"

    - name: Show where this server lives
      ansible.builtin.debug:
        msg: >-
          {{ ansible_ec2_instance_id }} is a {{ ansible_ec2_instance_type }}
          in {{ ansible_ec2_placement_availability_zone }}
```

*configure.yml: wait, gather facts, then normal configuration.*

The template it writes is three lines and uses the metadata facts:

```plaintext
INSTANCE_ID={{ ansible_ec2_instance_id }}
AVAILABILITY_ZONE={{ ansible_ec2_placement_availability_zone }}
INSTANCE_TYPE={{ ansible_ec2_instance_type }}
```

*templates/instance.env.j2*

- **hosts: role_app:** comes from `keyed_groups`, so any instance tagged `Role=app` is included automatically.
- **tags.Name and instance_id:** are host variables the aws_ec2 plugin sets for each instance. Adding the last six characters of the ID keeps 12 hostnames unique.
- **community.general.timezone:** sets `Asia/Kolkata`, which fixes the UTC timestamps on the payslips.

#### Running it

```bash
ansible-playbook -i aws_ec2.yml configure.yml --limit i-0b7e2c4f19a3d5e68
```

*Limit to one new instance while testing; CI runs it on the whole group.*

On a freshly launched Ubuntu 24.04 instance the output looks like this; IDs and zones will differ.

```plaintext
PLAY [Configure new app servers] **************************************************

TASK [Wait until SSH answers] *****************************************************
ok: [i-0b7e2c4f19a3d5e68]

TASK [Wait until cloud-init has finished] *****************************************
ok: [i-0b7e2c4f19a3d5e68]

TASK [Gather facts now that the host is ready] ************************************
ok: [i-0b7e2c4f19a3d5e68]

TASK [Read EC2 instance metadata] *************************************************
ok: [i-0b7e2c4f19a3d5e68]

TASK [Set the hostname from the Name tag] *****************************************
changed: [i-0b7e2c4f19a3d5e68]

TASK [Use Indian Standard Time] ***************************************************
changed: [i-0b7e2c4f19a3d5e68]

TASK [Install base packages] ******************************************************
changed: [i-0b7e2c4f19a3d5e68]

TASK [Create the deploy user] *****************************************************
changed: [i-0b7e2c4f19a3d5e68]

TASK [Create the config directory] ************************************************
changed: [i-0b7e2c4f19a3d5e68]

TASK [Write the instance details file] ********************************************
changed: [i-0b7e2c4f19a3d5e68]

TASK [Show where this server lives] ***********************************************
ok: [i-0b7e2c4f19a3d5e68] => {
    "msg": "i-0b7e2c4f19a3d5e68 is a t3.large in ap-south-1b"
}

PLAY RECAP ************************************************************************
i-0b7e2c4f19a3d5e68        : ok=11   changed=6    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

The first four tasks report `ok` because waiting and reading facts change nothing. A second run reports `changed=0`, which is how you know the playbook is idempotent.

---

## 6. Instance Metadata as Facts

Some facts only AWS knows: the instance ID, the instance type, the availability zone, the IAM role. Every instance can read them from the **Instance Metadata Service** at `169.254.169.254`. With IMDSv2, which new AMIs such as Amazon Linux 2023 require by default, a client must first get a session token.

![How ec2_metadata_facts reads metadata with IMDSv2, in two rows. First row: ec2_metadata_facts runs on the instance, then it sends PUT /latest/api/token to get a session token, highlighted in yellow. Second row: it sends GET /latest/meta-data with the token in the header, highlighted in yellow, then the black final step, ansible_ec2 facts with the ID, type and zone.](../images/ansible-configure-ec2/1796032598432-168989438.png)

*The module handles the token for you and turns the answers into ansible_ec2_* facts.*

You can see exactly what the module does by asking the service yourself from the instance:

```bash
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 300")
curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/placement/availability-zone
```

*Get a token valid for 300 seconds, then use it to read the availability zone.*

```plaintext
ap-south-1b
```

Esha's app now reads `AVAILABILITY_ZONE` from `/etc/payroll/instance.env` and adds it to every log line, so a zone level AWS problem shows up clearly in the dashboards.

---

## 7. Esha's Payroll Monday, Replayed Properly

The next month end, the same scale out ran with the fixed playbook:

1. **8:30 AM:** Terraform raises the app tier from 4 to 12 instances, all tagged `Env=prod` and `Role=app`.
2. **CI starts Ansible:** the aws_ec2 inventory finds all 12 instances, including the 8 that are seconds old.
3. **Waiting:** `wait_for_connection` holds each new host until SSH answers, then `wait_for` holds until cloud-init writes boot-finished.
4. **Configuring:** packages, the deploy user, IST timezone and the instance details file are applied. The 4 old servers report `changed=0`.
5. **8:37 AM:** the recap shows 12 hosts, `failed=0` and `unreachable=0`. The load balancer marks the new servers healthy.

> 💡 **The real lesson**
> 
> The fix was not a new tool. It was respecting that a server has a life cycle. Before you configure anything on EC2, ask two questions: can I reach it yet, and has its own boot process finished? Answer both in code, and the rest is the Ansible you already know.

---

## 8. Common Myths

**✅ Pros**

- Reality: EC2 instances are configured with the same modules, roles and handlers as any Linux server.
- Reality: running only means the VM started; SSH and cloud-init finish later.
- Reality: accept-new trusts first time keys and still catches a changed key.
- Reality: the aws_ssm connection plugin can configure instances with no open SSH port.

**❌ Cons**

- Myth: EC2 needs special Ansible modules for every configuration task.
- Myth: once EC2 says running, the playbook can start immediately.
- Myth: host key checking must be switched off completely for cloud servers.
- Myth: Ansible always needs port 22 open to configure an instance.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Gathering facts before the host is up | The play fails as UNREACHABLE on new servers | gather_facts: false, wait_for_connection, then setup |
| Starting apt while cloud-init runs | Could not get lock /var/lib/dpkg/lock-frontend | Wait for boot-finished and set lock_timeout |
| Using ec2-user on an Ubuntu AMI | Permission denied (publickey) | Match ansible_user to the AMI family |
| Hard coding IPs in a hosts file | New servers are missed, old IPs fail | Use the aws_ec2 inventory with tag groups |
| Turning host key checking off everywhere | A swapped or spoofed host goes unnoticed | Use StrictHostKeyChecking=accept-new |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you configure a freshly launched EC2 instance? | Dynamic inventory, wait_for_connection, wait for cloud-init, then normal roles |
| Why does apt fail with a lock error on new servers? | cloud-init or apt-daily holds the dpkg lock; wait for boot-finished and use lock_timeout |
| How do you reach instances in private subnets? | ProxyJump through a bastion, or the aws_ssm connection plugin with no port 22 |
| What is IMDSv2? | Token based metadata access: PUT for a token, then GET with the token header |
| How do you get the instance's zone inside a playbook? | amazon.aws.ec2_metadata_facts gives ansible_ec2_placement_availability_zone |

#### A weak answer and a strong one

> After the instance launches I just run my playbook against its IP. If it fails I run it again.

> I target instances through the aws_ec2 inventory grouped by tags. The play starts with gather_facts off, waits with wait_for_connection, then waits for cloud-init's boot-finished file, because otherwise apt hits the dpkg lock. Then it runs setup and our normal roles. For private subnets we use ProxyJump through a bastion. That took our month end scale out from almost two hours of reruns to seven minutes with zero failures.

The strong answer names each failure mode, the exact fix and a measurable result.

---

## 11. Try This Today

About 40 minutes on the AWS free tier or free plan credits. Terminate the instance when you finish.

- **Launch:** one `t3.micro` Ubuntu 24.04 instance with tags `Env=lab` and `Role=app`, using the provisioning playbook from the previous topic or the console.
- **Inventory:** write `aws_ec2.yml` with `keyed_groups` on `tags.Role` and run `ansible-inventory -i aws_ec2.yml --graph`.
- **See the failure:** terminate and relaunch, then immediately run a play that installs nginx with fact gathering on. Note the error you get.
- **Fix it:** add `wait_for_connection`, the boot-finished wait and `ec2_metadata_facts`, rerun, and print `ansible_ec2_placement_availability_zone`. Run once more and confirm `changed=0`.

---

## 12. Key Takeaways

- Configuring EC2 is normal Ansible over SSH; only reaching, waiting and metadata are EC2 specific.
- Running is not ready: wait for SSH with wait_for_connection, then for cloud-init's boot-finished file.
- Use the aws_ec2 inventory with tag based groups and the correct default user for the AMI.
- ec2_metadata_facts reads instance ID, type and zone through IMDSv2 for use in templates.
- accept-new and ProxyJump keep SSH safe and working for private, short lived servers.
- Next up is **Deploy Applications**, which ships real releases to these configured instances one batch at a time behind a load balancer.
