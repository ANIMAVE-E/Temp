# Provision EC2 (Concept)

*Ansible › Ansible with AWS (Concept)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-provision-ec2-concept

Yuvan was the only DevOps engineer at a logistics startup in Pune that builds route planning software for truck fleets. Every two weeks, before a release, the QA team needed four fresh test servers that looked exactly like production. Yuvan clicked through the AWS console each time: pick the AMI, pick the subnet, attach the security group, type the tags, repeat four times. It took about 45 minutes, and on a bad day it took longer because one server landed in the wrong subnet and could not reach the test database.

The real damage came quietly. After one sprint, two of the test servers were never terminated because everyone assumed someone else had done it. They were m5.large instances, and they ran for 19 days before the finance team asked why the AWS bill had jumped by close to ₹8,000. The team already used Ansible to configure servers, so Yuvan asked a simple question: could the same tool create the servers too, and remove them when the sprint ended?

![Map of this topic. At the top is a black header node, Provision EC2 (Concept), pointing to a dashed box with six parts. What it means, ec2_instance from localhost. exact_count, a number Ansible keeps true. Ansible or Terraform, an honest comparison. Tearing it down, terminate by tag. A full playbook, with key, group, AMI and instances. And Yuvan's QA sprint, 4 servers and no leftovers.](../images/ansible-provision-ec2-concept/1796032345514-264996672.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Provisioning EC2 With Ansible Means

> 💡 **In one line**
> 
> Provisioning EC2 with Ansible means running modules from the amazon.aws collection on your control node, which call the EC2 API to create, count, stop or terminate instances so that what exists in AWS matches what the playbook describes.

Everything you have done in Ansible so far connected to servers over SSH. Provisioning is different, because the server does not exist yet. There is nothing to SSH into. So the play runs against `localhost` with `connection: local`, and the modules talk to AWS over HTTPS using the Python SDK, **boto3**.

The main module is `amazon.aws.ec2_instance`. Around it you usually use `ec2_key` for key pairs, `ec2_security_group` for firewall rules and `ec2_ami_info` to look up an image. Once the instances are up, the configuration topics in this module take over, using the same playbooks you would run against any Linux server.

---

## 2. Where It Fits Next to Terraform

You met this comparison in the fundamentals module. Now that you are about to provision for real, it is worth being precise, because the honest answer decides which tool you reach for.

| Question | Ansible with amazon.aws | Terraform |
|---|---|---|
| How does it know what exists? | Asks AWS on every run, using filters and tags | Keeps a state file mapping resources to IDs |
| Removing something you deleted from code | Nothing happens unless you write a task with state: terminated | terraform plan shows it will be destroyed |
| Preview before change | --check mode, supported by most AWS modules | terraform plan, a core part of the workflow |
| Best fit | Short lived test servers, small setups, one tool for create and configure | Long lived VPCs, databases, whole environments |
| After the server exists | Same playbook carries on to configure it | Usually hands over to Ansible or user data |

Yuvan's case is a good fit for Ansible: a handful of identical servers that live for two weeks and then disappear. The VPC, subnets and the QA database were already managed by Terraform, and they stayed that way. Ansible only owns the short lived instances.

---

## 3. What You Need Before the First Run

Three things must be in place on the control node: the collection, the AWS SDK for Python, and credentials.

```bash
ansible-galaxy collection install amazon.aws
python3 -m pip install boto3 botocore
aws sts get-caller-identity
```

*Install the collection and the SDK, then confirm which AWS identity your credentials resolve to.*

On a control node running as an EC2 instance with an IAM role attached, the last command prints something like this; your account and role names will differ.

```plaintext
{
    "UserId": "AROAEXAMPLEID12345:i-0c51b2e8f7a9d3e41",
    "Account": "123456789012",
    "Arn": "arn:aws:sts::123456789012:assumed-role/ansible-control/i-0c51b2e8f7a9d3e41"
}
```

- **Collection:** `amazon.aws` holds the EC2, VPC, S3 and IAM modules. It is maintained by Red Hat and the community and released often, so pin a version in `requirements.yml` for team projects.
- **boto3 and botocore:** the modules import these at run time. A missing SDK gives an error saying the module requires boto3 and botocore, even when the collection is installed.
- **Credentials:** boto3 looks in the usual places: environment variables, `AWS_PROFILE` and `~/.aws`, then an IAM role on the instance. Prefer the role or short lived SSO credentials. Never paste access keys into a playbook.
- **Region:** pass `region` on each task or set `AWS_REGION`. Mumbai is `ap-south-1`.

---

## 4. How the ec2_instance Module Works

The module does not remember anything between runs. Each time it asks AWS what already exists, compares that with what you asked for, and acts on the difference.

![How ec2_instance works, in two rows. First row: the playbook runs with hosts localhost, then the ec2_instance module uses boto3 and your role, then it calls DescribeInstances with your filters, highlighted in yellow. Second row: it compares what it found with exact_count, highlighted in yellow, then calls RunInstances or TerminateInstances, then the black final step waits and returns instance IDs, IPs and state.](../images/ansible-provision-ec2-concept/1796032346213-74381223.png)

*No state file. Every run starts by asking AWS what matches your filters.*

The key word is **matches**. If you do not pass `filters`, the module builds its own from the `Name` tag, the AMI ID, the subnet and the instance state. That default is convenient but has a trap you will see in section 6. Writing your own filters on tags you control makes matching predictable.

The `state` parameter decides the end result: `present` makes sure the instances exist, `running` also waits until they are running, `stopped` stops them, and `terminated` or `absent` removes them.

---

## 5. A Complete Provisioning Playbook

This is the playbook Yuvan wrote, called `qa-up.yml`. It creates the key pair and security group if needed, finds the newest Ubuntu 24.04 image, and makes sure exactly four QA servers are running.

```yaml
---
- name: Provision QA servers on EC2
  hosts: localhost
  connection: local
  gather_facts: false
  vars:
    aws_region: ap-south-1
    qa_count: 4
    vpc_id: vpc-0a1b2c3d4e5f60718
    subnet_id: subnet-0f1e2d3c4b5a69788
    office_cidr: 203.0.113.0/24
  tasks:
    - name: Upload the team SSH public key
      amazon.aws.ec2_key:
        name: qa-team
        key_material: "{{ lookup('ansible.builtin.file', '~/.ssh/qa-team.pub') }}"
        region: "{{ aws_region }}"

    - name: Create the QA security group
      amazon.aws.ec2_security_group:
        name: qa-web
        description: QA web servers
        vpc_id: "{{ vpc_id }}"
        region: "{{ aws_region }}"
        rules:
          - proto: tcp
            ports: [22]
            cidr_ip: "{{ office_cidr }}"
            rule_desc: SSH from the office
          - proto: tcp
            ports: [80, 443]
            cidr_ip: 0.0.0.0/0
            rule_desc: Web traffic
      register: qa_sg

    - name: Find the latest Ubuntu 24.04 AMI
      amazon.aws.ec2_ami_info:
        owners: ["099720109477"]
        region: "{{ aws_region }}"
        filters:
          name: "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
          state: available
      register: ubuntu_amis

    - name: Ensure exactly four QA instances are running
      amazon.aws.ec2_instance:
        name: qa-web
        region: "{{ aws_region }}"
        image_id: "{{ (ubuntu_amis.images | sort(attribute='creation_date') | last).image_id }}"
        instance_type: t3.medium
        key_name: qa-team
        vpc_subnet_id: "{{ subnet_id }}"
        security_groups: ["{{ qa_sg.group_id }}"]
        exact_count: "{{ qa_count }}"
        filters:
          "tag:Env": qa
          "tag:Role": web
          instance-state-name: [pending, running]
        tags:
          Env: qa
          Role: web
          Owner: yuvan
        volumes:
          - device_name: /dev/sda1
            ebs:
              volume_size: 20
              volume_type: gp3
              delete_on_termination: true
        metadata_options:
          http_tokens: required
        state: running
        wait: true
      register: qa

    - name: Add the instances to the in memory inventory
      ansible.builtin.add_host:
        name: "{{ item.private_ip_address }}"
        groups: qa_web
        ansible_user: ubuntu
      loop: "{{ qa.instances }}"
      loop_control:
        label: "{{ item.instance_id }}"
```

*qa-up.yml: four tasks talk to AWS, the last one adds the new servers to this run's inventory.*

- **hosts: localhost and connection: local:** the API calls run on the control node, not on a remote host. `gather_facts: false` skips facts nobody needs here.
- **ec2_key:** uploads the team public key once. On later runs it reports ok because the key already exists.
- **ec2_security_group:** allows SSH only from the office range and web ports from anywhere. Rules are purged and rewritten to match, so manual console edits get reverted.
- **ec2_ami_info:** `099720109477` is Canonical's owner ID. Sorting by `creation_date` and taking the last one gives the newest image.
- **exact_count and filters:** keep exactly four running instances that carry `Env=qa` and `Role=web`.
- **metadata_options:** `http_tokens: required` enforces IMDSv2 on the instance metadata service, which security reviews now expect.
- **add_host:** puts each new private IP into a group called `qa_web`, so a later play in the same file can configure them.

#### Running it

```bash
ansible-playbook qa-up.yml
```

On the first run against an empty account the output looks like this; instance IDs will differ.

```plaintext
PLAY [Provision QA servers on EC2] ***********************************************

TASK [Upload the team SSH public key] *********************************************
changed: [localhost]

TASK [Create the QA security group] ***********************************************
changed: [localhost]

TASK [Find the latest Ubuntu 24.04 AMI] *******************************************
ok: [localhost]

TASK [Ensure exactly four QA instances are running] *******************************
changed: [localhost]

TASK [Add the instances to the in memory inventory] *******************************
changed: [localhost] => (item=i-0a3f9c27e51d84b06)
changed: [localhost] => (item=i-07d2b81e4c9a63f15)
changed: [localhost] => (item=i-0e64a1c9b38f27d50)
changed: [localhost] => (item=i-019bc5e7d2a48f36c)

PLAY RECAP ************************************************************************
localhost                  : ok=5    changed=4    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

Run it again straight away and the EC2 tasks report `ok`. The recap shows `changed=1`, and that one change is `add_host`, which always adds hosts to the fresh in memory inventory of the new run. Nothing in AWS changed.

---

## 6. exact_count: The Number Ansible Keeps True

`count` means launch this many every time you run. `exact_count` means make sure this many exist. For anything you run more than once, you almost always want `exact_count`.

![Decision made by exact_count. A black node, run starts with exact_count 4, leads to a yellow node that counts instances matching tag Env equals qa and tag Role equals web. From there three outcomes: found 2, launch 2 more. Found 4, ok and nothing changes. Found 6, terminate the 2 oldest.](../images/ansible-provision-ec2-concept/1796032346869-525373320.png)

*Fewer launches the gap, equal does nothing, more terminates the oldest by launch time.*

Here is the trap mentioned earlier. With default matching, the AMI ID is part of the filter. Canonical publishes new Ubuntu images regularly, so two weeks later the lookup returns a new AMI ID, no existing instance matches it, and Ansible happily launches four more servers. Your bill doubles and nothing failed. Explicit tag filters fix this, because the tags do not change when the image does.

> 💡 **Tags are your state file**
> 
> Terraform remembers what it created in a state file. Ansible has no such file, so your tags do that job. Pick a small, fixed set like Env, Role and Owner, apply them on every instance, and filter on exactly those. If the tags are sloppy, idempotency is sloppy.

---

## 7. Yuvan's Sprint, Replayed Properly

Removing servers is just another state. Yuvan's second playbook, `qa-down.yml`, terminates everything carrying the QA tags.

```yaml
---
- name: Remove QA servers
  hosts: localhost
  connection: local
  gather_facts: false
  tasks:
    - name: Terminate every QA web instance
      amazon.aws.ec2_instance:
        region: ap-south-1
        state: terminated
        filters:
          "tag:Env": qa
          "tag:Role": web
          instance-state-name: [pending, running, stopping, stopped]
```

*qa-down.yml: the same tags that created the servers are used to find and remove them.*

```bash
ansible-playbook qa-down.yml --check
ansible-playbook qa-down.yml
```

*Run with --check first to see what would be terminated, then for real.*

```plaintext
TASK [Terminate every QA web instance] ********************************************
changed: [localhost]

PLAY RECAP ************************************************************************
localhost                  : ok=1    changed=1    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

The new sprint routine looks like this:

1. **Sprint starts:** the QA lead triggers a CI job that runs `ansible-playbook qa-up.yml`. Four servers are up in about 3 minutes.
2. **Same pipeline configures them:** a second play targets the `qa_web` group and installs the app, which is the next topic.
3. **Mid sprint:** someone needs a fifth server, so `-e qa_count=5` launches exactly one more.
4. **Sprint ends:** the CI job runs `qa-down.yml`, and a scheduled run every Friday night catches anything missed.
5. **Audit:** Cost Explorer filtered on the `Env` tag shows QA spend per sprint once the tag is activated as a cost allocation tag.

The 45 minutes of clicking became about 6 minutes of mostly waiting, and the forgotten servers stopped happening because removal is a scheduled job, not a memory test.

---

## 8. Common Myths

**✅ Pros**

- Reality: Ansible can create, count, stop and terminate EC2 instances with supported modules.
- Reality: ec2_instance is idempotent when you give it stable filters and exact_count.
- Reality: plenty of teams use both, Terraform for the base network and Ansible for short lived servers.
- Reality: Ansible never cleans up on its own; you write the terminate step, just like the create step.

**❌ Cons**

- Myth: Ansible can only configure servers that already exist.
- Myth: running the provisioning playbook twice always creates duplicate servers.
- Myth: you must pick either Ansible or Terraform for the whole company.
- Myth: deleting a task from the playbook removes the instances it created.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using count instead of exact_count | Every run launches another batch of servers | Use exact_count with tag filters |
| Relying on default matching with a dynamic AMI lookup | A new AMI release creates a fresh set of duplicates | Pass explicit filters on your own tags |
| Access keys inside vars files | Keys leak through Git and stay valid for months | Use an IAM role, SSO or AWS_PROFILE |
| Running the play against the new hosts directly | SSH fails because the hosts do not exist yet | Provision on localhost, then target the new group |
| No terminate playbook | Forgotten instances keep billing for weeks | Write the down playbook on day one and schedule it |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Can Ansible provision EC2? | Yes, amazon.aws.ec2_instance on localhost through boto3, plus key, security group and AMI modules |
| How is it idempotent without a state file? | It queries AWS each run and matches on filters, so stable tags matter |
| count vs exact_count? | count launches more each run; exact_count converges to a number and can terminate extras |
| When would you choose Terraform instead? | Long lived, interlinked infrastructure that needs plan, state and dependency tracking |
| How do credentials reach the module? | boto3 chain: environment, profile, then IAM role; never keys in playbooks |

#### A weak answer and a strong one

> Yes, Ansible has an EC2 module, so you can create servers with it. It is easier than Terraform.

> Yes. The play runs on localhost and amazon.aws.ec2_instance calls the EC2 API through boto3. There is no state file, so I use exact_count with filters on fixed tags like Env and Role, otherwise a new AMI can create duplicates. I use it for short lived QA servers with a matching terminate playbook on a schedule, and keep VPCs and databases in Terraform.

The strong answer explains how it works, names the idempotency risk and draws a clear line between the two tools from real use.

---

## 11. Try This Today

This takes about 30 minutes and stays within the AWS free tier or free plan credits if you terminate the instance at the end.

- **Set up:** on a Linux machine or WSL, install `ansible-core`, run `ansible-galaxy collection install amazon.aws` and `pip install boto3 botocore`, then confirm credentials with `aws sts get-caller-identity`.
- **Provision:** adapt `qa-up.yml` to launch one `t3.micro` in your default VPC with `exact_count: 1` and tags `Env=lab`, `Role=web`.
- **Prove idempotency:** run it twice and confirm the second run shows ok on the instance task. Then change `exact_count` to 2 and watch one more appear.
- **Clean up:** write a down playbook with `state: terminated` and the same filters, run it with `--check`, then for real, and confirm in the console that nothing is left running.

---

## 12. Key Takeaways

- Provisioning plays run on localhost and call the EC2 API through amazon.aws modules and boto3.
- There is no state file, so stable tags and explicit filters are what make runs repeatable.
- exact_count converges to a number: it launches the gap or terminates the oldest extras.
- Write the terminate playbook alongside the create playbook, and schedule it.
- Use Ansible for short lived, simple fleets and Terraform for long lived infrastructure.
- Next up is **Configure EC2**, which takes these fresh instances and turns them into ready servers, handling SSH users, boot timing and instance metadata along the way.
