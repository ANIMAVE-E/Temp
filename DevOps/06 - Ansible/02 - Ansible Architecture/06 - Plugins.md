# Plugins

*Ansible › Ansible Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-plugins

Vanya was an SRE at a payments company in Gurugram. The payment API ran on 312 EC2 instances spread over Auto Scaling groups in Mumbai, and the team kept a hand written `hosts.ini` listing them by IP. In March, Vanya ran a playbook to switch off TLS 1.0 and 1.1 on every API server. The recap looked clean, the Jenkins job went green and everyone moved on.

Six weeks later the quarterly PCI DSS scan flagged 46 servers still accepting TLS 1.0. None of them were in `hosts.ini`, because Auto Scaling had launched them after the file was last edited. Worse, 12 IPs in the file belonged to terminated instances, so every run wasted time timing out on them. The Jenkins log for that run was 11,000 lines long and nobody had read it. Fixing this needed no new modules. It needed the parts of Ansible that run on the control node: plugins.

![Map of this topic. A black header node says Plugins and points to six parts. Plugins versus modules, controller versus managed node. Inventory plugins, live hosts from AWS. Plugin types, where each one fits. Lookups and filters, for data and secrets. Callbacks and caching, Vanya's 46 missed servers. And interview questions, what they really ask.](../images/ansible-plugins/1796031648483-322575703.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Plugin Is

> 💡 **In one line**
> 
> A plugin is a piece of Python code that runs on the control node and extends Ansible itself, deciding which hosts exist, how to connect, how to transform data and how results are shown, while modules are the code that runs on the managed nodes.

In the last topic, modules travelled over SSH to each server. Plugins never travel. They load inside the `ansible-playbook` process on your laptop or CI runner. Even the SSH you studied two topics back is a plugin: `ansible.builtin.ssh` is a **connection plugin**.

This one fact clears up many bugs. A `lookup('ansible.builtin.file', 'banner.txt')` reads the file on the *control node*, not on the server. A filter like `to_nice_yaml` runs on the control node before anything reaches the server.

---

## 2. Where Plugins Fit in a Run

Every playbook run passes through several plugin types in order, with the module as the only step that happens remotely.

![Where plugins fit in one run, in two rows. Top row: the inventory plugin builds the host list, the strategy plugin picks linear or free order, and the action plugin, highlighted in yellow, applies lookups, filters and templates. Bottom row: the connection and become plugins open ssh and then sudo, the module runs on the node, highlighted in yellow as the only remote part, and the callback plugin, shown in black, decides what you see in CI.](../images/ansible-plugins/1796031650417-559031177.png)

*Everything except the module runs on the control node.*

| Plugin type | What it does | Builtin examples |
|---|---|---|
| Inventory | Builds hosts and groups from a source | ini, yaml, constructed, auto |
| Connection | Reaches the host | ssh, paramiko_ssh, local, winrm |
| Become | Switches user on the host | sudo, su, runas |
| Lookup | Pulls data from outside into a variable | file, env, pipe, fileglob, template |
| Filter | Transforms data inside Jinja2 | default, to_nice_yaml, regex_replace, b64encode |
| Test | Returns true or false in conditions | defined, version, match, failed |
| Callback | Reacts to events, shapes output | default, minimal, junit |
| Cache | Stores facts between runs | memory, jsonfile |
| Strategy | Controls task order across hosts | linear, free, host_pinned, debug |
| Vars | Loads variables from extra sources | host_group_vars |

List what is installed with `ansible-doc -t <type> -l`. With only ansible-core 2.21 installed, for example:

```bash
ansible-doc -t callback -l
ansible-doc -t cache -l
```

```plaintext
ansible.builtin.default default Ansible screen output
ansible.builtin.junit   write playbook output to a JUnit file
ansible.builtin.minimal minimal Ansible screen output
ansible.builtin.oneline oneline Ansible screen output
ansible.builtin.tree    Save host events to files
ansible.builtin.jsonfile JSON formatted files
ansible.builtin.memory   RAM backed, non persistent
```

---

## 3. Inventory Plugins: Hosts That Are Always Current

A static file is a snapshot. An inventory plugin asks the source of truth every run. For AWS that is `amazon.aws.aws_ec2` from the `amazon.aws` collection, which calls the EC2 API with whatever AWS credentials the control node already has, ideally an IAM role on the runner.

```yaml
plugin: amazon.aws.aws_ec2
regions:
  - ap-south-1
filters:
  instance-state-name: running
  tag:env: prod
keyed_groups:
  - key: tags.role
    prefix: role
hostnames:
  - private-ip-address
compose:
  ansible_host: private_ip_address
```

*inventory/prod.aws_ec2.yml. The file name must end in aws_ec2.yml or aws_ec2.yaml for the plugin to accept it.*

![How the aws_ec2 inventory plugin works, top to bottom. The EC2 API in ap-south-1 is asked at the start of every run. The amazon.aws.aws_ec2 plugin, highlighted in yellow, keeps only running instances tagged env=prod. keyed_groups then builds groups such as role_payments and role_ledger from the role tag. The play targets hosts: role_payments, shown in black, and gets exactly today's servers.](../images/ansible-plugins/1796031652811-426867925.png)

*No file to edit when Auto Scaling adds or removes servers.*

```bash
ansible-inventory -i inventory/prod.aws_ec2.yml --graph role_payments
```

*Shows the group tree the plugin built. Run it before any change.*

```plaintext
@role_payments:
  |--10.40.1.15
  |--10.40.1.27
  |--10.40.2.9
  |--10.40.2.44
  ...
  |--10.40.3.112
```

The default `enable_plugins` list includes `auto`, which loads any plugin named on a `plugin:` line, so no extra setting is needed once the collection is installed. Azure and GCP have their own: `azure.azcollection.azure_rm` and `google.cloud.gcp_compute`.

---

## 4. Lookups, Filters and Tests

These three plugin types do the data work inside playbooks and templates. Lookups fetch, filters transform, tests answer yes or no.

```yaml
- name: Harden TLS on payment API servers
  hosts: role_payments
  become: true
  vars:
    db_password: "{{ lookup('amazon.aws.ssm_parameter', '/payments/prod/db_password', region='ap-south-1') }}"
    build_id: "{{ lookup('ansible.builtin.env', 'BUILD_NUMBER', default='local') }}"
    tls_protocols: [TLSv1.2, TLSv1.3]
  tasks:
    - name: Render nginx TLS settings
      ansible.builtin.template:
        src: templates/tls.conf.j2
        dest: /etc/nginx/conf.d/tls.conf
        mode: "0644"
      notify: Reload nginx

    - name: Record what was applied
      ansible.builtin.debug:
        msg: "Build {{ build_id }} set {{ tls_protocols | join(' ') }}, DB password {{ db_password | mask }}"
      when: ansible_facts['distribution_version'] is version('22.04', '>=')

  handlers:
    - name: Reload nginx
      ansible.builtin.service:
        name: nginx
        state: reloaded
```

*tls.yml. Two lookups, two filters (join and a custom mask) and one test (version).*

- **Lookups run on the control node:** `ssm_parameter` reads AWS Systems Manager Parameter Store from the runner, so the secret never sits in Git. `env` reads the runner's environment, such as Jenkins' `BUILD_NUMBER`.
- **Filters change values:** `join` turns a list into a string. `default`, `to_nice_yaml` and `regex_replace` are others you will use daily.
- **Tests return booleans:** `is version('22.04', '>=')` compares version strings properly, which plain string comparison does not.

#### Writing your own filter

When no filter fits, drop a Python file into a `filter_plugins/` folder next to the playbook. Ansible loads it automatically. Vanya wrote one to show only the last four characters of secrets in logs.

```python
class FilterModule:
    def filters(self):
        return {"mask": self.mask}

    @staticmethod
    def mask(value, keep=4):
        text = str(value)
        if len(text) <= keep:
            return "*" * len(text)
        return "*" * (len(text) - keep) + text[-keep:]
```

*filter_plugins/mask.py. The class must be named FilterModule and return a dict of filter names.*

```plaintext
TASK [Record what was applied] *************************************************
ok: [10.40.1.15] => {
    "msg": "Build 418 set TLSv1.2 TLSv1.3, DB password ************a9Qx"
}
```

> **Note**
> 
> The same folder pattern works for other types: `lookup_plugins/`, `callback_plugins/` and `library/` for custom modules. For anything shared across teams, package it in a collection instead.

---

## 5. Callbacks, Fact Caching and Strategy

These plugins change how a run feels: what you read, how long it takes and in what order tasks hit servers. They are mostly switched on in `ansible.cfg`.

```plaintext
[defaults]
inventory = inventory/prod.aws_ec2.yml
callbacks_enabled = ansible.posix.profile_tasks, ansible.builtin.junit
callback_result_format = yaml
gathering = smart
fact_caching = ansible.builtin.jsonfile
fact_caching_connection = /var/cache/ansible/facts
fact_caching_timeout = 7200
```

*ansible.cfg on the Jenkins runner.*

- **profile_tasks:** from the `ansible.posix` collection, prints how long each task took at the end of the run.
- **junit:** writes a JUnit XML report that Jenkins and GitLab show as test results, so a failed host is a red line, not line 9,400 of a log.
- **callback_result_format = yaml:** makes the default callback print results as readable YAML instead of dense JSON.
- **jsonfile cache with gathering = smart:** facts are saved per host for two hours, and gathered again only when missing or expired.
- **Strategy:** `linear` (default) runs each task on all hosts before the next. Setting `strategy: free` on a play lets fast hosts run ahead.

The end of a run with `profile_tasks` looks like this; your timings will differ:

```plaintext
===============================================================================
Render nginx TLS settings -------------------------------------------- 96.42s
Gathering Facts ------------------------------------------------------ 41.87s
Reload nginx --------------------------------------------------------- 18.03s
Record what was applied ----------------------------------------------- 2.11s
```

---

## 6. Vanya's Fix, Step by Step

1. **Collections:** added `amazon.aws` and `ansible.posix` to `collections/requirements.yml` and installed them in the Jenkins image.
2. **IAM role:** gave the runner read only EC2 access and one SSM parameter path, so no keys in files.
3. **Live inventory:** replaced `hosts.ini` with `prod.aws_ec2.yml` and checked the group count with `--graph`.
4. **Secrets by lookup:** moved the DB password from `group_vars` to SSM and read it with `ssm_parameter`.
5. **Readable output:** enabled `junit`, `profile_tasks` and YAML results.
6. **Rerun:** applied the TLS playbook to `role_payments` and rescanned.

```plaintext
PLAY RECAP *********************************************************************
10.40.1.15    : ok=4    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
...
10.40.3.112   : ok=4    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

> 💡 **What changed**
> 
> The playbook's tasks barely changed. The inventory plugin found 312 running servers instead of a stale list of 278, the 46 missed ones reported changed=2, and zero hosts timed out. The rescan came back clean, and the next audit was a 10 minute check of the Jenkins JUnit report.

---

## 7. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: plugins run on the control node; only modules run on managed nodes.
- Reality: ssh, sudo and the screen output you see are all plugins already.
- Reality: a filter_plugins folder with one Python class is enough for a custom filter.
- Reality: an inventory plugin reflects the cloud as it is at the start of each run.

**❌ Cons**

- Myth: plugins and modules are two names for the same thing.
- Myth: plugins are an advanced add on most teams never use.
- Myth: writing a plugin means forking Ansible.
- Myth: a static hosts file is fine for Auto Scaling fleets if you update it weekly.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| lookup('file') to read a remote file | It reads the control node's file instead | Use slurp or fetch for files on the host |
| Static inventory for Auto Scaling | New servers are missed, dead IPs time out | Use the cloud inventory plugin |
| Secrets hardcoded in group_vars | Passwords end up in Git history | Use a lookup to SSM, Vault or Ansible Vault |
| Short plugin names from collections | Wrong plugin loads, or none at all | Use FQCNs such as amazon.aws.aws_ec2 |
| Reading 10,000 line CI logs | Failures hide in the noise | Enable junit and profile_tasks callbacks |

---

## 8. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Plugin vs module? | Plugins run on the control node and extend Ansible; modules run on managed nodes |
| Name some plugin types. | inventory, connection, become, lookup, filter, test, callback, cache, strategy, vars |
| How do you manage a dynamic cloud fleet? | Inventory plugin like aws_ec2 with filters and keyed_groups |
| Where does a lookup run? | On the control node, so it reads local files, env and APIs from there |
| How do you add a custom filter? | Python FilterModule class in filter_plugins or a collection |

#### A weak answer and a strong one

> Plugins are extra features you can install to add more modules to Ansible.

> Modules run on the managed node; plugins run inside ansible-playbook on the control node and shape the run. Inventory plugins build hosts, connection and become plugins reach them, lookups and filters handle data, and callbacks shape output. On a 312 server EC2 fleet I replaced a stale hosts file with the aws_ec2 plugin, which found 46 servers our TLS hardening had missed, and enabled the junit callback so Jenkins showed failures clearly.

The strong answer draws the controller versus node line first, names real types and finishes with a measurable outcome.

---

## 9. Try This Today

Everything here works with ansible-core on any laptop or free tier VM, no cloud account needed.

- **Explore:** run `ansible-doc -t lookup -l` and `ansible-doc -t filter -l | wc -l` to see how many ship with ansible-core.
- **Lookups:** in a playbook with `hosts: localhost` and `connection: local`, print `lookup('ansible.builtin.env', 'HOME')` and `lookup('ansible.builtin.pipe', 'date')`.
- **Custom filter:** copy `mask.py` into `filter_plugins/` and print `{{ 'supersecret123' | mask }}`.
- **Callback:** set `callback_result_format = yaml` in a local `ansible.cfg` and compare the output with the default.
- **Inventory:** write a `constructed` inventory that groups hosts by a variable, then view it with `ansible-inventory --graph`.

---

## 10. Key Takeaways

- Plugins run on the control node and extend Ansible; modules are the only code that runs on managed nodes.
- Connection, become, inventory, lookup, filter, test, callback, cache, strategy and vars are the plugin types you will meet.
- Cloud inventory plugins such as amazon.aws.aws_ec2 keep host lists accurate for Auto Scaling fleets.
- Lookups pull data and secrets into a run; filters and tests shape and check it inside Jinja2.
- Callbacks and fact caching make runs readable in CI and faster to repeat.
- Next up is **Collections**, which explains how modules, plugins and roles are packaged, versioned and installed with ansible-galaxy.
