# Cloud Deployment Fundamentals

*AI Engineer › AI Agent Development › Deploying AI Agents to Production* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-cloud-deployment-fundamentals

An agent has to run somewhere that stays on. A laptop or an office computer goes down with every power cut and every restart for updates. Cloud providers rent computers and storage and networks in large data centres across the world. You pay for what you use and can add more in minutes. Yet the cloud has its own choices. Which region and how many zones. Virtual machines or containers or serverless functions. Which parts to run yourself and which to rent as managed services. **Cloud deployment fundamentals** are the building blocks behind those choices. Choosing well keeps the agent up and the bill reasonable and the data safe.

![Pick a region near users. Spread across two zones. Choose compute such as virtual machines or containers. Use a managed database and queue. Keep a private network with one public door](../images/aad-cloud-deployment-fundamentals/overview.png)

*The main choices when moving an agent to the cloud.*

This lesson covers regions and zones and the main kinds of compute. It also covers managed services and the split of duties between you and the provider. A Python example then compares four ways to host an agent on uptime and cost and run length.

---

## 1. Understanding the Cloud

These words come up in every cloud plan.

- **Region:** A geographic area with data centres such as Mumbai or Hyderabad.
- **Availability zone:** One or more separate data centres inside a region with their own power and cooling and network.
- **Virtual machine:** A rented computer you manage yourself.
- **Managed container service:** The provider runs your containers and restarts them when they fail.
- **Serverless function:** Code that runs per request with time limits and no server to manage.
- **Managed service:** A database or queue run by the provider.

> 💡 **Think of It Like This**
> 
> Think of a cocoa trader in Puttur who keeps stock in his own shed. When the shed floods he loses everything. He moves to a cooperative warehouse with two buildings on different sides of town and guards and a cold room.
> 
> He pays rent by the sack and lets the warehouse handle locks and power. He still decides which sacks go where.
> 
> **The cooperative warehouse is the cloud. Two buildings are two zones. Paying by the sack is paying for what you use.**

---

## 2. A Real Story: The Machine Under the Desk

Puttur is a town in Dakshina Kannada district of Karnataka. Areca and cocoa from the surrounding farms are traded there.

### 2.1 The Setup

A cocoa traders group in Puttur used an agent to give buyers prices and stock and to take bookings. Coordinator Ramachandra Bhat wanted buyers served even at night. Developer Deepika Rai ran the agent on an office computer under her desk with a home internet line.

### 2.2 What Went Wrong

On the morning of a big sale a power cut lasted four hours and the computer went down. There was no second machine. Later in the month the disk filled with logs and the agent stopped again. The office router also exposed the computer directly to the internet.

Buyers got no answers for hours on the busiest day and some bought from traders in Mangaluru.

![The agent ran on an office PC. A power cut came during the cocoa sale. There was no second machine. Buyers got no answers for hours](../images/aad-cloud-deployment-fundamentals/underdesk.png)

*One machine is one point of failure.*

### 2.3 Moving to the Cloud

Deepika moved the agent to a cloud provider.

> 💡 **Step by Step**
> 
> - She picked the Mumbai region close to the buyers.
> - Two copies of the agent container ran in two zones.
> - A managed database held prices and bookings with daily backups.
> - The agent sat on a private network behind a load balancer.
> - Only the load balancer accepted traffic from the internet.
> - Billing alerts warned her when spend crossed a set amount.

---

## 3. Building Blocks

Every cloud offers the same four kinds of parts under different names.

![An agent in the cloud uses compute to run code and storage and databases and network and a load balancer and identity and access rules](../images/aad-cloud-deployment-fundamentals/blocks.png)

*Four kinds of parts.*

| Block | Examples | Agent Use |
|---|---|---|
| Compute | Virtual machines and containers and functions | Runs the agent and workers |
| Storage | Object storage and managed databases | Files and state and history |
| Network | Private networks and load balancers | Safe traffic in and out |
| Identity | Roles and policies | Who may read which secret |

The big three clouds give these parts different names. This table maps the ones an agent team meets first.

| Part | AWS | Google Cloud | Azure |
|---|---|---|---|
| Virtual machine | EC2 | Compute Engine | Virtual Machines |
| Managed containers | ECS on Fargate or App Runner | Cloud Run | Container Apps |
| Serverless functions | Lambda | Cloud Run functions | Functions |
| Managed Postgres | RDS for PostgreSQL | Cloud SQL for PostgreSQL | Database for PostgreSQL |
| Object storage | S3 | Cloud Storage | Blob Storage |
| Secret store | Secrets Manager | Secret Manager | Key Vault |

---

## 4. Choosing Compute

Agents have long runs and bursts of traffic. That shapes the choice.

| Option | Good For | Watch Out For |
|---|---|---|
| Virtual machine | Full control and steady load | You patch and restart it |
| Managed containers | Most agent APIs and workers | Slightly more setup |
| Serverless functions | Short and spiky tasks | Time limits and cold starts |
| Managed agent platforms | Fast start | Less control and lock in |

> **Golden Rule**
> 
> Check the longest agent run before choosing serverless. A function that stops after fifteen minutes cannot hold a run that takes twenty five.

---

## 5. Who Does What

The provider and you share the work of keeping things safe.

- **Provider:** Buildings and power and hardware and the base of managed services.
- **You:** Your code and images and settings and data and access rules.
- **Between:** On virtual machines you patch the system and on managed services the provider does.
- **Always you:** Who can read data and which ports are open.

---

## 6. Compare Hosting Options in Python

