# What is Cloud Computing?

*Google Cloud › GCP Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-what-is-cloud-computing

Imagine you are starting a small company tonight. You need a server to run your website by tomorrow morning. Twenty years ago that meant buying a physical machine finding a place to keep it wiring up power and network cables and hiring someone to keep it running. Tonight instead you open a browser type a few details and your server is live in minutes.

That gap between those two worlds is what cloud computing is. Google owns huge data centers full of real physical machines and rents out slices of that hardware to anyone who needs it over the internet.

Every other Google Cloud service you will learn in this course from BigQuery to Kubernetes sits on top of this one simple idea renting infrastructure instead of owning it.

![Buying and waiting on hardware compared to renting elastic cloud capacity](../images/gcp-what-is-cloud-computing/1786777532034-53109247.png)

*Buying and waiting on hardware compared to renting elastic cloud capacity*

---

## 1. Core Concepts

A few core ideas make up what cloud computing is.

### 1.1 On demand self service

You provision resources yourself whenever needed through a console command line or API call. No human at Google needs to manually set anything up for you.

This is a real change from the old world where getting a new server sometimes meant filing a ticket and waiting days for another team to act on it.

### 1.2 Broad network access

Resources are reachable over the internet from almost any device. A laptop a phone or another server can all reach them using standard networking.

### 1.3 Resource pooling

Google serves many customers from the same pool of physical hardware. Each customer data stays fully isolated from every other customer.

### 1.4 Rapid elasticity

Capacity scales up within minutes when demand rises. It scales back down just as fast once demand drops.

### 1.5 Measured service

Usage gets metered automatically. You get billed for what you consumed whether that is virtual machine hours gigabytes stored or requests made.

This precise metering is what makes the pay as you go pricing model covered later in this topic possible in the first place.

| Concept | What It Means in Practice |
|---|---|
| On demand self service | Provision resources yourself instantly |
| Broad network access | Reachable from any standard device |
| Resource pooling | Shared hardware fully isolated per customer |
| Rapid elasticity | Scale up or down within minutes |
| Measured service | Billed automatically based on actual usage |

---

## 2. How It Works

Here is what happens behind a cloud request.

### 2.1 Step by step workflow

> 💡 **Step by step workflow**
> 
> You open the Google Cloud Console run gcloud or call the API directly.You choose the service you need for example a virtual machine and pick its size and zone.Google checks that zone available capacity.Google allocates a slice of its running infrastructure to your request.Within minutes your resource is live and billing for it begins.

![A request moving through each step until the resource goes live](../images/gcp-what-is-cloud-computing/1786777532193-460451801.png)

*A request moving through each step until the resource goes live*

---

## 3. Architecture

A cloud request travels through a few layers before it becomes a running resource. It goes from your entry point through Google API layer into a chosen region and down to the zone where the actual hardware sits.

![A request flowing through the API layer into a region and down to a zone](../images/gcp-what-is-cloud-computing/1786777532336-783315860.png)

*A request flowing through the API layer into a region and down to a zone*

This layered design is why cloud computing gives you both speed and reliability. The API layer handles your request instantly while the region and zone structure underneath keeps that resource running reliably afterward.

Every later topic in this course builds on this same three layer picture. Understanding it well now makes every future concept click into place faster.

---

## 4. Key Features

- No upfront hardware purchase needed to get started
- Capacity scales up or down within minutes to match real demand
- Google handles the physical maintenance of the underlying hardware
- Resources are reachable from anywhere with an internet connection
- Billing follows actual usage down to the second for most compute

![The five standout features that define the cloud computing experience](../images/gcp-what-is-cloud-computing/1786777532458-86275896.png)

*The five standout features that define the cloud computing experience*

### 4.1 No upfront hardware cost in practice

A new project can start with literally zero physical purchase. Money only starts flowing the moment you create a resource which changes how teams plan a new product launch entirely.

### 4.2 Reaching users on every continent

A single Google Cloud account can deploy resources across dozens of regions worldwide letting a small team serve a truly global audience without ever opening a second office.

---

## 5. Hands-on / CLI

Working with Google Cloud is not limited to clicking through the console. The gcloud CLI and client libraries like google-cloud for Python let you request and manage cloud resources directly from code.

### 5.1 Using the gcloud CLI

