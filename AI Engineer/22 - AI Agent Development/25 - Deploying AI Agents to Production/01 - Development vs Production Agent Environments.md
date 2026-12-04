# Development vs Production Agent Environments

*AI Engineer › AI Agent Development › Deploying AI Agents to Production* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-development-vs-production-agent-environments

An agent built on a laptop runs in a friendly place. The developer is the only user and payments are fake and the database is a small local file. Debug output shows every prompt and the step limit is high so nothing stops early. Production is a different world. Real people send messages at the same time and real money moves and personal data passes through every run. **Development and production environments** are separate setups of the same agent. The code is the same but the settings and data and keys differ. A staging environment sits in between and copies production as closely as possible. Every release is tested in staging and checked against rules before it reaches real users.

![Development runs on a laptop with test data. Staging is a copy of production. Checks test rules and parity. Production serves real guests and is watched and rolled back if needed](../images/aad-development-vs-production-agent-environments/overview.png)

*Same code with different settings at each stage.*

This lesson explains which settings differ by environment and why staging matters. It also covers drift between environments and simple checks that block unsafe releases. A Python example then compares the settings of four environments and blocks a bad production setup.

---

## 1. Understanding Environments

These words come up whenever an agent moves from a laptop to real users.

- **Environment:** One complete setup where the agent runs with its own settings and data.
- **Development:** The setup where code is written and tried with fake data.
- **Staging:** A setup that copies production for final tests.
- **Production:** The setup that serves real users.
- **Parity:** How closely staging matches production.
- **Drift:** Differences that creep in between environments over time.

> 💡 **Think of It Like This**
> 
> Think of a cook at a homestay in Madikeri trying a new dish. First he cooks a small pot in his own kitchen with whatever spices are at hand. Then he cooks it once in the guest kitchen with the same stove and the same coffee estate pepper that guests are served.
> 
> Only after that does it go on the menu for paying guests.
> 
> **His own kitchen is development. A trial in the guest kitchen is staging. Serving it on the menu is production.**

---

## 2. A Real Story: The Laptop Settings

Madikeri is the main town of Kodagu district in Karnataka. Coffee estates and homestays spread across its misty hills.

### 2.1 The Setup

A group of homestays near Madikeri used an agent to answer guests and take bookings and collect advance payments. Owner Bopanna Muthappa wanted bookings taken at night when the office was closed. Developer Kaveri Ponnamma built the agent on her laptop and it worked well with test bookings.

### 2.2 What Went Wrong

To launch before a long weekend she copied her laptop settings to the server. Payments still used test keys so guests got confirmations without paying. Debug mode wrote full prompts with guest phone numbers into the logs. The server ran one process with a step limit of fifty so a few looping runs blocked all other guests.

Thirty bookings over the weekend had no money behind them. Several rooms were double booked when unpaid guests and paying guests both arrived.

![Laptop settings were copied to the server. Test payments and debug mode were on. Guest phone numbers went into prompt logs. Bookings were unpaid for a weekend](../images/aad-development-vs-production-agent-environments/copied.png)

*A laptop setup is not a production setup.*

### 2.3 Separate Environments

Kaveri split the agent into three environments.

> 💡 **Step by Step**
> 
> - Development kept test keys and a local database and debug output.
> - A staging server copied the production model and version and limits.
> - Production got live payment keys and its own database.
> - Debug output and prompt logging were turned off in production.
> - A script checked production settings against a list of rules.
> - Any difference from staging blocked the release until explained.

---

## 3. What Changes Between Environments

The code stays the same. These things change.

![Production uses the same code and version with its own config and its own data and keys and stricter limits](../images/aad-development-vs-production-agent-environments/envs.png)

*Change settings and not code.*

| Setting | Development | Production |
|---|---|---|
| Data | Fake or small samples | Real users and records |
| Keys | Test keys | Live keys from a secret store |
| Model | Often a cheaper model | The model that passed tests |
| Logging | Full detail and prompts | Structured and masked |
| Limits | Loose | Tight step and cost limits |
| Scale | One process | Several workers |
| Tracing | Every step printed to the console | Sampled traces with personal data masked |

Usually one variable such as `APP_ENV` tells the agent which settings to load when it starts. The code reads values like the model name and step limit from those settings and never asks which environment it is in. The lesson on Environment Configuration covers this loading step in detail.

> **Golden Rule**
> 
> Keep one codebase and change behaviour through settings. Code that checks whether it is running in production grows hidden paths nobody tests.

---

## 4. Why Staging Matters

Staging catches the problems that only appear in a production like setup.

- **Same model and prompt version:** Answers in staging match what users will see.
- **Real services in test mode:** Payment and message providers behave like the real thing.
- **Realistic data:** Masked copies or careful samples and never live personal data.
- **Same limits:** Step and token limits fail in staging before they fail for users.
- **Evaluation runs:** The test set runs against staging before every release.

---

## 5. Stopping Drift

Environments slowly move apart unless someone checks.

- **Settings in files under version control:** Every change is reviewed.
- **Automatic rule checks:** Production must have live keys and debug off.
- **Parity checks:** Model and version and limits must match staging.
- **Same build:** The exact package tested in staging is what ships.
- **No hand edits on servers:** Fixes go through the normal release path.

---

## 6. Compare Environments in Python

This example holds settings for development and staging and two production attempts. The first production attempt is the laptop copy. The second is the fixed setup. A rule list checks production safety and a parity check compares production with staging. Any failure blocks the release.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Real settings would come from files or a config service.

