# What is Cloud Computing?

*AWS › AWS Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-what-is-cloud-computing

Aarav was the only backend engineer at an edtech startup in Jaipur that helped students prepare for Class 12 board exams. The app ran on four dedicated servers rented in a data centre in Noida. On normal days those servers were bored, sitting at about 12% CPU. Then came result day. Around 1.8 lakh students opened the app within the same hour to check their mock rank, and by 10:15 AM the site was returning errors. It stayed broken for almost three hours.

The fix sounded simple: add more servers. The hosting company quoted five weeks to deliver six new machines and about ₹9 lakh upfront, plus a yearly contract. Aarav did the maths on a whiteboard. Those six servers would be needed for maybe ten days a year and would sit idle for the other 355. The founder asked a fair question: "Why are we buying a whole shop when we only need it for one festival?" That question is the entire idea behind cloud computing, and this topic is where the AWS course begins.

![Map of this topic. A black header node reads What is Cloud Computing and points to six parts. The core idea, rent computing and do not own it. Your first commands, the AWS CLI in CloudShell. Five characteristics, the NIST checklist. Pay per use, per second billing. Behind the console, Regions, Availability Zones and the hypervisor. Interview questions, what they really ask.](../images/aws-what-is-cloud-computing/1796032420091-596950063.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cloud Computing Actually Is

> 💡 **In one line**
> 
> Cloud computing is renting computing resources such as servers, storage, databases and networking from a provider over the internet, on demand, and paying only for what you use instead of buying and running the hardware yourself.

A cloud provider like **Amazon Web Services (AWS)** builds huge data centres, fills them with servers, disks and network gear, and lets anyone with an account rent a slice of that capacity through a web console or an API. You ask for a server and get one in about a minute. You stop needing it and hand it back. The bill reflects only the time you held it.

AWS started selling this in 2006 with Amazon S3 for storage and Amazon EC2 for virtual servers. Microsoft Azure and Google Cloud followed. Today AWS runs Regions in many countries, including two in India: **Mumbai** (`ap-south-1`) and **Hyderabad** (`ap-south-2`).

> You stop owning servers and start renting outcomes: compute when you need it, storage that grows on its own, and a bill that follows your traffic.

---

## 2. Before the Cloud and After

To see why this matters, compare how Aarav's team got a server before and after moving to AWS.

| Step | Rented or own data centre | Cloud (AWS) |
|---|---|---|
| Getting a new server | Purchase order, delivery, racking: 3 to 6 weeks | One API call: about a minute |
| Paying for it | Large upfront amount or yearly contract | Per second or per hour, no upfront cost |
| Handling a traffic spike | Buy for the peak and stay idle the rest of the year | Add servers for the spike, remove them after |
| Hardware failure | Your team or the host replaces disks and boards | AWS replaces hardware; you launch a new instance |
| Physical security, power, cooling | Your problem or the host's contract | Handled by AWS |
| Going to a new country | Find a new data centre and sign new contracts | Pick another Region in the console |

Notice that the cloud does not remove servers. The servers still exist, in an AWS building somewhere in Mumbai. What changes is who buys them, who fixes them and how you pay for them.

---

## 3. The Five Characteristics That Make It Cloud

In 2011 the US National Institute of Standards and Technology (NIST) published a short definition, SP 800-145, that the whole industry still uses. A service counts as cloud computing when it has these five essential characteristics.

| Characteristic | What it means | How it looks on AWS |
|---|---|---|
| On demand self service | You get resources yourself, no human approval at the provider | Launch an EC2 instance from the console or CLI |
| Broad network access | Reachable over the network from standard devices | Console in a browser, CLI on a laptop, SDK in code |
| Resource pooling | Many customers share a large pool of hardware, isolated from each other | Your instance shares a physical host, but not memory or disks, with others |
| Rapid elasticity | Capacity grows and shrinks quickly, often automatically | EC2 Auto Scaling adds instances when CPU is high |
| Measured service | Usage is metered and billed | Billing dashboard shows instance seconds, GB stored, requests |

If a so called private cloud at your company needs a ticket and a two week wait for every new virtual machine, it is missing on demand self service. It may be virtualised, but it is not really cloud yet.

> **Note**
> 
> NIST also names three service models (IaaS, PaaS, SaaS) and deployment models such as public, private and hybrid. Each gets its own topic later in this module.

---

## 4. What Happens Behind the Console

When you click *Launch instance*, nothing magical happens. A chain of real systems does the work.

![Flow from top to bottom. You make a console, CLI or SDK call. It reaches the AWS API endpoint, ec2.ap-south-1.amazonaws.com. The EC2 control plane, highlighted in yellow, checks IAM permissions and finds free capacity. The Nitro hypervisor carves a virtual machine on a physical host. At the bottom, in black, your instance is running in ap-south-1a.](../images/aws-what-is-cloud-computing/1796032420874-995661023.png)

*Every click in the console is really an API call to a Regional endpoint.*

- **Region:** a geographic area such as Mumbai, with its own independent set of data centres and its own API endpoints.
- **Availability Zone (AZ):** one or more data centres inside a Region with separate power, cooling and networking. Mumbai has three: `ap-south-1a`, `ap-south-1b` and `ap-south-1c`.
- **Control plane:** the AWS software that receives your request, checks permissions with IAM and decides which physical host gets your virtual machine.
- **Hypervisor:** software that splits one physical server into many isolated virtual machines. On modern EC2 instances this is the **Nitro** hypervisor, with networking and storage offloaded to dedicated Nitro cards.

This is resource pooling in practice. The host your instance lands on may also run instances for a bank and a gaming company, yet none of them can see the others' memory, disks or network traffic.

---

## 5. Your First Cloud Commands

The fastest way to feel the cloud is the **AWS CLI**. AWS CloudShell, the browser terminal inside the console, has it preinstalled and already signed in as you. The outputs below are from CloudShell in the Mumbai Region; IDs and numbers will differ in your account.

#### Who am I signed in as?

```bash
aws sts get-caller-identity
```

*Always run this first. It confirms which account and identity every later command will act as.*

```plaintext
{
    "UserId": "AIDA4QXMPL7RAARAV2K9Q",
    "Account": "123456789012",
    "Arn": "arn:aws:iam::123456789012:user/aarav"
}
```

#### Which Availability Zones can I use?

```bash
aws ec2 describe-availability-zones --region ap-south-1 \
  --query "AvailabilityZones[].[ZoneName,ZoneId,State]" --output text
```

*`--query` picks fields from the JSON response and `--output text` prints them as plain columns.*

```plaintext
ap-south-1a	aps1-az1	available
ap-south-1b	aps1-az3	available
ap-south-1c	aps1-az2	available
```

The zone name to zone ID mapping can differ between accounts. Use zone IDs when you need to match the same physical zone across two accounts.

#### Rent a server for a few minutes

```bash
aws ec2 run-instances \
  --image-id resolve:ssm:/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64 \
  --instance-type t3.micro \
  --count 1 \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=exam-web-1}]' \
  --query "Instances[0].[InstanceId,State.Name]" --output text
```

*The `resolve:ssm:` prefix looks up the latest Amazon Linux 2023 image ID from a public Parameter Store path, so you never paste a stale AMI ID.*

```plaintext
i-0f3c9a7b12d4e5a68	pending
```

#### Give it back

```bash
aws ec2 terminate-instances --instance-ids i-0f3c9a7b12d4e5a68
```

```plaintext
{
    "TerminatingInstances": [
        {
            "CurrentState": {
                "Code": 32,
                "Name": "shutting-down"
            },
            "InstanceId": "i-0f3c9a7b12d4e5a68",
            "PreviousState": {
                "Code": 16,
                "Name": "running"
            }
        }
    ]
}
```

Three commands covered three of the five characteristics: self service (no ticket), broad network access (a browser shell) and measured service (the instance bills only while it runs).

---

## 6. Paying Only for What You Use

Measured service is what makes the cloud a different business model, not just a different place to keep servers.

![Lifecycle of an EC2 instance in two rows. First row, left to right: run-instances, request accepted. Pending, host chosen and booting. Running, per second billing starts, highlighted in yellow. Second row: terminate-instances, request accepted, then terminated, compute billing stops, shown in black.](../images/aws-what-is-cloud-computing/1796032421531-19572900.png)

*Compute billing follows the instance state, not the calendar.*

- **Per second billing:** Linux instances on EC2 are billed per second while in the running state, with a one minute minimum each time they start.
- **Storage keeps billing:** an EBS volume costs money while it exists, even if the instance is stopped. Terminating usually deletes the root volume; stopping does not.
- **Data transfer:** data coming into AWS is generally free, while data going out to the internet is charged per GB after a small free allowance.

For Aarav, this changes the result day maths completely. Twelve extra instances for eight hours is 96 instance hours. Even at a few rupees per hour, that is a tiny fraction of ₹9 lakh.

---

## 7. Aarav's Result Day, Replayed Properly

Three months later the startup had moved its app to AWS in Mumbai. This is how the next result day went.

1. **Two days before:** Aarav reviewed last year's traffic and expected about 2 lakh students in the first hour.
2. **Morning of:** a scheduled action raised the server group from 3 instances to 15, spread across all three Availability Zones.
3. **10:00 AM:** results went live. CPU across the group stayed near 55%, and a target tracking rule added 2 more instances on its own.
4. **Throughout:** a load balancer spread requests evenly and replaced one unhealthy instance automatically.
5. **Evening:** the group scaled back to 3 instances, and the extra ones were terminated.
6. **Next morning:** the bill for the extra capacity came to under ₹1,500. No outage, no purchase order, no idle hardware.

> 💡 **What changed**
> 
> The app code was almost the same. What changed was the model: instead of guessing capacity months ahead and paying for the peak all year, Aarav rented the peak for one day and gave it back.

---

## 8. Common Myths

**✅ Pros**

- Reality: the servers are real machines in real buildings; you just do not own or maintain them.
- Reality: cloud is cheaper for spiky or growing workloads, and can cost more for steady ones if left unmanaged.
- Reality: AWS secures the data centres and hardware, but your configuration, data and access are still your job.
- Reality: India has two AWS Regions, so data can stay inside the country.

**❌ Cons**

- Myth: the cloud is some magic place with no servers.
- Myth: the cloud is always cheaper than owning servers.
- Myth: once you move to the cloud, security is the provider's problem.
- Myth: using the cloud means your data has to leave India.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Stopping instances and forgetting volumes | EBS volumes and snapshots keep billing every month | Terminate what you do not need and check the EBS console |
| Launching in the wrong Region | Resources seem missing, or latency is high for Indian users | Check the Region selector and use --region in scripts |
| Using the root user for daily work | One leaked password exposes the entire account | Create an IAM identity and enable MFA on root |
| Treating instances like pets | A failed instance takes hours to rebuild by hand | Script or template every server so it can be recreated |
| No billing alert | A forgotten test cluster costs thousands by month end | Set an AWS Budgets alert on day one |

---

## 10. Interview Questions on This Topic

Freshers and career switchers almost always get one of these in the first round.

| Question | What a strong answer includes |
|---|---|
| What is cloud computing? | Renting compute, storage and networking on demand over the internet, pay per use, provider runs the hardware |
| Name the five NIST characteristics | On demand self service, broad network access, resource pooling, rapid elasticity, measured service |
| Region vs Availability Zone? | Region is a geographic area; an AZ is isolated data centres inside it with separate power and network |
| How is an EC2 instance billed? | Per second while running for Linux, one minute minimum, storage and data transfer billed separately |
| Is the cloud always cheaper? | No; it wins for variable load and speed, steady load needs right sizing and commitments |

#### A weak answer and a strong one

> Cloud computing means storing your data on the internet instead of your computer, like Google Drive.

> Cloud computing is renting servers, storage and networking from a provider like AWS on demand and paying only for what you use. NIST defines it by five traits: self service, network access, pooling, elasticity and metering. At my last project we scaled from 3 to 15 EC2 instances for a single result day and paid for those hours only.

The second answer gives a definition, shows the candidate knows the standard checklist and finishes with a real example and real numbers.

---

## 11. Try This Today

This takes about 20 minutes. CloudShell itself is free, and a t3.micro for a few minutes stays inside the AWS Free Tier for new accounts.

- **Sign in:** open the AWS console, switch the Region selector to Asia Pacific (Mumbai), and open CloudShell from the top bar.
- **Check identity:** run `aws sts get-caller-identity` and note the account ID.
- **Explore:** run the `describe-availability-zones` command above and write down your zone IDs.
- **Launch and terminate:** run the `run-instances` command, wait one minute, then terminate the instance with its ID.
- **Verify:** run `aws ec2 describe-instances --query "Reservations[].Instances[].[InstanceId,State.Name]" --output text` and confirm the state is terminated.

---

## 12. Key Takeaways

- Cloud computing is renting computing resources on demand over the internet and paying only for what you use.
- NIST lists five essential characteristics: self service, broad network access, resource pooling, rapid elasticity and measured service.
- Every console click is an API call to a Regional endpoint; a hypervisor on real hardware runs your instance.
- Mumbai and Hyderabad are the two AWS Regions in India, each with three Availability Zones.
- Compute billing follows the running state, but storage and data transfer have their own meters.
- Next up is **Why Cloud?**, which looks at the business reasons companies move to AWS and when the cloud is not the right answer.
