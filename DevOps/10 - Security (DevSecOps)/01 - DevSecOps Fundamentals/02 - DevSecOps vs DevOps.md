# DevSecOps vs DevOps

*Security (DevSecOps) › DevSecOps Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-vs-devops

Sara was a DevOps engineer at a health tech SaaS company in Pune that sold appointment and billing software to 140 clinics. Six product squads shipped about 60 deploys a week through GitHub Actions and Terraform. By every DevOps measure the team was doing well: small changes, fast pipelines, quick rollbacks. Security sat outside all of that. Two security engineers handled a Jira queue called *Security Review*, and the average ticket waited six working days.

Six days felt like forever to squads that shipped daily, so people learned to mark changes as "minor" and skip the queue. One of those minor changes was a Terraform edit to debug a slow query. It opened PostgreSQL port 5432 on a staging database to `0.0.0.0/0`. That staging database held a copy of production with 1.8 lakh patient records. Eleven days later an independent researcher emailed the support inbox with a screenshot of the table list.

Closing the port took Sara ten minutes. The legal and customer work took three weeks. In the postmortem the CTO said, "We are good at DevOps. Why did this still happen?" The honest answer was that the team practised DevOps without security inside it. This lesson explains exactly what changes when you move from DevOps to DevSecOps, and what stays the same.

