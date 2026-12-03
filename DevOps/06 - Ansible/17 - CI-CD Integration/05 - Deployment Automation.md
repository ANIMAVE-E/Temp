# Deployment Automation

*Ansible › CI/CD Integration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-deployment-automation

Saanvi was a platform engineer at an online pharmacy in Hyderabad. The order API ran on 12 EC2 instances in the AWS Mumbai region, behind an Application Load Balancer. Releases happened once a week, on Tuesday at 11 PM, and followed a 23 step checklist in a shared document. Two engineers stayed up for about 2 hours each time, copying files, restarting services and clicking around the AWS console.

One Tuesday the new release had a wrong database pool setting. The checklist said to restart all 12 servers together, so all 12 came up broken at the same moment. Around 18,000 customers trying to reorder medicines saw errors, and it took 47 minutes to roll back server by server by hand, because nobody had written down which folder held the old version.

The playbooks already existed from earlier modules. What was missing was a deploy that changes a few servers at a time, checks each one, and undoes itself when something is wrong. This lesson builds exactly that, and ties together everything from this module.

![Map of this topic. At the top is Deployment Automation. Below it are six parts: rolling deploys, a few servers at a time. Automatic rollback with block and rescue. Release layout, with releases and a symlink. Saanvi's Tuesday night, from 2 hours to 14 minutes. Pipeline wiring: tag, click, deploy. And interview questions, what they really ask.](../images/ansible-deployment-automation/1796032892656-678652608.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Deployment Automation Means

> 💡 **In one line**
> 
> Deployment automation is a repeatable, hands off path from a tagged release to production, where a pipeline runs a playbook that updates servers in small batches, checks each one, and rolls back by itself when a check fails.

You have already seen the pieces: playbooks, handlers, `serial`, `block` and `rescue`, CI secrets, exit codes. Deployment automation is the point where they stop being separate features and become one dependable process. The goal is boring deploys: same steps every time, on any day, with nobody copying commands from a document at midnight.

---

## 2. Choosing a Deployment Strategy

| Strategy | How it works | Downtime risk | Good fit |
|---|---|---|---|
| All at once | Update every server together | High: one bad release hits everyone | Dev and test environments |
| Rolling | Update a batch, check it, move on | Low: only one batch at risk | Most stateless APIs on VMs |
| Blue green | Build a full new set, switch traffic | Very low, but needs double capacity | Big releases, strict uptime |
| Canary | Send a small share of traffic to the new version first | Very low, needs traffic splitting | High traffic products with good metrics |

Saanvi picked a rolling deploy with a canary flavour: the first batch is a single server. If that one server fails its health check, 11 servers never get touched. Ansible supports this directly with `serial`.

---

## 3. The Release Layout That Makes Rollback Cheap

Instead of copying new files over old ones, each release gets its own folder, and a symlink called `current` points at the live one. The systemd unit runs `/opt/pharmacy-api/current/bin/pharmacy-api`, so switching versions is just moving the symlink and restarting.

```bash
ls -l /opt/pharmacy-api
ls /opt/pharmacy-api/releases
```

*Run on one of the API servers after a deploy.*

```plaintext
total 8
lrwxrwxrwx 1 root     root       34 Nov 24 23:06 current -> /opt/pharmacy-api/releases/v4.19.0
drwxr-xr-x 7 pharmacy pharmacy 4096 Nov 24 23:05 releases
drwxr-xr-x 4 pharmacy pharmacy 4096 Oct  2 11:40 shared
v4.15.1  v4.16.0  v4.17.3  v4.18.2  v4.19.0
```

*Output on an Ubuntu 24.04 server. Your dates and versions will differ.*

- **releases/:** one folder per version, so the previous one is always on disk.
- **current:** the symlink the service runs from. Rollback is one symlink change and a restart, which takes seconds.
- **shared/:** logs and uploaded files that must survive across releases.

---

## 4. The Rolling Deploy Playbook

Each server goes through the same cycle: leave the load balancer, drain, switch, check, and come back.

![Per server cycle in two rows. First row: deregister, leave the target group. Drain, wait for open requests. Switch release, highlighted, move the symlink and restart the service. Second row: health check, /healthz returns 200. Register, back in the target group. Next batch, 1, then 3, then 6.](../images/ansible-deployment-automation/1796032893924-826542221.png)

*The load balancer never sends traffic to a server while it changes.*

```yaml
- name: Rolling deploy of the pharmacy API
  hosts: api
  become: true
  serial:
    - 1
    - "25%"
    - "50%"
  max_fail_percentage: 0
  vars:
    app_root: /opt/pharmacy-api
    release_dir: "{{ app_root }}/releases/{{ app_version }}"
    artifact_url: "https://artifacts.internal.example/pharmacy-api/{{ app_version }}.tar.gz"
    health_url: "http://127.0.0.1:8080/healthz"

  pre_tasks:
    - name: Require an app_version
      ansible.builtin.assert:
        that: app_version is defined and app_version | length > 0
        quiet: true

    - name: Take the host out of the target group
      ansible.builtin.command: >
        aws elbv2 deregister-targets --target-group-arn {{ tg_arn }}
        --targets Id={{ instance_id }}
      delegate_to: localhost
      become: false
      changed_when: true

    - name: Wait until connections have drained
      ansible.builtin.command: >
        aws elbv2 wait target-deregistered --target-group-arn {{ tg_arn }}
        --targets Id={{ instance_id }}
      delegate_to: localhost
      become: false
      changed_when: false

  tasks:
    - name: Remember the current release
      ansible.builtin.stat:
        path: "{{ app_root }}/current"
      register: current_link

    - name: Deploy, check and roll back if unhealthy
      block:
        - name: Create the release directory
          ansible.builtin.file:
            path: "{{ release_dir }}"
            state: directory
            owner: pharmacy
            group: pharmacy
            mode: "0755"

        - name: Download and unpack the release
          ansible.builtin.unarchive:
            src: "{{ artifact_url }}"
            dest: "{{ release_dir }}"
            remote_src: true
            owner: pharmacy
            group: pharmacy
            creates: "{{ release_dir }}/bin"

        - name: Point current at the new release
          ansible.builtin.file:
            src: "{{ release_dir }}"
            dest: "{{ app_root }}/current"
            state: link
            force: true

        - name: Restart the service
          ansible.builtin.systemd_service:
            name: pharmacy-api
            state: restarted

        - name: Wait for the health check
          ansible.builtin.uri:
            url: "{{ health_url }}"
            status_code: 200
          register: health
          until: health.status == 200
          retries: 12
          delay: 5

      rescue:
        - name: Point current back at the previous release
          ansible.builtin.file:
            src: "{{ current_link.stat.lnk_source }}"
            dest: "{{ app_root }}/current"
            state: link
            force: true
          when: current_link.stat.islnk | default(false)

        - name: Restart the previous release
          ansible.builtin.systemd_service:
            name: pharmacy-api
            state: restarted

        - name: Put the old release back behind the load balancer
          ansible.builtin.command: >
            aws elbv2 register-targets --target-group-arn {{ tg_arn }}
            --targets Id={{ instance_id }}
          delegate_to: localhost
          become: false
          changed_when: true

        - name: Stop the rollout
          ansible.builtin.fail:
            msg: "{{ app_version }} failed its health check on {{ inventory_hostname }} and was rolled back"

  post_tasks:
    - name: Add the host back to the target group
      ansible.builtin.command: >
        aws elbv2 register-targets --target-group-arn {{ tg_arn }}
        --targets Id={{ instance_id }}
      delegate_to: localhost
      become: false
      changed_when: true

    - name: Wait until the load balancer marks it healthy
      ansible.builtin.command: >
        aws elbv2 wait target-in-service --target-group-arn {{ tg_arn }}
        --targets Id={{ instance_id }}
      delegate_to: localhost
      become: false
      changed_when: false
```

*deploy.yml. The AWS commands run on the CI runner through delegate_to: localhost.*

- **serial: [1, "25%", "50%"]:** with 12 servers the batches are 1, then 3, then 6, then the last 2. Ansible prints a new PLAY header for each batch.
- **max_fail_percentage: 0:** any failed host stops the whole play, so later batches never start.
- **aws elbv2 deregister-targets:** takes the instance out of the target group. The `wait target-deregistered` command then blocks until open connections have drained.
- **stat on current:** remembers which release was live, so the rescue knows where to go back.
- **uri with until:** polls `/healthz` up to 12 times, 5 seconds apart, so a slow start gets about a minute.
- **changed_when:** `command` tasks always report changed, so the waits are marked `false` to keep the recap honest. ansible-lint flags commands without it.

---

## 5. Automatic Rollback with block and rescue

If any task in the `block` fails, Ansible jumps to `rescue` for that host. The rescue puts the old symlink back, restarts, re-registers the old release with the load balancer, and then deliberately fails. That last step matters: a host that was rescued counts as rescued, not failed, so without the `fail` task the rollout would carry on to the next batch.

![Rollback decision, top to bottom. Health check, 12 tries 5 seconds apart, highlighted. If healthy, post_tasks register the host, and the next host or batch repeats the same cycle. If still failing, the rescue section starts. Roll back: symlink to the old release and restart. Re-register: the old release serves traffic again. Stop the rollout: a fail task, so the pipeline goes red.](../images/ansible-deployment-automation/1796032895137-425211915.png)

*A bad release costs one server for about a minute, not the whole fleet.*

This is what the bad Tuesday release looks like now. The output is trimmed, from ansible-core 2.21 on the CI runner.

```plaintext
TASK [Wait for the health check] ***********************************************
FAILED - RETRYING: [api-01]: Wait for the health check (11 retries left).
FAILED - RETRYING: [api-01]: Wait for the health check (10 retries left).
...
FAILED - RETRYING: [api-01]: Wait for the health check (0 retries left).
fatal: [api-01]: FAILED! => {"attempts": 12, "changed": false, "msg": "Status code was -1 and not [200]: Request failed: <urlopen error [Errno 111] Connection refused>", "status": -1, "url": "http://127.0.0.1:8080/healthz"}

TASK [Point current back at the previous release] ******************************
changed: [api-01]

TASK [Restart the previous release] ********************************************
changed: [api-01]

TASK [Put the old release back behind the load balancer] ***********************
changed: [api-01 -> localhost]

TASK [Stop the rollout] ********************************************************
fatal: [api-01]: FAILED! => {"changed": false, "msg": "v4.19.0 failed its health check on api-01 and was rolled back"}

NO MORE HOSTS LEFT *************************************************************

PLAY RECAP *********************************************************************
api-01                     : ok=12   changed=8    unreachable=0    failed=1    skipped=0    rescued=1    ignored=0
```

Only `api-01` appears in the recap. The other 11 servers were never touched, and the load balancer kept sending all traffic to them while `api-01` was out of the target group.

---

## 6. Wiring It Into the Pipeline

Saanvi's team uses GitLab, so production deploys start from a version tag such as `v4.19.0` and wait for a click, using the same patterns as the GitLab CI topic.

```yaml
deploy_production:
  stage: deploy
  image: registry.gitlab.com/pharmacy-platform/ansible-image:2.21.6
  tags:
    - deploy-vpc
  resource_group: production
  environment:
    name: production
  script:
    - chmod 600 "$PROD_SSH_KEY"
    - >
      ansible-playbook -i inventories/production/hosts.ini deploy.yml
      --private-key "$PROD_SSH_KEY"
      -e "app_version=$CI_COMMIT_TAG"
  rules:
    - if: $CI_COMMIT_TAG =~ /^v\d+\.\d+\.\d+$/
      when: manual
```

*The production job in .gitlab-ci.yml. The runner image also has the AWS CLI installed.*

```plaintext
[api]
api-01 ansible_host=10.20.1.11 instance_id=i-0a1b2c3d4e5f60001
api-02 ansible_host=10.20.1.12 instance_id=i-0a1b2c3d4e5f60002

[api:vars]
ansible_user=deploy
tg_arn=arn:aws:elasticloadbalancing:ap-south-1:111122223333:targetgroup/pharmacy-api/6d0ecf831eec9f09
```

*inventories/production/hosts.ini, trimmed to two of the twelve servers.*

- **AWS access:** the runner is an EC2 instance whose IAM role allows only `elasticloadbalancing:RegisterTargets`, `DeregisterTargets` and `DescribeTargetHealth`. No access keys are stored in GitLab.
- **resource_group:** two releases can never roll out at the same time.
- **Deregistration delay:** a target group waits 300 seconds by default before finishing deregistration. The order API's requests take under a second, so Saanvi set it to 30 seconds with `aws elbv2 modify-target-group-attributes` and the attribute `deregistration_delay.timeout_seconds`.
- **Full rollback:** to undo a release that passed health checks but has a business bug, run the same job with an older tag. The old release folder is still on disk, so it takes minutes.

---

## 7. Saanvi's Tuesday Night, Replayed

1. **Tag:** a release manager pushes `v4.19.0` after the merge request is approved.
2. **Build:** the pipeline builds the tarball and uploads it to the internal artifact store.
3. **Click:** the on call engineer clicks `deploy_production`.
4. **Canary:** one server deregisters, switches, passes `/healthz` and rejoins.
5. **Batches:** 3, then 6, then the last 2 follow the same cycle.
6. **Done:** the job turns green and the Environments page records who deployed which tag.

```plaintext
PLAY [Rolling deploy of the pharmacy API] **************************************
...
PLAY [Rolling deploy of the pharmacy API] **************************************
...
PLAY [Rolling deploy of the pharmacy API] **************************************
...
PLAY [Rolling deploy of the pharmacy API] **************************************
...
PLAY RECAP *********************************************************************
api-01                     : ok=12   changed=6    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
api-02                     : ok=12   changed=6    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
...
api-12                     : ok=12   changed=6    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0

Job succeeded
```

*A trimmed successful run. Four PLAY headers, one per batch.*

The whole rollout now takes about 14 minutes, during office hours, with one engineer watching instead of two staying up. Three weeks later a release with another bad config reached the canary server, failed its health check, and rolled itself back in about 70 seconds. Customers saw nothing, and the team fixed the config the next morning instead of at midnight.

> 💡 **What changed**
> 
> The servers, the app and even most of the playbook stayed the same. What changed was the order of operations: one server first, out of the load balancer while it changes, a real health check, and a rollback that runs without anyone deciding to start it.

---

## 8. Common Myths

**✅ Pros**

- Reality: rolling deploys with a load balancer give zero downtime on ordinary VMs.
- Reality: rollback is a tested code path in the playbook, run on every failure.
- Reality: a manual click before production is fine; the steps after the click are automated.
- Reality: the health check must test what users need, such as the database connection, not just that a port is open.

**❌ Cons**

- Myth: zero downtime deploys need Kubernetes.
- Myth: rollback is something you plan to write after the first big incident.
- Myth: automation means no human ever approves a release.
- Myth: if the process starts, the release is healthy.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Restarting servers while they take traffic | Users get errors during every deploy | Deregister, drain, then switch |
| Rescue without a final fail task | The host counts as rescued and the rollout continues | End rescue with `ansible.builtin.fail` |
| Forgetting to re-register in rescue | The rolled back server stays out of the load balancer | Register the old release before failing |
| Copying files over the live release | No clean previous version to go back to | Use release folders and a current symlink |
| Health check that only tests the port | A broken app that listens still passes | Check a `/healthz` that touches dependencies |
| Keeping every release forever | The disk fills up after months of deploys | Delete all but the last five releases |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you do zero downtime deploys with Ansible? | serial batches, deregister and drain, health check, re-register |
| How does automatic rollback work? | block and rescue, previous release from stat, re-register, then fail to stop |
| What does max_fail_percentage do? | Stops the play when failures in a batch exceed the limit; 0 means any failure |
| Rolling or blue green? | Rolling saves capacity; blue green switches all at once and needs double servers |
| How do you roll back a release that passed checks? | Re-run the deploy with the previous tag; old folders stay on disk |

#### A weak answer and a strong one

> We run the playbook on all servers and if something breaks we deploy the old version again.

> We tag a release and click deploy in GitLab. The playbook uses serial 1, 25% and 50%, so a canary goes first. Each host leaves the ALB target group, drains, switches a current symlink and must pass /healthz within a minute. A block and rescue rolls back the symlink, re-registers the host and then fails, and max_fail_percentage 0 stops the rollout. Last month that caught a bad config on one server in about 70 seconds.

The strong answer walks through the mechanism in order and ends with real evidence that it works.

---

## 11. Try This Today

You can practise the whole pattern on your laptop with Ansible and no cloud account.

- **Set up:** create an inventory of 6 hosts, all with `ansible_connection=local`, and a scratch folder with `releases/v1`, `releases/v2` and a `current` symlink to v1.
- **Fake a service:** run `python3 -m http.server 8080` in a folder that contains a file named `healthz`.
- **Write the play:** use `serial: [1, "50%"]`, `max_fail_percentage: 0`, a symlink switch and a `uri` check with `until`, inside block and rescue.
- **Break it:** stop the HTTP server and run again. Watch the retries, the rescue moving the symlink back, and the play stopping after the first host.

---

## 12. Key Takeaways

- Deployment automation turns a checklist into a playbook a pipeline runs the same way every time.
- serial with a first batch of 1 gives you a canary; max_fail_percentage: 0 stops on the first failure.
- Take each server out of the load balancer, drain, switch, health check, then put it back.
- Release folders plus a current symlink make rollback a few seconds of work.
- block and rescue must roll back, re-register and then fail, or the rollout carries on.
- Next up is **Verbose Mode (-v, -vv, -vvv)**, which opens the troubleshooting module and shows how to see exactly what Ansible is doing when a run goes wrong.
