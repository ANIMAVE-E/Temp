# IaaS, PaaS & SaaS

*Google Cloud › GCP Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-iaas-paas-saas

Imagine you are building a new product from scratch. You need raw virtual machines for a custom video processing engine you need a place to deploy your web app without managing servers and you need email and office tools for your own team.

You just described three different service models in one sentence without naming them. That video engine needs IaaS. That web app deployment needs PaaS. Your team email needs SaaS.

IaaS PaaS and SaaS are not competing options you pick one of. They are three different points on the same ladder of how much Google manages for you versus how much you manage yourself and most real systems use all three at once.

![IaaS PaaS and SaaS sit along one ladder from full control to full managed](../images/gcp-iaas-paas-saas/1786780567346-63661008.png)

*IaaS PaaS and SaaS sit along one ladder from full control to full managed*

---

## 1. Core Concepts

Each model hands you a different slice of the stack to manage.

### 1.1 Infrastructure as a Service

IaaS gives you raw virtual machines storage and networking. Google Compute Engine is the clearest GCP example. You install and manage the operating system runtime and application yourself.

### 1.2 Platform as a Service

PaaS gives you a platform to deploy code onto directly. Google App Engine and Cloud Run are GCP examples. Google manages the operating system and scaling while you manage only your application code.

### 1.3 Software as a Service

SaaS gives you a finished application ready to use. Google Workspace with Gmail Docs and Sheets is the clearest GCP example. You manage nothing beyond your own data and user accounts.

### 1.4 How responsibility shifts across the three

Moving from IaaS to PaaS to SaaS hands more responsibility to Google and takes more away from you. That trade is the entire point and picking correctly means matching that trade to what your team truly wants to own.

### 1.5 Where serverless functions fit in

Cloud Functions sits even further along the ladder than typical PaaS sometimes called Functions as a Service where you manage only a single function and nothing about the surrounding server at all.

### 1.6 A short note on naming

Google sometimes markets these under different names such as Cloud Run for containers or App Engine flexible environment but the underlying IaaS PaaS SaaS ladder concept stays exactly the same underneath.

### 1.7 Why this is a mix not a single choice

A real production system almost always uses a mix. Compute heavy custom workloads sit on IaaS. Application backends sit on PaaS. Internal team tools like email sit on SaaS all inside the same company.

### 1.8 Where Kubernetes and containers fit

GKE sits somewhere between IaaS and PaaS since you manage container deployments and scaling policy while Google manages the underlying node pool infrastructure for you.

| Model | You Manage | Google Manages | GCP Example |
|---|---|---|---|
| IaaS | OS runtime app scaling | Physical hardware network | Compute Engine |
| PaaS | Application code only | OS runtime scaling patching | App Engine Cloud Run |
| SaaS | Your data and users | Everything including the app | Google Workspace |

---

## 2. How It Works

Picking a model for a given piece of work follows a simple repeatable question.

> 💡 **Picking the right model**
> 
> Ask whether you need control over the operating system itself.If yes pick IaaS since only IaaS gives that level of control.If no ask whether you are deploying custom application code at all.If yes pick PaaS letting Google handle the operating system and scaling.If you need a finished ready to use tool with no code of your own pick SaaS.

![A simple decision path for picking IaaS PaaS or SaaS for a given piece of work](../images/gcp-iaas-paas-saas/1786780567738-759834144.png)

*A simple decision path for picking IaaS PaaS or SaaS for a given piece of work*

### 2.1 When the answer changes over time

A workload that needed IaaS early for a custom kernel module might move to PaaS later once that custom need goes away since PaaS reduces ongoing operational load once full control is no longer required.

### 2.2 Factoring in team skill

A team with no infrastructure background often gets more value picking PaaS even for a workload that could technically run on IaaS since the operational skill gap outweighs the small control benefit.

### 2.3 Writing the choice down

A short note on why a workload landed on IaaS PaaS or SaaS saves real confusion later when a new engineer questions a choice that made sense at the time for reasons no longer obvious from the code alone.

---

## 3. Architecture

A typical production system layers all three models together rather than picking just one for the whole company.

