# Application assessment

*OpenShift › Application Modernization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-application-assessment

Advik worked in the infrastructure team of a mid sized private bank in Mumbai. In January the CIO announced that every application would run on OpenShift within twelve months. The bank had 140 applications on about 600 virtual machines, and Advik was asked to start moving them. Wanting a big early win, Advik picked the payments reconciliation system, the app everyone complained about.

Three months later that one app was still not moved. It ran on Oracle WebLogic, used EJB timers and a shared file system that four other systems wrote into, and the only engineer who understood the nightly batch had left in 2022. Meanwhile, a simple loan status API used by 42,000 customers a day sat untouched on a RHEL 7 VM. Advik's manager asked a fair question in the review: how did we choose this one first? There was no good answer. The problem was not OpenShift. The problem was that nobody had assessed the portfolio before starting.

![Map of this topic. A black header node reads Application assessment and points to six parts. Four lenses: value, fit, risk and effort. Build the inventory with Ansible facts per VM. Analyse the code with MTA rules and its report. Score and pick an R, from rehost to retire. Plan the waves, Advik's 140 apps. And interview questions, what they really ask.](../images/openshift-application-assessment/1796022769105-962496297.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Application Assessment Is

> 💡 **In one line**
> 
> Application assessment is the structured review of every application in a portfolio, its business value, technical fit for containers, risk and migration effort, so you can decide what to do with each one (rehost, replatform, refactor, repurchase, retain or retire) and in which order to move them.

Assessment happens before any Containerfile is written. Its output is not code but a decision list: one row per app with an owner, a proposed action, an effort estimate and a wave number. Done well, it stops teams from starting with the hardest app, and it often finds apps nobody uses any more.

On OpenShift the main tool is the **Migration Toolkit for Applications (MTA)**, the Red Hat supported build of the open source Konveyor project. It gives you an application inventory, assessment questionnaires, source code analysis and a review screen to record the decision.

> Moving the wrong app first costs more than moving no app at all.

---

## 2. The Four Lenses

Every app is judged through four lenses. Skipping any one of them leads to bad choices.

| Lens | Questions you ask | Where the answer comes from |
|---|---|---|
| Business value | How many users? How often does it change? What does an hour of downtime cost? | App owner, analytics, incident history |
| Technical fit | Stateless? Which runtime and framework? Local files, fixed IPs, OS packages? | MTA analysis, VM inventory |
| Risk | Does anyone still understand it? Vendor support on containers? Compliance rules? | MTA questionnaire, team interviews |
| Effort | How many code changes? How much testing? Data migration? | MTA story points, team estimate |

High value with low effort goes first. Low value with high effort is a candidate to retain or retire. The loan status API scored high value and low effort, which is exactly the app Advik should have started with.

---

## 3. The Assessment Pipeline

A portfolio assessment runs through six stages. The first three gather facts, the last three turn facts into decisions.

![Assessment pipeline in two rows. Top row from left to right: inventory of apps, owners and VMs. Questionnaire giving a red, amber or green risk. Code analysis with MTA issues and story points, highlighted in yellow. An arrow leads down to the second row: score each app, value against effort, highlighted in yellow. Pick an R such as rehost, replatform or retire. Finally a black node, migration waves with easy and valuable apps first.](../images/openshift-application-assessment/1796022769939-793208354.png)

*Facts first, then scores, then decisions.*

- **Inventory:** every app, its owner, its VMs, its runtime and what it talks to.
- **Questionnaire:** MTA ships a default questionnaire about the app's dependencies, observability, deployment and team. Answers map to a red, amber or green risk.
- **Code analysis:** MTA scans source or binaries against rule sets and lists issues, each with a story point effort.
- **Score, decide, plan:** combine the facts into a value and effort score, record an action, and group apps into waves.

---

## 4. Step One: Build the Inventory

The bank's CMDB listed 140 apps, but half the entries were out of date. Advik collected live facts from every VM with a small Ansible playbook instead of trusting spreadsheets.

```yaml
- name: Collect VM facts for the assessment
  hosts: app_vms
  become: true
  gather_facts: true
  tasks:
    - name: Read service states
      ansible.builtin.service_facts:

    - name: List listening TCP ports
      ansible.builtin.command: ss -tln
      register: ports
      changed_when: false

    - name: Add one line per VM to the inventory file
      ansible.builtin.lineinfile:
        path: ./vm-inventory.csv
        line: "{{ inventory_hostname }},{{ ansible_distribution }} {{ ansible_distribution_version }},{{ ansible_memtotal_mb }},{{ ansible_facts.services | dict2items | selectattr('value.state', 'equalto', 'running') | list | length }},{{ (ports.stdout_lines | length) - 1 }}"
        create: true
        mode: "0644"
      delegate_to: localhost
      become: false
      throttle: 1
```

*One CSV line per VM: OS, memory, running services and listening ports. throttle: 1 stops hosts writing the file at the same time.*

```bash
ansible-playbook -i hosts.ini collect.yml
head -4 vm-inventory.csv
```

```plaintext
loanapi-vm01,RedHat 7.9,7821,31,3
loanapi-vm02,RedHat 7.9,7821,31,3
recon-wl01,RedHat 7.9,15885,44,9
kyc-vm01,RedHat 8.6,7680,29,4
```

Those are the first lines of Advik's file; yours will differ. Nine listening ports on the WebLogic box was already a warning sign. Advik joined this file with the CMDB on host name and added each app's owner, users per day and changes per month.

---

## 5. Step Two: Questionnaires and Code Analysis with MTA

MTA is installed from OperatorHub as the Migration Toolkit for Applications Operator, then you create a `Tackle` resource to start the hub UI. In the UI you import the app list, run the questionnaire with each owner and link each app to its Git repository for analysis. For a quick look from a laptop, the CLI runs the same analysis.

```bash
mta-cli analyze --input ./loan-status-api --output ./mta-report --target cloud-readiness --target openjdk17
```

*Scan the source against the cloud readiness and Java 17 rule sets and write an HTML report.*

The report lists issues grouped by rule, each with the file, line and a suggested fix. These are the findings that mattered most at the bank:

| Finding | Why it blocks containers | Typical fix |
|---|---|---|
| Writes to a local file path | Container file systems are thrown away on restart | Use a PVC or object storage |
| Hard coded IP or host name | Pod IPs change on every restart | Use a Service name or config |
| Session state in memory | Users lose sessions when traffic moves between pods | Store sessions in a cache like Redis |
| EJB timers or JNDI lookups | Tied to a full Java EE server | Move to JBoss EAP or a framework scheduler |
| Old Java APIs removed in 17 | The build or start fails on a modern JDK | Upgrade the library or code |

The loan status API came back with 18 story points, mostly a log file path and one hard coded URL. The reconciliation system came back with 410.

> **Note**
> 
> Story points are a relative effort signal, not hours. Use them to compare apps with each other, then ask the owning team for a real estimate on the shortlist.

---

## 6. Step Three: Score and Pick an R

Each app now gets one of the six common migration actions. MTA's review screen records the proposed action, effort estimate, business criticality and work priority.

![Decision tree from top to bottom. A yellow question asks: is anyone still using it? If no, a grey node says retire, archive data and switch off. If yes, a yellow question asks: do we own the source? If no, a white node says rehost or repurchase, a VM on OpenShift or SaaS. If yes, a yellow question asks: small MTA effort, few blocking issues? If yes, a black node says replatform, container with small changes. If no, a white node says refactor later, bigger redesign in a later wave.](../images/openshift-application-assessment/1796022770620-625846936.png)

*A simple tree that sorts most apps in under a minute each.*

| Action | What it means on OpenShift | Example at the bank |
|---|---|---|
| Rehost | Move the VM as is to OpenShift Virtualization | Vendor teller software |
| Replatform | Containerise with small changes | Loan status API |
| Refactor | Redesign parts of the app | Reconciliation on WebLogic |
| Repurchase | Replace with a SaaS or new product | Old HR leave portal |
| Retain | Leave where it is for now | Mainframe connector |
| Retire | Switch it off | SMS gateway with zero traffic |

To rank 140 apps quickly, Advik wrote a small scoring script over the joined CSV. Value comes from users and change rate; effort comes from MTA story points, with extra effort for stateful apps.

```python
import csv
import sys


def score(row):
    if row["used"] == "no":
        return "Retire", 0, 0
    value = min(int(row["users_per_day"]) // 5000, 5) + min(int(row["changes_per_month"]), 5)
    points = int(row["mta_story_points"])
    effort = 1 if points <= 20 else 2 if points <= 80 else 3
    if row["has_source"] == "no":
        return "Rehost", value, effort
    if row["stateless"] == "no":
        effort += 1
    if effort >= 4:
        return "Refactor later", value, effort
    return "Replatform", value, effort


def main(path):
    with open(path, newline="") as f:
        rows = list(csv.DictReader(f))
    results = [(r["app"], *score(r)) for r in rows]
    results.sort(key=lambda x: (x[1] == "Retire", -(x[2] - x[3])))
    print(f"{'app':<22}{'action':<16}{'value':>6}{'effort':>8}  wave")
    for app, action, value, effort in results:
        wave = "-" if action == "Retire" else 1 if value - effort >= 3 else 2 if value - effort >= 0 else 3
        print(f"{app:<22}{action:<16}{value:>6}{effort:>8}  {wave}")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "apps.csv")
```

*score.py: value minus effort decides the wave.*

```bash
python3 score.py apps.csv
```

```plaintext
app                   action           value  effort  wave
loan-status-api       Replatform          10       1  1
branch-locator        Replatform           4       1  1
kyc-upload            Replatform           5       3  2
card-dispute-portal   Replatform           4       2  2
recon-weblogic        Refactor later       1       4  3
old-sms-gateway       Retire               0       0  -
```

This is the real output for a six row sample file. The weights are a starting point. Agree them with the app owners before you trust the ranking.

---

## 7. Planning the Waves

1. **Wave 0, pilot:** two or three low effort apps to prove the build, deploy and monitoring path.
2. **Wave 1:** high value, low effort apps. Quick wins that build trust with leadership.
3. **Wave 2:** medium effort apps, using patterns and templates from wave 1.
4. **Wave 3:** refactors and stateful systems, with dedicated time from the owning teams.
5. **Alongside every wave:** retire unused apps and rehost vendor VMs that cannot change.
6. **Reassess each quarter:** scores change as teams fix issues and priorities move.

> 💡 **What changed**
> 
> Advik stopped choosing by reputation and started choosing by evidence. The same 140 apps, scored on value, fit, risk and effort, sorted themselves into a plan that leadership could read in one page.

The payoff was quick. Wave 1 moved 12 apps in eight weeks, starting with the loan status API. The assessment also found 23 apps with no real traffic, and retiring them freed 70 VMs and about ₹1.1 crore a year in licences and support. The reconciliation system went into wave 3 with a proper refactor plan.

---

## 8. Common Myths

**✅ Pros**

- Reality: a few weeks of assessment saves months of stuck migrations.
- Reality: a large share of most portfolios is rehost, retain or retire, not containers.
- Reality: tool findings need the owning team's judgement before they become estimates.
- Reality: the most critical app is rarely the right first app.

**❌ Cons**

- Myth: assessment is paperwork that slows the real work down.
- Myth: every app in the portfolio should end up as a container.
- Myth: the MTA report alone tells you exactly how long a migration takes.
- Myth: start with the most important app to show impact fast.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Trusting the CMDB as is | Apps and VMs are missing or already dead | Collect live facts from the VMs |
| Assessing code only | A valuable app with many issues gets pushed to the end | Weigh business value with effort |
| Skipping the app owners | Hidden batch jobs and partner links surface late | Run the questionnaire with each owner |
| Starting with the hardest app | Months pass with nothing to show | Pilot with low effort, high value apps |
| Forgetting to retire | You migrate and pay for apps nobody uses | Check real traffic before planning a move |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you decide which apps to move first? | Value against effort, pilot wave, quick wins |
| What are the 6 Rs? | Rehost, replatform, refactor, repurchase, retain, retire with one example each |
| What does MTA do? | Inventory, questionnaires, code analysis with rules and story points, review decisions |
| Which code patterns block containers? | Local files, fixed IPs, in memory sessions, Java EE server features |
| How do you handle apps with no source code? | Rehost with OpenShift Virtualization, or repurchase |

#### A weak answer and a strong one

> I would look at the apps and move the important ones to OpenShift first.

> I build a live inventory, run the MTA questionnaire with each owner and analyse the code for blockers like local files and in memory sessions. Then I score value against effort, record an R for each app and plan waves with a small pilot first. At my last job that put a loan status API with 18 story points in wave 1 and retired 23 unused apps.

---

## 11. Try This Today

- **Install the free CLI:** Konveyor's `kantra` is the open source version of the MTA CLI and runs with Podman on a laptop.
- **Analyse a real app:** clone Spring PetClinic from GitHub and run `kantra analyze --input ./spring-petclinic --output ./report --target cloud-readiness`, then open the HTML report.
- **Score a portfolio:** write a CSV of five apps you know, real or from your college projects, and run the scoring script from section 6.
- **Decide:** put each app through the decision tree and write one line on why it got its R.

---

## 12. Key Takeaways

- Assessment comes before migration and produces a decision list, not code.
- Judge every app on business value, technical fit, risk and effort.
- MTA gives inventory, questionnaires, code analysis with story points and a review screen.
- Pick one of six actions per app and move high value, low effort apps first.
- Retiring unused apps is often the biggest early saving.
- Next up is **Containerization**, which takes a replatform candidate from the assessment and builds a production ready image for OpenShift.
