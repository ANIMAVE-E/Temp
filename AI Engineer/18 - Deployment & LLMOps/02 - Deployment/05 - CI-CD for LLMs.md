# CI/CD for LLMs

*AI Engineer › Deployment & LLMOps › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/ci-cd-for-llms

GPU Deployment covered in the previous lesson showed how to run a model on the right hardware. This lesson covers CI/CD for LLMs which is the automated path every change takes from a pull request to production. For LLM applications that path must test not only code but also prompts and model versions and output quality.

![A code or model change ready to go out CI/CD automatically testing and deploying it no manual steps needed a safer faster path from change to running in production](../images/ci-cd-for-llms/1785947566054-40329684.png)

*This is exactly what CI/CD provides: a safer faster automated path from a change to running in production.*

---

## 1. Introduction

### 1.1 What is it?

CI stands for continuous integration. Every change is automatically built and tested when it is pushed. CD stands for continuous delivery or continuous deployment. Changes that pass are automatically packaged and released to an environment. Delivery stops at a manual approval before production while deployment goes all the way without one.

CI/CD for LLMs applies this to AI applications. Besides code a change can be a new system prompt or a new model version such as switching from one API model to another or a new fine tuned checkpoint or a rebuilt retrieval index. Any of these can silently change answers so the pipeline adds evaluation steps that score output quality before anything ships.

### 1.2 Why does it exist?

Manual releases depend on someone remembering every step under deadline pressure. LLM apps add a harder problem. A one word prompt edit can fix one case and break ten others and normal unit tests will not notice because the code still runs. CI/CD exists so that every change runs the same tests and the same quality checks and is deployed the same way every time.

### 1.3 Why should you learn it?

Teams that ship LLM features weekly need a safety net that catches regressions before users do. Knowing how to put an eval gate in a pipeline and how to release versioned images to Docker and Kubernetes from earlier in this module is what turns a prototype into a product people can trust.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A pharmaceutical factory tests every batch of tablets against a fixed set of checks before it leaves the plant. Nobody skips the dissolution test because a truck is waiting. A CI/CD pipeline is that quality lab for software. For LLM apps the lab also tastes the medicine by scoring sample answers.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Chennai SaaS company let product managers edit the support bot prompt directly in production. One edit asked the bot to be more concise. Answers became shorter and the bot stopped including refund timelines that customers needed. Tickets to human agents rose for a week before anyone linked it to the prompt change. After that the team moved prompts into Git and added a pipeline that ran 150 golden questions on every change and blocked merges that lowered the score.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Docker and Kubernetes covered earlier make it possible to run a new version. CI/CD decides whether that new version deserves to run. Without automated tests and quality gates every release of an LLM app is a guess.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Continuous integration | Automatically building and testing every change when it is pushed or opened as a pull request |
| Continuous delivery or deployment | Automatically releasing changes that pass. Delivery waits for a human approval before production and deployment does not |
| Pipeline | The ordered jobs a change goes through such as test then eval then build then deploy |
| Golden set | A fixed list of inputs with expected answers or grading rules used to score a version |
| Eval gate | A pipeline step that fails the build when quality scores drop below a threshold |
| Artifact | The versioned output of a build such as a Docker image tagged with the commit ID |
| Canary release | Sending a small share of traffic to the new version first and widening only if it behaves well |

### 3.2 Fundamental principles

Treat everything that changes behaviour as versioned code. Prompts and model names and generation settings and evaluation data live in Git next to the application. Every change then runs through the same pipeline.

LLM output is not fully deterministic so tests are layered. Unit tests check your own code such as prompt building and output parsing without calling any model. Eval tests call the model on a golden set and compare scores with the current baseline using a tolerance. Only changes that pass both reach deployment and the deployment itself is gradual so a bad version can be stopped early.

![Manually testing and deploying every change being slow error-prone and easy to skip a step compared with a CI/CD pipeline running the same automated steps every single time](../images/ci-cd-for-llms/1785947568097-135017449.png)

*This comparison shows exactly why CI/CD replaced manual testing and deployment for reliable model updates.*

### 3.3 Important components