![A real system layers IaaS PaaS and SaaS together rather than picking only one](../images/gcp-iaas-paas-saas/1786780567998-668040094.png)

*A real system layers IaaS PaaS and SaaS together rather than picking only one*

### 3.1 Why this layering makes real sense

The application backend on PaaS calls a custom video processing job running on IaaS while the internal team uses SaaS tools completely separate from either since none of these three pieces need the same level of control.

### 3.2 A common migration path between layers

Many teams start a new backend on IaaS for full control during early experimentation then migrate it to PaaS once the shape of the workload settles and manual server management stops paying for itself.

### 3.3 The rarer migration in the other direction

Occasionally a workload started on PaaS hits a real platform limit such as needing a custom kernel driver and moves down to IaaS specifically to unlock the control that PaaS intentionally hides.

---

## 4. Key Features

- IaaS gives full control over operating system and networking configuration
- PaaS removes operating system and scaling concerns entirely from your team
- SaaS removes every operational concern leaving only data and user management
- All three models can run side by side inside one Google Cloud project

### 4.1 Lock in increases as you move up the ladder

SaaS is the most convenient but also the hardest to move away from since your data and workflows are shaped around that specific tool. IaaS is the most portable since a virtual machine can move almost anywhere.

### 4.2 Speed of delivery increases the same way

A team can turn on a SaaS tool in minutes deploy a PaaS backend in hours and needs days to properly configure a production ready IaaS environment from scratch.

---

## 5. Hands-on / CLI

Seeing the difference firsthand means deploying the same idea both ways.

### 5.1 Creating an IaaS virtual machine

```bash
# Creates a raw virtual machine, you now manage the OS yourself
gcloud compute instances create custom-video-worker \
  --zone=asia-south1-a \
  --machine-type=e2-standard-4 \
  --image-family=debian-12 \
  --image-project=debian-cloud
```

### 5.2 Deploying to PaaS with App Engine

```bash
# Deploys application code directly, Google handles the OS and scaling
gcloud app deploy app.yaml --project=my-project-id
```

### 5.3 Going one step further with a function

```bash
# Deploys a single function, no server concept exposed at all
gcloud functions deploy processOrder \
  --runtime=nodejs20 \
  --trigger-http \
  --region=asia-south1
```

### 5.4 Cleaning up test resources

Any IaaS virtual machine PaaS deployment or function created while testing this out should be deleted right after so a quick comparison exercise does not turn into an ongoing unexpected bill.

---

## 6. IAM & Security

Security responsibility shrinks for you as you move from IaaS toward SaaS since Google absorbs more of the stack at each step.

### 6.1 IaaS security scope

With IaaS you patch the operating system yourself configure your own firewall rules and manage every account with access to that virtual machine directly.

### 6.2 PaaS security scope

With PaaS Google patches the runtime and operating system for you leaving your responsibility limited to your own application code and the IAM roles controlling who can deploy it.

### 6.3 Application code vulnerabilities stay yours everywhere

No matter which model you pick a security bug in your own application code such as an injection flaw remains your responsibility to find and fix since Google only secures the layers below your code.

### 6.4 SaaS security scope

With SaaS your only real responsibility is managing user accounts and access through IAM or Cloud Identity since Google owns every layer of the application itself.

### 6.5 Shared fate applies to all three models

Google offers secure by default settings and guidance at every layer of the stack regardless of which model you pick which is what shared fate means in practice beyond just a shared responsibility boundary.

- Never assume PaaS or SaaS means zero security work left for your team
- IAM configuration remains your responsibility no matter which of the three models you pick

---

## 7. Networking

Networking control also shrinks as you move up the ladder from IaaS toward SaaS.

### 7.1 Full networking control with IaaS

IaaS lets you design your own VPC subnets firewall rules and routing exactly the way a workload needs down to the smallest detail.

### 7.2 Networking gets abstracted with PaaS

PaaS still lets you configure ingress and connect to a VPC through a connector but the underlying network plumbing running your app instances is fully managed and hidden from you.

### 7.3 SaaS gives you almost no networking control

