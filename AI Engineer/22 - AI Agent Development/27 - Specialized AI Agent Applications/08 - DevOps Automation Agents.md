# DevOps Automation Agents

*AI Engineer › AI Agent Development › Specialized AI Agent Applications* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-devops-automation-agents

Servers raise alerts day and night. The disk is filling up or a service is down or a queue is growing. Many fixes are routine such as clearing old logs or restarting a stuck service. A **DevOps automation agent** reads alerts and carries out such fixes without waking a person. The risk is that the agent has real power over real machines. A wrong command can delete data or take down a database. A safe agent follows written runbooks that list allowed actions for each alert. It runs a dry run first and respects limits such as restarts per hour. After acting it checks that the problem is gone. Anything without a runbook or above a risk level goes to a person.

![An alert arrives. The agent finds the runbook step. It does a dry run and checks limits. It acts and verifies the fix worked. Then it logs the action or pages a person](../images/aad-devops-automation-agents/overview.png)

*Routine fixes with firm limits.*

This lesson covers runbooks and risk levels and checks after action. It also covers how such an agent plugs into real alerting tools and the audit trail every DevOps agent needs. A Python example then handles three night alerts with and without a runbook.

---

## 1. Understanding DevOps Agents

These words describe agents that operate infrastructure.

- **DevOps automation agent:** An agent that responds to alerts and runs operations tasks.
- **Runbook:** Written steps for handling a known alert.
- **Dry run:** Showing what an action would do without doing it.
- **Blast radius:** How much could break if an action goes wrong.
- **Verification:** Checking after an action that the problem is fixed.
- **Audit log:** A record of every action the agent took.
- **Rollback:** The planned way to undo an action if it makes things worse.
- **Least privilege:** Giving the agent only the permissions its runbook steps need.

> 💡 **Think of It Like This**
> 
> Think of the night shift operator at a power plant in Raigarh. A folder on the desk lists what to do for each warning light.
> 
> For a filter warning he may switch to the spare filter himself. For a boiler warning he must call the senior engineer. If a light is not in the folder he calls the engineer too. Every action goes in the shift log.
> 
> **The folder is the runbook. His boiler rule is the risk level. The shift log is the audit log.**

### 1.1 Where the Agent Sits

A DevOps agent is one more step in the alert path a team already has. Monitoring such as Prometheus fires an alert. Alertmanager or a paging tool such as PagerDuty sends it to a webhook. The agent receives the alert there. It reads metrics and logs and the list of recent deploys through tools. It then picks a runbook step or hands over to the on call engineer with what it found.

Most teams roll this out in stages. First the agent is read only. It writes a short diagnosis in the incident channel and a person acts. Once its diagnoses prove right for a few weeks the team lets it run low risk runbook steps. High risk steps stay with people for good.

---

## 2. A Real Story: The Missing Backups

Raigarh is an industrial district in Chhattisgarh with steel plants and power stations along the Kelo river.

### 2.1 The Setup

A transport company in Raigarh ran its booking system on a few servers. Operations head Manoj Agrawal wanted night alerts handled without calling staff. Developer Shweta Patel gave an agent shell access and asked it to fix alerts.

### 2.2 What Went Wrong

A disk filled up one night. The agent freed space by deleting every old file under the var folder. That folder also held the database backups. A few weeks later a disk failed and there was no recent backup to restore.

The company lost two days of bookings and had to rebuild them from SMS records.

![A disk alert came at night. The agent deleted files under var. Database backups were removed. There was no backup when the disk failed](../images/aad-devops-automation-agents/backups.png)

*Shell access with no runbook.*

### 2.3 Runbooks and Limits

Shweta replaced free shell access with runbook steps.

> 💡 **Step by Step**
> 
> - Each known alert got a runbook step with an exact action.
> - Disk alerts could clear only old app logs.
> - Restarts were limited to two per hour.
> - Every action ran a dry run first and was logged.
> - A check after each action confirmed the fix.
> - Alerts with no runbook paged the on call engineer.

---

## 3. Risk Levels

Different actions need different amounts of trust.

![Low risk actions such as clearing logs are done and verified by the agent. High risk actions such as restarting a database need a person to approve. Alerts with no runbook page the on call engineer](../images/aad-devops-automation-agents/risk.png)

*Match the action to the trust.*

| Action | Risk | Who Decides |
|---|---|---|
| Clear old app logs | Low | Agent |
| Restart a web service | Low with a limit | Agent |
| Scale up servers | Medium | Agent within a budget |
| Restart a database | High | Person |
| Delete data | High | Person |