![Map of this topic. A black header node reads DevSecOps vs DevOps and points to six parts. What really changes, security joins the loop. Guardrails in the PR, Trivy on Terraform. Goals and metrics, speed plus safety. Sara's open port, 1.8 lakh records exposed. Who owns what, devs, platform and security. Interview questions, what they really ask.](../images/security-devsecops-vs-devops/1796025994284-356519895.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Changes and What Stays the Same

> 💡 **In one line**
> 
> DevSecOps is DevOps with security built into the same pipelines, tools and team habits, so that every change is checked for risk automatically and security is owned by the whole team instead of a separate gate at the end.

DevSecOps does not replace DevOps. It keeps everything DevOps already gives you: version control for everything, CI/CD, infrastructure as code, small batches, monitoring and blameless postmortems. It then adds one more question to every step: *is this change safe?*

- **Stays the same:** the pipeline, the deploy frequency, the tools your squads already use, the habit of automating anything you do twice.
- **Changes:** security checks run inside that pipeline, security rules are written as code, findings go to the developer who made the change, and security has numbers on the team dashboard.
- **Disappears:** the separate ticket queue for routine changes. People still review high risk designs, but they stop reviewing every port number by hand.

> DevOps asks how fast can we ship safely. DevSecOps makes sure the word safely includes security.

---

## 2. Goals, Metrics and Ownership Side by Side

Here is the comparison interviewers expect you to explain in your own words.

| Area | DevOps | DevSecOps |
|---|---|---|
| Main goal | Ship value fast and keep systems stable | The same, plus keep every change free of known security risk |
| Who owns security | Mostly the security team | Everyone, with the security team setting rules and coaching |
| When security runs | Before big releases or after incidents | On every commit, pull request and deploy |
| How rules are kept | Wiki pages and checklists | Code: scanner configs, policies, pipeline jobs |
| Typical pipeline | Build, test, deploy | Build, test, scan, policy check, deploy |
| Key metrics | DORA metrics for speed and stability | DORA metrics plus time to fix vulnerabilities |
| Evidence for audits | Collected by hand before the audit | Produced by the pipeline on every run |

The last row matters more than beginners expect. Sara's company sold to clinics that asked for security questionnaires every year. With DevSecOps, the answer to "how do you check infrastructure changes?" becomes a link to pipeline runs instead of a spreadsheet someone fills in on a Friday night.

---

## 3. The Pipeline Before and After

The clearest way to see the difference is to look at one pull request in each world.

![Two pipelines, one above the other. Top row, plain DevOps, left to right: DevOps PR with build, test and merge. Then a grey review ticket that waits about 6 days. Then release, or a quiet bypass. Bottom row, DevSecOps, left to right: DevSecOps PR with build, test and scans, in yellow. Then policy as code that blocks risky changes, in yellow. Then a black final node, release the same day with evidence.](../images/security-devsecops-vs-devops/1796025995016-301154963.png)

*The security check moves from a slow queue beside the pipeline into the pipeline itself.*

Here is the Terraform workflow Sara's platform team ran before the incident. It is good DevOps: formatting, initialisation and validation on every pull request.

```yaml
name: infra
on:
  pull_request:
    paths: ["infra/**"]
permissions:
  contents: read
jobs:
  validate:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
      - run: terraform -chdir=infra fmt -check
      - run: terraform -chdir=infra init -backend=false
      - run: terraform -chdir=infra validate
```

*.github/workflows/infra.yml, the DevOps version*

And here is the DevSecOps version. Only one step is new, but it changes who catches the mistake and when.

```yaml
name: infra
on:
  pull_request:
    paths: ["infra/**"]
permissions:
  contents: read
jobs:
  validate:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
      - run: terraform -chdir=infra fmt -check
      - run: terraform -chdir=infra init -backend=false
      - run: terraform -chdir=infra validate
      - name: Misconfiguration scan
        run: >-
          docker run --rm -v "$PWD/infra:/src"
          aquasec/trivy:0.57.0 config
          --severity HIGH,CRITICAL --exit-code 1 /src
```

*.github/workflows/infra.yml, the DevSecOps version*

- **trivy config:** scans infrastructure as code such as Terraform, Kubernetes YAML and Dockerfiles for risky settings.
- **--severity HIGH,CRITICAL:** reports only serious problems, so squads are not flooded on day one.
- **--exit-code 1:** makes the step fail when it finds one, which turns a report into a gate.
- **Pinned image tag:** `0.57.0` keeps results stable; bump it on purpose, not by accident.

> **Note**
> 
> A scan that never fails the build is a report, not a control. Decide which findings block a merge, write that down in the pipeline, and treat changes to that rule like any other code change, with review.

---

## 4. Catching Sara's Open Port in the Pull Request

This is the kind of change that slipped through. It looks harmless in a diff of three lines.

```hcl
resource "aws_security_group" "staging_db" {
  name   = "staging-db"
  vpc_id = var.vpc_id

  ingress {
    description = "Postgres for debugging"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
```

*infra/staging_db.tf*

With the new step, the pull request fails in about 20 seconds. The output below is trimmed from a GitHub hosted runner; wording can differ slightly between Trivy versions.

```plaintext
staging_db.tf (terraform)

Failures: 1 (HIGH: 0, CRITICAL: 1)

AVD-AWS-0107 (CRITICAL): Security group rule allows ingress from public internet.
Opening up ports to the public internet is generally to be avoided.
See https://avd.aquasec.com/misconfig/avd-aws-0107
  staging_db.tf:10
    via staging_db.tf:5-11 (ingress)

Error: Process completed with exit code 1.
```

The developer who opened the pull request sees the problem while the change is still fresh, in the tool they already use. The fix is to allow only the network that really needs the database, here the private range of the VPC where the app runs.

```hcl
resource "aws_security_group" "staging_db" {
  name   = "staging-db"
  vpc_id = var.vpc_id

  ingress {
    description = "Postgres from app subnets only"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["10.20.0.0/16"]
  }
}
```

*The fixed rule. Engineers who need to debug use a bastion host or AWS Systems Manager Session Manager instead of a public port.*

Notice what did not happen. Nobody opened a ticket. Nobody waited six days. The security team did not even see this pull request, because the rule they wrote once did the job for them.

---

## 5. Who Does What Now

The biggest change in DevSecOps is not a tool. It is who is responsible for what.

![A loop of four steps from top to bottom. A black node, security team, writes rules and coaches. It points to the platform team, which puts rules in pipelines. That points to developers, in yellow, who fix findings in their PR. That points to production, which is monitored and patched. An arrow labelled lessons and new rules goes from production back to the security team.](../images/security-devsecops-vs-devops/1796025995695-201967733.png)

*Security becomes a loop shared by three groups, not a gate owned by one.*

| Role | In DevOps | In DevSecOps |
|---|---|---|
| Developers | Write code and tests, fix failing builds | Also fix security findings in their own pull requests |
| Platform or DevOps team | Build and run pipelines and infrastructure | Also add scanners, policies and secure defaults to every pipeline |
| Security team | Review changes by hand, run audits | Write rules as code, tune noise, coach squads, handle hard cases |
| Security champions | Usually do not exist | One trained developer per squad who answers first questions |
| Managers | Track delivery speed | Track delivery speed and open critical findings together |

At Sara's company the two security engineers stopped reviewing routine tickets. They spent that time writing rules, tuning false positives and running a monthly session for the six squad champions. Their queue shrank from about 45 open tickets to under 10, and the tickets that remained were real design reviews worth a human's time.

---

## 6. Measuring Both Speed and Safety

DevOps teams usually track the DORA metrics: deployment frequency, lead time for changes, change failure rate and how long it takes to recover from a failed deployment. DevSecOps keeps all four and adds a few security numbers next to them.

| Metric | What it tells you | A sensible starting target |
|---|---|---|
| Mean time to fix critical findings | How fast real risk is removed | Days, not months; many teams start at 7 to 15 days |
| Critical findings older than target | Risk the team is carrying knowingly | Zero, or each one has a written exception |
| Repos with scanning switched on | Coverage of your guardrails | 100% of production repositories |
| Builds blocked by security | Whether the gates are doing anything | Some, falling over time as habits improve |
| Secrets found after push | How well earlier layers work | Falling towards zero |

Put these on the same dashboard as the DORA metrics. If deploy frequency drops sharply after adding scans, the gates are too slow or too noisy and need tuning. If it stays flat while critical findings fall, DevSecOps is working.

---

## 7. Sara's Incident, Replayed Properly

Here is the plan Sara's team rolled out over the next six weeks, and how the same mistake plays out afterwards.

1. **Contain:** close the rule, rotate the database password, check database and VPC flow logs for unknown connections, and tell legal and affected clinics.
2. **Remove the bad pattern:** stop copying production data into staging and use masked or generated data instead.
3. **Add the guardrail:** the Trivy step from section 3 runs on every pull request that touches `infra/`.
4. **Make it required:** branch protection on `main` marks the infra check as required, so nobody can merge around it.
5. **Close the queue:** routine changes no longer need a Security Review ticket; only new data flows and new external integrations do.
6. **Measure:** the weekly squad dashboard shows open critical findings beside deploy frequency.

> 💡 **What changed**
> 
> Four months later a new developer added a debug rule with 0.0.0.0/0 on port 6379 for Redis. The pull request failed in 20 seconds with AVD-AWS-0107. The developer switched to Session Manager, pushed again and merged the same afternoon. Deploys stayed at about 60 a week. The security team only heard about it in the monthly report.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Treating DevSecOps as a new team | A new silo forms and the old queue comes back | Put security work into existing squads and pipelines |
| Building a second pipeline just for security | Two pipelines drift apart and one gets ignored | Add security steps to the pipeline you already have |
| Scanning without failing the build | Reports pile up and nobody acts | Block on HIGH and CRITICAL, report the rest |
| Sending findings to the security team | Fixes wait for the person with the least context | Send findings to the author of the change |
| Measuring only speed | Security debt grows quietly | Track critical finding age next to DORA metrics |
| Keeping exceptions in chat | Nobody knows why a rule is skipped | Record exceptions in code with a reason and expiry date |

---

## 9. Common Myths

**✅ Pros**

- Reality: DevSecOps is DevOps done properly, with security as one more quality check.
- Reality: fast scans in the pull request usually add a minute or two, far less than a review queue.
- Reality: the security team still exists and focuses on rules, coaching and hard problems.
- Reality: tools help, but ownership, required checks and metrics are what make them work.

**❌ Cons**

- Myth: DevSecOps is a separate methodology that competes with DevOps.
- Myth: adding security to the pipeline always slows delivery down.
- Myth: once developers own security, the security team is no longer needed.
- Myth: buying a scanner turns a DevOps team into a DevSecOps team.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the difference between DevOps and DevSecOps? | Same pipelines and culture, security built in, shared ownership, rules as code |
| Does DevSecOps slow teams down? | Fast automated checks replace slow manual queues; tune noise to keep it fast |
| Who owns security in DevSecOps? | Everyone; security team writes rules and coaches, developers fix their findings |
| What would you add first to a DevOps pipeline? | Secrets scanning, dependency scanning, IaC scanning, with clear fail rules |
| How do you measure success? | DORA metrics plus time to fix critical findings and scan coverage |

#### A weak answer and a strong one

> DevSecOps is DevOps plus security. We add a security team to the DevOps process.

> DevSecOps keeps everything DevOps gives us, the same pipelines and small fast changes, and builds security into them. Instead of a review queue, rules live as code, like a Trivy IaC scan that fails a pull request with a public security group. Developers fix their own findings, the security team writes rules and coaches, and we track time to fix critical findings next to the DORA metrics. In my last team that removed a six day review wait without dropping deploy frequency.

The strong answer shows that DevSecOps extends DevOps, gives a concrete control, explains ownership and ends with a measurable result.

---

## 11. Try This Today

This exercise is free and runs on your laptop with Docker in about 15 minutes. No cloud account is needed, because Trivy only reads the files.

```bash
mkdir iac-lab && cd iac-lab || exit
cat > main.tf <<'EOF'
resource "aws_security_group" "db" {
  name = "lab-db"
  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
EOF
docker run --rm -v "$PWD:/src" aquasec/trivy:0.57.0 config /src
```

- **Step 1:** run the commands and find AVD-AWS-0107 in the output. Note the other, lower severity findings too.
- **Step 2:** change the CIDR to `10.0.0.0/16`, run the scan again and confirm the critical finding is gone.
- **Step 3:** add `--severity HIGH,CRITICAL --exit-code 1` and check the exit code with `echo $?` before and after the fix.
- **Step 4:** push the files to a personal GitHub repository and add the DevSecOps workflow from section 3. Open a pull request with the bad rule and watch it fail.

---

## 12. Key Takeaways

- DevSecOps extends DevOps; it keeps the same pipelines and culture and builds security into them.
- Security rules become code that runs on every pull request, and serious findings fail the build.
- Developers fix their own findings, the platform team wires in guardrails, and the security team writes rules and coaches.
- Track security numbers, like time to fix critical findings, on the same dashboard as the DORA metrics.
- A good DevSecOps change removes slow manual queues instead of adding new ones.
- Next up is **Shift Left Security**, which shows how to move each check as early as possible, right into the editor and the pull request.
