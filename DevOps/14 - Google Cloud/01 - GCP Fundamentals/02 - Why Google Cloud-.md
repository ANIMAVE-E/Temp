# Why Google Cloud?

*Google Cloud › GCP Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-why-google-cloud

Saanvi was the only DevOps engineer at a growing edtech startup in Pune with about 2 lakh active students. Every Monday at 9 AM the founders opened a dashboard of course completions and test scores, and every Monday the report took 18 minutes to load. It ran heavy SQL against a single PostgreSQL reporting server that cost about ₹1.4 lakh a month and held 600 GB of quiz attempts. Twice that quarter the query had locked the database and slowed the live app for students in the middle of a mock test.

The CTO wanted to move the new analytics platform to a cloud and asked Saanvi a simple question in a team meeting: "AWS, Azure or Google Cloud, and why?" Saanvi had used AWS a little at a previous job and had heard that Google Cloud was "good for data", but that was a feeling, not an answer. With a budget review in two weeks, Saanvi needed a reasoned choice backed by a small test, not a blog post. This lesson walks through how that answer was built.

![Map of this topic. At the top is Why Google Cloud. Below it are six parts: what GCP is, Google's public cloud. Where it shines, data, Kubernetes, AI and network. How it is organised, organization, folders and projects. First gcloud commands, projects, regions and BigQuery. Saanvi's decision, a proof and not a guess. And interview questions, what they really ask.](../images/gcp-why-google-cloud/1796025972536-247290879.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Google Cloud Actually Is

> 💡 **In one line**
> 
> Google Cloud Platform (GCP) is Google's public cloud: a set of on demand services for compute, storage, databases, networking, data analytics and AI that run in Google's own data centres and that you pay for by usage.

When people say **Google Cloud** they usually mean GCP, the infrastructure and platform services you build on. Google also sells Google Workspace (Gmail, Docs, Drive for companies) under the wider Google Cloud brand, but as a DevOps engineer you will spend your time in GCP: Compute Engine VMs, Google Kubernetes Engine (GKE), Cloud Run, Cloud Storage, Cloud SQL, BigQuery and friends.

GCP is the third largest public cloud by revenue, behind AWS and Microsoft Azure. That ranking matters less than you think. What matters is whether its strengths match your workload, and whether your team can run it well. Google runs GCP on the same kind of global infrastructure and private network that serves Search and YouTube, and it has two regions in India: `asia-south1` in Mumbai and `asia-south2` in Delhi.

> You do not pick a cloud because it is popular. You pick it because your workload, your team and your bill all agree.

---

## 2. Where Google Cloud Shines

Every big cloud can run a VM, a database and a load balancer. The differences show up in a few areas, and these are the ones teams usually mention when they choose GCP.

| Strength | What it means in practice | Key service |
|---|---|---|
| Data analytics | Serverless warehouse, no cluster to size, pay per query or per slot | BigQuery |
| Kubernetes | Kubernetes started at Google, inspired by its internal Borg system; managed clusters with an Autopilot mode | GKE |
| Serverless containers | Run any container, scale to zero, pay per request time | Cloud Run |
| AI and ML | Gemini models, model training and serving, TPUs | Vertex AI |
| Global network | Traffic rides Google's private backbone between regions and to users | Premium Tier networking |
| Pricing details | Per second billing, automatic discounts on some VM families | Compute Engine |

The network point is easy to miss, so here is what it looks like. With the default Premium Tier, a request from a student's phone enters Google's network at the nearest edge location and then travels on Google's own fibre to the region, instead of hopping across many public internet providers.

![Path of one request on Google's network. A student in Pune opens the app. The request reaches the Google edge, the nearest entry point. It then travels on the Google backbone, private fibre, highlighted in yellow. It reaches asia-south1, Mumbai with three zones, also in yellow. Finally Cloud Run, shown in black, answers the request.](../images/gcp-why-google-cloud/1796025974136-55041816.png)

*With Premium Tier networking, most of the journey happens on Google's private backbone.*

A few of these deserve a sentence more. Compute Engine bills VMs per second after the first minute. Some machine families get **sustained use discounts** automatically when a VM runs for a large part of the month, and **committed use discounts** give bigger savings for a 1 or 3 year commitment. Compute Engine can also **live migrate** most VMs to another host during maintenance, so routine host patching does not reboot your servers.

GCP is not the best at everything. AWS still has the widest catalogue of services and the biggest pool of engineers who know it. Azure fits naturally in companies already deep in Microsoft licences and Active Directory. A fair engineer says both things out loud.

---

## 3. How GCP Is Organised: The Resource Hierarchy

Before running a single command you need to know where things live. GCP arranges everything in a tree, and permissions and policies flow down that tree.

![GCP resource hierarchy from top to bottom. The Organization node, learnkart.in tied to your domain, is at the top in black. Under it are folders such as Engineering, Data and Finance. Under folders are projects such as learnkart-analytics-prod, highlighted in yellow. Each project contains resources like VMs, buckets and BigQuery datasets, and each project is linked to a billing account, shown in grey, that pays for it.](../images/gcp-why-google-cloud/1796025973421-33041427.png)

*Everything you create lives inside a project, and every project sits somewhere in this tree.*

- **Organization:** the root node, linked to your company's Google Workspace or Cloud Identity domain.
- **Folders:** optional groups for teams, departments or environments.
- **Projects:** the unit of almost everything: APIs are enabled per project, resources belong to one project, and billing attaches to a project. Each has a globally unique project ID and a numeric project number.
- **Resources:** the actual VMs, buckets, clusters and datasets.

An IAM role granted at a folder applies to every project inside it. Teams that come from AWS often map a GCP project to an AWS account, which is a decent first mental model.

---

## 4. Your First gcloud Commands

The `gcloud` CLI is how DevOps engineers work with GCP day to day. You can install the Google Cloud CLI locally or open **Cloud Shell** in the console, a free browser terminal with `gcloud`, `bq`, `kubectl` and Terraform already installed. The outputs below are from Cloud Shell; your project names and numbers will differ.

#### Point gcloud at the right project and region

```bash
gcloud config set project learnkart-analytics
gcloud config set compute/region asia-south1
gcloud config list
```

*Set the default project and region once, so every later command uses them.*

```plaintext
[compute]
region = asia-south1
[core]
account = saanvi@learnkart.in
disable_usage_reporting = True
project = learnkart-analytics

Your active configuration is: [default]
```

#### Which Indian regions and zones can I use?

```bash
gcloud compute regions list --filter="name~^asia-south"
gcloud compute zones list --filter="region:asia-south1"
```

```plaintext
NAME         CPUS  DISKS_GB  ADDRESSES  RESERVED_ADDRESSES  STATUS  TURNDOWN_DATE
asia-south1  0/24  0/4096    0/8        0/8                 UP
asia-south2  0/24  0/4096    0/8        0/8                 UP
NAME           REGION       STATUS  NEXT_MAINTENANCE  TURNDOWN_DATE
asia-south1-c  asia-south1  UP
asia-south1-b  asia-south1  UP
asia-south1-a  asia-south1  UP
```

The CPUS column shows your quota usage, for example 0 of 24 vCPUs used. Quotas are per project and per region, and you can request increases.

#### Turn on the APIs you need

```bash
gcloud services enable bigquery.googleapis.com run.googleapis.com
gcloud services list --enabled --filter="name:bigquery"
```

*In GCP almost every service is an API you must enable in the project before using it.*

```plaintext
NAME                            TITLE
bigquery.googleapis.com         BigQuery API
bigquerystorage.googleapis.com  BigQuery Storage API
```

Enabling one API can switch on a few related ones, so your list may show more BigQuery APIs than this.

#### Feel BigQuery for yourself

```bash
bq query --use_legacy_sql=false \
'SELECT word, SUM(word_count) AS total
 FROM `bigquery-public-data.samples.shakespeare`
 GROUP BY word ORDER BY total DESC LIMIT 3'
```

*This queries a free public dataset. No cluster, no server, nothing to size.*

```plaintext
Waiting on bqjob_r4c1d2e3f4a5b6c7_0000019a2b3c4d5e_1 ... (0s) Current status: DONE
+------+-------+
| word | total |
+------+-------+
| the  | 25568 |
| I    | 21028 |
| and  | 19649 |
+------+-------+
```

> **Note**
> 
> The free tier includes 1 TiB of BigQuery query processing and 10 GiB of storage every month. Always check how much a query will scan with `bq query --dry_run` before running it on large tables.

---

## 5. GCP Compared With AWS and Azure

You will be asked to compare clouds in meetings and interviews. Knowing the equivalent names makes you useful on day one.

| Need | Google Cloud | AWS | Azure |
|---|---|---|---|
| Virtual machines | Compute Engine | EC2 | Virtual Machines |
| Managed Kubernetes | GKE | EKS | AKS |
| Serverless containers | Cloud Run | App Runner, Fargate | Container Apps |
| Object storage | Cloud Storage | S3 | Blob Storage |
| Data warehouse | BigQuery | Redshift | Synapse Analytics, Fabric |
| Account boundary | Project | Account | Subscription |
| CLI | gcloud, bq, gsutil | aws | az |

The names change but the ideas carry over. An engineer who understands networking, IAM and containers on one cloud can be productive on another within weeks.

---

## 6. Saanvi's Decision, Done Properly

Instead of arguing in meetings, Saanvi ran a two week proof of concept using the free trial credits that new Google Cloud customers get. The whole test cost the company nothing.

1. **Write down the real workload:** 600 GB of quiz data growing about 40 GB a month, 12 dashboard queries, read mostly on Monday mornings.
2. **Create a project:** `learnkart-analytics-poc` in `asia-south1`, because student data should stay in India.
3. **Load a copy of the data:** export tables to CSV in Cloud Storage, then load them into a BigQuery dataset with `bq load`.
4. **Run the slow report:** the 18 minute PostgreSQL query finished in 9 seconds in BigQuery.
5. **Estimate cost:** use `--dry_run` to see bytes scanned per query, then the Google Cloud pricing calculator for a monthly figure.
6. **Check the team fit:** the app already ran in Docker, so Cloud Run looked like a gentle next step after analytics.

```bash
bq mk --location=asia-south1 --dataset learnkart-analytics-poc:quiz
bq load --source_format=CSV --skip_leading_rows=1 --autodetect \
  quiz.attempts gs://learnkart-poc-export/attempts-*.csv
```

*Create a dataset in Mumbai and load the exported CSV files from a Cloud Storage bucket.*

```plaintext
Dataset 'learnkart-analytics-poc:quiz' successfully created.
Waiting on bqjob_r7a8b9c0d1e2f3a4_0000019a2b4f6e21_1 ... (41s) Current status: DONE
```

The estimate came to well under a third of the ₹1.4 lakh reporting server, and the live database never got locked again because reports no longer touched it. Saanvi presented one slide: the workload, the 9 second result, the monthly estimate and one honest risk, that only Saanvi knew GCP so far. The CTO approved it in ten minutes.

> 💡 **What changed**
> 
> Saanvi did not prove that Google Cloud is the best cloud. Saanvi proved that it was the right cloud for this workload, with numbers from a real test. That is the only kind of cloud choice that survives a budget review.

---

## 7. Common Myths

**✅ Pros**

- Reality: GCP runs full production systems for banks, retailers and startups, not just side projects.
- Reality: every cloud can be cheap or expensive; the bill depends on your design and discounts.
- Reality: Kubernetes, Linux and Terraform skills transfer directly between clouds.
- Reality: GCP has two Indian regions, Mumbai and Delhi, for data residency and low latency.

**❌ Cons**

- Myth: Google Cloud is only for data science teams.
- Myth: Google Cloud is always cheaper than AWS.
- Myth: learning GCP means starting from zero if you know AWS.
- Myth: you must host in the US or Singapore to use Google Cloud.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Choosing a cloud from blog posts | The choice falls apart at the first budget review | Run a small proof of concept on your real workload |
| Putting everything in one project | Permissions and bills get tangled across teams | Use separate projects per environment and team |
| Forgetting to set a budget alert | A forgotten VM or query eats your credits | Create a budget with email alerts on day one |
| Running SELECT * on big BigQuery tables | You pay for every column scanned | Select only needed columns and use --dry_run |
| Picking a US region by default | Higher latency for Indian users, possible compliance issues | Use asia-south1 or asia-south2 unless there is a reason not to |

---

## 9. Interview Questions on This Topic

Cloud selection questions test judgement more than memory. Interviewers want balance, not fandom.

| Question | What a strong answer includes |
|---|---|
| Why would a company choose GCP? | BigQuery, GKE, Cloud Run, Vertex AI, network, and a real workload fit |
| What is a GCP project? | The container for resources, APIs, IAM and billing, with a unique project ID |
| Explain the resource hierarchy | Organization, folders, projects, resources, and policy inheritance |
| How does GCP billing save money? | Per second billing, sustained use and committed use discounts, budgets |
| GCP vs AWS for a new startup? | Depends on workload and team skills; name service equivalents and trade offs |

#### A weak answer and a strong one

> Google Cloud is good because it is made by Google and it is cheaper than AWS.

> GCP is the third largest cloud, and its strengths are BigQuery for analytics, GKE since Kubernetes came from Google, Cloud Run for serverless containers and its private global network. It has two Indian regions. For a data heavy workload I would pick it after a small proof of concept. At my last company we moved weekly reports from PostgreSQL to BigQuery and cut an 18 minute query to 9 seconds.

The second answer names specific services, admits that the choice depends on the workload and ends with a result the candidate can defend in follow up questions.

---

## 10. Try This Today

Get hands on with GCP in about 30 minutes without spending money.

- **Sign up:** create a Google Cloud account; new customers get free trial credits, and the always free tier stays after the trial.
- **Set a budget:** in Billing, create a budget of ₹500 with alerts at 50%, 90% and 100%.
- **Open Cloud Shell:** click the terminal icon in the console and run `gcloud config list`.
- **Explore regions:** run `gcloud compute regions list` and find the two Indian regions.
- **Query BigQuery:** run the Shakespeare query from section 4, then try it with `--dry_run` and note the bytes it would process.

---

## 11. Key Takeaways

- GCP is Google's public cloud, third by revenue, with Mumbai and Delhi regions in India.
- Its standout strengths are BigQuery, GKE, Cloud Run, Vertex AI and Google's private network.
- Everything lives in projects, which sit under folders and an organization, and policies flow downwards.
- gcloud and bq are your daily tools, and APIs must be enabled per project.
- Pick a cloud with a proof of concept on your real workload, not on reputation.
- Next up is **Cloud Deployment Models**, which explains public, private, hybrid and multi cloud setups and when each one makes sense.