```python
ENVIRONMENTS = {
    "dev": {
        "model": "model-small",
        "payments": "test",
        "database": "sqlite:local.db",
        "debug": True,
        "log_prompts": True,
        "workers": 1,
        "max_steps": 50,
        "agent_version": "1.4.0",
    },
    "staging": {
        "model": "model-large",
        "payments": "test",
        "database": "pg:staging",
        "debug": False,
        "log_prompts": False,
        "workers": 2,
        "max_steps": 12,
        "agent_version": "1.4.0",
    },
    "prod_v1": {
        "model": "model-small",
        "payments": "test",
        "database": "sqlite:local.db",
        "debug": True,
        "log_prompts": True,
        "workers": 1,
        "max_steps": 50,
        "agent_version": "1.3.2",
    },
    "prod_v2": {
        "model": "model-large",
        "payments": "live",
        "database": "pg:prod",
        "debug": False,
        "log_prompts": False,
        "workers": 4,
        "max_steps": 12,
        "agent_version": "1.4.0",
    },
}

PROD_RULES = [
    ("payments must be live", lambda c: c["payments"] == "live"),
    ("database must not be a local file", lambda c: not c["database"].startswith("sqlite")),
    ("debug must be off", lambda c: not c["debug"]),
    ("prompts with guest data must not be logged", lambda c: not c["log_prompts"]),
    ("more than one worker", lambda c: c["workers"] > 1),
    ("step limit of 20 or less", lambda c: c["max_steps"] <= 20),
]

PARITY_KEYS = ["model", "agent_version", "max_steps"]


def prod_problems(config):
    return [name for name, ok in PROD_RULES if not ok(config)]


def parity_gaps(staging, prod):
    return [f"{k}: staging {staging[k]} vs prod {prod[k]}" for k in PARITY_KEYS if staging[k] != prod[k]]


def show_table():
    keys = list(ENVIRONMENTS["dev"])
    names = list(ENVIRONMENTS)
    print(f"{'setting':<14}" + "".join(f"{n:<17}" for n in names))
    for k in keys:
        print(f"{k:<14}" + "".join(f"{str(ENVIRONMENTS[n][k]):<17}" for n in names))


def check(name):
    config = ENVIRONMENTS[name]
    problems = prod_problems(config)
    gaps = parity_gaps(ENVIRONMENTS["staging"], config)
    print(f"Checking {name}")
    for p in problems:
        print(f"  FAIL  {p}")
    for g in gaps:
        print(f"  DRIFT {g}")
    verdict = "ready to deploy" if not problems and not gaps else "blocked"
    print(f"  result: {verdict}  ({len(problems)} rule failures  {len(gaps)} parity gaps)")


def main():
    show_table()
    print()
    check("prod_v1")
    print()
    check("prod_v2")


main()
```

### 6.2 What You Will See

Save the file as environments.py and run `python environments.py`.

```text
setting       dev              staging          prod_v1          prod_v2          
model         model-small      model-large      model-small      model-large      
payments      test             test             test             live             
database      sqlite:local.db  pg:staging       sqlite:local.db  pg:prod          
debug         True             False            True             False            
log_prompts   True             False            True             False            
workers       1                2                1                4                
max_steps     50               12               50               12               
agent_version 1.4.0            1.4.0            1.3.2            1.4.0            

Checking prod_v1
  FAIL  payments must be live
  FAIL  database must not be a local file
  FAIL  debug must be off
  FAIL  prompts with guest data must not be logged
  FAIL  more than one worker
  FAIL  step limit of 20 or less
  DRIFT model: staging model-large vs prod model-small
  DRIFT agent_version: staging 1.4.0 vs prod 1.3.2
  DRIFT max_steps: staging 12 vs prod 50
  result: blocked  (6 rule failures  3 parity gaps)

Checking prod_v2
  result: ready to deploy  (0 rule failures  0 parity gaps)
```

### 6.3 How the Code Works

1. **ENVIRONMENTS.** Settings for each environment as dictionaries.
2. **PROD_RULES.** Named checks that production settings must pass.
3. **parity_gaps.** Lists settings where production differs from staging.
4. **show_table.** Prints every setting side by side.
5. **check.** Prints failures and drift and a final verdict.

Look at the first production attempt. It failed all six rules and differed from staging on model and version and step limit. Every one of those matches the weekend story. The fixed setup passed every rule and matched staging so it was ready to deploy.

### 6.4 Try These Changes Yourself

1. Add a rule that the model must not be the small one.
2. Add a cost limit setting and include it in the parity check.
3. Load the settings from JSON files instead of a dictionary.

---

## 7. Common Mistakes

These mistakes bring laptop habits into production.

### 7.1 Mistakes Teams Make

- Copying development settings to the server.
- Test keys left in production or live keys used in development.
- Debug logs with personal data in production.
- No staging so the first real test is with users.
- Staging that uses a different model or version.
- Hand edits on production servers.

> **Golden Rule**
> 
> Block a release when production differs from staging. A difference nobody can explain is a bug waiting for real users.

---

## 8. Interview Questions

These questions check whether you understand agent environments.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What changes between environments? | Settings and data and keys but not code. |
| What is staging for? | Final tests on a copy of production. |
| What is drift? | Differences that creep in between environments. |
| Why turn off prompt logging in production? | Prompts carry personal data. |
| How do you stop drift? | Settings in version control with automatic checks. |
| What ships to production? | The exact build tested in staging. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- One codebase with settings per environment.
- Staging copies production closely.
- Live keys and real data only in production.
- Check rules and parity before release.
- No hand edits on servers.

### 9.2 What Comes Next

The easiest way to ship the same build everywhere is a container. The next lesson **Containerizing Agents with Docker** shows how.