- Source control holding code and prompts and model configuration and eval datasets.
- A CI runner such as GitHub Actions or GitLab CI that runs jobs on each push.
- Fast unit tests that never call a paid model.
- An eval job that scores the golden set and compares with the baseline.
- A build step that creates an image tagged with the commit ID and pushes it to a registry.
- A deploy step or GitOps tool that rolls the new image out and can roll it back.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A developer opens a pull request that changes code or a prompt or the model version.
> - CI runs lint and unit tests in a few minutes.
> - CI runs the eval set and posts scores against the baseline. A big drop fails the check.
> - A reviewer approves and the change is merged to main.
> - The pipeline builds an image tagged with the commit and pushes it to the registry.
> - The image is deployed to staging and then gradually to production while metrics are watched.
> - If errors or quality signals get worse the previous image is restored.

### 4.2 Internal processing

Each pipeline run starts on a fresh runner machine. It checks out the exact commit and installs pinned dependencies and runs each job in order. Jobs share results through artifacts and job outputs. A failing step stops the jobs that depend on it so the deploy job never runs after a failed eval. Secrets such as API keys are injected by the CI system at run time and are masked in logs.

![A developer pushing a code or model change the CI/CD pipeline automatically building and testing that change if tests pass the pipeline automatically deploying the new version the updated model running in production without manual deployment steps](../images/ci-cd-for-llms/1785947569822-746372532.png)

*This flow is exactly the practical process behind safely and automatically shipping a model update to production.*

### 4.3 Data flow

The commit flows in as source code. Test and eval results flow out as pass or fail signals and as reports attached to the pull request. The build produces one image whose tag is the commit ID. That same image moves from staging to production without being rebuilt so what you tested is exactly what runs. The eval scores of the released version become the new baseline for the next change.

![Why CI/CD matters for reliable model updates including every change being tested automatically and consistently before reaching production deployment happening the same repeatable way every time and teams being able to ship model updates much faster and more safely](../images/ci-cd-for-llms/1785947571584-902919588.png)

*Recognizing these benefits together is exactly why CI/CD became standard practice for shipping model updates reliably.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A Git repository triggers the CI system on every push. The CI system runs unit tests and an eval job that calls the model on the golden set. On the main branch it builds an image and pushes it to a container registry. A deploy job or a GitOps controller such as Argo CD updates the Kubernetes deployment to the new tag and the monitoring stack watches the rollout.

![A developer committing a change to the model repository CI/CD pipeline running automated tests against the new change tests passing triggering an automated deployment to the serving environment the updated model serving real production traffic reliably and quickly](../images/ci-cd-for-llms/1785947573154-639308093.png)

*This end-to-end view is exactly how CI/CD safely and automatically carries a model change from commit to production.*

### 5.2 Component interaction

- This ties together Docker and Kubernetes from earlier in this module. The pipeline builds the image and updates the deployment.
- Prompt Versioning and Model Registry in the LLMOps Fundamentals module give the pipeline versioned prompts and models to test.
- Continuous Evaluation and Rollbacks later in the course extend the same quality checks into production and give a safe way back.
- The next module covers Inference Optimization starting with Quantization.

### 5.3 Scalability considerations

As the team grows pipelines must stay fast. Run quick unit tests and a small eval sample of perhaps 50 cases on every pull request. Run the full eval set of hundreds or thousands of cases nightly and before releases. Cache model responses for unchanged inputs and run eval cases in parallel to cut both time and API cost.

### 5.4 Where it fits in production

Every production LLM application should have at least automated unit tests and a basic eval gate before deployment. Teams with strict compliance needs add a manual approval step before production. Teams that ship many times a day rely on canary releases and automatic rollback instead.

---

## 6. Examples

### 6.1 Beginner example

Start with tests that run in seconds and cost nothing. They check the code around the model such as how the prompt is built and how the reply is parsed. Here is a pytest file for a support ticket router.

```python
import json

import pytest

SYSTEM_PROMPT = "Classify the support ticket into billing, technical or other. Reply as JSON."


def build_messages(ticket):
    return [
        {"role": "system", "content": SYSTEM_PROMPT},
        {"role": "user", "content": ticket.strip()[:2000]},
    ]


def parse_label(raw):
    data = json.loads(raw)
    label = data.get("label")
    if label not in {"billing", "technical", "other"}:
        raise ValueError(f"unexpected label: {label}")
    return label


def test_prompt_has_system_and_user_messages():
    messages = build_messages("  Refund not received  ")
    assert [m["role"] for m in messages] == ["system", "user"]
    assert messages[1]["content"] == "Refund not received"


def test_long_ticket_is_truncated():
    assert len(build_messages("a" * 5000)[1]["content"]) == 2000


def test_parser_accepts_valid_label():
    assert parse_label('{"label": "billing"}') == "billing"


@pytest.mark.parametrize("raw", ['{"label": "sales"}', "not json"])
def test_parser_rejects_bad_output(raw):
    with pytest.raises(ValueError):
        parse_label(raw)
```

