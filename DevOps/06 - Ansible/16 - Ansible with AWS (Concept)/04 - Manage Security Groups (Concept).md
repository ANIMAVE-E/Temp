# Manage Security Groups (Concept)

*Ansible › Ansible with AWS (Concept)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-manage-security-groups-concept

Samar ran infrastructure for a logistics startup in Hyderabad that plans delivery routes for about 1,800 trucks a day. Over four years the AWS account in the Mumbai region had collected 46 security groups across three VPCs. Every one of them had been made by hand in the console, usually during a rush, and many had names like `launch-wizard-3` that told nobody anything.

Then a private bank wanted to use the routing platform and sent its security team for a review. The report came back in a week. Port 22 was open to `0.0.0.0/0` on 9 groups. The production Postgres port was open to a single home IP address that belonged to a contractor who had left 14 months earlier. Samar spent two full days fixing it all in the console. Two weeks later, during an incident at 1 AM, a teammate opened SSH to the world "for five minutes" and forgot. The second review flagged it again, with the partnership deadline 10 days away.

Samar realised the problem was not carelessness. The problem was that firewall rules lived only in a web console, with no review, no history and no way to notice drift. This lesson follows how Samar moved those rules into Ansible.

![Map of this topic. At the top is Manage Security Groups. Below it are six parts: security groups 101, stateful and allow only. The reconcile loop, with check, diff and purge. The amazon.aws module, ec2_security_group. Samar's audit, with 9 groups that had open SSH. A three tier playbook covering the load balancer, app and database. And interview questions, what they really ask.](../images/ansible-manage-security-groups-concept/1796032882245-89068781.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Managing Security Groups Means

> 💡 **In one line**
> 
> Managing security groups with Ansible means describing each AWS security group and its inbound and outbound rules in a playbook, so the `amazon.aws.ec2_security_group` module can make AWS match that description on every run, and every change goes through Git and review instead of console clicks.

A **security group** is a virtual firewall that AWS attaches to the network interface of an EC2 instance, a load balancer, an RDS database and many other resources. It decides which traffic may come in and which may go out. Ansible does not replace the security group. It becomes the single place where you say what each group should allow.

This is a concept topic. You will see the real module and a real playbook, but the bigger lesson is the habit: firewall rules are code, they get reviewed like code, and any change made outside that code is drift that the next run will correct.

---

## 2. Security Groups in Five Facts

Before automating something, be clear about how it behaves. These five facts explain most security group surprises.

- **Allow only:** a security group has no deny rules. Anything you do not allow is blocked. To block one IP inside an allowed range you need a network ACL, which works at the subnet level.
- **Stateful:** if a request is allowed in, the reply is allowed out automatically, whatever the outbound rules say. Network ACLs are stateless and need rules in both directions.
- **Default rules:** a new group allows no inbound traffic and allows all outbound traffic.
- **Sources can be groups:** a rule can allow traffic from another security group instead of an IP range. Any instance in that source group is allowed, even when its IP changes.
- **Changes apply at once:** editing a rule affects running instances within seconds. No restart is needed, which is great for fixes and dangerous for mistakes.

The fourth fact is the one that makes a clean design possible. In Samar's new layout, the load balancer group is open to the internet, the app group accepts traffic only from the load balancer group, and the database group accepts traffic only from the app group.

![Traffic path through three security groups from top to bottom. Users on the internet, any IP address, reach dispatch-alb-sg, which allows ports 80 and 443 from 0.0.0.0/0. The office VPN, 10.20.0.0/16, and the load balancer both reach dispatch-app-sg, highlighted in yellow, which allows port 8080 only from dispatch-alb-sg plus SSH from the VPN. At the bottom, dispatch-db-sg allows port 5432 only from dispatch-app-sg.](../images/ansible-manage-security-groups-concept/1796032883116-84357884.png)

*Each tier trusts only the group in front of it, not a list of IP addresses.*

---

## 3. The Module and What It Needs

Security groups are managed by two modules in the `amazon.aws` collection: `ec2_security_group` creates, updates and deletes groups, and `ec2_security_group_info` reads them. Both talk to the AWS API through the boto3 library, so they run on the control node, usually against `localhost`, not on your servers.

```bash
ansible-galaxy collection install amazon.aws
python3 -m pip install boto3 botocore
export AWS_PROFILE=infra-admin
aws sts get-caller-identity
```

*Install the collection and its Python libraries, then confirm which AWS identity the modules will use. Credentials come from a profile or an instance role, never from the playbook.*

| Option | What it does | Worth knowing |
|---|---|---|
| name | Name of the group, and how the module finds it | Changing it creates a new group; the old one stays |
| description | Required when creating a group | AWS cannot change it later, so pick it carefully |
| vpc_id | VPC the group belongs to | Group names are unique per VPC, not per account |
| rules | Inbound rules: proto, ports, and a source | Source is cidr_ip, cidr_ipv6, group_id, group_name or ip_prefix |
| rules_egress | Outbound rules | Leave it out to keep the default allow all outbound rule |
| purge_rules | Remove inbound rules not listed in rules | Defaults to true |
| tags | Tags on the group | Tag managed_by: ansible so people know not to click |
| state | present or absent | absent deletes the group, which fails while it is still in use |

---

## 4. A Three Tier Playbook

Here is the playbook Samar wrote for the dispatch app. It runs on the control node and builds the three groups from the diagram above.

```yaml
- name: Manage security groups for the dispatch app
  hosts: localhost
  connection: local
  gather_facts: false
  vars:
    vpc_id: vpc-0a1b2c3d4e5f67890
    office_vpn_cidr: 10.20.0.0/16
    common_tags:
      app: dispatch
      env: production
      managed_by: ansible
  module_defaults:
    group/aws:
      region: ap-south-1
  tasks:
    - name: Load balancer group
      amazon.aws.ec2_security_group:
        name: dispatch-alb-sg
        description: Public web traffic for the dispatch load balancer
        vpc_id: "{{ vpc_id }}"
        rules:
          - proto: tcp
            ports: [80, 443]
            cidr_ip: 0.0.0.0/0
            rule_desc: Public HTTP and HTTPS
        tags: "{{ common_tags }}"
      register: alb_sg

    - name: App server group
      amazon.aws.ec2_security_group:
        name: dispatch-app-sg
        description: Dispatch app servers behind the load balancer
        vpc_id: "{{ vpc_id }}"
        rules:
          - proto: tcp
            ports: [8080]
            group_id: "{{ alb_sg.group_id }}"
            rule_desc: App port from the load balancer only
          - proto: tcp
            ports: [22]
            cidr_ip: "{{ office_vpn_cidr }}"
            rule_desc: SSH from the office VPN
        tags: "{{ common_tags }}"
      register: app_sg

    - name: Database group
      amazon.aws.ec2_security_group:
        name: dispatch-db-sg
        description: Postgres for the dispatch app
        vpc_id: "{{ vpc_id }}"
        rules:
          - proto: tcp
            ports: [5432]
            group_id: "{{ app_sg.group_id }}"
            rule_desc: Postgres from app servers only
        tags: "{{ common_tags }}"
```

*`module_defaults` sets the region once for every AWS module. `register` saves each result so the next group can reference the previous one by `group_id`.*

A few details matter here. The `ports` list can hold single ports or ranges such as `"8000-8100"`. Each rule gets a `rule_desc`, which shows up in the console and answers the question "why is this open?" a year later. The app and database rules use `group_id` instead of a subnet CIDR, so auto scaled instances with new IPs work without any rule change.

The playbook passes `ansible-playbook --syntax-check` and `ansible-lint` cleanly. Commit it next to the rest of your infrastructure code.

---

## 5. How a Run Reconciles Rules

Every run of the module follows the same loop. It reads the group from AWS, compares it with your task, adds what is missing and, when `purge_rules` is true, removes what you did not declare.

![The reconcile loop in two rows. First row: the task declares rules, the desired state. Ansible reads the current group with DescribeSecurityGroups. It compares desired against actual, highlighted in yellow. Second row: it authorizes missing rules that are not in AWS, revokes extra rules only when purge_rules is true, and reports ok or changed.](../images/ansible-manage-security-groups-concept/1796032883809-25568964.png)

*Ansible never asks what changed since last time. It compares the whole group with your task on every run.*

Always preview first. Check mode asks AWS what is there and reports what would change without changing anything.

```bash
ansible-playbook security_groups.yml --check --diff
```

On a control node pointed at Samar's account the output looked like this, the morning after the 1 AM incident. Your task names and counts will differ.

```plaintext
PLAY [Manage security groups for the dispatch app] *****************************

TASK [Load balancer group] *****************************************************
ok: [localhost]

TASK [App server group] ********************************************************
changed: [localhost]

TASK [Database group] **********************************************************
ok: [localhost]

PLAY RECAP *********************************************************************
localhost                  : ok=3    changed=1    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

`changed` on the app group, during a dry run, means AWS no longer matches the code. With `--diff`, Ansible also prints the rule lists before and after, which showed the extra SSH rule from `0.0.0.0/0`. Running without `--check` removes it, and a second run reports `ok` for all three tasks.

> **Note**
> 
> `purge_rules: true` is what makes drift correction work, and it is also the most common surprise. If another tool or another playbook adds rules to the same group, each run will remove them. One group should have exactly one owner.

---

## 6. Auditing Groups You Did Not Write

Before Samar could put 46 groups into code, Samar needed a list of the risky ones. The info module reads groups using the same filters as the EC2 API.

```yaml
- name: Audit security groups for open SSH
  hosts: localhost
  connection: local
  gather_facts: false
  tasks:
    - name: Find groups that mention port 22 and 0.0.0.0/0
      amazon.aws.ec2_security_group_info:
        region: ap-south-1
        filters:
          ip-permission.from-port: "22"
          ip-permission.cidr: 0.0.0.0/0
      register: open_ssh

    - name: List them for review
      ansible.builtin.debug:
        msg: "{{ open_ssh.security_groups | map(attribute='group_name') | list }}"
```

*The two filters narrow the list to groups that mention port 22 and 0.0.0.0/0. EC2 can match them on different rules, so treat the result as a shortlist to check by eye.*

```plaintext
TASK [List them for review] ****************************************************
ok: [localhost] => {
    "msg": [
        "launch-wizard-3",
        "routing-worker-old",
        "bastion-temp",
        "dispatch-app-sg"
    ]
}
```

*Example output from an account in ap-south-1. Your group names will differ.*

This audit playbook is safe to run any time, because the info module only reads. Samar later scheduled it nightly from the team's CI pipeline, together with the main playbook in check mode, so drift showed up as a failed job in the morning instead of in a bank's report.

---

## 7. Samar's Review, Replayed Properly

Here is how Samar closed the findings and kept them closed, in about three days of work.

1. **Find the risky groups:** run the audit playbook and list every group with SSH or database ports open to the world.
2. **Map who uses what:** check which instances and load balancers use each group, and delete the unused ones with `state: absent`.
3. **Write the groups as code:** one task per group, sources as group references, and a `rule_desc` on every rule.
4. **Adopt existing groups:** keep the same name and VPC so the module updates the live group instead of creating a new one, and run with `--check --diff` first.
5. **Move SSH behind the VPN:** port 22 from `10.20.0.0/16` only, and the contractor's old rule simply disappears because it is not in the code.
6. **Lock the console:** limit who can call `AuthorizeSecurityGroupIngress` through IAM, so changes go through pull requests.
7. **Watch for drift:** a nightly job runs the playbook in check mode and alerts the team if any task reports `changed`.

> 💡 **What changed**
> 
> The same 46 rules could have been fixed by hand a third time. What changed is that the rules now live in a reviewed file, and AWS is made to match that file. When someone opens a port at 1 AM, the next morning's check shows it, and the next real run removes it.

The bank's second review found no open SSH or database ports, and the partnership went live before the deadline.

---

## 8. Common Myths

**✅ Pros**

- Reality: security groups are allow only; anything not allowed is already denied.
- Reality: rule changes reach running instances within seconds, with no restart.
- Reality: Ansible can adopt an existing group by name and VPC and manage it from then on.
- Reality: replies to allowed inbound traffic flow out even with no outbound rules, because groups are stateful.

**❌ Cons**

- Myth: you need deny rules to block traffic in a security group.
- Myth: instances must be restarted before new rules take effect.
- Myth: Ansible can only manage groups it created itself.
- Myth: removing all outbound rules breaks responses to web requests.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Opening SSH or database ports to 0.0.0.0/0 | Bots scan and attack them within hours | Allow a VPN range or a group, or use Session Manager |
| Two tools managing the same group | purge_rules removes the other tool's rules every run | Give each group exactly one owner |
| Using subnet CIDRs between tiers | Rules are too wide or break when IPs change | Use group_id or group_name as the source |
| Renaming a group in the playbook | A new group is created and the old one stays attached | Treat the name as permanent, migrate deliberately |
| Setting rules_egress: [] by accident | All outbound traffic is blocked, updates and APIs fail | Leave it out unless you mean to restrict egress |
| Hard coding access keys in vars | Keys leak through Git history | Use AWS profiles, instance roles or OIDC |

---

## 10. Interview Questions on This Topic

Cloud and DevOps interviews often mix security group basics with how you keep them under control.

| Question | What a strong answer includes |
|---|---|
| Security group vs network ACL? | Stateful and allow only at the interface, versus stateless with allow and deny at the subnet |
| How do you let only the app talk to the database? | Database group allows 5432 from the app group as the source, not from IPs |
| How does Ansible manage security groups? | amazon.aws.ec2_security_group, run from localhost with boto3 and AWS credentials |
| What does purge_rules do? | Removes rules not declared in the task; defaults to true; one owner per group |
| How do you detect manual changes? | Run the playbook in check mode on a schedule and alert on changed |

#### A weak answer and a strong one

> I create security groups in the AWS console and only open the ports that are needed.

> I define security groups in Ansible with amazon.aws.ec2_security_group. Tiers reference each other by group, so the database only accepts 5432 from the app group. purge_rules stays on, so anything added by hand is removed on the next run, and a nightly check mode job alerts us when someone changes a group outside Git. That is how we closed an audit finding about SSH open to the internet.

The second answer shows the module, the design, the drift control and a real result. Interviewers can follow up on any part of it.

---

## 11. Try This Today

Security groups cost nothing on AWS, so this exercise is free on any account, including the free tier.

- **Set up:** install `amazon.aws`, boto3 and botocore, and configure an AWS profile with permission to manage EC2 security groups.
- **Create:** write a playbook with one group named `lab-web-sg` in your default VPC that allows 443 from anywhere and 22 from your own IP with a `/32`. Run it twice and confirm the second run says `ok`.
- **Drift:** add a rule by hand in the console, for example port 8080 from anywhere. Run the playbook with `--check --diff` and read what it would remove.
- **Fix and clean up:** run it for real, check the console, then change the task to `state: absent` and run once more to delete the group.

---

## 12. Key Takeaways

- A security group is a stateful, allow only firewall attached to network interfaces in a VPC.
- `amazon.aws.ec2_security_group` runs on the control node and makes AWS match the rules you declare.
- Use other groups as rule sources between tiers, and keep SSH and database ports off `0.0.0.0/0`.
- `purge_rules` defaults to true, which removes manual changes; give every group a single owner.
- Preview with `--check --diff`, and run check mode on a schedule to catch drift early.
- Next up is **Jenkins Integration**, which shows how to run playbooks like this one from a Jenkins pipeline with stored credentials and an approval step.