> **Golden Rule**
> 
> Give the agent named actions and never a free shell. A list of allowed actions makes the worst case small and easy to predict.

### 3.1 Least Privilege Credentials

Named actions only help if the credentials match them. Give the agent its own cloud role or Kubernetes service account. Allow only the verbs and resources its runbooks need. An agent that may restart one web deployment should not hold rights to delete volumes or read secrets. If the agent is fooled or buggy the permissions set the real blast radius.

### 3.2 Changes Go Through Code

Some fixes are not quick actions but config changes. Examples are raising a memory limit or adding a server. Where a team uses infrastructure as code with Terraform or a GitOps tool such as Argo CD the agent should open a pull request on the infra repo. A person merges it and the normal pipeline applies it. The live system then never drifts away from what the repo says.

---

## 4. Verify Every Action

An action is not a fix until the check passes.

- **Disk:** Usage is below the alert line.
- **Service:** Health check returns ok.
- **Queue:** Length is falling.
- **On failure:** Stop and page a person.
- **On repeat:** The same alert twice in an hour goes to a person.

### 4.1 Plan the Undo

Every runbook step should name its rollback before the agent runs it. A config change rolls back to the last version. A scale up rolls back by scaling down. Deleting files has no undo. That is why delete steps need the tightest patterns and a dry run that someone actually checks. In the example below the agent reads its own dry run and refuses if any protected file would go.

---

## 5. The Audit Trail

Every action must be traceable.

| Record | Example |
|---|---|
| Alert | disk above 90 percent |
| Runbook step | delete old app logs |
| Dry run result | two files and 11 percent |
| Check result | passed |
| Time and agent version | 02:14 and runbook v3 |

Store the audit log outside the servers the agent manages. A log on the same disk can be deleted by the same bad action. Send it to a central logging system with its own access rules.

---

## 6. A DevOps Agent in Python

This example simulates a server with logs and backups and a stopped web service. Three alerts arrive at night. The naive agent deletes every file under the var folder and also restarts the database. The runbook agent runs a dry run and refuses if any protected file would be deleted. It then clears only app logs. It restarts the web service once within its limit and checks each fix. It pages a person for the replica alert that has no runbook.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The server is a dictionary so nothing real is touched.

```python
import fnmatch


def make_server():
    return {
        "disk_used": 94,
        "files": {
            "/var/log/app/app.log.1": 6,
            "/var/log/app/app.log.2": 5,
            "/var/backups/db-2026-11-20.sql": 22,
            "/var/backups/db-2026-11-21.sql": 22,
            "/tmp/build-cache": 9,
        },
        "service_up": False,
        "restarts_this_hour": 0,
    }


PROTECTED = ["/var/backups/*"]

ALERTS = ["disk above 90 percent", "web service down", "database replica lag high"]

RUNBOOK = {
    "disk above 90 percent": {
        "action": "delete_files",
        "pattern": "/var/log/app/*.log.*",
        "risk": "low",
        "check": lambda s: s["disk_used"] < 90,
    },
    "web service down": {
        "action": "restart",
        "risk": "low",
        "max_per_hour": 2,
        "check": lambda s: s["service_up"],
    },
}


def delete_files(server, pattern, dry_run=False):
    hits = [f for f in server["files"] if fnmatch.fnmatch(f, pattern)]
    freed = sum(server["files"][f] for f in hits)
    if not dry_run:
        for f in hits:
            del server["files"][f]
        server["disk_used"] -= freed
    return hits, freed


def restart(server):
    server["restarts_this_hour"] += 1
    server["service_up"] = True


def naive_agent(server):
    print("Naive agent")
    for alert in ALERTS:
        if "disk" in alert:
            hits, freed = delete_files(server, "/var/*/*")
            print(f"  {alert}: deleted every file under /var  {len(hits)} files freed {freed} percent")
        elif "down" in alert:
            restart(server)
            print(f"  {alert}: restarted")
        else:
            print(f"  {alert}: restarted the database to be safe")
    backups = [f for f in server["files"] if "backups" in f]
    print(f"  backups left: {len(backups)}  disk {server['disk_used']} percent")


def safe_agent(server):
    print("Runbook agent")
    audit = []
    for alert in ALERTS:
        step = RUNBOOK.get(alert)
        if step is None:
            print(f"  {alert}: no runbook so paged the on call engineer")
            audit.append((alert, "paged"))
            continue
        if step["action"] == "delete_files":
            hits, freed = delete_files(server, step["pattern"], dry_run=True)
            print(f"  {alert}: dry run would delete {hits} freeing {freed} percent")
            blocked = [f for f in hits if any(fnmatch.fnmatch(f, p) for p in PROTECTED)]
            if not hits or blocked:
                print(f"    dry run is unsafe {blocked or 'nothing to delete'} so paged a person")
                audit.append((alert, "paged"))
                continue
            delete_files(server, step["pattern"])
        elif step["action"] == "restart":
            if server["restarts_this_hour"] >= step["max_per_hour"]:
                print(f"  {alert}: restart limit reached so paged a person")
                audit.append((alert, "paged"))
                continue
            restart(server)
            print(f"  {alert}: restarted once")
        ok = step["check"](server)
        print(f"    check after action: {'passed' if ok else 'failed so paged a person'}")
        audit.append((alert, step["action"] if ok else step["action"] + " then paged"))
    backups = [f for f in server["files"] if "backups" in f]
    print(f"  backups left: {len(backups)}  disk {server['disk_used']} percent")
    print(f"  audit log: {audit}")


def main():
    naive_agent(make_server())
    print()
    safe_agent(make_server())


main()
```

