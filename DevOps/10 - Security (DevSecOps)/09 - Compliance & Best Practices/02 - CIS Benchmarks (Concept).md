# CIS Benchmarks (Concept)

*Security (DevSecOps) › Compliance & Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-cis-benchmarks-concept

Kiara ran infrastructure for a lending startup in Hyderabad. The company had 40 RHEL 9 servers on AWS and a small Amazon EKS cluster, and it was about to sign its biggest partner yet, a private bank that would route about 8,000 loan applications a day through Kiara's APIs. Then the bank's security team sent a 212 row questionnaire. Row 37 read: *"Are all servers hardened according to CIS Benchmarks or an equivalent standard? Attach evidence."*

The deal had a 14 day deadline. Kiara's first honest answer was "we harden things, sort of". Some servers had root SSH login turned off, some did not. Nobody could say which. A quick check on five random servers found three different `sshd_config` files and one server still accepting passwords from the internet. Kiara needed a standard everyone could point to, a way to measure it, and a way to fix 40 servers without logging into each one.

![Map of this topic. A black header node reads CIS Benchmarks (Concept) and points to six parts. What a benchmark is, a tested hardening guide. Scanning tools, OpenSCAP and kube-bench. Level 1 and Level 2, how strict to go. Kiara's bank audit, 40 servers in 14 days. Fixing with code, an Ansible playbook. And interview questions, what they really ask.](../images/security-devsecops-cis-benchmarks-concept/1796026637272-309819167.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CIS Benchmarks Are

> 💡 **In one line**
> 
> A CIS Benchmark is a free, consensus based configuration guide from the Center for Internet Security that lists, for one specific product and version, the exact settings that make it harder to attack, along with how to check each setting and how to fix it.

The **Center for Internet Security** is a US non profit. It publishes benchmarks for well over a hundred technologies: operating systems like Ubuntu, RHEL and Windows Server, cloud accounts like AWS, Azure and Google Cloud, plus Kubernetes, Amazon EKS, Docker, databases, browsers and network devices. Each benchmark is written and reviewed by volunteers from companies, governments and security vendors, which is what "consensus based" means.

A benchmark is very specific. There is no single "Linux benchmark". There is a CIS Red Hat Enterprise Linux 9 Benchmark and a separate CIS Ubuntu Linux 24.04 LTS Benchmark, each with its own version number. Auditors usually ask which benchmark, which version and which profile you followed.

> OWASP tells you what goes wrong in your application. CIS tells you how to set up the machines and services underneath it.

---

## 2. Benchmarks vs CIS Controls vs Other Standards

People mix these up all the time, including in interviews.

| Thing | What it is | Example item |
|---|---|---|
| CIS Benchmarks | Per product configuration guides with exact settings | Ensure SSH PermitRootLogin is disabled |
| CIS Controls | 18 high level security practices for a whole organisation | Control 4: Secure Configuration of Enterprise Assets and Software |
| CIS Hardened Images | Paid cloud machine images already configured to a benchmark | A CIS hardened RHEL 9 image on AWS Marketplace |
| DISA STIGs | US Department of Defense configuration guides, often stricter | Similar SSH and audit rules with DoD specific items |
| ISO 27001, SOC 2, PCI DSS | Management and compliance frameworks | "Maintain secure configurations", which a benchmark helps prove |

The link that matters for Kiara: frameworks like PCI DSS and the bank's questionnaire say *what* to achieve. A CIS Benchmark gives the *how*, setting by setting, and a scan report is the evidence.

---

## 3. How a Benchmark Is Organised

![Structure of a CIS Benchmark from top to bottom. A black node for the CIS Benchmark, for example RHEL 9, splits into two profiles. A yellow Level 1 profile, safe on almost any server. A white Level 2 profile, stricter and may break apps. Both profiles lead to a recommendation such as 5.1.x, disable SSH root login. The recommendation has two yellow parts: Audit, how to check it, and Remediation, how to fix it.](../images/security-devsecops-cis-benchmarks-concept/1796026638116-332455822.png)

*Every recommendation belongs to one or more profiles and carries its own audit and fix steps.*

- **Sections:** numbered groups such as initial setup, services, network, logging and auditing, access and authentication. Section numbers vary by benchmark and version.
- **Recommendations:** single settings like "Ensure sshd PermitRootLogin is disabled", each with a rationale, impact, audit and remediation.
- **Profiles:** **Level 1** is the practical baseline that should not break normal use. **Level 2** adds defence in depth for sensitive systems and can affect functionality. OS benchmarks split these further into Server and Workstation profiles.
- **Automated or Manual:** automated items can be checked by a tool; manual items need a human to judge, such as "ensure only approved services are running".

> **Note**
> 
> Level 2 is not "better" by default. It is for systems where the extra risk reduction is worth the extra effort and the chance of breaking something.

---

## 4. Checking a Few Settings by Hand

Before running any tool, it helps to see what a check really looks at. These commands come straight from the kind of audit steps a benchmark lists. The output is from one of Kiara's unhardened RHEL 9 servers.

```bash
sudo sshd -T | grep -Ei '^(permitrootlogin|passwordauthentication|maxauthtries|x11forwarding) '
stat -c '%a %U %G' /etc/ssh/sshd_config
```

*`sshd -T` prints the effective SSH server settings after all includes are applied, which is what the benchmark audit checks.*

```plaintext
permitrootlogin yes
maxauthtries 6
passwordauthentication yes
x11forwarding yes
644 root root
```

Four findings in two commands: root can log in, passwords are accepted, six login attempts are allowed per connection and X11 forwarding is on. The config file is also readable by every user, where the benchmark expects `600`.

---

## 5. Scanning With Tools

#### Linux servers with OpenSCAP

On RHEL 9, the free OpenSCAP scanner and the SCAP Security Guide content include CIS aligned profiles. One command scores a server against the Level 1 Server profile and writes an HTML report.

```bash
sudo dnf install -y openscap-scanner scap-security-guide
sudo oscap xccdf eval \
  --profile xccdf_org.ssgproject.content_profile_cis_server_l1 \
  --results /tmp/cis-results.xml \
  --report /tmp/cis-report.html \
  /usr/share/xml/scap/ssg/content/ssg-rhel9-ds.xml
```

*Install the scanner and content, then evaluate. Use the `cis` profile instead for Level 2 Server.*

```plaintext
Title   Ensure SSH root login is disabled
Rule    xccdf_org.ssgproject.content_rule_sshd_disable_root_login
Result  fail

Title   Set SSH authentication attempt limit
Rule    xccdf_org.ssgproject.content_rule_sshd_set_max_auth_tries
Result  fail

Title   Verify Permissions on SSH Server config file
Rule    xccdf_org.ssgproject.content_rule_file_permissions_sshd_config
Result  fail
```

The terminal shows one block per rule; the HTML report adds a score and the remediation for each failure. Identifier numbers and the exact rule count change with content versions. On Ubuntu, Canonical's Ubuntu Security Guide does the same job with `sudo usg audit cis_level1_server`, and it needs Ubuntu Pro, which is free for personal use on a few machines.

#### Kubernetes with kube-bench

kube-bench from Aqua Security runs the CIS Kubernetes checks. On Amazon EKS, AWS runs the control plane, so you only check worker nodes against the CIS Amazon EKS Benchmark.

```bash
kubectl apply -f https://raw.githubusercontent.com/aquasecurity/kube-bench/main/job-eks.yaml
kubectl logs job/kube-bench | grep -A4 'Summary node'
```

*Runs kube-bench once as a Kubernetes Job on a node and prints the summary.*

```plaintext
== Summary node ==
13 checks PASS
2 checks FAIL
5 checks WARN
0 checks INFO
```

WARN usually means a manual check that kube-bench cannot decide for you. For the AWS account itself, AWS Security Hub offers a CIS AWS Foundations Benchmark standard you can switch on, and open source tools like Prowler can check it too.

---

## 6. Fixing With Code, Not by Hand

Fixing 40 servers over SSH one by one would take days and drift again within weeks. Kiara wrote the fixes as an Ansible playbook so every server gets the same settings and the playbook itself becomes part of the evidence.

```yaml
- name: Apply CIS Level 1 SSH and network settings
  hosts: rhel_servers
  become: true
  tasks:
    - name: Set SSH hardening options
      ansible.builtin.lineinfile:
        path: /etc/ssh/sshd_config
        regexp: "^#?{{ item.key }} "
        line: "{{ item.key }} {{ item.value }}"
        validate: /usr/sbin/sshd -t -f %s
      loop:
        - { key: PermitRootLogin, value: "no" }
        - { key: PasswordAuthentication, value: "no" }
        - { key: MaxAuthTries, value: "4" }
        - { key: X11Forwarding, value: "no" }
      notify: Restart sshd

    - name: Restrict sshd_config permissions
      ansible.builtin.file:
        path: /etc/ssh/sshd_config
        owner: root
        group: root
        mode: "0600"

    - name: Disable ICMP redirects
      ansible.builtin.copy:
        dest: /etc/sysctl.d/60-cis-network.conf
        content: |
          net.ipv4.conf.all.accept_redirects = 0
          net.ipv4.conf.default.accept_redirects = 0
          net.ipv4.conf.all.send_redirects = 0
        mode: "0644"
      notify: Reload sysctl

  handlers:
    - name: Restart sshd
      ansible.builtin.service:
        name: sshd
        state: restarted

    - name: Reload sysctl
      ansible.builtin.command: sysctl --system
      changed_when: true
```

*`validate` tests the new SSH config with `sshd -t` before saving it, so a typo can never lock everyone out.*

```bash
ansible-playbook -i inventory.ini cis-hardening.yml --check --diff --limit staging
ansible-playbook -i inventory.ini cis-hardening.yml --limit staging
```

*Dry run with `--check --diff` on staging first, then apply for real.*

Watch out: on RHEL 9, files in `/etc/ssh/sshd_config.d/` are read first and the first value wins, so a cloud image drop in file can override your main config. That is exactly why the audit uses `sshd -T` to read the effective settings.

---

## 7. The Hardening Loop Kiara Followed

![The hardening loop in two rows. Top row from left to right: pick a benchmark and profile, scan the baseline to get a score and failures in yellow, then fix with code using Ansible or Terraform in yellow. This leads down to the second row: document exceptions with a reason, build a golden image hardened by default, and finally the black node, scan continuously to catch drift.](../images/security-devsecops-cis-benchmarks-concept/1796026638798-114711407.png)

*Hardening is a loop, not a one time project.*

1. **Pick the benchmark:** CIS RHEL 9, Level 1 Server for all 40 servers, CIS Amazon EKS for the worker nodes.
2. **Scan a baseline:** OpenSCAP on every server gave an average score of 61%. The HTML reports went into a shared folder.
3. **Fix with code:** the Ansible playbook above plus roles for auditd, password policy and unused services, tried on staging first.
4. **Document exceptions:** the EKS nodes need IP forwarding for pod networking, so the IP forwarding check was marked as an accepted exception with the reason written down.
5. **Bake a golden image:** a hardened AMI built with Packer, so new servers start at the target score.
6. **Scan continuously:** a weekly scheduled job re runs OpenSCAP and posts any score drop to Slack.

> 💡 **Why exceptions are fine**
> 
> A benchmark is a starting point, not a law. Auditors accept a failed check when you can show the business reason, the compensating control and who approved it. What they do not accept is a failure nobody knew about.

On day 11 Kiara attached 40 OpenSCAP reports averaging 94%, the kube-bench output for the EKS nodes, the playbook and a one page exceptions list. The bank's reviewer accepted row 37 without a single follow up question, and the integration went live the next month.

---

## 8. Common Myths

**✅ Pros**

- Reality: Level 1 is designed to be safe for most systems; Level 2 is a deliberate choice.
- Reality: a documented exception with a reason is normal and accepted by auditors.
- Reality: hardening drifts, so scans must repeat on a schedule.
- Reality: the benchmark PDFs are free to download after a simple registration.

**❌ Cons**

- Myth: you must apply every Level 2 rule to be compliant.
- Myth: a 100% score is the only acceptable result.
- Myth: once a server is hardened it stays hardened.
- Myth: CIS Benchmarks are only available to paying members.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Applying Level 2 everywhere on day one | Apps, monitoring agents or Kubernetes networking break | Start with Level 1, add Level 2 where risk justifies it |
| Fixing servers by hand over SSH | Settings drift and nobody can prove what changed | Use Ansible or a golden image and keep it in Git |
| Disabling SSH passwords before keys work | Everyone, including you, is locked out | Test key login and keep a console session open first |
| Using the wrong benchmark version | Checks do not match the OS and auditors reject the report | Match the benchmark to the exact OS and version |
| Hiding failed checks | Auditors find them and trust drops | Document exceptions with a reason and an approver |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a CIS Benchmark? | Free, consensus based, per product configuration guide with audit and remediation steps |
| Level 1 vs Level 2? | Practical baseline versus defence in depth that may affect functionality |
| How do you check compliance at scale? | OpenSCAP or USG for Linux, kube-bench for Kubernetes, Security Hub or Prowler for cloud, on a schedule |
| How do you apply it to 100 servers? | Ansible or similar, tested on staging, plus hardened golden images |
| Benchmarks vs CIS Controls? | Exact settings per product versus 18 organisation wide practices |

#### A weak answer and a strong one

> CIS Benchmarks are security rules. We follow them to keep our servers safe.

> CIS Benchmarks are consensus based hardening guides for a specific product version, like RHEL 9 or Amazon EKS. Each recommendation has an audit and a remediation step and sits in a Level 1 or Level 2 profile. On my last project we scanned 40 RHEL servers with OpenSCAP using the Level 1 Server profile, fixed failures with an Ansible playbook, documented an IP forwarding exception for EKS nodes, baked a hardened AMI and moved the average score from 61% to 94%.

The strong answer shows the candidate knows the structure, used real tools, handled exceptions and can prove the result with a number.

---

## 11. Try This Today

You can do this for free on a local VM or a free tier instance.

- **Get a test server:** a Rocky Linux 9 or AlmaLinux 9 VM, or a free tier EC2 instance you can throw away later.
- **Read before you scan:** download the matching CIS Benchmark PDF from the CIS website and read the SSH section.
- **Check by hand:** run `sudo sshd -T | grep -Ei 'permitrootlogin|passwordauthentication|maxauthtries'` and compare with the benchmark.
- **Scan:** install `openscap-scanner` and `scap-security-guide`, list profiles with `oscap info` on the datastream file, and run a CIS Level 1 Server scan.
- **Fix and rescan:** fix three failures with a small Ansible playbook, rescan and compare the scores.

---

## 12. Key Takeaways

- A CIS Benchmark is a free, consensus based hardening guide for one specific product and version.
- Level 1 is the practical baseline; Level 2 adds stricter settings that can affect functionality.
- Every recommendation has an audit step and a remediation step, which tools like OpenSCAP and kube-bench automate.
- Apply fixes with code and golden images, and rescan on a schedule to catch drift.
- Documented exceptions with a reason are normal; unknown failures are the real problem.
- Next up is **Supply Chain Security**, which moves from hardening the machines to trusting everything you build and ship with: dependencies, build systems and container images.
