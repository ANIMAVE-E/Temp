# Automation

*SRE › SRE Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-automation

Aadhya was an SRE at an edtech company in Hyderabad that ran online mock tests for about 3 lakh students. The platform sat on 140 Ubuntu servers plus a PostgreSQL primary and a replica. Every month, two engineers patched the fleet by hand. They opened a terminal, pasted a list of hostnames, ran the upgrade and rebooted each server, one group at a time. The job took about six hours on a Saturday night, which came to 12 engineer hours a month.

In August, the pasted host list had one extra line at the bottom. It was the database primary. It rebooted at 9:40 PM, right in the middle of a mock test with 40,000 students online. The test froze for nine minutes, the support team got over 1,100 complaints, and the company refunded test credits worth about ₹2.6 lakh.

Nobody had been careless in a way anyone could have noticed. The process itself was the problem: a human copying commands by hand at night, 140 times, with no check between steps. Aadhya was asked to make sure it never happened again. The answer was automation, built carefully.

![Map of this topic. A black header node, Automation, points to a dashed box of six parts. What it is, machines do the repeat work. Is it worth it, payback in hours. Levels of automation, from script to system. Safe automation with dry runs, batches and stopping. A real playbook for patching 140 servers. And interview questions, what they really ask.](../images/sre-automation/1796026739832-351984230.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Automation Means in SRE

> 💡 **In one line**
> 
> Automation in SRE means turning repeated operational work into reviewed, tested code that machines run the same way every time, so humans spend their time on judgement instead of typing.

In the previous topic, toil was the problem. Automation is one of the main answers. But SRE automation is not "write a quick script". A script that lives on one laptop and only its author understands is barely better than doing the work by hand, and sometimes it is worse, because it fails faster.

Good automation is software. It lives in Git, gets reviewed, has tests or at least a dry run mode, logs what it did and stops itself when something looks wrong.

---

## 2. Why Automate: More Than Saving Time

Saving hours is the obvious benefit, but Google's SRE book points out several others that often matter more.

| Benefit | What it means | In Aadhya's patching job |
|---|---|---|
| Consistency | The same steps in the same order, every time | No more extra lines in a pasted host list |
| A platform | One tool other teams can reuse and extend | The same playbook later patched the CI fleet |
| Faster repair | Machines react in seconds, not minutes | A failed health check stops the run at once |
| Faster action | Work happens without waiting for a person | Patching can run on a schedule in a quiet window |
| Time savings | Hours returned to the team | 12 engineer hours a month back |

> The real win was not the saved Saturday. It was knowing that the database could never be in the list again.

---

## 3. Levels of Automation

Automation is not on or off. Most teams climb a ladder, and it helps to know which step you are on.

![A ladder of five levels from top to bottom. Level 1, manual: runbook steps typed by hand. Level 2, personal script: lives on one laptop. Level 3, shared tool: in Git, reviewed and reused, in yellow. Level 4, built into the service: owned by the service team, in yellow. Level 5, self managing: no human step needed, shown in black.](../images/sre-automation/1796026740499-350460457.png)

*Each level removes a little more human risk. Most teams aim for level 3 or 4.*

- **Level 1:** a wiki page with commands. Every run depends on someone reading carefully at night.
- **Level 2:** a script in someone's home folder. It works until that person goes on leave.
- **Level 3:** a shared tool in Git, such as an Ansible playbook, that anyone on the team can run and review.
- **Level 4:** the service ships its own automation, like a Kubernetes operator that handles failover for its database.
- **Level 5:** the system needs no human step at all. Kubernetes restarting a crashed pod is a simple example.

---

## 4. Is It Worth Automating?

Not every task deserves automation. A one time migration or a task you do twice a year may cost more to automate than to do by hand. A quick payback calculation keeps the decision honest.

| Task | Hours per month by hand | Hours to automate | Payback |
|---|---|---|---|
| Monthly patching of 140 servers | 12 | 40 | about 3.3 months |
| Cleaning old releases on app servers | 4 | 6 | about 1.5 months |
| Yearly data centre audit report | about 0.7 | 30 | over 3 years, skip |

Payback is only part of the story. Aadhya's patching job had a clear payback, but the stronger reason was risk: one bad manual run had already cost ₹2.6 lakh. When a task is risky, automate it even if the hours alone do not justify it.

> **Note**
> 
> Count maintenance too. A playbook needs updates when the OS version, the app port or the load balancer changes. Add a few hours a quarter to the cost side.

---

## 5. Rules for Safe Automation

Automation multiplies whatever it does. A correct step runs on 140 servers in minutes, and so does a wrong one. These rules keep the damage small when something goes wrong.

| Rule | Why it matters | How it looks in practice |
|---|---|---|
| Dry run by default | You see what will change before it changes | ansible-playbook --check --diff, or a script that needs --apply |
| Small batches | A bad change hits a few servers, not all | serial: "10%" in Ansible |
| Stop on first failure | Problems do not spread to the next batch | max_fail_percentage: 0 |
| Idempotent steps | Running twice gives the same result as once | Use modules that check state before acting |
| One run at a time | Two runs never fight over the same servers | A lock file with flock |
| Log everything | You can answer "what did it change?" | Write to syslog or a central log |
| Narrow targets | Only the intended servers are touched | Inventory groups, never pasted lists |

Here is a small script that shows several of these rules at once. It removes old release folders on an app server but keeps the latest five.

```bash
#!/usr/bin/env bash
set -euo pipefail
releases_dir="${RELEASES_DIR:-/opt/app/releases}"
keep="${KEEP:-5}"
apply=false
[[ "${1:-}" == "--apply" ]] && apply=true

exec 9>/run/lock/clean-releases.lock
flock -n 9 || { echo "another run is in progress, exiting"; exit 0; }

mapfile -t old < <(find "$releases_dir" -mindepth 1 -maxdepth 1 -type d -printf '%T@ %p\n' | sort -rn | tail -n +"$((keep + 1))" | cut -d' ' -f2-)

if [[ ${#old[@]} -eq 0 ]]; then
  echo "nothing to clean, $keep or fewer releases present"
  exit 0
fi

for dir in "${old[@]}"; do
  if $apply; then
    rm -rf -- "$dir"
    logger -t clean-releases "removed $dir"
    echo "removed $dir"
  else
    echo "would remove $dir"
  fi
done
```

*Saved as clean-releases.sh. Without `--apply` it only prints. `flock -n` refuses a second run, and `logger` writes each removal to syslog. It uses GNU find, so run it on Linux.*

```bash
bash clean-releases.sh
bash clean-releases.sh --apply
```

*First a dry run to read the plan, then the real run.*

On an Ubuntu 24.04 app server with seven releases, the dry run printed this; your folder names will differ.

```plaintext
would remove /opt/app/releases/2026-10-28-1412/
would remove /opt/app/releases/2026-10-21-1630/
```

Run it again after `--apply` and it prints *nothing to clean, 5 or fewer releases present*. That is idempotency: the second run changes nothing.

---

## 6. A Real Playbook: Patching 140 Servers

Aadhya replaced the pasted host list with an inventory file. Servers belong to named groups, so the database simply cannot end up in an app server run.

```plaintext
[app_servers]
app-[001:140].internal

[db_servers]
pg-primary.internal
pg-replica.internal
```

*inventory.ini. The range app-[001:140] expands to 140 hostnames.*

The playbook patches 10% of the app servers at a time. Each server leaves the load balancer, gets patched, reboots only if the kernel or a core library changed, and rejoins only after the app reports healthy. The load balancer health check in this setup reads a `ready` file that nginx serves, so removing the file takes the server out of rotation.

```yaml
- name: Patch Ubuntu app servers in safe batches
  hosts: app_servers
  become: true
  serial: "10%"
  max_fail_percentage: 0
  tasks:
    - name: Take the server out of the load balancer
      ansible.builtin.file:
        path: /var/www/health/ready
        state: absent

    - name: Let open connections drain
      ansible.builtin.wait_for:
        timeout: 30

    - name: Upgrade all packages
      ansible.builtin.apt:
        update_cache: true
        upgrade: dist

    - name: Check whether a reboot is required
      ansible.builtin.stat:
        path: /var/run/reboot-required
      register: reboot_flag

    - name: Reboot only when needed
      ansible.builtin.reboot:
        reboot_timeout: 600
      when: reboot_flag.stat.exists

    - name: Wait until the app reports healthy
      ansible.builtin.uri:
        url: http://localhost:8080/actuator/health
        status_code: 200
      register: health
      until: health.status == 200
      retries: 20
      delay: 15

    - name: Put the server back in the load balancer
      ansible.builtin.file:
        path: /var/www/health/ready
        state: touch
        mode: "0644"
```

*patch.yml. `serial` sets the batch size, and `max_fail_percentage: 0` stops the whole run if any server in a batch fails.*

- **hosts: app_servers:** targets only that inventory group. The database group is never touched.
- **serial: "10%":** 140 servers become 10 batches of 14.
- **/var/run/reboot-required:** Ubuntu creates this file when an update needs a reboot, so the playbook skips needless reboots.
- **until, retries, delay:** polls the health endpoint every 15 seconds for up to 5 minutes before giving up.

![A run in two rows. Top row from left to right: dry run first, with check and diff. Take one batch, 14 servers or 10%, in yellow. Patch and reboot, out of the load balancer. Bottom row: health check, does the app answer 200, in yellow. If yes, next batch until all 140 are done, shown in black. If no, stop the whole run and alert a human.](../images/sre-automation/1796026741165-450688772.png)

*Each batch must prove it is healthy before the next one starts.*

Aadhya always starts with a dry run, then runs it for real.

```bash
ansible-playbook -i inventory.ini patch.yml --check --diff
ansible-playbook -i inventory.ini patch.yml
```

*The first command shows what would change without changing anything. Some tasks, like the health check, are skipped or reported as skipped in check mode.*

The end of a real run looks like this. The output is trimmed to three of the 140 hosts; your numbers will differ.

```plaintext
PLAY RECAP *********************************************************************
app-001.internal           : ok=8    changed=4    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
app-002.internal           : ok=7    changed=3    unreachable=0    failed=0    skipped=1    rescued=0    ignored=0
app-140.internal           : ok=8    changed=4    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

app-002 shows *skipped=1* because no reboot was needed there. The servers that rebooted show one more change.

---

## 7. Aadhya's Next Patch Night

The first automated run happened on a Tuesday afternoon instead of a Saturday night, because the batches made it safe during low traffic.

1. **Review:** the playbook went through a pull request, and a second SRE checked the inventory groups.
2. **Dry run:** `--check --diff` listed the packages to upgrade on all 140 app servers and nothing else.
3. **Run:** ten batches of 14 servers, about 9 minutes per batch.
4. **Catch:** in batch 4, app-047 failed its health check because its disk was full. The run stopped before batch 5, so the remaining 84 servers were never touched.
5. **Fix and resume:** Aadhya cleared the disk, then reran the playbook. Already patched servers found nothing to upgrade and needed no reboot, so their batches went quickly.
6. **Result:** total time 1 hour 40 minutes, one engineer watching, zero customer impact.

> 💡 **What changed**
> 
> The commands were almost the same as before. What changed was the guardrails: a fixed list of targets, small batches, a health check between steps and an automatic stop. Automation made patching faster, but the guardrails made it safe.

---

## 8. Common Myths

**✅ Pros**

- Reality: bad automation fails faster and wider than a human, so safety rules matter more.
- Reality: automation needs owners, reviews and updates like any other code.
- Reality: some tasks are too rare or too varied to be worth automating.
- Reality: automation removes repetitive work, and the team moves on to harder problems.

**❌ Cons**

- Myth: any automation is better than doing it by hand.
- Myth: once automated, a task is solved forever.
- Myth: everything should be automated.
- Myth: automation will make SREs unnecessary.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running against all servers at once | One bad change breaks everything together | Use small batches with serial |
| No dry run mode | You only find out what it does after it does it | Make dry run the default and require --apply |
| Scripts on one laptop | Nobody else can run or fix them | Keep automation in Git with reviews |
| Automating before fixing the cause | A broken process now breaks faster | Ask why the task exists first |
| Ignoring failures and continuing | A problem spreads across the fleet | Stop on the first failure and alert |

---

## 10. Interview Questions on This Topic

Interviewers want to know whether you can automate safely, not just whether you can write scripts.

| Question | What a strong answer includes |
|---|---|
| Why automate beyond saving time? | Consistency, faster repair, a reusable platform, less human risk |
| How do you decide what to automate? | Measure toil, compare hours saved to hours to build and maintain, weigh risk |
| What makes automation safe? | Dry run, small batches, stop on failure, idempotency, locks, logging, narrow targets |
| What is idempotency? | Running the same automation twice leaves the system in the same state as running it once |
| Tell me about automation that went wrong | Honest story, what guardrail was missing, what was added |

#### A weak answer and a strong one

> I automate everything with Bash scripts so that nobody has to do anything manually.

> I automate tasks that are frequent or risky, and I build in guardrails. At my last company we patched 140 servers by hand and once rebooted the database by mistake. I wrote an Ansible playbook that targets only the app group, patches 10% at a time, waits for a health check and stops on any failure. It cut patching from 12 engineer hours to under two, and it caught a full disk on one server before it spread.

The strong answer explains when to automate, shows real safety features and gives a concrete result.

---

## 11. Try This Today

You can try all of this for free on your laptop in about 45 minutes.

- **Make two servers:** launch two Ubuntu VMs with Multipass, or use two AWS free tier instances.
- **Install Ansible:** on your laptop with `pipx install --include-deps ansible`.
- **Write an inventory:** put both VMs in an `app_servers` group.
- **Run the playbook:** adapt the patching playbook from section 6, drop the load balancer and health check tasks, set `serial: 1` and run it with `--check --diff` first.
- **Run it twice:** run it again for real and notice how the second run reports far fewer changes.

---

## 12. Key Takeaways

- SRE automation is reviewed code in Git that runs the same way every time, not a quick script on a laptop.
- The benefits go beyond time: consistency, faster repair and less human risk.
- Do a payback check, and automate risky tasks even when the hours alone do not justify it.
- Safe automation uses dry runs, small batches, stop on failure, idempotency, locks and logs.
- Fix the cause of toil first; automate what is left.
- Next up is **Shared Ownership**, which explains how developers and SREs share responsibility for running services in production.
