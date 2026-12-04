# Production Readiness Checklist

*AI Engineer › AI Agent Development › Deploying AI Agents to Production* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-production-readiness-checklist

Each lesson in this part covered one piece of putting an agent into production. Real launches fail in the gaps between those pieces. The container is fine but uses the latest tag. The queue works but its timeout is shorter than the job. The health check passes but calls the model. A **production readiness checklist** turns all the lessons into one review that runs before launch and again before big changes. Each item is a yes or no question with a clear owner. Any no is a blocker until it is fixed or knowingly accepted. Running the review as code means it can run in the pipeline every time.

![Build and ship safely. Run on solid cloud parts. Scale and stop cleanly. Watch and release slowly. Recover from the worst day](../images/aad-production-readiness-checklist/overview.png)

*Everything an agent needs before real users arrive.*

This lesson joins the ideas of this part into one checklist. It covers the main areas and how to run a review. A Python example then checks a launch plan against twenty items and shows the blockers before and after fixes.

---

## 1. Understanding Readiness Reviews

These words describe getting a system ready to launch.

- **Production readiness:** A system meeting the bar to serve real users safely.
- **Readiness review:** A check of the system against a list before launch.
- **Blocker:** A failed item that stops the launch.
- **Accepted risk:** A known gap that an owner agrees to live with for now.
- **Owner:** The person responsible for an item.
- **Checklist as code:** Checks written as a program that runs in the pipeline.

> 💡 **Think of It Like This**
> 
> Think of a new wholesale shop opening in the Changanassery market. Before opening day the owner walks through with a list. Are the scales checked and is the cash counter locked and is the fire extinguisher filled and is the stock register ready.
> 
> Each staff member answers for their own items. Anything missing is fixed before the shutters open.
> 
> **The walk through is the readiness review. Each missing item is a blocker. Each staff member is an owner.**

---

## 2. A Real Story: The Gaps Between

Changanassery is a town in Kottayam district of Kerala. Its market has long been a trading centre for rice and spices and household goods.

### 2.1 The Setup

A wholesale grocery firm in Changanassery built an agent that let shopkeepers order stock and check prices by chat. Owner Jose Mathew set a launch date before the Onam season. Developer Reshma Thomas and two colleagues each built and tested their own parts.

### 2.2 What Went Wrong

A week before launch an older developer asked to walk through the whole system with a list. Nine items failed. The image was tagged latest and keys sat in an env file. The queue timeout was shorter than invoice jobs. Liveness called the model. The load balancer used plain round robin and autoscaling watched CPU. There was no SIGTERM handler and the release plan was to switch everyone at once. Nobody had ever restored a backup.

Each part had passed its own tests. The gaps only showed when the whole system was reviewed.

![The launch date was fixed. Each piece was tested on its own. Nobody checked the whole. Gaps would have been found by shopkeepers](../images/aad-production-readiness-checklist/rushed.png)

*Pieces passed while the system did not.*

### 2.3 The Review

Reshma turned the walk through into a repeatable review.

> 💡 **Step by Step**
> 
> - Every lesson of this part became one or two checklist items.
> - Each item got an owner and a yes or no test.
> - The checks were written as code and run in the pipeline.
> - All nine blockers were fixed in two weeks.
> - A second review passed every item.
> - Launch went smoothly and the review runs before every big release.

---

## 3. The Checklist

The picture groups the checks into four areas so each area has clear owners. Shipping covers images and config and secrets and CI. Running covers the API and workers and data. Operating covers health and scaling and shutdown and monitoring. Recovering covers releases and DR. The table splits these areas into ten smaller groups that map to the lessons of this part.

![Ready to launch rests on shipping with images and config and secrets and CI and running with API and workers and database and queues and operating with health and scaling and shutdown and watching and recovering with releases and alerts and DR](../images/aad-production-readiness-checklist/areas.png)

*Four areas and many small checks.*

| Area | Items to Confirm |
|---|---|
| Environments | Staging matches production and no hand edits |
| Containers | Version tags and pinned packages and no secrets inside |
| Config and secrets | Checked at startup and keys in a store with rotation |
| CI/CD | Tests and evaluation gate and same image to production |
| API and workers | Keys and limits and separate worker service |
| Data | Pools and migrations and queue settings and dead letters |
| Operations | Shallow liveness and busy aware balancing and scaling |
| Shutdown and releases | SIGTERM handled and canary releases |
| Monitoring | Queue age and synthetic tasks and SLO alerts |
| Recovery | RPO and RTO and tested restores |

> **Golden Rule**
> 
> Write the checklist as code that runs in the pipeline. A list in a document is read once while a list in code checks every release.

A plain web service checklist misses risks that only agents have. Add these items to the list for any agent that calls a model and tools.