```bash
# The gcloud CLI talks to Google Cloud the same way the console does through its API.
# This command asks Google which regions are currently available to your project.
gcloud compute regions list

# Each row returned is a real physical Google data center location
# for example us-central1 in Iowa or asia-south1 in Mumbai.
```

### 5.2 Using the Python client library

```python
from google.cloud import compute_v1

# Create a client for the Compute Engine service.
client = compute_v1.RegionsClient()

# Ask Google for a list of every region available to this project.
response = client.list(project='my-project-id')

# Print each region name.
for region in response:
    print(region.name)

# Requires Google Cloud credentials configured first via 'gcloud auth application-default login'.
```

### 5.3 Launching your first resource

```bash
# Launches a small Free Tier eligible virtual machine.
gcloud compute instances create my-first-vm \
  --machine-type=e2-micro \
  --zone=us-central1-a

# Confirms it is running.
gcloud compute instances list --format="value(status)"
```

### 5.4 Cleaning up when done

Deleting a resource stops billing for it right away. Making this a habit after every experiment is one of the simplest ways to avoid an unexpected bill later.

```bash
# Deletes the test VM, billing for it stops immediately.
gcloud compute instances delete my-first-vm --zone=us-central1-a --quiet
```

---

## 6. IAM & Security

Cloud computing runs on a shared responsibility model. Google secures the physical data centers hardware and core infrastructure software. You secure your own data access rules and how you configure each service.

### 6.1 Where the line sits

This split matters from day one. A resource left publicly open or a login shared across a whole team sits entirely on your side of that line no matter how secure Google own infrastructure is underneath.

### 6.2 Identity as the real starting point

Every action on Google Cloud is tied to an identity a person a group or an application. Nothing happens anonymously which is exactly what makes it possible to trace who did what during a later review.

### 6.3 The idea of least privilege

Least privilege means granting only the exact access a person or app needs and nothing more. It is a theme that repeats across almost every security topic later in this course.

### 6.4 Encryption without any extra work

Data stored on Google Cloud is encrypted at rest by default with no setup needed on your side. This baseline protection exists whether or not you ever think about it directly.

### 6.5 A record of who did what

Cloud Audit Logs quietly record every administrative action taken on your resources giving a real trail to look back through during a security review or an incident investigation.

![Every action checks the requesting identity against its actual granted access first](../images/gcp-what-is-cloud-computing/1786777532646-670610721.png)

*Every action checks the requesting identity against its actual granted access first*

- Never use your primary personal account as a shared team login
- Grant only the narrow access a person or app needs
- Review who has access to a project periodically

---

## 7. Networking

Every cloud resource reaches the outside world through Google network. Google owns one of the largest private fiber networks on the planet routing traffic across its own backbone for much of a request journey instead of the open public internet.

### 7.1 Why the private backbone matters

This matters for something as basic as opening a webpage. A user in Mumbai reaching a resource in the same region gets that private low latency path automatically without needing any special networking setup on your end.

### 7.2 A first look at virtual networks

Every project gets its own virtual private network isolating your resources from every other customer network by default. Later topics go deep into subnets routes and firewall rules that shape how traffic moves inside that network.

### 7.3 A first look at firewall rules

By default most inbound traffic is blocked until you explicitly allow it. This default closed posture is a deliberate safety choice rather than something you need to fight against.

### 7.4 How names become addresses

Cloud DNS handles turning a friendly domain name into the actual address of your resource. It does the same job DNS does everywhere else on the internet but managed directly inside your Google Cloud project.

### 7.5 Connecting back to your own office

Cloud VPN and Cloud Interconnect let an existing office or data center connect directly into your Google Cloud network a common need once a company starts moving workloads gradually rather than all at once.

---

## 8. Scaling & Availability

Rapid elasticity shows up in real numbers not marketing talk. A resource that would take weeks to add in a traditional data center can be added on Google Cloud in minutes letting a system absorb a sudden traffic spike without any advance planning.

### 8.1 Two ways to scale

Scaling up means making one resource bigger. Scaling out means adding more resources running side by side. Cloud computing makes the second option far easier than it ever was with physical hardware.

### 8.2 Why availability needs more than one zone

Availability comes from spreading resources across multiple zones and sometimes multiple regions covered in depth in later topics so no single piece of failing hardware takes your whole system down.

### 8.3 Elasticity versus scalability

Scalability means a system can grow to handle more load. Elasticity means it can grow and shrink automatically as real demand changes. Cloud computing is what makes true elasticity practical for most teams.