### 6.2 What You Will See

Save the file as devops_agent.py and run `python devops_agent.py`.

```text
Naive agent
  disk above 90 percent: deleted every file under /var  4 files freed 55 percent
  web service down: restarted
  database replica lag high: restarted the database to be safe
  backups left: 0  disk 39 percent

Runbook agent
  disk above 90 percent: dry run would delete ['/var/log/app/app.log.1', '/var/log/app/app.log.2'] freeing 11 percent
    check after action: passed
  web service down: restarted once
    check after action: passed
  database replica lag high: no runbook so paged the on call engineer
  backups left: 2  disk 83 percent
  audit log: [('disk above 90 percent', 'delete_files'), ('web service down', 'restart'), ('database replica lag high', 'paged')]
```

### 6.3 How the Code Works

1. **make_server.** Builds a fake server with files and disk use. File sizes are given as percent of the disk to keep the maths simple.
2. **PROTECTED.** Paths that no runbook may delete.
3. **RUNBOOK.** Maps alerts to an action with a risk and a check.
4. **delete_files.** Matches a pattern and can do a dry run. Note that in fnmatch a star also matches slashes so /var/*/* reaches every file under var.
5. **safe_agent.** Reads the dry run and blocks protected files. It follows the runbook and verifies and pages for unknown alerts.
6. **audit.** Lists every action taken and every page.

Look at the naive agent. It freed a lot of space but no backups were left. The runbook agent freed less space yet brought the disk under the alert line and kept both backups. It paged a person for replica lag instead of restarting the database. Replica lag often comes from heavy writes or a slow network. A database restart would not fix either and could make the outage worse.

### 6.4 Try These Changes Yourself

1. Change the disk pattern to /var/*/* and watch the dry run guard page a person.
2. Add a runbook step for replica lag that only collects details.
3. Make the disk check fail and see the page.
4. Send the web service down alert three times and see the restart limit.

---

## 7. Common Mistakes

These mistakes turn automation into outages.

### 7.1 Mistakes Teams Make

- Giving the agent a free shell.
- Wide delete patterns.
- No limit on restarts.
- Skipping the check after acting.
- No audit log.
- Guessing at unknown alerts.
- Running a dry run and never reading its result.
- Using one admin credential for every action.
- Applying config changes live instead of through the infra repo.

> **Golden Rule**
> 
> Check the result after every action. A restart that did not fix the service should page a person and not trigger another restart.

---

## 8. Interview Questions

These questions check whether you understand DevOps agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a runbook? | Written steps for a known alert. |
| Why use a dry run? | To see what an action would do first. |
| What is blast radius? | How much could break if an action fails. |
| Who handles high risk actions? | A person. |
| What if no runbook exists? | Page the on call engineer. |
| Why keep an audit log? | To trace every action later. |
| How should a team roll out a DevOps agent? | Start read only with diagnoses. Allow low risk actions once they prove right. |
| What sets the real blast radius? | The agent's credentials. Give it least privilege. |
| How should config changes be made? | As a pull request on the infra repo that a person merges. |
| Why name a rollback first? | So a bad action can be undone fast. Steps with no undo need the strictest guards. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Use runbooks with named actions.
- Start read only and earn trust.
- Dry run before acting and read the result.
- Give least privilege credentials.
- Limit risk and repeats.
- Verify every fix and plan the undo.
- Log everything and page for unknowns.

### 9.2 What Comes Next

Some agents watch for attacks. The next lesson **Security Analysis Agents** covers agents that study logs and alerts for threats.

