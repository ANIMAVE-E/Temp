# Configuration Management

*SRE › Infrastructure & Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-configuration-management

Ishita was an SRE at an insurance tech company in Gurugram. The policy renewal API ran on 24 Ubuntu servers on EC2 behind an Application Load Balancer. Two years earlier, an engineer who had since left tuned nginx on every server by hand: `worker_connections` raised to 4096 and a higher open file limit. None of it was written down anywhere except on the servers themselves.

In February the team added a 24th server, `app-17`, built quickly from a fresh image with default settings. Nobody noticed, because nothing was busy. Then came 31 March, the last day to renew policies for tax saving. At 6 PM traffic tripled. The nginx log on `app-17` filled with `768 worker_connections are not enough`, and about one request in 24 failed. The load balancer health check hit a light `/healthz` page that still passed, so the server stayed in rotation. It took 2 hours and 10 minutes to find the one different server, and around 3,800 customers saw errors on the payment page. Ishita's postmortem title was blunt: "The fix existed. It just lived in someone's memory."

![Map of this topic. A black header node reads Configuration Management and points to six parts. Desired state, servers described as code. Why SRE cares, snowflakes and drift. Ansible in practice, playbooks and inventory. Check and diff, see drift before it bites. Ishita's renewal day, one server out of 24. And interview questions, what they really ask.](../images/sre-configuration-management/1796025492733-536763232.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Configuration Management Actually Is

> 💡 **In one line**
> 
> Configuration management is the practice of describing how every server should be set up, its packages, files, services and settings, as version controlled code, and using a tool to apply that description again and again so every server matches it.

You write down the **desired state**: nginx installed, this exact `nginx.conf`, this open file limit, the service enabled and running. The tool compares that with the **actual state** of each server and changes only what differs. Run it once or a hundred times, the end result is the same.

- **Desired state:** what a server should look like, written as code in Git.
- **Drift:** any difference between the desired state and what is really on a server, usually caused by a manual change or a missed update.
- **Snowflake server:** a server that is unique because of hand made changes. It cannot be rebuilt exactly because nobody knows everything that was done to it.
- **Idempotent:** running the same task again changes nothing if the server is already correct.

---

## 2. Why SRE Cares About Drift

To an SRE, drift is hidden risk. A fleet of 24 servers that look identical in the console may behave as 24 slightly different machines under load. Three reliability problems follow directly:

- **Inconsistent incidents:** the bug only happens on one server, so it looks random and takes hours to find, exactly like `app-17`.
- **Failed recovery:** in a disaster recovery rebuild you can only recreate what is written down. Hand fixes vanish with the old server.
- **No audit trail:** `git log` answers who changed what and when. A manual SSH edit answers nothing.

Configuration management turns tribal knowledge into reviewed code. The tuning that saved the other 23 servers would have been a template in Git, applied to the new server automatically on its first run.

---

## 3. How an Ansible Run Works

Ishita's team picked Ansible because it is agentless. It connects over SSH from a control node, needs only Python on the servers and is written in YAML that the developers could already read.

![Two rows showing one Ansible run. Top row from left to right: Git repository with playbooks and templates. Then the control node runs ansible-playbook. Then SSH to each server, no agent needed. An arrow drops to the second row: compare desired versus actual, highlighted in yellow. Then change only the gap, using idempotent tasks. Then a black node, report ok, changed or failed.](../images/sre-configuration-management/1796025493491-570112122.png)

*Ansible pushes the desired state over SSH and changes only what differs.*

Here is the playbook, `site.yml`, that now describes every policy API server.

```yaml
- name: Configure policy API web servers
  hosts: tag_Service_policy_api
  become: true
  tasks:
    - name: Install nginx
      ansible.builtin.apt:
        name: nginx
        state: present
        update_cache: true
        cache_valid_time: 3600

    - name: Render nginx.conf from the template
      ansible.builtin.template:
        src: templates/nginx.conf.j2
        dest: /etc/nginx/nginx.conf
        owner: root
        group: root
        mode: "0644"
        validate: nginx -t -c %s
      notify: Reload nginx

    - name: Create the nginx systemd drop in folder
      ansible.builtin.file:
        path: /etc/systemd/system/nginx.service.d
        state: directory
        mode: "0755"

    - name: Raise the open file limit for nginx
      ansible.builtin.copy:
        dest: /etc/systemd/system/nginx.service.d/limits.conf
        content: |
          [Service]
          LimitNOFILE=65536
        mode: "0644"
      notify: Restart nginx

    - name: Keep nginx enabled and running
      ansible.builtin.service:
        name: nginx
        state: started
        enabled: true

  handlers:
    - name: Reload nginx
      ansible.builtin.service:
        name: nginx
        state: reloaded

    - name: Restart nginx
      ansible.builtin.systemd_service:
        name: nginx
        state: restarted
        daemon_reload: true
```

*Every line describes an end state, not a step to type. The tuned worker_connections value lives in templates/nginx.conf.j2.*

- **`state: present`:** install nginx if missing, do nothing if it is there. That is idempotency in one line.
- **`validate: nginx -t -c %s`:** tests the rendered file before it replaces the real one, so a typo never reaches a live server.
- **`notify` and handlers:** nginx reloads only when its config actually changed, and restarts with a systemd reload only when the limit file changed.
- **`become: true`:** runs tasks with sudo, because these files belong to root.

---

## 4. Finding Servers and Checking Them

Hard coded IP lists go stale on EC2. A dynamic inventory asks AWS which servers exist right now. This file must end in `aws_ec2.yml` and needs the `amazon.aws` collection plus boto3.

```yaml
plugin: amazon.aws.aws_ec2
regions:
  - ap-south-1
filters:
  instance-state-name: running
  tag:Env: prod
keyed_groups:
  - key: tags.Service
    prefix: tag_Service
hostnames:
  - tag:Name
compose:
  ansible_host: private_ip_address
```

*Every running prod instance with the tag Service=policy_api lands in the group tag_Service_policy_api, named by its Name tag.*

Before changing anything, an ad hoc command shows whether the servers really match. Comparing a checksum of the config is a fast drift test.

```bash
ansible tag_Service_policy_api -i inventory/aws_ec2.yml -m ansible.builtin.command -a "md5sum /etc/nginx/nginx.conf"
```

```plaintext
app-01 | CHANGED | rc=0 >>
4c9a1f0e7b2d83a6f15e9c0d2b7a6e31  /etc/nginx/nginx.conf
app-02 | CHANGED | rc=0 >>
4c9a1f0e7b2d83a6f15e9c0d2b7a6e31  /etc/nginx/nginx.conf
app-17 | CHANGED | rc=0 >>
b81e6d3c90f4a27e5d1c8f6a0e4b9d72  /etc/nginx/nginx.conf
```

This is trimmed to three hosts from Ishita's fleet; your hashes will differ. The command module always says CHANGED because Ansible cannot know whether a shell command changed anything. The odd hash on `app-17` is the snowflake.

Now the real tool for drift: **check mode with diff**. It shows exactly what the playbook would change, without changing it.

```bash
ansible-playbook -i inventory/aws_ec2.yml site.yml --check --diff
```

```plaintext
TASK [Render nginx.conf from the template] *************************************
--- before: /etc/nginx/nginx.conf
+++ after: /opt/config-repo/templates/nginx.conf.j2
@@ -6,7 +6,7 @@
 include /etc/nginx/modules-enabled/*.conf;

 events {
-	worker_connections 768;
+	worker_connections 4096;
 }

changed: [app-17]
ok: [app-01]
ok: [app-02]

PLAY RECAP *********************************************************************
app-01   : ok=6    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
app-02   : ok=6    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
app-17   : ok=8    changed=5    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

This trimmed output shows only one task's diff. The PLAY RECAP is the summary to read first: `changed=0` means a server already matches the code. On `app-17`, five changes are pending, the three tasks plus the two handlers they would trigger. Run the same command without `--check` and the drift is gone.

---

## 5. Push and Pull Tools Compared

| Tool | Model | Language | Agent on servers |
|---|---|---|---|
| Ansible | Push over SSH, or pull with ansible-pull | YAML playbooks | No, needs SSH and Python |
| Puppet | Pull, agent checks in on a schedule (30 minutes by default) | Puppet DSL | Yes |
| Chef | Pull, chef-client runs on a schedule | Ruby based DSL | Yes |
| Salt | Push or pull through minions | YAML with Jinja | Usually yes |
| AWS Systems Manager State Manager | Pull through the SSM Agent | SSM documents, can run Ansible playbooks | Yes, SSM Agent |

Pull based tools fix drift continuously because the agent keeps reapplying the desired state. Push based Ansible fixes drift when you run it, so teams add a scheduled run or a drift check, which is the next section.

---

## 6. Catching Drift Every Night

Drift is not a one time cleanup. Someone will SSH in during an incident and tweak a value again. Ishita added a nightly check on the control node, run by a systemd timer at 2 AM.

```bash
#!/usr/bin/env bash
set -euo pipefail

cd /opt/config-repo
git pull --quiet --ff-only

if ! output=$(ansible-playbook -i inventory/aws_ec2.yml site.yml --check --diff 2>&1); then
  echo "drift check could not finish" >&2
  printf '%s\n' "$output" | tail -20 >&2
  exit 1
fi

drifted=$(printf '%s\n' "$output" | grep -E 'changed=[1-9]' | awk '{print $1}' | paste -sd, - || true)

if [[ -n "$drifted" ]]; then
  curl -sS -X POST -H 'Content-Type: application/json' \
    --data "{\"text\":\"Config drift found on: ${drifted}\"}" \
    "$SLACK_WEBHOOK_URL"
fi
```

*drift-check.sh: run check mode, read the PLAY RECAP and post the drifted hosts to Slack.*

![Two rows showing the nightly drift check. Top row from left to right: nightly timer at 2 AM on the control node. Then check mode, where no changes are made. Then a yellow decision node, any changed? read the PLAY RECAP. Arrows lead to the second row: no drift, stay quiet. And a black node, drift found, Slack alert and fix in Git.](../images/sre-configuration-management/1796025494250-199373980.png)

*A drift check turns silent snowflakes into a morning Slack message.*

When drift shows up, there are only two correct answers. Either the manual change was right, so it goes into the playbook through a pull request, or it was wrong, so the next real run puts the server back. What you never do is leave the server different.

> **Note**
> 
> Secrets such as database passwords do not belong in plain YAML. Ansible Vault encrypts variable files in the repository, and `ansible-playbook --ask-vault-pass` or a vault password file decrypts them at run time. Many teams instead pull secrets from AWS Secrets Manager or HashiCorp Vault.

---

## 7. Ishita's Renewal Day, Replayed Properly

Here is how the same story goes with configuration management in place.

1. **Capture:** Ishita copies the tuned `nginx.conf` from a good server into `templates/nginx.conf.j2` and opens a pull request. A teammate reviews it.
2. **Preview:** `--check --diff` across all 24 servers shows exactly one host with pending changes, `app-17`.
3. **Apply carefully:** Ishita runs the playbook with `--limit app-17` first, then the whole group with `serial: 25%` on later changes so only a quarter of servers reload at once.
4. **Fix the health check:** the load balancer now checks a deeper endpoint that touches nginx and the app together.
5. **Bake it into new servers:** the EC2 launch template runs the playbook on first boot, so a 25th server matches from minute one.
6. **Watch for drift:** the nightly check posts any difference to Slack before customers find it.

In the next March rush, traffic rose four times. All 26 servers, including two added that week, served it with the same config. A nightly check in January had already caught one hand edit made during an incident, and it went into Git the next morning.

> 💡 **What changed**
> 
> The tuning was never the problem. The problem was that it lived on servers and in one person's head. Once it lived in Git, every server, old or new, got the same fix automatically.

---

## 8. Common Myths

**✅ Pros**

- Reality: even 5 servers drift within weeks if people SSH in to fix things.
- Reality: Terraform creates infrastructure, configuration management sets up what runs inside it. Many teams use both.
- Reality: Ansible only reports what it changes, and check mode shows that before anything runs.
- Reality: containers still run on hosts that need patched kernels, agents and settings.

**❌ Cons**

- Myth: configuration management only matters for hundreds of servers.
- Myth: Terraform already does configuration management, so Ansible is redundant.
- Myth: running the playbook again will redo everything and break the servers.
- Myth: with containers you never need to configure servers again.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using shell or command for everything | Tasks always report changed and are not idempotent | Use real modules like apt, template and service |
| Hand fixing a server during an incident and forgetting | The fix vanishes or becomes drift | Raise a pull request for the fix the same day |
| Static IP inventories on cloud | New servers are missed, dead ones fail the run | Use the aws_ec2 dynamic inventory |
| Restarting services on every run | Needless blips on every apply | Use handlers that fire only on change |
| Applying to the whole fleet at once | One bad template breaks every server | Use --limit, then serial batches |
| Plain text passwords in YAML | Secrets leak through Git history | Use Ansible Vault or a secrets manager |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is configuration drift? | Difference between code and reality, caused by manual changes, found with check mode or agents |
| What does idempotent mean in Ansible? | Same result on every run, changed only when something differs, modules over shell |
| Push versus pull configuration management? | Ansible over SSH versus Puppet or Chef agents, how each handles drift |
| How do you roll out a risky config change? | Check and diff, limit to one host, serial batches, validate before replace |
| Terraform or Ansible? | Provisioning versus configuring, often used together |

#### A weak answer and a strong one

> Configuration management is using Ansible to install software on servers.

> It means every server's packages, files and services are described as code in Git and applied by a tool, so servers stay identical and rebuildable. We use Ansible with an aws_ec2 dynamic inventory, validate templates before they replace live files and run check mode with diff every night to catch drift. That check once found a single server with default nginx limits that had caused a two hour partial outage.

The strong answer explains the why, names concrete Ansible features and links them to a real reliability result.

---

## 11. Try This Today

Practise drift detection for free in about 30 minutes, using Multipass on a Mac or Linux laptop, or WSL with Ubuntu on Windows.

- **Create a target:** `multipass launch --name web1`, then add your SSH public key to it.
- **Install Ansible:** `python3 -m pip install --user ansible` on your laptop or in WSL.
- **Write a small playbook:** install nginx, render an `nginx.conf` template with `worker_connections 4096` and add a reload handler.
- **Apply it twice:** the second run should show `changed=0`. If it does not, find the task that is not idempotent.
- **Create drift:** SSH in, change the value back to 768 by hand, then run `--check --diff` and read the diff.

---

## 12. Key Takeaways

- Configuration management describes every server as code in Git and applies it again and again.
- Drift and snowflake servers cause random looking incidents and failed rebuilds.
- Idempotent Ansible modules, validated templates and handlers make repeated runs safe.
- A dynamic inventory finds real servers, and `--check --diff` shows drift before you change anything.
- Every manual fix either goes into Git or gets overwritten. Never leave a server different.
- Next up is **Immutable Infrastructure**, which removes drift entirely by replacing servers instead of changing them.