SaaS tools like Workspace expose no networking configuration to you at all beyond access controls since the entire application including its network path is fully owned and run by Google.

---

## 8. Scaling & Availability

Scaling responsibility follows the same pattern as everything else in this topic.

### 8.1 IaaS scaling needs your own setup

IaaS scaling requires you to configure a managed instance group and autoscaling policy yourself before your virtual machines will add or remove capacity automatically.

### 8.2 PaaS scales automatically by default

PaaS services like App Engine and Cloud Run scale instances up and down automatically based on incoming traffic with no manual autoscaling policy needed from your side at all.

### 8.3 Scaling is completely invisible with SaaS

SaaS scaling happens entirely inside Google infrastructure with no visibility or control exposed to you at all beyond simply adding more user seats to your account.

---

## 9. Pricing & Cost Optimization

Pricing shape also changes across the three models not just the raw amount.

### 9.1 IaaS pricing

IaaS bills for the virtual machine running whether it is busy or idle which means cost optimization means actively right sizing or turning off unused instances yourself.

### 9.2 PaaS pricing

PaaS often bills closer to actual usage with some services scaling down to zero cost when idle which naturally optimizes cost for spiky or low traffic workloads without any manual tuning.

### 9.3 SaaS pricing

SaaS almost always bills per user seat per month which makes budgeting simple but means cost grows in a straight line with headcount rather than with actual usage of the tool.

---

## 10. Monitoring & Troubleshooting

Debugging depth available to you also shrinks as you move up the ladder since Google owns more of the internals at each step.

### 10.1 Full debugging access on IaaS

On IaaS you can SSH into the machine directly and inspect kernel logs processes and disk state exactly like any server you fully own.

### 10.2 Limited debugging access on PaaS

On PaaS you only see application logs and metrics through Cloud Logging and Cloud Monitoring since there is no underlying machine you are allowed to directly access.

### 10.3 No debugging access on SaaS

On SaaS you cannot see any internal logs at all beyond an admin activity audit trail since the entire application runs inside Google infrastructure with zero technical access exposed to you.

- Instrument application level logging well on PaaS since you cannot fall back to machine level debugging
- Keep IaaS monitoring agents up to date since Google will not patch or manage them for you

> **Common beginner mistake**
> 
> Choosing PaaS for a workload that truly needs custom kernel level tuning then fighting the platform trying to work around missing OS access is a common early mistake.

### 10.4 Alerting setup differs across the three

IaaS alerting needs its own custom dashboards built from raw metrics. PaaS gives ready made dashboards out of the box. SaaS only offers admin activity alerts with no performance metrics exposed at all.

---

## 11. Real-World Use Cases

Spotify runs custom high performance audio processing workloads on IaaS style compute where fine grained control over the machine matters a real amount for that specific workload.

Many startups build their entire backend on PaaS services like Cloud Run specifically to avoid hiring a dedicated infrastructure team in their earliest and leanest days.

Nearly every company of every size uses SaaS tools like Google Workspace or Salesforce for everyday business functions without any of their own engineers ever touching that infrastructure.

Snap runs a mix of custom IaaS compute for media processing and PaaS services for faster moving application backends inside the same overall platform.

Etsy uses PaaS style managed services heavily for its web backends letting engineers focus on product features rather than server maintenance across its large catalog platform.

Most schools and universities run on SaaS tools like Google Workspace for Education rather than hosting their own email and document systems on any kind of owned infrastructure.

---

## 12. Common Mistakes

A few mistakes repeat across teams picking between these three models.

- Defaulting to IaaS out of habit when a workload has no real need for OS level control
- Picking SaaS for something the team needs to customize deeply
- Assuming PaaS removes all security responsibility rather than just the OS layer
- Not revisiting an old IaaS choice even after the workload no longer needs that level of control

The right choice matches how much control a workload truly needs against how much operational burden your team wants to carry for it.

> **Common beginner mistake**
> 
> Signing an entire company up for a SaaS tool without checking whether it satisfies a specific compliance rule the business needs is a mistake that surfaces months later during an audit.
