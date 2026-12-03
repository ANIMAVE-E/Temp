# Deploy Applications

*Ansible › Ansible with AWS (Concept)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-deploy-applications

Harsh was a DevOps engineer at a bus and train ticket booking company in Jaipur. The booking API, a Spring Boot service, ran on 8 EC2 instances behind an Application Load Balancer. Sunday evening is the busiest time of the week, because people book their Monday travel, and that is exactly when a pricing fix had to go out.

The old deploy was a shell loop that copied the new jar to all 8 servers and restarted them together. The service needs about 70 seconds to start, so for nearly 4 minutes the load balancer had no healthy targets and returned 502 and 503 errors. About 1,100 booking attempts failed. Then it got worse: the new release had a wrong database pool setting, and putting the old jar back by hand on each server took another 25 minutes. The team already configured these servers with Ansible. Harsh decided the deploy should be an Ansible playbook too, one that could never take all 8 servers down at once.

![Map of this topic. At the top is a black header node, Deploy Applications, pointing to a dashed box with six parts. Rolling with serial, a few servers at a time. Release layout, releases and a symlink. Load balancer drain, elb_target out and in. Health gates, uri until 200. Rollback, the same playbook with the old version. And Harsh's Sunday release, 8 servers and 0 errors.](../images/ansible-deploy-applications/1796032784192-582404057.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Deploying an Application With Ansible Means

> 💡 **In one line**
> 
> Deploying with Ansible means a playbook that puts a specific, versioned build on your servers in small batches, takes each server out of traffic while it changes, proves it is healthy, and only then moves on to the next batch.

The previous two topics created EC2 instances and configured them with Java, a deploy user and a systemd unit. Deployment is the part that runs again and again, every release, often several times a week. That makes two things matter more than anything else: users must not notice, and a bad release must be easy to undo.

Nothing here needs new Ansible concepts. It combines `serial`, handlers, `delegate_to`, `until` retries and two AWS modules into one careful sequence.

---

## 2. The Release Layout on Each Server

Never overwrite the running jar in place. Give every release its own folder and point a symlink at the live one.

```bash
tree -L 2 /opt/booking-api
```

*Run on one of Harsh's servers after a few releases. Install tree with apt if it is missing.*

```plaintext
/opt/booking-api
├── current -> /opt/booking-api/releases/1.8.4
└── releases
    ├── 1.8.2
    ├── 1.8.3
    └── 1.8.4

5 directories, 0 files
```

- **releases/VERSION:** each release lives in its own folder, so the previous one is still on disk.
- **current:** the systemd unit starts `/opt/booking-api/current/booking-api.jar`, so it never needs editing.
- **Switching:** changing the symlink is a single quick step, and rolling back is the same step pointing at the older folder.

---

## 3. Rolling Deployment With serial

By default Ansible runs each task on all hosts before moving to the next task. For a restart, that is exactly Harsh's outage. The play keyword `serial` changes this: the whole play runs on one batch of hosts, start to finish, before the next batch begins.

| Approach | How it is written | Capacity while deploying | If the release is bad |
|---|---|---|---|
| All at once | No serial | Zero during restarts | Every server is broken |
| Fixed batches | serial: 2 | 6 of 8 serving | Only the first batch is hit |
| Growing batches | serial: [1, "25%", "50%"] | Starts with a single canary | One server is hit |
| Blue green | New instances, then switch the listener | Full | Switch back to the old set |

Inside each batch, every server goes through the same six steps:

![One batch of a rolling deploy, in two rows. First row: deregister, leaving the target group, highlighted in yellow. Then connections drain during a 30 second delay. Then the new release, jar plus symlink. Second row: restart the service with the handler flushed now. Then the health check, /actuator/health returns 200, highlighted in yellow. Then the black final step, register again and wait until healthy.](../images/ansible-deploy-applications/1796032785088-18612583.png)

*Traffic leaves before anything changes, and returns only after the app proves it is healthy.*

Pair `serial` with `max_fail_percentage: 0`. Without it, if one server in a batch fails and the other succeeds, Ansible carries on to the next batch. With it, any failure stops the whole play.

---

## 4. The Deploy Playbook

This is Harsh's `deploy.yml`. The hosts come from the aws_ec2 inventory group `role_api`, which also provides the `instance_id` variable for each host.

```yaml
---
- name: Rolling deploy of the booking API
  hosts: role_api
  gather_facts: false
  become: true
  serial: 2
  max_fail_percentage: 0
  vars:
    app_name: booking-api
    app_port: 8080
    artifact_bucket: yatra-releases-ap-south-1
    target_group: booking-api-tg
    release_dir: "/opt/{{ app_name }}/releases/{{ app_version }}"
  pre_tasks:
    - name: Fail early if no version was given
      ansible.builtin.assert:
        that: app_version is defined
        fail_msg: Pass the release with -e app_version=1.8.4
        quiet: true

    - name: Take the instance out of the target group
      community.aws.elb_target:
        target_group_name: "{{ target_group }}"
        target_id: "{{ instance_id }}"
        target_port: "{{ app_port }}"
        state: absent
        target_status: unused
        target_status_timeout: 120
        region: ap-south-1
      delegate_to: localhost
      become: false

  tasks:
    - name: Create the release directory
      ansible.builtin.file:
        path: "{{ release_dir }}"
        state: directory
        owner: deploy
        group: deploy
        mode: "0755"

    - name: Download the release jar from S3
      amazon.aws.s3_object:
        bucket: "{{ artifact_bucket }}"
        object: "{{ app_name }}/{{ app_version }}/{{ app_name }}.jar"
        dest: "{{ release_dir }}/{{ app_name }}.jar"
        mode: get
        region: ap-south-1

    - name: Point current at the new release
      ansible.builtin.file:
        src: "{{ release_dir }}"
        dest: "/opt/{{ app_name }}/current"
        state: link
      notify: Restart the API

    - name: Restart now if the release changed
      ansible.builtin.meta: flush_handlers

    - name: Wait until the app reports healthy
      ansible.builtin.uri:
        url: "http://127.0.0.1:{{ app_port }}/actuator/health"
        status_code: 200
      register: health
      until: health.status == 200
      retries: 30
      delay: 5

  post_tasks:
    - name: Put the instance back in the target group
      community.aws.elb_target:
        target_group_name: "{{ target_group }}"
        target_id: "{{ instance_id }}"
        target_port: "{{ app_port }}"
        state: present
        target_status: healthy
        target_status_timeout: 180
        region: ap-south-1
      delegate_to: localhost
      become: false

  handlers:
    - name: Restart the API
      ansible.builtin.systemd_service:
        name: "{{ app_name }}"
        state: restarted
```

*deploy.yml: a rolling deploy in batches of 2 behind an ALB target group.*

#### What each part does

- **assert:** stops before touching anything if someone forgets `-e app_version`.
- **community.aws.elb_target, state: absent:** deregisters the instance and waits until its status is `unused`. The target group's deregistration delay is 300 seconds by default; Harsh set it to 30 seconds, so the 120 second timeout is enough.
- **delegate_to: localhost and become: false:** AWS API calls run on the control node with its credentials, not on the app server, and need no sudo.
- **amazon.aws.s3_object:** runs on the instance and downloads the versioned jar. The instance role allows `s3:GetObject` on the bucket, and the configure playbook installed `python3-boto3`.
- **notify and meta: flush_handlers:** the restart happens straight away when the symlink changed, so the health check tests the new code.
- **uri with until:** checks Spring Boot's health endpoint every 5 seconds, up to 30 times. If it never returns 200, the host fails and the play stops.
- **elb_target, state: present:** registers the instance again and waits until the load balancer itself reports it `healthy`.

> **Note**
> 
> Artifacts come from S3 by version, built once by CI. Building on each server or pulling from a branch means two servers can end up running different code under the same version number.

---

## 5. Running It and Reading the Output

```bash
ansible-playbook -i aws_ec2.yml deploy.yml -e app_version=1.8.4
```

*Run from the CI runner, which has an IAM role allowed to change the target group.*

The output below is the first batch of a real looking run; your instance IDs will differ. Notice the PLAY banner. With `serial`, it prints once per batch, so you will see it four times for 8 servers.

```plaintext
PLAY [Rolling deploy of the booking API] ******************************************

TASK [Fail early if no version was given] *****************************************
ok: [i-0a91c3e5f7b2d4068]
ok: [i-03f6b8d1a9c2e5704]

TASK [Take the instance out of the target group] **********************************
changed: [i-0a91c3e5f7b2d4068 -> localhost]
changed: [i-03f6b8d1a9c2e5704 -> localhost]

TASK [Create the release directory] ***********************************************
changed: [i-0a91c3e5f7b2d4068]
changed: [i-03f6b8d1a9c2e5704]

TASK [Download the release jar from S3] *******************************************
changed: [i-0a91c3e5f7b2d4068]
changed: [i-03f6b8d1a9c2e5704]

TASK [Point current at the new release] *******************************************
changed: [i-0a91c3e5f7b2d4068]
changed: [i-03f6b8d1a9c2e5704]

RUNNING HANDLER [Restart the API] *************************************************
changed: [i-0a91c3e5f7b2d4068]
changed: [i-03f6b8d1a9c2e5704]

TASK [Wait until the app reports healthy] *****************************************
FAILED - RETRYING: [i-0a91c3e5f7b2d4068]: Wait until the app reports healthy (30 retries left).
FAILED - RETRYING: [i-03f6b8d1a9c2e5704]: Wait until the app reports healthy (30 retries left).
ok: [i-03f6b8d1a9c2e5704]
ok: [i-0a91c3e5f7b2d4068]

TASK [Put the instance back in the target group] **********************************
changed: [i-0a91c3e5f7b2d4068 -> localhost]
changed: [i-03f6b8d1a9c2e5704 -> localhost]
```

The two `FAILED - RETRYING` lines are normal. They are the health check waiting while Java starts, not errors. After batch 4, the recap shows all 8 servers:

```plaintext
PLAY RECAP ************************************************************************
i-01d7e9b3a5c8f2046        : ok=8    changed=6    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
i-03f6b8d1a9c2e5704        : ok=8    changed=6    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
i-05b2d8f4a1c6e9370        : ok=8    changed=6    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
i-07e4a2c9f1b5d8063        : ok=8    changed=6    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
i-09c1f5a7d3e8b2046        : ok=8    changed=6    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
i-0a91c3e5f7b2d4068        : ok=8    changed=6    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
i-0c8a3e1f6d2b9a745        : ok=8    changed=6    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
i-0e5f9b2d7a4c1e836        : ok=8    changed=6    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

Eight `ok` results per host: seven tasks plus the handler. Six of them changed something. The whole run took about 9 minutes, and six servers were always serving traffic.

---

## 6. Rollback: The Same Playbook, the Old Version

Because every release stays in its own folder, rolling back is just deploying the previous version. The jar is already on disk, so `s3_object` compares checksums and skips the download, the symlink flips, and the service restarts.

![What happens after each batch. A black node, batch of 2 deployed with the health check running, leads to a yellow question, healthy within 150 seconds, with 30 retries 5 seconds apart. If yes, register again and the next batch starts. If no, the play stops because max_fail_percentage is 0, and then you rerun with the old version, so the symlink flips back, highlighted in yellow.](../images/ansible-deploy-applications/1796032786039-661947157.png)

*A bad release stops at the first batch. The rest of the fleet never sees it.*

```bash
ansible-playbook -i aws_ec2.yml deploy.yml -e app_version=1.8.3
```

*Rolling back is the same command with the last good version.*

Old releases do pile up. A small cleanup task that keeps the newest five folders stops `/opt` from slowly filling the disk.

---

## 7. Harsh's Sunday Release, Replayed Properly

Three weeks later, another release had to go out on a Sunday evening. This time the build had a broken config, just like before.

1. **7:05 PM:** CI runs `deploy.yml` with `app_version=1.9.0`. Batch 1 takes two servers out of the target group; six keep serving.
2. **7:07 PM:** the health check on both servers keeps failing because the app cannot connect to the database. After 30 retries the hosts fail.
3. **The play stops:** `max_fail_percentage: 0` ends the run. Batches 2 to 4 are never touched, and the two broken servers stay out of the target group, so no user reaches them.
4. **7:10 PM:** Harsh runs the same playbook with `app_version=1.8.4`. The symlinks flip back, health checks pass, and the servers rejoin within 2 minutes.
5. **Result:** the load balancer logged zero 5xx errors from the release. The team fixed the config on Monday morning, calmly.

> 💡 **Design for the bad release**
> 
> A deploy process is judged on its worst day, not its best. Batches limit how many servers a bad build can reach, health checks catch it before users do, and versioned folders make the way back the same as the way forward.

---

## 8. Common Myths

**✅ Pros**

- Reality: with serial, deregistration and health checks, Ansible can do zero downtime rolling deploys.
- Reality: a load balancer only hides restarts if you remove the server first and wait for draining.
- Reality: with versioned folders, rollback is the same playbook run with the previous version.
- Reality: serial on its own continues after a partial batch failure; max_fail_percentage: 0 is what stops it.

**❌ Cons**

- Myth: Ansible can only push files, so zero downtime needs a separate deploy tool.
- Myth: behind a load balancer, restarting servers is always safe.
- Myth: rollback needs its own complicated playbook.
- Myth: serial alone guarantees a failed release stops early.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Restarting all hosts at once | No healthy targets, users see 502 and 503 | serial with small batches |
| Overwriting the live jar in place | No quick way back to the old version | Versioned release folders and a current symlink |
| Registering back without a health check | Traffic hits an app that is still starting | uri with until, then wait for healthy in the target group |
| Running AWS API tasks on the app server | Needs AWS rights on every instance | delegate_to: localhost with become: false |
| Deploying from a git branch | Servers can run different code under one version | Deploy a versioned artifact built once by CI |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you deploy with zero downtime using Ansible? | serial batches, deregister, drain, deploy, health check, register |
| What does serial do? | Runs the whole play on one batch of hosts before the next batch |
| Why add max_fail_percentage: 0? | So a single failure in a batch stops the play instead of continuing |
| How do you roll back? | Versioned folders and a symlink; rerun the playbook with the last good version |
| Why delegate_to: localhost for elb_target? | AWS calls run with control node credentials, not on the target |

#### A weak answer and a strong one

> I copy the new jar to all servers with Ansible and restart the service. The load balancer handles the rest.

> I deploy versioned artifacts from S3 with serial: 2 and max_fail_percentage: 0. Each server leaves the ALB target group, drains, gets the new release in its own folder, the current symlink flips, a handler restarts it, and a uri check waits for 200 before it rejoins. When a release with a bad config went out, it stopped at the first batch and we rolled back by rerunning with the previous version in two minutes.

The strong answer walks through the sequence and shows what happens on a bad day, which is what interviewers really want to hear.

---

## 11. Try This Today

About an hour, using free tier or free plan credits. Terminate everything afterwards, because an ALB is billed by the hour.

- **Set up:** launch two `t3.micro` Ubuntu instances tagged `Role=api`, put them in a target group on port 80 behind an ALB, and install nginx with the configure playbook.
- **Fake a release:** instead of a jar, deploy an `index.html` containing the version into `/opt/site/releases/VERSION` and point nginx at the `current` symlink.
- **Roll it:** use `serial: 1`, elb_target out and in, and a `uri` check. Keep a loop of `curl` against the ALB running in another terminal and confirm it never fails.
- **Break it:** deploy a version whose health check fails, watch the play stop after the first server, then roll back with the previous version.

---

## 12. Key Takeaways

- serial runs the whole play batch by batch; add max_fail_percentage: 0 so one failure stops the rollout.
- Take each server out of the target group, let connections drain, then change it.
- Flush handlers and gate on a real health check before the server rejoins.
- Versioned release folders and a current symlink make rollback the same playbook with an older version.
- Run AWS API tasks with delegate_to: localhost, and deploy artifacts built once by CI.
- Next up is **Manage Security Groups (Concept)**, which covers controlling the firewall rules these servers and the load balancer depend on, straight from Ansible.