Running python -m pytest -q prints:

```text
.....                                                                    [100%]
5 passed in 0.00s

```

The timing at the end varies between runs. None of these tests call a model so they can run on every push.

### 6.2 Intermediate example

The eval gate scores a version on a golden set and fails when a metric drops below the baseline by more than a tolerance. Here two prompt versions are compared. The model functions are stand ins so the script runs offline. In a real pipeline they call your LLM.

```python
import json
import sys

GOLDEN_SET = [
    {"ticket": "I was charged twice for my plan", "expected": "billing"},
    {"ticket": "Refund still not credited to my UPI", "expected": "billing"},
    {"ticket": "App crashes when I upload a PDF", "expected": "technical"},
    {"ticket": "Login OTP never arrives", "expected": "technical"},
    {"ticket": "Do you have an office in Pune", "expected": "other"},
    {"ticket": "Invoice shows wrong GST number", "expected": "billing"},
]

BASELINE = {"accuracy": 0.83, "valid_json_rate": 1.0}
MAX_DROP = 0.05


def candidate_model(ticket):
    text = ticket.lower()
    if any(word in text for word in ["charged", "refund", "invoice", "gst"]):
        return json.dumps({"label": "billing"})
    if any(word in text for word in ["crash", "otp", "error"]):
        return json.dumps({"label": "technical"})
    return json.dumps({"label": "other"})


def new_prompt_model(ticket):
    raw = json.loads(candidate_model(ticket))["label"]
    return raw.capitalize() if "otp" in ticket.lower() else json.dumps({"label": raw})


def run_eval(model):
    correct = valid = 0
    for case in GOLDEN_SET:
        raw = model(case["ticket"])
        try:
            label = json.loads(raw)["label"]
            valid += 1
        except (json.JSONDecodeError, KeyError):
            continue
        correct += label == case["expected"]
    n = len(GOLDEN_SET)
    return {"accuracy": round(correct / n, 2), "valid_json_rate": round(valid / n, 2)}


def gate(scores, baseline, max_drop):
    failures = []
    for metric, base in baseline.items():
        if scores[metric] < base - max_drop:
            failures.append(f"{metric} {scores[metric]} is below baseline {base} minus {max_drop}")
    return failures


if __name__ == "__main__":
    exit_code = 0
    for name, model in [("current prompt", candidate_model), ("new prompt", new_prompt_model)]:
        scores = run_eval(model)
        failures = gate(scores, BASELINE, MAX_DROP)
        print(f"{name}: {scores} -> {'failed' if failures else 'passed'}")
        for failure in failures:
            print("  FAIL:", failure)
        exit_code = 1 if failures else exit_code
    sys.exit(exit_code)
```

Output:

```text
current prompt: {'accuracy': 1.0, 'valid_json_rate': 1.0} -> passed
new prompt: {'accuracy': 0.83, 'valid_json_rate': 0.83} -> failed
  FAIL: valid_json_rate 0.83 is below baseline 1.0 minus 0.05

```

The script exits with code 1 so the CI step fails and the new prompt cannot be merged. Accuracy alone would have passed. The JSON validity check caught that the new prompt sometimes returns plain text which would break the parser in production.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team building a RAG assistant keeps 400 golden questions in the repository. Every pull request runs 60 of them with automatic checks for citation presence and JSON format plus an LLM judge for correctness. The full 400 run nightly. A model upgrade from one API version to a newer one goes through the same gate and then a canary at 5 percent of traffic for a day before full rollout.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a GitHub Actions workflow for the ticket router. Pull requests run unit tests and the eval gate. Pushes to main also build an image tagged with the commit and roll it out to Kubernetes.

