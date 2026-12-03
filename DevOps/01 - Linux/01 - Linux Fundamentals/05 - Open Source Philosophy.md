# Open Source Philosophy

*Linux › Linux Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-open-source-philosophy

Anika was the only platform engineer at a 60 person HR software startup in Pune. The product had four services, nine Docker images and about 1,140 npm and Python packages under them. One Monday, a private bank that was about to sign a ₹1.8 crore yearly contract sent a vendor risk questionnaire. Question 14 asked for every open source component, its licence, and a clear flag on anything under GPL or AGPL. The deadline was five working days.

Anika had always thought open source simply meant free. If it was on GitHub and npm install worked, it was fair to use. On day two that belief cracked. The payslip service, which bank employees would open in their browsers, used a PDF library whose newer versions were licensed under AGPL 3.0. The head of legal asked one blunt question on Slack: "Does this mean we have to publish our payslip code?" Nobody in the channel knew the answer, and the contract was waiting.

![Map of this topic. At the top is the black header node Open Source Philosophy, pointing to six parts. The four freedoms, use, study, change and more. Licence families, such as MIT, GPL and AGPL. Who builds it, maintainers and foundations. Checking licences on servers and projects. Anika's audit, the AGPL surprise. And interview questions, what they really ask.](../images/linux-open-source-philosophy/1796020709585-327550853.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Open Source Really Means

> 💡 **In one line**
> 
> Open source software is software whose source code is published under a licence that lets anyone use, study, change and share it, as long as they follow the conditions that licence sets.

The key word is **licence**. Code on GitHub with no licence file is not open source at all. By default, copyright law gives the author all rights, and you get none. The licence is the written permission that turns public code into code you are allowed to use.

The Free Software Foundation describes this with **four freedoms**:

- **Freedom 0:** run the program for any purpose.
- **Freedom 1:** study how it works and change it, which needs access to the source code.
- **Freedom 2:** share copies with others.
- **Freedom 3:** share your changed versions, so the whole community benefits.

The Open Source Initiative (OSI) keeps a similar list called the **Open Source Definition**, and it approves licences that meet it. A famous phrase sums up the idea: free as in *free speech*, not as in *free beer*. Price is not the point. Freedom to read and change the code is.

---

## 2. A Short History That Explains Today

Most of the tools you will use as a DevOps engineer exist because of a few decisions made decades ago.

| Year | What happened | Why it matters to you |
|---|---|---|
| 1983 | Richard Stallman announces the GNU project | GNU tools like bash, grep and coreutils are on every Linux server |
| 1989 | The first GNU General Public License (GPL) is published | Copyleft keeps shared code open when it is passed on |
| 1991 | Linus Torvalds releases the Linux kernel, soon under GPL version 2 | The kernel is still GPLv2 today |
| 1998 | The term open source is coined and the OSI is founded | Companies get a business friendly way to talk about it |
| 2000s | Foundations like Apache and the Linux Foundation grow | Neutral homes for projects many companies depend on |
| 2015 | The CNCF is formed under the Linux Foundation | Kubernetes, Prometheus and Helm live here, all Apache 2.0 |

Each step made it safer for companies to bet on shared code, which is why most production stacks today are open source.

---

## 3. Licence Families: Permissive, Copyleft and Network Copyleft

There are hundreds of licences, but almost all fall into a few families. The question that separates them is simple: if you build on this code, what must you give back?

![Decision diagram. At the top, a black node: your product uses an open source library. It branches into three families. Permissive, such as MIT, BSD and Apache 2.0, leads to keep the notice, your code can stay closed. Copyleft, such as GPL, LGPL and MPL, leads to share source when you ship binaries. Network copyleft, AGPL 3.0, highlighted in yellow, leads to share source even when users only connect over a network, also in yellow.](../images/linux-open-source-philosophy/1796020710326-810223923.png)

*The family decides what you owe back. AGPL is the one that surprises SaaS teams.*

| Licence | Family | Main condition | Seen in DevOps tools |
|---|---|---|---|
| MIT | Permissive | Keep the copyright and licence notice | Many npm packages, Node.js tooling |
| Apache 2.0 | Permissive | Keep notices, state changes, includes a patent grant | Kubernetes, Docker Engine (Moby), Prometheus |
| BSD 2 or 3 clause | Permissive | Keep the notice | nginx, FreeBSD |
| GPL v2 or v3 | Strong copyleft | If you distribute it, share the source of the whole work | Linux kernel (v2), Git (v2), Ansible (v3) |
| LGPL, MPL 2.0 | Weak copyleft | Share changes to the library itself, not your app | glibc (LGPL), Firefox (MPL) |
| AGPL 3.0 | Network copyleft | Users who interact with it over a network can get the source | Grafana, MinIO |
| BSL 1.1, SSPL | Source available, not OSI approved | Limits on competing or hosted use | Terraform since 2023 |

The last row is important. In 2023 HashiCorp moved Terraform from MPL 2.0 to the Business Source License, and the community fork **OpenTofu** was created under the Linux Foundation. In 2024 Redis changed its licence and the **Valkey** fork appeared. Licences can change between versions, so you check the licence of the version you actually run.

> **Note**
> 
> This lesson explains the ideas so you can spot risk early. Final decisions on licences belong with your company's legal team.

---

## 4. Who Builds Open Source and How

A project is run by **maintainers**, people with the right to merge changes. Big projects sit inside a **foundation** so no single company controls them. Anyone can contribute by sending a patch or pull request, and maintainers review it.

Many projects ask contributors to certify that they have the right to submit the code. The Linux kernel uses the **Developer Certificate of Origin** (DCO). You agree to it by adding a `Signed-off-by` line, which Git adds for you with `-s`.

```bash
gh repo fork prometheus/node_exporter --clone
cd node_exporter
git switch -c fix-readme-typo
git commit -s -am "Fix typo in README"
git log -1 --format='%an%n%s%n%n%b'
```

*Fork and clone a project, make a branch, then commit with a DCO sign off and check the commit message.*

```plaintext
Anika Kulkarni
Fix typo in README

Signed-off-by: Anika Kulkarni <anika@example.com>
```

---

## 5. Checking Licences on a Linux Server

Every package on a Linux server carries its licence information. On Red Hat family systems (RHEL, Rocky, AlmaLinux, Amazon Linux) the RPM database stores it. On a Rocky Linux 9 server the output looks something like this; newer builds may print SPDX names such as `GPL-3.0-or-later` instead of `GPLv3+`.

```bash
rpm -q --queryformat '%{NAME}: %{LICENSE}\n' bash git curl python3
```

*Ask the RPM database for the name and licence of four installed packages.*

```plaintext
bash: GPLv3+
git: GPLv2
curl: MIT
python3: Python
```

On Debian and Ubuntu, every package ships a copyright file at `/usr/share/doc/<package>/copyright`. Open one with `less /usr/share/doc/bash/copyright` to see the authors and licence text.

Licence names are standardised by **SPDX**, a Linux Foundation project. `MIT`, `Apache-2.0` and `GPL-2.0-only` are SPDX identifiers, and many source files start with an `SPDX-License-Identifier` line so tools can read the licence automatically.

---

## 6. Scanning Your Own Project

Server packages are only half the story. Your application pulls in hundreds of libraries, and each one has its own licence. For a Node.js service, `license-checker` reads the licence field of every installed package.

```bash
npm ci
npx --yes license-checker@25.0.1 --production --summary
```

*Install exact versions from the lock file, then summarise licences of production dependencies.*

```plaintext
├─ MIT: 712
├─ ISC: 84
├─ Apache-2.0: 39
├─ BSD-3-Clause: 17
├─ BSD-2-Clause: 11
├─ (MIT OR Apache-2.0): 5
├─ BlueOak-1.0.0: 3
├─ AGPL-3.0: 1
└─ UNKNOWN: 2
```

*Output for Anika's payslip service. One AGPL package and two with no licence field need a human look.*

Trivy, the open source scanner many teams already use for vulnerabilities, can scan licences too. It sorts them into categories such as forbidden and restricted and gives each a severity.

```bash
trivy fs --scanners license --severity HIGH,CRITICAL --exit-code 1 .
```

*Scan the project folder for licences, show only high and critical findings, and exit with 1 if any are found.*

#### Make it automatic in CI

A one time audit goes stale the next time someone runs npm install. The real fix is a gate in the pipeline that fails when a forbidden licence enters.

![Pipeline in two rows. Top row, left to right: a pull request adds a new package. npm ci installs exact versions. license-checker reads every licence, highlighted in yellow. From license-checker two arrows lead to the bottom row. The arrow labelled forbidden goes to forbidden licence found, build fails and PR blocked, in yellow. The arrow labelled all allowed goes to all licences allowed, PR can merge, shown in black.](../images/linux-open-source-philosophy/1796020710917-887260377.png)

*The licence check runs on every pull request, so a risky package never reaches main.*

```yaml
name: licence-check
on:
  pull_request:
  push:
    branches: [main]
jobs:
  licences:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - name: Block network copyleft licences
        run: npx --yes license-checker@25.0.1 --production --failOn "AGPL-3.0;AGPL-3.0-only;AGPL-3.0-or-later;SSPL-1.0"
```

*.github/workflows/licence-check.yml: a GitHub Actions job that fails the build if any production dependency uses AGPL or SSPL.*

The `--failOn` list is separated by semicolons, and the tool exits with code 1 on the first match, which fails the job. Pinning the tool version keeps results the same on every run.

---

## 7. Anika's Audit, Done Properly

With these tools Anika turned a panic into a plan. The whole audit took three days, two days inside the deadline.

1. **List everything:** ran license-checker on all four services and `rpm` and `dpkg` queries inside the nine Docker images.
2. **Group by family:** 97% permissive, a few LGPL system libraries, one AGPL library and two packages with no licence field.
3. **Check the risky ones:** the AGPL PDF library sat inside a service the bank's users reach over the web, which is exactly the case AGPL covers.
4. **Replace, do not hide:** swapped it for pdf-lib, which is MIT licensed, and reran the payslip tests. 212 tests passed.
5. **Fix the unknowns:** both packages had a licence file in the repository but an empty package.json field, so Anika recorded the real licence.
6. **Stop it coming back:** added the licence gate workflow to every repository.

> 💡 **What changed**
> 
> The code barely changed. What changed was the team's understanding that open source comes with conditions. Once the conditions were known, checking them became a routine pipeline step instead of a Friday night emergency.

The bank's vendor risk team got a clean licence report on day four. The contract was signed the next week.

---

## 8. Common Myths

**✅ Pros**

- Reality: open source is about rights to use, study, change and share. Some open source products are sold with paid support.
- Reality: code without a licence gives you no rights, even if it is public on GitHub.
- Reality: GPL obligations apply when you distribute the software. Running GPL tools like bash or Git on your servers is fine.
- Reality: the licence can change in a new version, so you check the version you actually use.

**❌ Cons**

- Myth: open source just means the software is free of cost.
- Myth: if the code is public on GitHub, anyone can use it.
- Myth: using any GPL tool forces you to publish all your company code.
- Myth: once a project is open source, it stays under the same licence forever.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying code from a repo with no licence | You have no legal right to use it | Use only code with a clear licence file |
| Checking licences once, by hand | New dependencies slip in a week later | Add a licence check to CI |
| Ignoring transitive dependencies | The risky licence hides three levels deep | Scan the full installed tree, not just package.json |
| Assuming the old licence still applies | An upgrade quietly brings in BSL or AGPL | Check the licence again when you upgrade major versions |
| Treating UNKNOWN as fine | Missing metadata can hide a restrictive licence | Open the repository and record the real licence |

---

## 10. Interview Questions on This Topic

Licence questions are less common than Linux commands, but platform and security focused roles do ask them, usually with a SaaS scenario.

| Question | What a strong answer includes |
|---|---|
| What makes software open source? | A licence granting use, study, change and share; OSI approved licences |
| Permissive versus copyleft? | MIT and Apache only need notices; GPL needs source shared when distributed |
| Why is AGPL risky for SaaS? | Network use counts, so users of the hosted service can ask for source |
| Why was OpenTofu created? | Terraform moved to BSL in 2023; the community forked the last MPL version |
| How would you control licences in a company? | SBOM or scanner, allow and deny lists, a CI gate, legal review for exceptions |

#### A weak answer and a strong one

> Open source means the code is free and anyone can use it however they want.

> Open source means the code comes with a licence that lets you use, study, change and share it, under conditions. Permissive licences like MIT and Apache 2.0 only ask you to keep notices. GPL asks you to share source when you distribute, and AGPL extends that to users over a network, which matters for SaaS. In my last project I added license-checker with a failOn list to our GitHub Actions pipeline after we found an AGPL library in a customer facing service.

The strong answer names licence families, explains the SaaS angle and ends with a real action. That shows judgement, not just memory.

---

## 11. Try This Today

Spend 20 minutes auditing something real. All of this is free.

- **Pick a project:** clone any Node.js project you have, or a small open source one from GitHub, and run `npm ci`.
- **Summarise licences:** run `npx --yes license-checker@25.0.1 --production --summary` and note how many are MIT, Apache 2.0 and anything else.
- **Find one surprise:** run `npx --yes license-checker@25.0.1 --production --onlyunknown` and open the repository of one result to find its real licence.
- **On a Linux box:** in WSL, Multipass or a free tier instance, read `/usr/share/doc/bash/copyright` or run the `rpm -q --queryformat` command from section 5.

---

## 12. Key Takeaways

- Open source is defined by its licence, which grants the freedoms to use, study, change and share.
- Permissive licences ask for notices; copyleft asks you to share source when you distribute; AGPL extends that to network use.
- Public code with no licence gives you no rights at all.
- Licences can change between versions, as Terraform and Redis showed, and forks like OpenTofu and Valkey follow.
- rpm, /usr/share/doc, license-checker and Trivy show you what licences you run, and a CI gate keeps it that way.
- Next up is **Linux Architecture**, which walks through the layers of a Linux system, from hardware and kernel up to the shell and your applications.
