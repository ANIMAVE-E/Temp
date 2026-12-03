# Why CI/CD?

*CI/CD › CI/CD Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-why-cicd

Harsh was a backend engineer at a direct to consumer snacks brand in Pune. Six developers worked on one Spring Boot checkout service that ran on four EC2 servers behind a load balancer. Releases happened every second Friday at 10 PM. Three people joined a call, one read steps from a Google Doc, and Harsh typed commands into four SSH windows. A normal release took about three hours. Nobody enjoyed it, but it mostly worked.

Then came the Diwali sale. The team had a fortnight of changes waiting, including a switch to a new payment gateway endpoint. Halfway through the release, Harsh's SSH session to the third server dropped. The runbook moved on, the call moved on, and that server kept running the old code. One in four checkout requests now hit a server calling an endpoint the payment partner had already switched off. For 47 minutes, about 1,100 orders failed, worth roughly ₹6.2 lakh. The postmortem had one honest line: the release process itself was the bug.

This lesson is about that line. Earlier topics explained what CI and CD are. Here we look at why teams bother, what manual releases really cost, and what a small pipeline changes on day one.

![Map of this topic. At the top is Why CI/CD. Below it are six parts: the real question, what pain it removes. Cost of manual releases, hours, errors and fear. Where releases break, integration and drift. A first pipeline, the workflow and deploy script. Harsh's Diwali outage, replayed with a pipeline. And interview questions, how to argue for it.](../images/ci-cd-why-cicd/1796033603087-322756614.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. The Real Question Behind Why CI/CD

> 💡 **In one line**
> 
> CI/CD exists because merging, building, testing and releasing software by hand is slow, error prone and stressful, and a pipeline turns those steps into the same automatic, checked process on every single change.

**Continuous Integration** means every change is merged into a shared branch often and checked automatically by a build and tests. **Continuous Delivery** means every change that passes is ready to release with one approval. **Continuous Deployment** goes one step further and releases it automatically.

None of these ideas is new. Continuous Integration grew out of Extreme Programming in the late 1990s. What changed is the tooling. GitHub Actions, GitLab CI/CD, Jenkins, Azure Pipelines and AWS CodePipeline make it cheap for a team of any size to automate the path from commit to production.

So the honest answer to "why CI/CD" is not "because it is best practice". It is because the manual way has costs that grow every month, and most teams only notice them during an outage like Harsh's.

---

## 2. What a Manual Release Actually Costs

Harsh later sat down and added up what the Friday release was costing the team. The numbers surprised everyone, including the founders.

| Cost | Harsh's team before CI/CD | Why it happens |
|---|---|---|
| Engineer time | 3 people x 3 hours x 26 releases = 234 hours a year | Every step is typed and checked by a human |
| Waiting time | A finished fix waits up to 14 days to reach users | Releases are rare because they are painful |
| Release size | About 40 commits per release | Two weeks of work ships together |
| Debugging time | Hours to find which of 40 commits broke something | Too many changes landed at once |
| Risk | One missed server caused a ₹6.2 lakh outage | Humans skip steps when tired or rushed |
| Morale | Late Friday calls, nobody wants to release | Fear makes releases rarer, which makes them riskier |

Notice the loop in the last row. Painful releases happen less often, so each one carries more change, so each one is riskier and more painful. CI/CD breaks that loop by making a release small and boring.

---

## 3. Where Manual Releases Break

Every manual release has the same weak points. The diagram shows the path Harsh's team followed every second Friday.

![A manual release flow from top to bottom. Merge two weeks of work, 40 commits from 6 people. Build on each server with git pull and mvn package. Tests skipped with -DskipTests to save time, highlighted in yellow. Restart by hand, 4 servers one at a time. One server missed, so two versions run behind one load balancer, shown in grey. Final outcome in black: checkout fails for 47 minutes and 1,100 orders.](../images/ci-cd-why-cicd/1796033607535-773825329.png)

*Each box is a step where a tired human can slip. The pipeline removes most of them.*

#### Integration hell

When six people work on separate branches for two weeks, their changes only meet on release day. Merge conflicts, broken builds and tests that pass alone but fail together all show up at the worst moment. CI makes changes meet many times a day, while each one is still small.

#### Works on my machine

Each server built its own jar from source. If one server had a different Maven cache or JDK patch version, it produced a slightly different program. A pipeline builds the artifact once, on a clean runner, and ships that exact file everywhere.

#### The skipped step

This is what the manual runbook looked like on each server. It is valid shell, and it is exactly the problem.

```bash
ssh deploy@10.0.1.11
cd /opt/checkout
git pull origin release
mvn -q package -DskipTests
sudo systemctl restart checkout
exit
```

*Repeated four times by hand. `-DskipTests` crept in because tests took 12 minutes per server, and nothing checked the service after the restart.*

---

## 4. What a Pipeline Changes

A CI/CD pipeline is a file in the repository that describes the steps, plus a service that runs them on every change. The steps are the same ones Harsh typed. The difference is that a machine runs them the same way every time and stops at the first failure.

![A pipeline flow in two rows. First row: push or pull request, any change to main. Build and test with mvn -B verify, highlighted in yellow. Artifact, one checkout.jar. Second row: deploy job, main branch only. Health check, each server in turn, highlighted in yellow. Final outcome in black: production updated with the same jar everywhere.](../images/ci-cd-why-cicd/1796033609082-243288596.png)

*The jar is built once, tested once and copied everywhere. A failed check stops the rollout.*

- **Fast feedback:** a broken test shows up within minutes of the push, while the author still remembers the change.
- **One artifact:** the file that passed the tests is the file that reaches every server.
- **No skipped steps:** the pipeline cannot be tired, distracted or in a hurry.
- **A record:** every run has a log, a commit and a person attached, so audits and postmortems take minutes.
- **Smaller releases:** because releasing is cheap, the team releases a few commits at a time.

---

## 5. A First Pipeline, Line by Line

Harsh's team used GitHub because the code already lived there. This is the workflow they added at `.github/workflows/ci.yml`. It passes `actionlint`.

```yaml
name: ci

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  build-test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: "21"
          cache: maven
      - run: mvn -B verify
      - uses: actions/upload-artifact@v4
        with:
          name: checkout-jar
          path: target/checkout.jar

  deploy:
    needs: build-test
    if: github.event_name == 'push' && github.ref == 'refs/heads/main'
    runs-on: [self-hosted, linux, prod-vpc]
    environment: production
    steps:
      - uses: actions/checkout@v4
      - uses: actions/download-artifact@v4
        with:
          name: checkout-jar
          path: target
      - run: ./scripts/deploy.sh
```

*Two jobs: build and test on every push and pull request, deploy only after a push to main.*

- **on:** runs the workflow for pushes to `main` and for pull requests that target `main`.
- **mvn -B verify:** compiles, runs unit and integration tests, and packages the jar. `-B` is batch mode, which keeps logs clean on a CI runner. The `pom.xml` sets `finalName` to `checkout`, so Maven writes `target/checkout.jar`.
- **upload-artifact:** stores that exact jar so the deploy job uses it instead of building again.
- **needs and if:** the deploy job waits for tests to pass and never runs for a pull request.
- **self-hosted runner:** the servers have private IPs like 10.0.1.11, so the deploy job runs on a runner inside the same VPC that already holds the deploy SSH key.
- **environment: production:** lets the team add protection rules such as required reviewers in the repository settings, so a person approves each production deploy. On private repositories this depends on your GitHub plan.

The deploy script copies the jar to one server at a time and refuses to continue if a server does not come back healthy. It passes `shellcheck`.

```bash
#!/usr/bin/env bash
set -euo pipefail

JAR="target/checkout.jar"
SERVERS=("10.0.1.11" "10.0.1.12" "10.0.1.13" "10.0.1.14")

for host in "${SERVERS[@]}"; do
  echo "Deploying to ${host}"
  scp -q "$JAR" "deploy@${host}:/opt/checkout/checkout.jar"
  ssh "deploy@${host}" "sudo systemctl restart checkout"
  for attempt in 1 2 3 4 5 6; do
    if ssh "deploy@${host}" "curl -fsS http://localhost:8080/actuator/health" >/dev/null; then
      echo "${host} healthy after ${attempt} check(s)"
      break
    fi
    if [ "$attempt" -eq 6 ]; then
      echo "${host} failed health check, stopping rollout"
      exit 1
    fi
    sleep 10
  done
done
echo "Rollout finished on ${#SERVERS[@]} servers"
```

*`set -euo pipefail` stops the script on any failed command. A dropped SSH connection now fails the job instead of being silently skipped.*

In the deploy job log on GitHub, a good run prints this. Spring Boot exposes `/actuator/health` on port 8080 by default when Actuator is on the classpath; your timings will differ.

```plaintext
Deploying to 10.0.1.11
10.0.1.11 healthy after 3 check(s)
Deploying to 10.0.1.12
10.0.1.12 healthy after 3 check(s)
Deploying to 10.0.1.13
10.0.1.13 healthy after 2 check(s)
Deploying to 10.0.1.14
10.0.1.14 healthy after 3 check(s)
Rollout finished on 4 servers
```

From a laptop, `gh run list --limit 3` shows recent runs of the workflow. The output looks roughly like this; IDs and times will differ.

```plaintext
STATUS  TITLE                       WORKFLOW  BRANCH          EVENT         ID           ELAPSED  AGE
✓       Retry payment on timeout    ci        main            push          13418820516  8m51s    about 1 hour ago
✓       Retry payment on timeout    ci        fix/pay-retry   pull_request  13418611042  4m37s    about 2 hours ago
X       Add COD limit for pincode   ci        feat/cod-limit  pull_request  13417930288  3m02s    about 5 hours ago
```

The failed run at the bottom is the pipeline doing its job. A test caught a bug in a pull request, hours before it could reach a customer.

---

## 6. Manual Release vs CI/CD Pipeline

|  | Manual release | CI/CD pipeline |
|---|---|---|
| Who runs the steps | An engineer reading a runbook | A runner reading a YAML file in the repo |
| When tests run | When someone remembers | On every push and pull request |
| What gets deployed | Whatever each server built | One tested artifact, copied everywhere |
| Release size | Weeks of changes together | A few commits at a time |
| Time to release | Hours, usually at night | Minutes, during working hours |
| When something fails | Noticed by customers | The job stops and the team is notified |
| Audit trail | Chat messages and memory | Run logs tied to commits and approvers |

---

## 7. Harsh's Diwali Outage, Replayed With a Pipeline

Six weeks after the outage, the team had the workflow above running. Here is how the same payment endpoint change would go now.

1. **Open a pull request:** the change from `fix/new-payment-endpoint` triggers `build-test` on a clean runner.
2. **Tests run every time:** an integration test fails because one config file still points at the old endpoint, and the pull request shows a red cross.
3. **Fix and push:** the author fixes the config, the run goes green and a reviewer approves.
4. **Merge to main:** the push to `main` builds one `checkout.jar` and waits for approval on the `production` environment.
5. **Roll out one server at a time:** `deploy.sh` copies the jar and checks `/actuator/health` on each server.
6. **Stop on failure:** if a connection drops, `set -e` fails the job and no server is silently left behind.

> 💡 **What changed**
> 
> The commands are almost the same ones Harsh typed on that Friday. What changed is who runs them. A pipeline never skips the tests, never forgets the third server and always stops when a health check fails. The team now releases three or four times a week, in the afternoon, in about nine minutes.

---

## 8. Common Myths

**✅ Pros**

- Reality: a two person team gets value from a 30 line workflow on the first day.
- Reality: CI/CD makes releases safer because each one is small and fully tested.
- Reality: free tiers on GitHub Actions and GitLab cover most small projects.
- Reality: you can start with build and test only and add deployment later.

**❌ Cons**

- Myth: CI/CD is only for big companies with platform teams.
- Myth: releasing more often means more outages.
- Myth: CI/CD needs expensive tools and dedicated servers.
- Myth: you must automate everything up to production before it helps.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Building on each server | Servers end up running slightly different code | Build once in CI and ship the same artifact |
| Skipping tests to save time | The pipeline becomes a faster way to ship bugs | Speed up tests with caching and parallel jobs |
| No health check after deploy | A broken server keeps taking traffic | Check a health endpoint and stop on failure |
| Automating everything at once | The project stalls and the team loses trust | Start with build and test, then add deploy |
| Leaving the old manual path open | People bypass the pipeline in a hurry | Make the pipeline the only way to production |

---

## 10. Interview Questions on This Topic

Interviewers ask this to see whether you understand the problem CI/CD solves, not just the tool names.

| Question | What a strong answer includes |
|---|---|
| Why do teams adopt CI/CD? | Manual releases are slow and error prone; small automated releases are faster and safer |
| What is integration hell? | Long lived branches meeting late, with conflicts and failures on release day |
| Why build the artifact only once? | The tested file is the deployed file, so environments cannot drift |
| How would you convince a team to adopt it? | Measure current release cost, automate the most painful step first, show results |
| Does releasing more often increase risk? | No, smaller changes are easier to test, review and roll back |

#### A weak answer and a strong one

> CI/CD is important because it automates things and every company uses it now.

> Manual releases cost time and fail in predictable ways: tests get skipped, servers drift, and weeks of changes land at once. At a previous team we lost 47 minutes of checkout because one of four servers missed a manual update. A pipeline that built one jar, ran the tests on every pull request and checked health on each server one at a time removed that whole class of failure and let us release several times a week.

The strong answer names the failure modes, ties them to a real incident and explains which pipeline feature fixes which problem.

---

## 11. Try This Today

Feel the difference yourself in about 30 minutes, free on GitHub.

- **Create a repo:** make a small public repository with any app that has a test, for example a Python file with one `pytest` test.
- **Time the manual way:** clone it fresh, install dependencies and run the tests by hand. Note every step and the minutes it took.
- **Add a workflow:** create `.github/workflows/ci.yml` with a single job that checks out the code, sets up the language and runs the tests on push and pull_request.
- **Break it on purpose:** open a pull request that makes a test fail and watch the red cross appear before merge.
- **Compare:** write down what the pipeline did that you could have forgotten by hand.

---

## 12. Key Takeaways

- CI/CD exists to replace slow, error prone manual merging, building, testing and releasing.
- Painful releases become rare and large, which makes them riskier; CI/CD breaks that loop.
- Build the artifact once, test it once and ship that exact file to every server.
- A pipeline never skips a step and stops at the first failed test or health check.
- Start small with build and test, then add deployment with approval and health checks.
- Next up is **Benefits of CI/CD**, which shows how to measure the gains with numbers such as deployment frequency, lead time and change failure rate.