| Agent Item | Yes or No Test |
|---|---|
| Run limits | Every run has a maximum number of steps and a token or rupee budget |
| Model fallback | A second model or provider is configured and was tested in the last release |
| Tool permissions | Each tool uses its own key with only the access it needs |
| Risky actions | Payments and deletes and outside messages need human approval or a hard limit |
| Prompt injection | Text from users and documents and web pages cannot change tool permissions |
| Personal data | Chats with personal data follow the retention rules agreed under the DPDP Act 2023 |

---

## 4. Running a Review

A review is a short meeting with a clear outcome.

- **Before launch:** And before big changes such as a new model or region.
- **Owners answer:** Each item is answered by the person who owns it.
- **Evidence:** A link to a test or a dashboard or a drill record.
- **Blockers or accepted risks:** Every no is fixed or signed off with a date.
- **Repeat:** Run the automated part on every release.

---

## 5. Keeping It Alive

A checklist must change with the system.

- **Add items after incidents:** Each incident review can add a check.
- **Remove stale items:** Drop checks for parts that no longer exist.
- **Track trends:** Count blockers per review over time.
- **Share it:** New teams start from the same list.

---

## 6. A Readiness Check in Python

This example describes the grocery agent's launch plan as a dictionary. Twenty checks cover every lesson of this part from staging parity to restore drills. The first review finds nine blockers. The plan is then fixed and the second review passes every check.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. In practice the values would come from config files and the platform and pipeline records.

```python
import copy

DRAFT = {
    "staging_matches_prod": True,
    "image_tag": "latest",
    "requirements_pinned": True,
    "config_checked_at_start": True,
    "secrets_in_store": False,
    "eval_gate_in_pipeline": True,
    "api_keys_and_rate_limits": True,
    "workers_separate_service": True,
    "db_pool_and_migrations": True,
    "queue_visibility_s": 30,
    "longest_job_s": 120,
    "liveness_calls_model": True,
    "balancer_policy": "round robin",
    "scale_signal": "cpu",
    "max_copies": 12,
    "sigterm_handler": False,
    "release_strategy": "big bang",
    "synthetic_task": True,
    "queue_age_alert": True,
    "rpo_rto_agreed": True,
    "restore_drill_days_ago": 400,
}

CHECKS = [
    ("Environments", "staging matches production", lambda m: m["staging_matches_prod"]),
    ("Containers", "image tagged with a version", lambda m: m["image_tag"] != "latest"),
    ("Containers", "package versions pinned", lambda m: m["requirements_pinned"]),
    ("Config", "config checked at startup", lambda m: m["config_checked_at_start"]),
    ("Secrets", "keys in a secret store", lambda m: m["secrets_in_store"]),
    ("CI/CD", "evaluation gate in the pipeline", lambda m: m["eval_gate_in_pipeline"]),
    ("API", "API keys and rate limits", lambda m: m["api_keys_and_rate_limits"]),
    ("Workers", "workers run as their own service", lambda m: m["workers_separate_service"]),
    ("Database", "connection pool and migrations", lambda m: m["db_pool_and_migrations"]),
    ("Queues", "visibility longer than the longest job", lambda m: m["queue_visibility_s"] > m["longest_job_s"]),
    ("Health", "liveness does not call the model", lambda m: not m["liveness_calls_model"]),
    ("Balancing", "busy aware balancing policy", lambda m: m["balancer_policy"] == "least outstanding"),
    ("Scaling", "scales on busy slots or queue depth", lambda m: m["scale_signal"] in ("busy slots", "queue depth")),
    ("Scaling", "maximum copies set", lambda m: m["max_copies"] > 0),
    ("Shutdown", "SIGTERM handled", lambda m: m["sigterm_handler"]),
    ("Releases", "canary or blue green releases", lambda m: m["release_strategy"] in ("canary", "blue green")),
    ("Monitoring", "synthetic task end to end", lambda m: m["synthetic_task"]),
    ("Monitoring", "alert on oldest queue job", lambda m: m["queue_age_alert"]),
    ("Recovery", "RPO and RTO agreed", lambda m: m["rpo_rto_agreed"]),
    ("Recovery", "restore drill in the last 90 days", lambda m: m["restore_drill_days_ago"] <= 90),
]


def review(name, manifest):
    failed = [(area, text) for area, text, check in CHECKS if not check(manifest)]
    passed = len(CHECKS) - len(failed)
    print(f"{name}: {passed}/{len(CHECKS)} checks passed")
    for area, text in failed:
        print(f"  BLOCKER  {area:<12} {text}")
    print("  verdict:", "ready to launch" if not failed else "not ready")
    return failed


def main():
    review("First review", DRAFT)
    fixed = copy.deepcopy(DRAFT)
    fixed.update(
        image_tag="2.0.0",
        secrets_in_store=True,
        queue_visibility_s=360,
        liveness_calls_model=False,
        balancer_policy="least outstanding",
        scale_signal="busy slots",
        sigterm_handler=True,
        release_strategy="canary",
        restore_drill_days_ago=3,
    )
    print()
    review("Second review two weeks later", fixed)


main()
```

