# Patch Management

*Security (DevSecOps) › Compliance & Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-patch-management

Navya was a senior DevOps engineer at a logistics company in Chennai that tracked about 40,000 parcels a day. The platform ran on 220 Ubuntu servers on EC2 and two EKS clusters. Patching was something the team did "when there was time", which in practice meant once a quarter, by hand, over a long weekend.

On 1 July 2024 Qualys disclosed **regreSSHion**, CVE-2024-6387, a remote code execution bug in the OpenSSH server on glibc based Linux. Every one of the 220 servers ran an affected version. It took the team nine days to patch them all. Two API servers did not come back after a careless parallel reboot, which caused 35 minutes of failed parcel scans in three warehouses. And on day eight someone found a forgotten test server with SSH open to the internet that was not on any list. Navya's manager asked for one thing: *next time, critical patches everywhere in 48 hours, with nobody noticing*.

![Map of this topic. At the top is a black header node, Patch Management. It points to six parts in two rows of three. Top row: the patch lifecycle, find, rank, test and roll out, in yellow. What to patch first, CVSS, EPSS and KEV, in yellow. Linux servers, apt, dnf and automatic updates. Bottom row: fleet scale, Ansible and SSM. Containers and nodes, rebuild rather than patch. Interview questions, what they really ask, in grey.](../images/security-devsecops-patch-management/1796024882072-864244663.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Patch Management Actually Is

> 💡 **In one line**
> 
> Patch management is the repeatable process of finding which systems miss security fixes, deciding what to fix first, testing the fix, rolling it out safely and proving afterwards that every system is patched.

Installing an update is the easy part. The hard parts are knowing every machine you own, picking the few patches that truly cannot wait, and rolling them out without taking production down. A good process covers six steps:

- **Inventory:** every server, image, cluster node and managed service, with owner and environment.
- **Assess:** which of them miss which fixes, using scanners and vendor advisories.
- **Prioritise:** by severity, real world exploitation and exposure, not by CVSS alone.
- **Test:** on staging or a canary group first.
- **Deploy:** in waves, with reboots and health checks.
- **Verify and report:** rescan, and show compliance per severity to auditors and leadership.

---

## 2. Why Patching Cannot Wait for a Quarter

Most real breaches do not use clever new bugs. They use known vulnerabilities for which a fix already existed. Attackers scan the whole internet for vulnerable versions within days, sometimes hours, of an advisory.

That is why most companies write patch timelines into their security policy, usually called **patch SLAs**. A common shape looks like this:

| Severity | Example | Typical deadline |
|---|---|---|
| Critical and actively exploited | Listed in the CISA KEV catalogue, internet facing | 48 to 72 hours |
| Critical | Remote code execution, CVSS 9.0 or above | 7 days |
| High | Privilege escalation on internal servers | 14 to 30 days |
| Medium and low | Hard to exploit or limited impact | Next monthly cycle |

Auditors for ISO 27001 and SOC 2 check that you have such timelines and meet them. In India, CERT-In publishes advisories and vulnerability notes that many banks and government buyers expect vendors to track and act on.

---

## 3. What to Patch First: CVSS, EPSS and KEV

A typical server has dozens of pending updates. You cannot treat all of them as emergencies, so use more than one signal.

| Signal | What it tells you | Where it comes from |
|---|---|---|
| CVSS score | How bad the bug is in theory, 0 to 10 | NVD and vendor advisories |
| EPSS score | Probability the bug is exploited in the next 30 days | FIRST, updated daily |
| KEV listing | Attackers are already using it in the wild | CISA Known Exploited Vulnerabilities catalogue |
| Exposure | Is the service reachable from the internet? | Your own inventory and security groups |
| Fix available | Can you patch now, or only mitigate? | Distro security trackers |

regreSSHion scored 8.1 on CVSS, below the 9.0 line many teams treat as critical. But it was unauthenticated, gave root on the SSH daemon, and SSH was exposed on several of Navya's servers. Exposure and impact made it a 48 hour patch, whatever the score said.

> Severity says how bad it could be. EPSS and KEV say how likely it is to happen to you.

---

## 4. Patching Linux Servers

#### Ubuntu and Debian

```bash
sudo apt update
apt list --upgradable 2>/dev/null | grep -i security
apt-cache policy openssh-server
```

*List pending updates from the security pocket, then check the installed and candidate version of one package.*

On one of Navya's Ubuntu 24.04 servers in July 2024 the output looked like this; versions on your machine will differ.

```plaintext
openssh-client/noble-updates,noble-security 1:9.6p1-3ubuntu13.3 amd64 [upgradable from: 1:9.6p1-3ubuntu13]
openssh-server/noble-updates,noble-security 1:9.6p1-3ubuntu13.3 amd64 [upgradable from: 1:9.6p1-3ubuntu13]
openssh-sftp-server/noble-updates,noble-security 1:9.6p1-3ubuntu13.3 amd64 [upgradable from: 1:9.6p1-3ubuntu13]
openssh-server:
  Installed: 1:9.6p1-3ubuntu13
  Candidate: 1:9.6p1-3ubuntu13.3
```

```bash
sudo apt install --only-upgrade openssh-server openssh-client openssh-sftp-server
systemctl is-active ssh
[ -f /var/run/reboot-required ] && cat /var/run/reboot-required.pkgs
```

*Upgrade just the affected packages, confirm the SSH service is running, and check whether anything needs a reboot.*

#### RHEL, Rocky, AlmaLinux and Amazon Linux

```bash
sudo dnf updateinfo list --security
sudo dnf upgrade --security -y
sudo dnf needs-restarting -r
```

*List security advisories, install only security updates, then ask whether a reboot is needed. needs-restarting comes from the dnf utilities plugins package.*

#### Automatic security updates

For security fixes that rarely break anything, let the server patch itself every night. On Ubuntu that is `unattended-upgrades`, controlled by two files.

```plaintext
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
```

*/etc/apt/apt.conf.d/20auto-upgrades turns the daily run on.*

```plaintext
Unattended-Upgrade::Allowed-Origins {
        "${distro_id}:${distro_codename}-security";
};
Unattended-Upgrade::Remove-Unused-Kernel-Packages "true";
Unattended-Upgrade::Automatic-Reboot "false";
```

*/etc/apt/apt.conf.d/50unattended-upgrades limits it to the security pocket. Reboots stay manual so they happen in controlled waves.*

```bash
sudo unattended-upgrade --dry-run --debug
```

*Shows what would be installed tonight without changing anything.*

> **Note**
> 
> Kernel and glibc updates only take effect after a reboot, and library updates only after the services using them restart. A server can show zero pending updates and still run vulnerable code in memory. The `needrestart` tool on Ubuntu lists services that still use old libraries.

---

## 5. Patching a Fleet Without Downtime

Logging into 220 servers one by one is how the team lost nine days. At fleet scale you need two things: a way to see who is missing a patch, and a way to roll it out in waves.

![Fleet patch flow in two rows. Top row from left to right: in black, an advisory lands, a KEV listed or critical CVE. Scan the fleet to find who is missing it. Patch staging first, in yellow, until smoke tests pass. An arrow goes down to the second row. Rolling waves, 20 percent at a time, in yellow. Reboot if needed, with health checks as gates. Finally, in black, rescan and report compliance at 100 percent.](../images/security-devsecops-patch-management/1796024883419-161764685.png)

*Every critical patch follows the same path: scan, staging, waves, verify.*

#### Rolling waves with Ansible

```yaml
- name: Rolling security patch for web servers
  hosts: web
  become: true
  serial: "20%"
  max_fail_percentage: 0
  tasks:
    - name: Install pending updates
      ansible.builtin.apt:
        update_cache: true
        upgrade: safe

    - name: Check whether a reboot is needed
      ansible.builtin.stat:
        path: /var/run/reboot-required
      register: reboot_flag

    - name: Reboot only when required
      ansible.builtin.reboot:
        reboot_timeout: 600
      when: reboot_flag.stat.exists

    - name: Wait until the app is healthy again
      ansible.builtin.uri:
        url: http://localhost:8080/health
        status_code: 200
      register: health
      until: health.status == 200
      retries: 10
      delay: 6
```

*serial: 20% patches one fifth of the group at a time. max_fail_percentage: 0 stops the whole run if any host fails, so a bad patch never reaches the other 80 percent.*

Behind a load balancer, add a step before the reboot that drains the node from its target group, so health checks are not the only thing protecting users.

#### AWS Systems Manager Patch Manager

On AWS, Patch Manager does the scan and install for you on any instance running the SSM Agent. A **patch baseline** says which patches are approved, for example security updates 7 days after release, and a **maintenance window** says when they may be installed.

```bash
aws ssm send-command \
  --document-name "AWS-RunPatchBaseline" \
  --targets "Key=tag:PatchGroup,Values=prod-web" \
  --parameters "Operation=Scan" \
  --max-concurrency "20%" --max-errors "0"

aws ssm describe-instance-patch-states --instance-ids i-0a12b34c56d78e9f0
```

*Operation=Scan only reports. Operation=Install patches and reboots if needed. The second command shows one instance's result.*

```plaintext
{
    "InstancePatchStates": [
        {
            "InstanceId": "i-0a12b34c56d78e9f0",
            "PatchGroup": "prod-web",
            "InstalledCount": 612,
            "MissingCount": 3,
            "FailedCount": 0,
            "CriticalNonCompliantCount": 1,
            "SecurityNonCompliantCount": 3,
            "Operation": "Scan"
        }
    ]
}
```

---

## 6. Containers and Kubernetes Nodes: Rebuild, Do Not Patch

You never run `apt upgrade` inside a running container. Containers are immutable: a patch means a new image built from an updated base, then a normal rolling deployment. The same idea applies to Kubernetes nodes: replace them with nodes from a newer image.

![Immutable patch flow in two rows. Top row from left to right: in black, a new base image or new node AMI is released. CI rebuilds the app image and runs a Trivy scan. The new tag is deployed with a rolling update, in yellow. An arrow goes down to the second row. Nodes are replaced, in yellow, by cordoning, draining and moving to the new AMI. Finally, in black, old pods and nodes are gone and nothing was patched in place.](../images/security-devsecops-patch-management/1796024884314-728531993.png)

*For images and nodes, patching means replacing, not editing.*

```bash
docker build --pull -t registry.example.in/parcel-api:2.8.1 .
trivy image --severity CRITICAL,HIGH --ignore-unfixed registry.example.in/parcel-api:2.8.1
```

*--pull fetches the latest version of the base image tag. Trivy then confirms the critical and high findings with available fixes are gone.*

```bash
aws eks describe-nodegroup --cluster-name prod --nodegroup-name general \
  --query 'nodegroup.releaseVersion' --output text
aws eks update-nodegroup-version --cluster-name prod --nodegroup-name general
```

*The first command shows the node AMI release in use. The second rolls the managed node group to the latest AMI release for the cluster's Kubernetes version, draining nodes one batch at a time.*

Tools like Dependabot or Renovate open pull requests when a base image tag gets a new version, and Karpenter can replace nodes automatically when the AMI it tracks changes. Together they turn image and node patching into a routine part of normal deploys.

---

## 7. Navya's Next Critical Patch

Navya spent the next three months building the process. At the end of June 2025 a critical local privilege escalation in sudo, CVE-2025-32463, was published, and Ubuntu shipped fixed packages quickly. This time it went differently.

1. **Scan:** a Patch Manager scan across all PatchGroup tags showed every affected instance within 20 minutes, including two new servers nobody had mentioned.
2. **Rank:** local only, but on every server and easy to exploit, so the team treated it as a 72 hour patch.
3. **Staging:** the Ansible playbook ran on staging, and smoke tests on parcel scanning passed.
4. **Waves:** production ran in five waves of 20 percent with health checks between them; no reboot was needed for sudo.
5. **Images:** Renovate opened PRs for the base images, CI rebuilt and Trivy passed, and the normal deploy shipped them.
6. **Report:** a rescan showed 100 percent compliance on day 2, and the report went to the client security teams.

Not a single parcel scan failed during the whole rollout. The patch took two days instead of nine, and most of that time was the deliberate wait on staging.

> 💡 **What changed**
> 
> The fix itself was one package upgrade, exactly like in 2024. What changed was an inventory that could not miss servers, a ranking rule everyone agreed on in advance, and waves with health checks so no reboot ever hit all servers at once.

---

## 8. Common Myths

**✅ Pros**

- Reality: a few high risk patches matter far more than clearing every pending update.
- Reality: rolling waves with health checks make patching invisible to users.
- Reality: containers carry their own OS packages and need rebuilding too.
- Reality: a kernel fix is only active after a reboot or a livepatch.

**❌ Cons**

- Myth: every update must be applied the day it comes out.
- Myth: patching always means downtime, so it has to wait for a weekend.
- Myth: patching the host also patches the containers on it.
- Myth: if apt shows nothing pending, the server is fully patched.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No complete inventory | Forgotten servers stay vulnerable for months | Track every instance with SSM or a CMDB and tags |
| Rebooting the whole group at once | The service goes down, like Navya's two API servers | Use serial waves and health checks |
| Ranking only by CVSS | Exploited medium bugs wait while theory critical ones jump ahead | Add KEV, EPSS and exposure |
| Running apt upgrade in containers | Changes are lost on the next restart | Rebuild the image with an updated base |
| Skipping verification | You report patched when services still run old libraries | Rescan and check reboot and restart needs |

---

## 10. Interview Questions on This Topic

Patch management questions are common in DevOps, SRE and security interviews, often as "a critical CVE just dropped, what do you do?"

| Question | What a strong answer includes |
|---|---|
| A critical CVE affects all servers. Walk me through it. | Inventory scan, rank, staging, waves, reboots, rescan, report |
| How do you prioritise patches? | CVSS plus EPSS, KEV and exposure, mapped to SLAs |
| How do you patch without downtime? | Serial waves, drain from load balancer, health checks, stop on failure |
| How do you patch containers? | Rebuild from an updated base, scan, roll out a new tag |
| How do you patch EKS nodes? | Update the managed node group AMI or let Karpenter replace drifted nodes |

#### A weak answer and a strong one

> I would SSH into the servers and run apt upgrade, then reboot them.

> First I find exposure: a Patch Manager scan or our inventory shows every affected host and image. I rank it with KEV, EPSS and whether it is internet facing, which sets the SLA. I patch staging, then production in 20 percent waves with Ansible, draining from the load balancer and gating on health checks. Images get rebuilt from the fixed base and redeployed, nodes move to the new AMI, and a rescan proves 100 percent before I report back.

The strong answer covers the whole lifecycle, mentions safety at every step and treats servers, images and nodes differently. That is exactly what interviewers look for.

---

## 11. Try This Today

All of this works on a free Ubuntu VM on your laptop or a free tier EC2 instance, in about 20 minutes.

- **See what is pending:** `sudo apt update && apt list --upgradable` and count how many come from the security pocket.
- **Check auto updates:** `cat /etc/apt/apt.conf.d/20auto-upgrades` and run `sudo unattended-upgrade --dry-run --debug`.
- **Find reboot needs:** check `/var/run/reboot-required` and run `sudo needrestart -r l` to list services using old libraries.
- **Scan an image:** `trivy image --severity CRITICAL,HIGH nginx:1.27`, then compare with a newer tag.
- **Write your SLA:** draft a four row table like the one in section 2 for a project you work on.

---

## 12. Key Takeaways

- Patch management is a lifecycle: inventory, assess, prioritise, test, deploy, verify.
- Rank patches with CVSS plus EPSS, the KEV catalogue and real exposure, and tie them to SLAs.
- Use unattended security updates for routine fixes and rolling waves with health checks for the rest.
- Containers and nodes are patched by rebuilding and replacing, never by editing in place.
- A patch is done only when a rescan proves it, including reboots and service restarts.
- Next up is **Security Best Practices**, which brings the whole DevSecOps course together into habits you can apply on every project.
