# Dynamic Inventory (Concept)

*Ansible › Inventory*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-dynamic-inventory-concept

Advik worked in the platform team of an edtech company in Hyderabad that hosts exam results for state boards. On a normal day the results portal ran on 6 EC2 web servers behind a load balancer. On results day the Auto Scaling group climbed to 34 servers within 40 minutes, as about 9 lakh students refreshed the page at the same time.

At 10:20 AM a bot started hammering the search API, and Advik pushed a tighter nginx rate limit with Ansible. The playbook finished in under a minute with no failures. The bot traffic barely dropped. The static inventory listed only the 6 servers that existed when someone last edited it, so 28 servers never got the change, and two IPs in the file belonged to servers terminated the night before, which showed up as UNREACHABLE. It took 25 minutes to copy fresh IPs out of the AWS console by hand. That morning convinced Advik that the inventory should come from AWS itself.

![Map of this topic. At the top is a black header node, Dynamic Inventory (Concept), pointing to a dashed box with six parts. The core idea, ask a live source. Inventory plugins, aws_ec2.yml and friends. Why static breaks, servers come and go. Tags become groups through keyed_groups and compose. The script contract, JSON for --list. And Advik's results day, 34 servers and one push.](../images/ansible-dynamic-inventory-concept/1796031474883-874667724.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Dynamic Inventory Is

> 💡 **In one line**
> 
> A dynamic inventory builds the host list at run time by asking a live source, such as a cloud API, a CMDB or a virtualisation platform, instead of reading a file a person maintains.

To the rest of Ansible, nothing changes. Playbooks still target groups, variables still come from `group_vars`, and patterns still work. The only difference is where the list of hosts comes from. With a static file, it is what someone typed last month. With a dynamic source, it is what exists right now.

This lesson covers the idea and the two ways Ansible implements it: **inventory plugins**, the modern approach, and **inventory scripts**, the older one you will still meet in existing projects. Cloud specific setup gets its own topics later in the course.

---

## 2. Why a Static File Breaks in the Cloud

A static inventory assumes servers are pets with stable names and IPs. Cloud fleets behave differently.

- **Auto Scaling:** instances appear and disappear with traffic, often many times a day.
- **Immutable deploys:** blue green and rolling releases replace servers instead of updating them, so every release brings new IPs.
- **Spot instances:** AWS can reclaim them with two minutes of warning, and a replacement comes up with a new address.
- **Many hands:** Terraform, the console and other teams all create servers, and none of them edit your hosts file.

Each of these leaves the file wrong in one of two ways. A new server is missing, so it silently never gets the change, or a dead server is listed, so the run reports UNREACHABLE. Advik hit both on the same morning.

---

## 3. How It Works Under the Hood

When you pass a dynamic source with `-i`, Ansible runs it at the start of the run, before any task, and builds the same in memory inventory a static file would produce.

![Dynamic inventory flow in two rows. First row: you run a play with -i aws_ec2.yml, then the auto plugin reads the plugin line, then the aws_ec2 plugin calls DescribeInstances, highlighted in yellow. Second row: AWS answers with instances, tags and IPs, then groups are built with keyed_groups and compose, highlighted in yellow, then the black final step, the play targets role_web with a fresh list.](../images/ansible-dynamic-inventory-concept/1796031475591-638550203.png)

*The host list is rebuilt from the source each time, or read from a short cache.*

|  | Inventory plugin | Inventory script |
|---|---|---|
| What you write | A YAML config file | An executable program in any language |
| How Ansible runs it | Loads Python code from a collection | Runs it with --list and reads JSON from stdout |
| Grouping by tags | Built in with keyed_groups, groups and compose | You code it yourself |
| Caching | Built in cache options | You code it yourself |
| Status today | Recommended | Supported, mostly for legacy and internal systems |

---

## 4. The Script Contract: JSON for --list

Scripts are the easiest way to see what dynamic inventory really is. Any executable works if it follows two rules: with `--list` it prints all groups as JSON, and with `--host NAME` it prints that host's variables. If the JSON includes a `_meta.hostvars` key, Ansible gets every host's variables in one call and skips the per host calls.

Here is a small script that reads servers from an internal CMDB over HTTP and skips anything not running.

```python
#!/usr/bin/env python3
import json
import os
import sys
import urllib.request

CMDB_URL = os.environ.get("CMDB_URL", "http://cmdb.internal:8080/api/servers")


def fetch_servers():
    with urllib.request.urlopen(CMDB_URL, timeout=10) as resp:
        return json.load(resp)


def build_inventory(servers):
    inventory = {"_meta": {"hostvars": {}}}
    for server in servers:
        if server["status"] != "running":
            continue
        name = server["name"]
        group = server["role"]
        inventory.setdefault(group, {"hosts": []})["hosts"].append(name)
        inventory["_meta"]["hostvars"][name] = {"ansible_host": server["ip"]}
    return inventory


if __name__ == "__main__":
    if len(sys.argv) == 2 and sys.argv[1] == "--list":
        print(json.dumps(build_inventory(fetch_servers()), indent=2))
    elif len(sys.argv) == 3 and sys.argv[1] == "--host":
        print(json.dumps({}))
    else:
        sys.exit("usage: cmdb_inventory.py --list | --host NAME")
```

*cmdb_inventory.py. Make it executable with chmod +x so Ansible treats it as a script.*

```bash
chmod +x cmdb_inventory.py
ansible-inventory -i cmdb_inventory.py --graph
```

When the CMDB returned four servers, one of them marked terminated, ansible-core 2.21 printed this:

```plaintext
@all:
  |--@ungrouped:
  |--@web:
  |  |--web-01
  |  |--web-02
  |--@worker:
  |  |--worker-01
```

The terminated `web-03` never reached Ansible, so it can never cause an UNREACHABLE error. That filtering is the whole point.

---

## 5. Inventory Plugins: The Modern Way

For clouds you rarely write code. Collections ship inventory plugins, and you describe what you want in YAML. The `auto` plugin, enabled by default, reads the `plugin:` line and hands the file to the right plugin. For AWS you need the `amazon.aws` collection plus the boto3 and botocore Python libraries.

```bash
ansible-galaxy collection install amazon.aws
python3 -m pip install boto3 botocore
```

```yaml
---
plugin: amazon.aws.aws_ec2
regions:
  - ap-south-1
filters:
  instance-state-name: running
  tag:Project: results-portal
hostnames:
  - private-ip-address
keyed_groups:
  - key: tags.Role
    prefix: role
  - key: tags.Env
    prefix: env
compose:
  ansible_host: private_ip_address
cache: true
cache_plugin: ansible.builtin.jsonfile
cache_connection: /tmp/ansible_aws_cache
cache_timeout: 300
```

*inventories/prod/aws_ec2.yml. The file name must end in aws_ec2.yml or aws_ec2.yaml, or the plugin refuses it.*

- **regions:** which AWS regions to query. Mumbai is `ap-south-1`.
- **filters:** the same filters the EC2 DescribeInstances API accepts. Here only running instances tagged for this project.
- **hostnames:** what to call each host. Private IPs suit a control node inside the VPC.
- **keyed_groups:** creates groups from instance data, explained in the next section.
- **compose:** sets host variables from Jinja2 expressions.
- **cache options:** keep the result for 300 seconds so repeated runs do not call the AWS API every time. `--flush-cache` forces a fresh lookup.

> **Note**
> 
> The plugin only reads from AWS. Give the control node an IAM role or profile with read access such as ec2:DescribeInstances, never long lived admin keys in the repo.

---

## 6. Turning Tags Into Groups

Dynamic inventory is only as good as your tags. `keyed_groups` joins a prefix and a value with an underscore, so an instance tagged `Role=web` lands in `role_web`.

![How one instance becomes groups and variables. At the top is a black node, an EC2 instance tagged Role=web and Env=prod. It feeds two yellow nodes: keyed_groups, prefix plus tag value, and compose, Jinja2 sets host vars. keyed_groups produces two groups, role_web from tags.Role and env_prod from tags.Env. compose produces ansible_host, set to private_ip_address.](../images/ansible-dynamic-inventory-concept/1796031476426-643517237.png)

*Consistent tags in, predictable groups out.*

```bash
ansible-inventory -i inventories/prod/aws_ec2.yml --graph
```

On a normal afternoon with 4 web servers and 1 worker, the output looks like this. Your IPs will differ.

```plaintext
@all:
  |--@ungrouped:
  |--@aws_ec2:
  |  |--10.20.1.15
  |  |--10.20.1.16
  |  |--10.20.1.23
  |  |--10.20.1.31
  |  |--10.20.2.40
  |--@role_web:
  |  |--10.20.1.15
  |  |--10.20.1.16
  |  |--10.20.1.23
  |  |--10.20.1.31
  |--@env_prod:
  |  |--10.20.1.15
  |  |--10.20.1.16
  |  |--10.20.1.23
  |  |--10.20.1.31
  |  |--10.20.2.40
  |--@role_worker:
  |  |--10.20.2.40
```

The plugin also puts every host in an `aws_ec2` group. Playbooks now target groups that describe roles, not addresses:

```yaml
---
- name: Push the new nginx rate limit to every web server
  hosts: role_web:&env_prod
  become: true
  tasks:
    - name: Copy the rate limit config
      ansible.builtin.copy:
        src: files/rate-limit.conf
        dest: /etc/nginx/conf.d/rate-limit.conf
        owner: root
        group: root
        mode: "0644"
      notify: Reload nginx

  handlers:
    - name: Reload nginx
      ansible.builtin.service:
        name: nginx
        state: reloaded
```

*nginx-rate-limit.yml targets hosts that are both web and prod, however many exist.*

---

## 7. Advik's Results Day, Done Properly

Before the next results season, Advik moved the team to the plugin. These were the steps.

1. **Fix the tags:** the launch template now sets `Project`, `Role` and `Env` on every instance, so Auto Scaling copies them to each new server.
2. **Give read access:** the Ansible control node got an IAM role allowed to describe EC2 instances.
3. **Add the config:** `inventories/prod/aws_ec2.yml` went into Git in place of the old `hosts.ini`.
4. **Check in CI:** a job runs `ansible-inventory --graph` on every change to the inventory folder.
5. **Count before pushing:** `ansible 'role_web:&env_prod' --list-hosts` is compared with the target group's instance count.
6. **Push:** run the playbook with `--flush-cache` during a scaling event so the list is current to the second.

On the next results day the group hit 34 servers again, and a rate limit fix was needed again. This time `--list-hosts` showed 34 hosts, the playbook reached all 34, and the bot traffic fell within two minutes. Nobody opened the AWS console.

> 💡 **What changed**
> 
> The playbook was the same. The question "which servers exist?" moved from a file people forget to update to the API that actually launches the servers, and the tags made the answer readable.

---

## 8. Static, Dynamic, and the Common Plugins

| Source | Plugin or method | Typical use |
|---|---|---|
| AWS EC2 | `amazon.aws.aws_ec2` | Auto Scaling groups and tagged fleets |
| Azure VMs | `azure.azcollection.azure_rm` | Virtual machines and scale sets |
| Google Cloud | `google.cloud.gcp_compute` | Compute Engine instances |
| NetBox | `netbox.netbox.nb_inventory` | Data centres that use NetBox as the source of truth |
| Your own CMDB | `ansible.builtin.script` with an executable | Internal systems with no plugin |
| Extra groups from existing data | `ansible.builtin.constructed` | Grouping on top of any other inventory |

Run `ansible-doc -t inventory -l` to list the inventory plugins installed on your machine, and `ansible-doc -t inventory amazon.aws.aws_ec2` for every option of one plugin.

#### Common myths

**✅ Pros**

- Reality: groups, patterns and group_vars work exactly the same; only the source of hosts changes.
- Reality: plugins read with describe permissions and never create or delete servers.
- Reality: small fixed fleets are often better served by a static file, and many teams mix both.
- Reality: bad or missing tags produce empty or wrong groups, so tagging rules matter more than ever.

**❌ Cons**

- Myth: switching to dynamic inventory means rewriting every playbook.
- Myth: a dynamic inventory can change your cloud resources.
- Myth: dynamic inventory is always better than static.
- Myth: once dynamic inventory is set up, grouping takes care of itself.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Naming the file inventory.yml | The aws_ec2 plugin skips it and Ansible finds no hosts | Name it ending in aws_ec2.yml |
| No state filter | Stopped instances appear and fail as UNREACHABLE | Filter on instance-state-name: running |
| Inconsistent tag values | web, Web and webserver become three groups | Enforce tags in the launch template or Terraform |
| Long cache during scaling | New instances are missed for minutes | Short cache_timeout, and --flush-cache when it matters |
| Admin keys in the repo | Leaked credentials with full account access | An IAM role with read only describe permissions |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is dynamic inventory? | Hosts built at run time from a live source such as a cloud API or CMDB |
| Plugin or script, which and why? | Plugins are recommended: YAML config, keyed_groups, caching; scripts for internal systems |
| What must an inventory script output? | JSON groups for --list, host vars for --host, _meta.hostvars to skip per host calls |
| How do you group EC2 instances by role? | Consistent tags plus keyed_groups, for example prefix role on tags.Role |
| How do you avoid hitting API limits? | Plugin caching with cache_timeout, and --flush-cache when freshness matters |

#### A weak answer and a strong one

> Dynamic inventory is when Ansible gets servers automatically from AWS instead of a file.

> Dynamic inventory builds hosts at run time from a live source. For AWS I use the amazon.aws.aws_ec2 plugin with a file ending in aws_ec2.yml, filter on running instances, build groups with keyed_groups from Role and Env tags, and set ansible_host with compose. It runs on an IAM role with describe access and a five minute cache. On a results day with 34 auto scaled servers, that meant a config push reached every server instead of the 6 in an old file.

The strong answer names the plugin, the key options and the security setup, then ties it to a real scaling problem.

---

## 11. Try This Today

You can learn the contract without any cloud account or cost.

- **Write a script:** create `my_inventory.py` that prints a fixed JSON dictionary with two groups and a `_meta.hostvars` section for `--list`, and `{}` for `--host`.
- **Run it:** `chmod +x my_inventory.py`, then `ansible-inventory -i my_inventory.py --graph` and `--host` on one host.
- **Make it dynamic:** read the hosts from a local JSON file and mark one as terminated, then confirm it disappears from the graph.
- **Read a real plugin:** run `ansible-doc -t inventory ansible.builtin.constructed` and note how keyed_groups and compose are described.

---

## 12. Key Takeaways

- Dynamic inventory asks a live source for hosts at run time, so new servers are included and dead ones drop out.
- Plugins are the modern way: a YAML file, a collection, and options like filters, keyed_groups, compose and cache.
- Scripts still work: JSON for --list, variables for --host, and _meta.hostvars for speed.
- Tags drive groups, so consistent tagging is the real foundation.
- Use a read only IAM role, a short cache, and --list-hosts before risky pushes.
- Next up is **INI Inventory**, which goes deep into the classic INI format: groups, ranges, variables and the string trap in :vars sections.