### 6.2 What You Will See

Save the file as readiness.py and run `python readiness.py`.

```text
First review: 11/20 checks passed
  BLOCKER  Containers   image tagged with a version
  BLOCKER  Secrets      keys in a secret store
  BLOCKER  Queues       visibility longer than the longest job
  BLOCKER  Health       liveness does not call the model
  BLOCKER  Balancing    busy aware balancing policy
  BLOCKER  Scaling      scales on busy slots or queue depth
  BLOCKER  Shutdown     SIGTERM handled
  BLOCKER  Releases     canary or blue green releases
  BLOCKER  Recovery     restore drill in the last 90 days
  verdict: not ready

Second review two weeks later: 20/20 checks passed
  verdict: ready to launch
```

### 6.3 How the Code Works

1. **DRAFT.** The launch plan as first written with its gaps.
2. **CHECKS.** Twenty area and text and test entries.
3. **review.** Runs every check and prints blockers and a verdict.
4. **fixed.** A copy of the plan with the nine gaps closed.
5. **main.** Runs the first and second reviews.

Look at the first review. Eleven of twenty passed and the nine blockers match the story. They came from containers and secrets and queues and health and balancing. Scaling and shutdown and releases and recovery also failed. After the fixes all twenty passed and the verdict changed to ready to launch.

### 6.4 Try These Changes Yourself

1. Add a check that the grace period is longer than the longest run.
2. Mark one blocker as an accepted risk with an owner and date.
3. Read the plan from a JSON file and exit with code 1 on any blocker.

---

## 7. Common Mistakes

These mistakes make readiness reviews useless.

### 7.1 Mistakes Teams Make

- Testing parts but never the whole.
- A checklist kept in a document nobody reads.
- Items with no owner.
- Answers with no evidence.
- Running the review only once at launch.
- Never adding items after incidents.
- Using a web service checklist with no agent items such as run limits and tool permissions.

> **Golden Rule**
> 
> Run the review again before every big change. A new model or region or queue can undo a launch that was once ready.

---

## 8. Interview Questions

These questions check whether you can judge production readiness.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a readiness review? | A check of the whole system against a list before launch. |
| What is a blocker? | A failed item that stops launch until fixed or accepted. |
| Why write the checklist as code? | So it runs on every release. |
| Why does each item need an owner? | So someone answers for it with evidence. |
| When should the review run again? | Before any major release such as a model swap. |
| Where do new items come from? | Incidents and new parts of the system. |

---

## 9. Quick Revision

Here is the lesson and this part of the course in brief.

### 9.1 Points to Remember From This Lesson

- Review the whole system and not only its parts.
- Give every item an owner and evidence.
- Fix blockers or accept them knowingly.
- Run the checklist as code in the pipeline.
- Repeat it whenever the system changes a lot.

### 9.2 Deploying AI Agents to Production on One Page

| Lesson | Key Idea |
|---|---|
| Development vs Production Agent Environments | Same code with separate settings and data and keys |
| Containerizing Agents with Docker | One pinned image built once and run everywhere |
| Environment Configuration | Values outside code and checked at startup |
| Secret Management | Keys in a store with access rules and overlap rotation |
| CI/CD for Agent Applications | One pipeline with an evaluation gate |
| Cloud Deployment Fundamentals | Regions and zones and the right kind of compute |
| Deploying Agent APIs | Workers and keys and limits and lined up timeouts |
| Deploying Background Workers | A separate service with a queue per job type |
| Managed Database Integration | Pools and migrations and tested backups |
| Queue Services | Visibility above job time and repeat safe workers |
| Health Checks | Shallow liveness and readiness on own connections |
| Load Balancing | Send to the least busy copy with shared state |
| Autoscaling | Scale on busy slots and warm up before peaks |
| Graceful Shutdown | Handle SIGTERM and finish or checkpoint work |
| Deployment Strategies | Canary releases with automatic rollback |
| Monitoring Deployed Agents | Queue age and synthetic tasks and deploy markers |
| Disaster Recovery | RPO and RTO with backups in another region and drills |
| Production Readiness Checklist | Every piece checked together before launch |

### 9.3 What Comes Next

Next comes **Enterprise AI Agent Architecture**. It starts with **Designing an Enterprise Agent Platform** where many teams share one foundation for building and running agents.

