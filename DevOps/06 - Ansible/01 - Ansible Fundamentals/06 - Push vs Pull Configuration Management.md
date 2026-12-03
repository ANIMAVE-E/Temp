# Push vs Pull Configuration Management

*Ansible › Ansible Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-push-vs-pull-configuration-management

Samar ran infrastructure for a supermarket chain headquartered in Chennai, with 640 stores across Tamil Nadu and Karnataka. Every store had a small Ubuntu server next to the billing counters, connected to head office over a 4G router. Each night at 11 PM a scheduled job at head office pushed the next day's prices and settings to all 640 servers with Ansible.

The trouble was the 4G links. On a normal night about 110 stores, roughly 17%, were unreachable at the exact moment the push reached them. One Friday the chain cut prices on 300 items for a weekend offer. 96 stores missed the push, opened on Saturday with old prices, and the finance team spent a week reconciling about ₹3.1 lakh of price differences. The playbook was fine. The model was wrong for those servers: the push only works if the target is online when you knock.

![Map of this topic. At the top is Push vs Pull. Below it, inside a dashed box, are six parts. First row: push model, the control node starts. Pull model, nodes fetch config. Side by side, timing and network. Second row: ansible-pull setup with cron and Git. Choosing a model, 640 stores. And interview questions, what they ask.](../images/ansible-push-vs-pull-configuration-management/1796031672151-333696041.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Push and Pull Mean

> 💡 **In one line**
> 
> In push configuration management a central control node decides when to run and connects out to every server, while in pull configuration management each server runs on its own schedule, fetches its desired configuration from a central source and applies it to itself.

The difference is about **who starts the run** and **which way the network connection goes**. In push, the control node is the active side. In pull, every managed node is active and the central side just stores the configuration.

Ansible is a push tool by default: you run `ansible-playbook` and it connects to the hosts. Puppet and Chef are pull tools by default: an agent on each node checks in, by default every 30 minutes, and applies whatever the server says it should look like. Ansible also ships a pull mode called `ansible-pull`, which is what this lesson builds towards.

> Push asks: is everyone there right now? Pull asks: whenever you are back, please catch up.

---

## 2. The Push Model in Ansible

![Push flow from top to bottom. An engineer or scheduler runs ansible-playbook at 11 PM. The control node, highlighted in yellow, opens SSH to every store. It splits into two outcomes side by side: online stores, where the change is applied now, and offline stores in grey, marked UNREACHABLE with the change missed. The online path ends in one recap with a clear result per host.](../images/ansible-push-vs-pull-configuration-management/1796031680080-692354159.png)

*Push gives exact timing and one report, but only reaches hosts that are online at that moment.*

This was Samar's nightly job. The playbook itself was simple.

```yaml
- name: Push the nightly store config
  hosts: stores
  become: true
  tasks:
    - name: Write the price sync settings
      ansible.builtin.template:
        src: templates/price-sync.env.j2
        dest: /etc/pos/price-sync.env
        mode: "0640"
```

*A normal push playbook. Nothing in it says push; the model comes from how it is run.*

```bash
ansible-playbook -i stores.ini nightly-push.yml --forks 50
```

For an offline store, the run output and recap look like this; host names and IPs are from Samar's inventory.

```plaintext
fatal: [store-0417]: UNREACHABLE! => {"changed": false, "msg": "Failed to connect to the host via ssh: ssh: connect to host 10.88.4.17 port 22: Connection timed out", "unreachable": true}

PLAY RECAP *********************************************************************
store-0416                 : ok=2    changed=1    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
store-0417                 : ok=0    changed=0    unreachable=1    failed=0    skipped=0    rescued=0    ignored=0
```

Push has real strengths. You choose the exact moment of change, which matters for a database migration or a release window. You see every host's result in one place. And the managed nodes need no scheduler or Git access, only SSH. The weakness is equally clear: a host that is down at run time is simply skipped until someone runs the play again.

---

## 3. The Pull Model and ansible-pull

`ansible-pull` flips the direction. It runs *on the managed node itself*. It clones or updates a Git repository, then runs a playbook from that repository against localhost with the local connection, so no SSH is involved at all.

![Pull flow from top to bottom on one store server. cron fires every 15 minutes. A random sleep of up to 120 seconds follows. git fetch updates the config repo on the main branch, highlighted in yellow. Then the check: repo changed? With the -o flag it quits if not, highlighted in yellow. If it changed, local.yml runs with the local connection. The result is a store that matches Git, even after being offline.](../images/ansible-push-vs-pull-configuration-management/1796031684938-21675930.png)

*Each node pulls on its own timer, so a node that was offline simply catches up on its next run.*

```bash
ansible-pull \
  -U https://git.example.com/retail/store-config.git \
  -C main \
  -d /var/lib/ansible-pull \
  -o \
  -s 120 \
  local.yml
```

*Run as root on the store server, usually from cron or a systemd timer.*

- **-U:** the URL of the repository that holds the playbooks.
- **-C:** the branch, tag or commit to check out.
- **-d:** where to keep the checkout on the node.
- **-o:** only run the playbook if the repository changed since the last pull, which saves CPU on quiet days.
- **-s 120:** sleep a random 0 to 120 seconds first, so 640 stores do not all hit the Git server in the same second.
- **local.yml:** the playbook to run. If you leave it out, ansible-pull looks for a playbook named after the host's FQDN, then its short host name, then `local.yml`.

---

## 4. Push and Pull Side by Side

|  | Push (ansible-playbook) | Pull (ansible-pull, Puppet, Chef) |
|---|---|---|
| Who starts the run | Control node, a person or a scheduler | Each node on its own timer |
| Network direction | Control node to every node over SSH | Every node to Git or a config server |
| Timing | Exact, you choose the moment | Spread out, within one interval |
| Offline nodes | Skipped and marked unreachable | Catch up on the next run |
| Firewall shape | Inbound SSH to every node | Only outbound HTTPS or SSH from nodes |
| Seeing results | One recap on the control node | Logs on each node unless you report centrally |
| What nodes need | SSH and Python | Ansible, Git and credentials to read the repo |
| Best for | Releases, migrations, ordered rollouts | Large or flaky fleets, laptops, edge sites, autoscaling |

> **Note**
> 
> Pull mode costs something: every node now needs `ansible-core` and Git installed, plus read access to the repository. That is close to running an agent, which is the trade off you accept to gain self healing on unreliable networks.

---

## 5. Setting Up ansible-pull on a Fleet

The neat trick is that Samar used a *push* playbook once to set up *pull* everywhere. It ran during a week of good connectivity, and repeated runs were harmless because every task is idempotent.

```yaml
- name: Set up ansible-pull on store servers
  hosts: stores
  become: true
  tasks:
    - name: Install ansible-core and git
      ansible.builtin.apt:
        name:
          - ansible-core
          - git
        state: present
        update_cache: true

    - name: Run ansible-pull every 15 minutes
      ansible.builtin.cron:
        name: ansible-pull
        user: root
        minute: "*/15"
        job: >-
          ansible-pull -U https://git.example.com/retail/store-config.git
          -C main -d /var/lib/ansible-pull -o -s 120 local.yml
          >> /var/log/ansible-pull.log 2>&1
```

*The cron module writes a named entry, so running this playbook again never adds a duplicate line.*

The repository holds the playbook the stores run on themselves.

```yaml
- name: Store server baseline
  hosts: localhost
  vars_files:
    - vars/prices.yml
  tasks:
    - name: Write the price sync settings
      ansible.builtin.template:
        src: templates/price-sync.env.j2
        dest: /etc/pos/price-sync.env
        owner: root
        group: pos
        mode: "0640"
      notify: Restart price sync

    - name: Keep the price sync service running
      ansible.builtin.service:
        name: price-sync
        state: started
        enabled: true

  handlers:
    - name: Restart price sync
      ansible.builtin.service:
        name: price-sync
        state: restarted
```

*`local.yml` targets localhost. ansible-pull runs it with `-c local`, so there is no SSH and no become needed when cron runs it as root.*

When a price change lands in Git, the next run in `/var/log/ansible-pull.log` on a store looks like this, trimmed; your hashes and times will differ.

```plaintext
Starting Ansible Pull at 2026-11-28 21:30:01
/usr/bin/ansible-pull -U https://git.example.com/retail/store-config.git -C main -d /var/lib/ansible-pull -o -s 120 local.yml
Sleeping for 74 seconds...
localhost | CHANGED => {
    "after": "c41f9e2b7d0a",
    "before": "8a0d3b71e5f4",
    "changed": true
}

PLAY RECAP *********************************************************************
localhost                  : ok=4    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

On quiet runs with no new commit, `-o` stops early and the log simply says `Repository has not changed, quitting`.

---

## 6. Choosing Between Push and Pull

| Situation | Better fit | Why |
|---|---|---|
| Coordinated release at 2 AM across 30 servers | Push | Exact timing, ordered batches, one recap |
| Hundreds of edge sites on mobile data | Pull | Offline sites catch up by themselves |
| Autoscaling instances that appear at any time | Pull, or push from a launch hook | New nodes configure themselves at boot |
| Nodes behind NAT with no inbound SSH | Pull | Only outbound connections are needed |
| Strict audit of every change in one report | Push, or pull with central reporting | Results land in one place |

> 💡 **Most real teams run both**
> 
> Push for things that need exact timing and ordering, such as releases and database changes. Pull for keeping a large, scattered fleet in its baseline state. Scheduled push runs from cron, a CI pipeline or AWX also give regular drift correction without installing Ansible on every node.

Note that a scheduled push is still push. If the host is offline at 11 PM, it is still skipped. Scheduling fixes the *who presses the button* problem, not the *who is online* problem.

---

## 7. Samar's Stores, Replayed Properly

1. **Split the fleet:** head office servers stay on push; the 640 store servers move to pull.
2. **Create the repo:** `store-config` holds `local.yml`, templates and `vars/prices.yml`, with pull requests for every change.
3. **Bootstrap once:** the push playbook installs ansible-core, Git and the cron entry on every reachable store, and is rerun nightly until all 640 report ok.
4. **Ship a price change:** merge to main at 9:15 PM; stores pick it up within about 17 minutes.
5. **Watch for silence:** each run updates a timestamp the monitoring system reads, so a store that has not pulled for 2 hours raises an alert.
6. **Use push when timing matters:** a billing software release still goes out by push, in batches of 50 with `serial`.

At the next weekend offer, 638 of 640 stores had the new prices within two hours, including 104 that came online late. The two left were flagged by the missing check in, and both turned out to have dead routers. Price differences that weekend: zero.

---

## 8. Common Myths

**✅ Pros**

- Reality: Ansible pushes by default but ships ansible-pull for a true pull model.
- Reality: a scheduled push still skips hosts that are offline at that moment.
- Reality: each model has a natural fit, and many teams use both.
- Reality: pull nodes still need ansible-core, Git and repo credentials.

**❌ Cons**

- Myth: Ansible can only push.
- Myth: putting ansible-playbook in cron turns it into a pull model.
- Myth: pull is always better because it self heals.
- Myth: ansible-pull needs nothing installed on the node.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pushing to flaky edge sites and ignoring unreachable | Some sites silently run old config | Use pull, or rerun push for unreachable hosts |
| Running ansible-pull without -s on a big fleet | Hundreds of clones hit Git at the same second | Add a random sleep with -s |
| Pointing pull at a branch everyone pushes to | A bad commit reaches every node in 15 minutes | Protect main and require reviews |
| No reporting from pull nodes | Nobody notices a node that stopped pulling | Alert on the last successful run time |
| Using pull for ordered releases | Nodes change at random times within the interval | Use push with serial for releases |

---

## 10. Interview Questions on This Topic

This comes up whenever Ansible is compared with Puppet or Chef.

| Question | What a strong answer includes |
|---|---|
| What is the difference between push and pull? | Who starts the run, network direction, timing and offline behaviour |
| Is Ansible push or pull? | Push by default with ansible-playbook; ansible-pull gives a pull mode |
| How does ansible-pull work? | Runs on the node, clones Git, runs local.yml with the local connection, often from cron |
| When would you choose pull? | Large or flaky fleets, NAT, autoscaling, edge sites |
| What is the main downside of pull? | Tools on every node, harder central reporting, less control over exact timing |

#### A weak answer and a strong one

> Ansible is push based and Puppet is pull based. Push is faster.

> In push, a control node decides when to run and connects to every node, which gives exact timing and one recap but skips offline hosts. In pull, each node fetches its config on a timer and catches up after outages. Ansible pushes by default but has ansible-pull. For 640 retail stores on 4G, I moved stores to ansible-pull every 15 minutes with a random sleep and kept push for releases.

The strong answer explains the trade off instead of declaring a winner, and shows the candidate has picked a model for a real reason.

---

## 11. Try This Today

Try both models on one free machine in about 30 minutes.

- **Get a node:** run `multipass launch --name edge1` or start a free tier Ubuntu instance.
- **Make a repo:** create a public GitHub repository with a `local.yml` that installs `htop` on localhost.
- **Pull it:** on the node, `sudo apt install -y ansible-core git`, then `sudo ansible-pull -U YOUR_REPO_URL local.yml`.
- **Add -o:** run it again with `-o` and see it quit because nothing changed. Then commit a change and watch it run.
- **Compare with push:** from your laptop, run the same tasks with `ansible-playbook` against the node's IP and note who started each run.

---

## 12. Key Takeaways

- Push means the control node starts the run and connects out; pull means each node fetches its own config on a schedule.
- Ansible pushes by default; ansible-pull runs on the node, clones Git and applies local.yml locally.
- Push gives exact timing and one recap but skips hosts that are offline at run time.
- Pull self heals on flaky networks but needs tools on every node and central reporting.
- Use -o and -s with ansible-pull, protect the branch it reads, and alert when a node stops checking in.
- Next up is **Ansible Use Cases**, which walks through the real jobs teams use Ansible for, from server setup and patching to app deployment and network automation.
