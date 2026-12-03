# Migration Strategies (6Rs)

*AWS › Migration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-migration-strategies-6rs

Aarav led the cloud team at an insurance broker in Chennai. The company ran 64 applications on 210 virtual machines in a rented data centre, and the colocation bill was ₹38 lakh a month. In March the landlord confirmed the lease would end in 9 months. The board's instruction was short: move everything to AWS, as it is, in 6 months.

Aarav had seen this go wrong at a previous job. That team copied every server to EC2 without asking what each one did. They migrated a quote engine nobody had opened in two years, a reporting server whose only job was to email a PDF to a manager who had left, and an Oracle database that then cost more on AWS than on premises. The cloud bill was higher than the old data centre for a full year.

So Aarav asked for four weeks before moving a single server, and spent them answering one question per application: what is the right thing to do with this one? The framework for that question is the 6 Rs.

![Map of this topic. At the top is Migration Strategies (6Rs). Below it are six parts: what the 6 Rs are, one choice per app. Discovery first, servers, users and links. Each R explained, with AWS tools. Decision flow, four questions per app. Aarav's plan, 64 apps in 8 months. And interview questions, what they really ask.](../images/aws-migration-strategies-6rs/1796033506743-16761287.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the 6 Rs Are

> 💡 **In one line**
> 
> The 6 Rs are six standard choices for each application in a cloud migration: Retire, Retain, Repurchase, Rehost, Replatform and Refactor, so that every app gets the amount of effort it actually deserves.

The idea comes from a Gartner model of five Rs from 2010, which AWS expanded into six in its migration guidance. AWS now lists a seventh, **Relocate**, for moving whole virtualised environments, such as VMware workloads, to a VMware based platform on AWS without touching each VM. Interviews and most job descriptions still say "6 Rs", so learn all seven and know why the seventh was added.

The key word is *each*. The Rs are not a choice for the whole company. A single portfolio almost always ends up with a mix: some apps switched off, a large group rehosted for speed, a few rebuilt because they matter most.

---

## 2. Each R Explained, With AWS Tools

| Strategy | What you do | Example | Typical AWS tools |
|---|---|---|---|
| Retire | Switch the app off and archive its data | A quote engine with zero logins in 90 days | S3 Glacier for archived data |
| Retain | Keep it where it is for now and revisit later | A mainframe billing system with a licence till 2028 | None yet; maybe Direct Connect to reach it |
| Repurchase | Replace it with a SaaS product | On premises Exchange to Microsoft 365, an HR tool to a SaaS HRMS | AWS Marketplace, data export tools |
| Rehost | Move the servers as they are (lift and shift) | A Windows policy printing server | AWS Application Migration Service (MGN) |
| Replatform | Move with small changes to use managed services | Self run MySQL to Amazon RDS, Tomcat to Elastic Beanstalk | AWS DMS, RDS, Elastic Beanstalk |
| Refactor | Re architect the app to be cloud native | A claims portal split into services on ECS or Lambda | ECS, EKS, Lambda, API Gateway, DynamoDB |
| Relocate | Move a whole virtualised platform without changing VMs | A VMware cluster moved to a VMware based service on AWS | VMware based services on AWS |

Rehost is the fastest per app, often days. Refactor is the slowest, often months, but gives the most benefit later: autoscaling, lower running cost, faster releases. The usual advice is to rehost first to hit a deadline, then improve the apps that earn it once they are on AWS. Teams often call this approach "migrate then modernise".

> **Note**
> 
> Replatform does not mean rewriting code. Moving a database to Amazon RDS while the app keeps the same JDBC driver is replatforming. If you are changing the app's architecture, you are refactoring.

---

## 3. Discovery First: Know What You Have

You cannot pick an R for an app you do not understand. Discovery collects, for every server: size, utilisation, operating system, what runs on it and what it talks to. At scale, teams use tools such as AWS Application Discovery Service or Migration Evaluator to collect this automatically. On a small estate, or to double check a tool's results, a few Linux commands go a long way.

#### How big is this server, really?

```bash
nproc
free -g | awk '/Mem:/{print $2" GB RAM"}'
df -h --total | tail -1
```

*CPU count, total RAM and total disk. Compare these with real usage before sizing the EC2 instance.*

```plaintext
8
31 GB RAM
total           500G  212G  288G  43% -
```

*Example output from a RHEL 8 VM in Aarav's data centre.*

#### Who does it talk to?

```bash
sudo ss -tnp state established
```

*Lists live TCP connections with the process that owns each. Run it a few times across a day, because batch jobs connect only at certain hours.*

```plaintext
Recv-Q Send-Q Local Address:Port  Peer Address:Port Process
0      0        10.20.4.15:48212   10.20.6.31:1521  users:(("java",pid=2214,fd=88))
0      0        10.20.4.15:39874   10.20.6.40:445   users:(("java",pid=2214,fd=91))
0      0        10.20.4.15:51022   10.20.1.12:25    users:(("java",pid=2214,fd=95))
```

*Example output. Port 1521 is an Oracle database, 445 is an SMB file share and 25 is an SMTP mail relay. All three must move with this app or stay reachable from AWS.*

Those three lines are why migrations are planned in **waves** of related apps. Move the app without its Oracle database, and every query now crosses a VPN from AWS to Chennai and back.

---

## 4. Turning the Inventory Into Decisions

Aarav's team exported discovery data and login counts into a simple spreadsheet. Here are 8 of the 64 rows.

```plaintext
app,users_90d,saas_option,must_stay,change_needed
claims-portal,5400,no,no,rebuild
agent-mobile-api,3100,no,no,tweak
old-quote-engine,0,no,no,none
hr-leave-system,620,yes,no,none
email-exchange,700,yes,no,none
policy-printing,180,no,no,none
mainframe-billing,900,no,yes,none
reports-batch,40,no,no,tweak
```

*`inventory.csv`: users in the last 90 days, whether a SaaS product could replace it, whether something forces it to stay, and how much change the team wants.*

A short Python script applied the same four questions to every row, so nobody argued app by app from memory.

```python
import csv
import sys
from collections import Counter


def pick(row):
    if int(row["users_90d"]) == 0:
        return "Retire"
    if row["saas_option"] == "yes":
        return "Repurchase"
    if row["must_stay"] == "yes":
        return "Retain"
    return {"none": "Rehost", "tweak": "Replatform", "rebuild": "Refactor"}[row["change_needed"]]


counts = Counter()
with open(sys.argv[1], newline="") as f:
    for row in csv.DictReader(f):
        r = pick(row)
        counts[r] += 1
        print(f"{row['app']:<20} {r}")

print()
for r, n in counts.most_common():
    print(f"{r:<11} {n}")
```

*`classify.py`: the rules run in a fixed order, the same order as the decision flow in the next section.*

```bash
python3 classify.py inventory.csv
```

```plaintext
claims-portal        Refactor
agent-mobile-api     Replatform
old-quote-engine     Retire
hr-leave-system      Repurchase
email-exchange       Repurchase
policy-printing      Rehost
mainframe-billing    Retain
reports-batch        Replatform

Replatform  2
Repurchase  2
Refactor    1
Retire      1
Rehost      1
Retain      1
```

*Output of the script on the sample file.*

The script is only a first pass. Its real value is that it forces a written answer for every app, which the business owner then confirms or challenges.

---

## 5. A Decision Flow for Each Application

![Decision flow from top to bottom. First question, in yellow: still used? Check 90 days of logins. If no, Retire, switch it off, in grey. If yes, next question: can a SaaS replace it? If yes, Repurchase, move to SaaS. If no, next question: must it stay for now, because of licence, latency or a contract? If yes, Retain, revisit later. If no, last question: how much change? None leads to Rehost, as it is. Small leads to Replatform, managed services. Big leads to Refactor, cloud native, shown as the black box.](../images/aws-migration-strategies-6rs/1796033508094-986421811.png)

*Ask the cheap questions first. Most effort is saved by the first two.*

1. **Is it still used?** Check logins, API calls or batch runs for 90 days. Zero means retire, after the owner signs off and the data is archived.
2. **Can a SaaS replace it?** Email, HR, ticketing and CRM rarely need to be run by you.
3. **Must it stay for now?** A licence that cannot move, very low latency to factory machines, or a regulator decision in progress means retain and revisit.
4. **How much change?** No change needed means rehost. A clear managed service fit, like RDS, means replatform. A business critical app that needs to scale or ship faster means refactor.

---

## 6. Aarav's Plan, Wave by Wave

After discovery, the 64 applications split like this.

| Strategy | Apps | Why |
|---|---|---|
| Retire | 9 | No real users in 90 days; data archived to S3 Glacier |
| Retain | 4 | Mainframe billing and three apps tied to a licence ending in 2028 |
| Repurchase | 6 | Email, HR, helpdesk and three small internal tools moved to SaaS |
| Rehost | 32 | Stable apps with no reason to change now |
| Replatform | 10 | Self run MySQL and SQL Server moved to Amazon RDS |
| Refactor | 3 | Claims portal, agent mobile API and policy search |

![Timeline in two rows. First row: discover in weeks 1 to 4, then assign an R in weeks 5 to 7, highlighted in yellow, then wave 1 with 12 low risk rehosts. Second row: waves 2 to 4, rehost and replatform. Then refactor the 3 core apps, in yellow. Finally the data centre exit in month 8, shown as the black outcome box.](../images/aws-migration-strategies-6rs/1796033510025-806385661.png)

*Retiring and repurchasing first shrank the number of servers to move before any wave started.*

Retiring 9 apps and repurchasing 6 removed 41 of the 210 VMs before a single migration wave. The rehost waves used AWS Application Migration Service, and the database moves used AWS DMS. The three refactors ran in parallel and the last one went live in month 8, a month before the lease ended. The first full AWS bill was ₹24 lakh, against the old ₹38 lakh colocation bill.

> 💡 **Why it worked**
> 
> The deadline was met by rehosting the majority, not by rushing everything. The time saved by retiring and repurchasing was spent where it mattered: three apps that customers touched every day.

---

## 7. Common Myths

**✅ Pros**

- Reality: most portfolios use four or five Rs at once.
- Reality: rehost is a valid first step; optimise once the app runs on AWS.
- Reality: retire and repurchase are often the biggest savings in the whole project.
- Reality: retain is a decision with a review date, not a failure.

**❌ Cons**

- Myth: a company picks one strategy for the whole migration.
- Myth: lift and shift is always a mistake.
- Myth: every app must be moved to count as migrated.
- Myth: keeping an app on premises means the migration failed.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skipping discovery | Unknown dependencies break apps after cutover | Map connections with tools and ss over several days |
| Refactoring everything | The deadline slips and the data centre lease runs out | Refactor only the few apps that earn it |
| Rehosting oversized VMs one to one | The cloud bill exceeds the old data centre | Right size from real utilisation data |
| Retiring without the owner's sign off | A quarterly job someone needed disappears | Get written approval and archive the data first |
| Moving an app without its database | Every query crosses the VPN and pages crawl | Plan waves of apps that talk to each other |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are the 6 Rs? | All six with an example each, plus Relocate as the seventh |
| Rehost vs replatform vs refactor? | Amount of change, time per app, long term benefit |
| How do you choose an R for an app? | Usage, SaaS options, constraints, change needed, business value |
| Why plan migrations in waves? | Dependencies, risk control, learning from early waves |
| When is retain the right choice? | Licences, latency, compliance; with a review date |

#### A weak answer and a strong one

> The 6 Rs are rehost, replatform, refactor and a few others. Rehost is the best because it is fastest.

> The 6 Rs are retire, retain, repurchase, rehost, replatform and refactor, and AWS now adds relocate. I pick one per application from usage, SaaS options, constraints and business value. On a 64 app migration we retired 9 and repurchased 6 before any wave, rehosted 32 with Application Migration Service, moved 10 databases to RDS and refactored 3 core apps.

The strong answer names all of them, shows a method for choosing, and gives real numbers from a real plan.

---

## 10. Try This Today

No AWS account needed for this one.

- **List your apps:** write down 8 to 10 applications you know, from work, college or your own projects.
- **Fill the columns:** add users in the last 90 days, a SaaS option, anything forcing it to stay, and the change you would want.
- **Run the script:** save `classify.py` from this lesson and run it on your file.
- **Challenge it:** for each result, write one line on whether you agree and why. The disagreements are where the real thinking is.

---

## 11. Key Takeaways

- The 6 Rs are retire, retain, repurchase, rehost, replatform and refactor; AWS now also lists relocate.
- Choose an R per application, never one for the whole portfolio.
- Discovery comes first: size, usage and dependencies decide the strategy.
- Retire and repurchase shrink the migration before it starts.
- Rehost to meet deadlines, then replatform or refactor the apps that earn it.
- Next up is **Application Migration**, which shows how to actually move servers and apps to AWS with AWS Application Migration Service.