```yaml
name: llm-app

on:
  pull_request:
  push:
    branches: [main]

env:
  IMAGE: ghcr.io/${{ github.repository }}/ticket-router

jobs:
  test-and-eval:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"
          cache: pip
      - run: pip install -r requirements.txt
      - name: Unit tests with no model calls
        run: pytest -q tests/unit
      - name: Eval gate on the golden set
        run: python evals/eval_gate.py
        env:
          OPENAI_API_KEY: ${{ secrets.OPENAI_API_KEY }}

  deploy:
    needs: test-and-eval
    if: github.event_name == 'push'
    runs-on: ubuntu-latest
    environment: production
    permissions:
      contents: read
      packages: write
    steps:
      - uses: actions/checkout@v4
      - uses: docker/login-action@v3
        with:
          registry: ghcr.io
          username: ${{ github.actor }}
          password: ${{ secrets.GITHUB_TOKEN }}
      - name: Build and push image tagged with the commit
        run: |
          docker build -t "$IMAGE:${{ github.sha }}" .
          docker push "$IMAGE:${{ github.sha }}"
      - name: Roll out to Kubernetes
        run: |
          echo "${{ secrets.KUBECONFIG_B64 }}" | base64 -d > kubeconfig
          export KUBECONFIG=$PWD/kubeconfig
          kubectl set image deployment/ticket-router api="$IMAGE:${{ github.sha }}"
          kubectl rollout status deployment/ticket-router --timeout=5m

```

### 7.2 Code explanation

- The workflow runs on every pull request and on pushes to main.
- test-and-eval installs pinned dependencies and runs unit tests first and then the eval gate. A non zero exit from either fails the job.
- The API key for the eval comes from repository secrets and is never written in the file.
- deploy has needs: test-and-eval so it runs only after that job passes and the if condition skips it on pull requests.
- environment: production lets you add required reviewers in GitHub so a human can approve releases.
- The image is tagged with github.sha instead of latest so every release is traceable and rollback means pointing back to an older tag. Registry paths must be lowercase so use a lowercase repository name.
- kubectl rollout status waits for the new pods to become ready and fails the job if they do not.

### 7.3 Best coding practices

- Keep unit tests free of real model calls so they are fast and free and deterministic.
- Version prompts and eval data in Git and review prompt changes like code.
- Tag images with the commit ID and promote the same image through environments.
- Store keys in the CI secret store and prefer short lived cloud credentials through OIDC where your cloud supports it.
- Never let the deploy job run when tests or evals failed.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pytest for unit tests and for wrapping eval checks as tests.
- promptfoo which runs prompt and model evaluations from a config file and is designed to run in CI.
- DeepEval which provides pytest style LLM metrics.
- Ragas for retrieval augmented generation metrics such as faithfulness and context precision.
- LangSmith and Langfuse which store datasets and run experiments that a pipeline can trigger.

### 8.2 Frameworks

GitHub Actions and GitLab CI and Jenkins and Azure Pipelines all run the same kind of pipeline. For deployment Argo CD and Flux follow a GitOps model where the pipeline updates an image tag in a Git repository and the controller applies it to the cluster.

### 8.3 Tools

Container registries such as GitHub Container Registry and Amazon ECR and Google Artifact Registry store the images. MLflow or a model registry stores fine tuned model versions. Argo Rollouts or a service mesh handles canary traffic splits.

### 8.4 When to use each

| Check | When to run it |
|---|---|
| Lint and unit tests | Every push and pull request |
| Small eval sample | Every pull request that touches prompts or model settings or retrieval code |
| Full eval set | Nightly and before every production release |
| Canary release | Every production deployment of a user facing model change |
| Manual approval | When compliance or high risk changes require a human sign off |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Every change is tested the same way before it reaches users.
- Prompt and model changes get a measurable quality check instead of a gut feeling.
- Releases are repeatable and every running version maps to a commit.
- Rollback is fast because old images are kept with clear tags.

### 9.2 Drawbacks

- Building a good golden set and graders takes real effort.
- Eval runs cost API money and time on every change.
- LLM judges and small samples are noisy so thresholds need care.
- A weak eval set gives false confidence.

### 9.3 Trade-offs

More eval cases give a more reliable signal but slow the pipeline and cost more. Most teams balance this with a small sample on each pull request and a full run less often. Strict gates catch more regressions but can block good changes when scores are noisy so a small tolerance is common.

### 9.4 Common mistakes

- Editing prompts directly in production without going through the pipeline.
- Calling a paid model inside unit tests which makes them slow and flaky and costly.
- Deploying the latest tag so nobody knows which version is running.
- Comparing eval scores with a fixed number instead of the current baseline.
- Letting the deploy step run even when an earlier step failed.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice keeps prompts and eval data in version control and runs evals as required checks on pull requests. Images are tagged immutably and deployments are gradual with automated health checks.

### 10.2 Optimization techniques