This example compares four ways to host the cocoa agent. Each has a fixed monthly price and a price per thousand requests and an uptime for one copy. Some run more than one copy and each needs some hours of upkeep. The script works out uptime and downtime and monthly cost. It also checks whether the longest run fits the time limit. It then picks the cheapest option that meets the target.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. All prices are made up figures.

```python
HOURS = 730
BUSY_HOURS = 240
REQUESTS_BUSY = 900
REQUESTS_QUIET = 60

OPTIONS = [
    {"name": "office PC", "kind": "own machine", "fixed": 1500, "per_1k": 0, "copies": 1, "up": 0.97, "ops_hours": 12},
    {"name": "one VM", "kind": "virtual machine", "fixed": 2600, "per_1k": 0, "copies": 1, "up": 0.995, "ops_hours": 6},
    {"name": "containers x2", "kind": "managed containers in 2 zones", "fixed": 4800, "per_1k": 0, "copies": 2, "up": 0.995, "ops_hours": 2},
    {"name": "serverless", "kind": "functions billed per request", "fixed": 300, "per_1k": 9, "copies": 1, "up": 0.9995, "ops_hours": 1, "max_seconds": 900},
]

LONGEST_RUN_SECONDS = 1500
TARGET_UPTIME = 0.999
BUDGET_RS = 7000
OPS_RATE_RS = 500


def monthly_requests():
    return BUSY_HOURS * REQUESTS_BUSY + (HOURS - BUSY_HOURS) * REQUESTS_QUIET


def availability(option):
    down_all = (1 - option["up"]) ** option["copies"]
    return 1 - down_all


def cost(option):
    usage = monthly_requests() / 1000 * option["per_1k"]
    return option["fixed"] + usage + option["ops_hours"] * OPS_RATE_RS


def fits_long_runs(option):
    return option.get("max_seconds", 10**9) >= LONGEST_RUN_SECONDS


def main():
    print(f"Monthly requests: {monthly_requests():,}".replace(",", " "))
    print(f"{'option':<15}{'uptime':>9}{'down h/mo':>11}{'cost Rs':>9}  long runs  verdict")
    best = None
    for o in OPTIONS:
        a = availability(o)
        down = (1 - a) * HOURS
        c = cost(o)
        long_ok = fits_long_runs(o)
        ok = a >= TARGET_UPTIME and c <= BUDGET_RS and long_ok
        verdict = "fits" if ok else "no"
        print(f"{o['name']:<15}{a:>9.3%}{down:>11.1f}{c:>9.0f}  {'yes' if long_ok else 'no':<9}  {verdict}")
        if ok and (best is None or c < cost(best)):
            best = o
    print()
    print(f"Target uptime {TARGET_UPTIME:.1%}  budget Rs {BUDGET_RS}  longest run {LONGEST_RUN_SECONDS} s")
    print(f"Choice: {best['name']} ({best['kind']})" if best else "Choice: none fits")


main()
```

### 6.2 What You Will See

Save the file as hosting_options.py and run `python hosting_options.py`.

```text
Monthly requests: 245 400
option            uptime  down h/mo  cost Rs  long runs  verdict
office PC        97.000%       21.9     7500  yes        no
one VM           99.500%        3.7     5600  yes        no
containers x2    99.997%        0.0     5800  yes        fits
serverless       99.950%        0.4     3009  no         no

Target uptime 99.9%  budget Rs 7000  longest run 1500 s
Choice: containers x2 (managed containers in 2 zones)
```

### 6.3 How the Code Works

1. **OPTIONS.** Prices and uptime and copies and upkeep for each choice.
2. **availability.** The chance that at least one copy is up.
3. **cost.** Fixed price plus usage plus upkeep hours.
4. **fits_long_runs.** Checks the longest run against any time limit.
5. **main.** Prints the table and picks the cheapest option that fits.

Look at the office PC. It was down about 22 hours a month and its upkeep made it the most costly choice. One virtual machine was cheaper but missed the uptime target. Serverless was cheapest but could not hold a 25 minute run. Two containers in two zones met every rule within budget.

The uptime for two copies assumes they fail on their own. That is why the copies sit in two zones. Two copies on the same machine or in the same zone often go down together and then the real uptime is close to that of one copy.

### 6.4 Try These Changes Yourself

1. Cut the longest run to ten minutes and see which option wins.
2. Give the virtual machine a second copy in another zone.
3. Double the busy hour traffic and compare costs.

---

## 7. Common Mistakes

These mistakes undo the benefits of the cloud.

### 7.1 Mistakes Teams Make

- Running one copy in one zone.
- A region far from users.
- Serverless for runs longer than its limit.
- Databases open to the internet.
- No billing alerts.
- Running databases by hand when a managed one would serve well.

> **Golden Rule**
> 
> Run at least two copies in two zones for anything users depend on. A zone can go down and a single copy goes with it.

---

## 8. Interview Questions

These questions check whether you understand cloud basics for agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an availability zone? | A separate data centre inside a region. |
| Why use two zones? | So one zone failing does not stop the agent. |
| When is serverless a poor fit? | When runs are longer than its time limit. |
| What is a managed service? | A database or queue run by the provider. |
| What stays your job in the cloud? | Code and data and access rules. |
| How do you avoid bill shocks? | Billing alerts and budgets. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Pick a region near users.
- Run copies in two zones.
- Match compute to run length and traffic.
- Prefer managed databases and queues.
- Keep services private behind one public door.

### 9.2 What Comes Next

With the basics in place the agent needs a front door. The next lesson **Deploying Agent APIs** covers putting the agent behind an API in the cloud.