### 8.4 Spreading traffic across many resources

A load balancer sits in front of many identical resources sending each request to a healthy one automatically. This single idea underlies almost every highly available design covered later in this course.

### 8.5 Adjusting capacity without a human watching

An autoscaler watches real load and adds or removes resources on its own keeping a system sized correctly around the clock without anyone needing to react manually.

---

## 9. Pricing & Cost Optimization

Most compute bills down to the second with no minimum commitment required. Google also applies automatic sustained use discounts the longer a resource runs within a month with zero setup needed on your side.

### 9.1 Starting with the Free Tier

The GCP Free Tier gives newcomers a small ongoing allowance across select services letting you learn and experiment safely before spending real money. This is covered in full detail in a later topic.

### 9.2 Where deeper discounts come from

Beyond automatic discounts you can commit to a set amount of usage for one or three years in exchange for a much lower rate a strategy worth considering once your usage pattern becomes predictable.

### 9.3 Seeing where money goes

Billing reports break spending down by project service and even individual resource labels letting you answer exactly which part of your system is driving cost rather than guessing.

### 9.4 A steep discount for flexible work

Spot VMs use Googles spare capacity at a much lower price but can be reclaimed with short notice a good fit for batch jobs that can tolerate an occasional interruption.

- Set a billing budget alert early so unexpected usage does not turn into a surprise bill
- Delete test resources once an experiment is done
- Check the pricing page for a service before relying on it heavily in production

---

## 10. Monitoring & Troubleshooting

Cloud Monitoring gives you visibility into every resource you run tracking things like CPU usage request counts and errors automatically the moment a resource is created.

### 10.1 Metrics tell you what and logs tell you why

A metric shows a number changing over time like rising CPU usage. A log shows the actual events behind that number. Real troubleshooting almost always needs both working together.

### 10.2 Getting notified before a user complains

An alert lets you set a threshold on a metric so your team hears about a problem the moment it starts rather than waiting for a customer to report it first.

### 10.3 Seeing system health at a glance

A dashboard pulls key metrics into one view letting a team check overall system health in seconds instead of digging through individual resource pages one at a time.

- If a resource is not reachable check that a firewall rule is not blocking traffic
- If costs look unexpectedly high check the Billing reports to see exactly which service is driving the spend
- If a service feels slow confirm you are running it in a region close to your actual users

> **Common beginner mistake**
> 
> Forgetting to delete a test virtual machine after an experiment is the single most common cause of a surprise Google Cloud bill. Always check what is still running before you stop for the day.

---

## 11. Real-World Use Cases

Spotify runs almost its entire streaming platform on Google Cloud instead of owning its own data centers. When a hit album drops and millions of people stream it at once Spotify requests extra Google Cloud capacity automatically to absorb that spike then releases it once listening settles down.

Snap the company behind Snapchat runs a large part of its infrastructure on Google Cloud relying on cloud computing elasticity to handle traffic spikes whenever a new feature goes viral without owning a single physical server for that load.

PayPal uses Google Cloud for parts of its fraud detection and data analytics workloads leaning on the ability to spin up large scale data processing capacity only when a job needs it.

Twitter runs large parts of its data processing infrastructure on Google Cloud pointing to Googles strong network and data tools as a good match for the huge volume of real time data it creates every second.

Home Depot moved large parts of its online store to Google Cloud specifically for strong scaling during big traffic events like seasonal sales.

Etsy runs a large part of its search and recommendation systems on Google Cloud leaning on network speed and data tools to serve millions of product searches quickly.

Niantic the maker of Pokémon Go relies on Google Cloud to serve millions of concurrent players across many countries during live in game events.

---

## 12. Common Mistakes

A few mistakes show up again and again with newcomers to cloud computing.

- Assuming cloud computing means everything is automatically free until a real bill arrives
- Leaving a test resource running long after the experiment is done
- Never reading the shared responsibility line and assuming Google covers your own configuration mistakes too
- Picking a default region without checking if it is close to real users
- Treating the console as the only way to work instead of learning the CLI early
- Skipping a budget alert until after the first surprising bill already arrives

None of these mistakes are complicated to avoid. They mostly come down to slowing down for a few minutes before moving fast.

Every later topic in this course will call back to these same fundamentals so getting comfortable with them now pays off across the rest of the course.