Cache dependencies and model responses for unchanged inputs. Run eval cases in parallel. Only run expensive evals when relevant files change by using path filters on the workflow trigger.

### 10.3 Performance recommendations

Keep the pull request pipeline under about ten minutes so developers wait for it instead of working around it. Track flaky tests and fix or remove them because a pipeline that fails randomly gets ignored.

---

## 11. Real Company Usage

### 11.1 GitHub Actions

GitHub Actions is one of the most used CI systems for open source and company repositories. Workflows like the one in section 7.1 run tests and evals and deploys from YAML files stored in the repository.

### 11.2 promptfoo

promptfoo is an open source tool for testing prompts and models. Its documentation shows how to run evaluations in GitHub Actions and other CI systems so prompt changes are checked on every pull request.

### 11.3 OpenAI Evals

OpenAI publishes an evaluation framework and an Evals API that let developers define test datasets and graders and rerun them when prompts or models change.

### 11.4 LangSmith and Langfuse

LangSmith and Langfuse both provide datasets and experiments for LLM applications and document running evaluations from CI to compare versions before release.

### 11.5 Argo CD

Argo CD is a CNCF GitOps tool that keeps a Kubernetes cluster in sync with manifests in Git. Pipelines update an image tag in Git and Argo CD rolls it out.

### 11.6 Ragas and DeepEval

Ragas and DeepEval are open source libraries of LLM and RAG metrics that teams commonly wrap in pytest so evaluations run as part of CI.

### 11.7 Production architecture

A typical setup keeps code and prompts in one repository. CI runs unit tests and evals on pull requests. Merges to main build an image tagged with the commit and push it to a registry. A GitOps tool deploys it to staging and then to production as a canary while metrics and online evaluation watch for problems.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a pipeline for a small LLM feature such as the ticket router. It should block a prompt change that lowers quality and deploy a good change with a traceable image tag.

### 12.2 Step-by-step implementation

1. Move the prompt and model name into files in your repository.
2. Write unit tests for prompt building and output parsing like section 6.1.
3. Create a golden set of at least 30 tickets with expected labels.
4. Write an eval gate like section 6.2 that calls your model and compares with a baseline.
5. Add the GitHub Actions workflow from section 7.1 and make the test-and-eval job a required check.
6. Open a pull request with a deliberately worse prompt and confirm the gate blocks it.

### 12.3 Production-ready approach

A production ready pipeline also stores eval reports for every run and alerts on failing nightly evals. It records which prompt and model version and image each deployment used and releases through a canary with automatic rollback on error spikes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include flaky eval steps caused by rate limits or random sampling and tests that pass locally but fail in CI because of missing environment variables. Another is an image that works in staging but fails in production because it was rebuilt instead of promoted.

### 13.2 Debugging techniques

Open the failing step log first. For eval failures save the per case results as a pipeline artifact so you can see exactly which inputs regressed. Rerun the same commit to check whether a failure is flaky before changing thresholds.

### 13.3 Monitoring

Track pipeline duration and failure rate and eval scores over time. A slow rise in pipeline time or a falling nightly eval score are early warnings worth fixing.

### 13.4 Logging

Keep logs for every run and attach eval reports to the pull request. Record the commit and image tag and prompt version in deployment logs so production issues can be traced to a change.

### 13.5 Security

Store API keys and cluster credentials as CI secrets and give the deploy job only the permissions it needs. Do not expose secrets to pull requests from forks. Protect the main branch so changes merge only through reviewed pull requests with passing checks.

### 13.6 Cost optimization

Use a small eval sample on pull requests and a cheaper model for LLM judging where its agreement with humans is good enough. Cache responses and skip evals when only documentation changes.

---

## 14. Summary

### 14.1 Key takeaways

- CI/CD automatically tests and releases every change the same way.
- LLM apps must treat prompts and model versions and eval data as versioned code.
- Unit tests check your code without model calls and eval gates check output quality against a baseline.
- Images tagged with the commit and gradual rollouts make releases traceable and reversible.

### 14.2 Important points to remember

- Never deploy after a failed test or eval.
- Never deploy the latest tag.
- Run a small eval on every pull request and the full set nightly.
- The next module covers Inference Optimization starting with Quantization.

### 14.3 Quick revision

CI/CD for LLMs runs unit tests and an eval gate on every change and then builds a commit tagged image and rolls it out gradually. This completes the Deployment module. The next module covers Inference Optimization starting with Quantization which makes models smaller and cheaper to serve.

