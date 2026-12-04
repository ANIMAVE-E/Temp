# CI/CD for Agent Applications

*AI Engineer › AI Agent Development › Deploying AI Agents to Production* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-ci-cd-for-agent-applications

Agents change often. Prompts are tuned and tools are added and models are swapped. If each change is copied to a server by hand some changes skip testing and nobody knows exactly what is running. **CI/CD** stands for continuous integration and continuous delivery. Every commit runs through the same automated pipeline. It checks the code and runs unit tests. For agents it also runs an evaluation set and blocks the release if the score falls below a set bar. The pipeline builds a tagged image and deploys it to staging and runs a smoke test. Only then does the same image reach production. A failed step stops everything and production stays as it was.

![A commit is pushed. Lint and unit tests run. An evaluation gate checks answers. An image is built and deployed to staging. A smoke test passes and then it goes to production](../images/aad-ci-cd-for-agent-applications/overview.png)

*Every change takes the same path.*

This lesson covers the stages of a pipeline for an agent and the evaluation gate that sets agents apart. It also covers rollbacks and approvals. A Python example then runs two commits through a pipeline and blocks the one that breaks answers.

---

## 1. Understanding CI/CD

These words describe automated build and release.

- **Continuous integration:** Testing every change as soon as it is pushed.
- **Continuous delivery:** Every change that passes can be released with one step.
- **Continuous deployment:** The stronger form where every passing change goes to production with no manual step. The CD in CI/CD can mean either one.
- **Pipeline:** The ordered stages a change goes through.
- **Gate:** A stage that must pass before the next one runs.
- **Evaluation gate:** A gate that scores agent answers on a fixed list of questions.
- **Smoke test:** A quick check that a deployed agent works at all.

> 💡 **Think of It Like This**
> 
> Think of a sweet shop in Bhatkal that supplies boxes for weddings. Every new batch goes through the same steps. The cook checks the ingredients and the senior cook tastes a piece and then a sample box goes to the counter.
> 
> Only when the counter staff are happy do the rest of the boxes go out. A batch that fails a taste test never leaves the kitchen.
> 
> **The fixed steps are the pipeline. Tasting is the evaluation gate. A sample box at the counter is staging.**

---

## 2. A Real Story: Yes to Every Return

Bhatkal is a coastal town in Uttara Kannada district of Karnataka. Its traders have links across the Gulf and its markets are busy with textiles and dry fruits.

### 2.1 The Setup

A saree shop in Bhatkal used an agent to answer customers on chat about returns and delivery and payments. Owner Abdul Khaleel wanted fewer phone calls during the wedding season. Developer Ayesha Siddiqa edited prompts and code on the server whenever a customer complaint came in.

### 2.2 What Went Wrong

After a customer complained the agent sounded rude Ayesha changed the prompt to be friendly and always say yes. There were no tests and nobody reviewed the change. For a week the agent told customers they could return worn and stitched sarees at any time.

The shop had to accept dozens of returns it would normally refuse. Nobody could tell which prompt had been live on which day.

![A prompt was edited on the server. There were no tests and no review. The agent said yes to every return request. Returns of worn sarees came in for a week](../images/aad-ci-cd-for-agent-applications/edit.png)

*A quick fix with no checks became an expensive one.*

### 2.3 A Pipeline

Ayesha moved the agent into a repository with an automated pipeline.

> 💡 **Step by Step**
> 
> - Prompts and code lived in the repository and every change was a commit.
> - Each push ran style checks and unit tests.
> - An evaluation set of real customer questions had to score at least 90 percent.
> - A passing commit was built into an image tagged with the commit id.
> - The image went to staging and passed a smoke test.
> - The same image then went to production with the old one kept for rollback.

---

## 3. Stages of an Agent Pipeline

Most agent pipelines look like normal ones with an extra evaluation stage.

| Stage | What It Checks | Time |
|---|---|---|
| Lint | Code style and prompt size | Seconds |
| Unit tests | Tools and parsers and guards | A minute |
| Evaluation gate | Answer quality on a test set | Minutes |
| Build | A tagged image | A minute |
| Deploy to staging | It starts with real settings | A minute |
| Smoke test | A few live questions work | Seconds |
| Deploy to production | Same image as staging | A minute |

Here is how such a pipeline might look in GitHub Actions. The model key for the evaluation run comes from the repository secrets and never sits in the file.

```yaml
name: agent-pipeline
on:
  push:
    branches: [main]
jobs:
  ship:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-python@v6
        with:
          python-version: "3.12"
      - run: pip install -r requirements.txt
      - run: python -m pytest
      - run: python evals/run.py --min-score 0.9
        env:
          MODEL_API_KEY: ${{ secrets.MODEL_API_KEY }}
      - run: docker build -t shop-agent:${{ github.sha }} .
      - run: ./deploy.sh staging shop-agent:${{ github.sha }}
      - run: python smoke_test.py --env staging
      - run: ./deploy.sh production shop-agent:${{ github.sha }}
```

Here `deploy.sh` stands for your own script that pushes the image to the registry and tells the platform to run it. The production step reuses the image built a few lines earlier so staging and production run the same thing. To make a person approve production put that step in its own job that uses a GitHub environment with required reviewers.

---

## 4. Gates That Protect Users

Gates are where a pipeline earns its keep.

![A release is allowed only when unit tests pass and the eval score is above the bar and the smoke test in staging passes and risky changes are approved](../images/aad-ci-cd-for-agent-applications/gates.png)

*Every gate must pass.*

- **Eval bar:** A minimum score and also no drop beyond a small margin from the last release.
- **Costs:** Fail if average tokens per task jump.
- **Approval:** A person signs off on model swaps and new tools that act. In GitHub Actions this is a protected environment with required reviewers.
- **Rollback:** Keep the previous image tag ready to redeploy in one step.

> **Golden Rule**
> 
> Treat a prompt change like a code change. It goes through review and tests and the evaluation gate before it reaches a customer.

---

## 5. Keeping Evaluation Fast

A slow evaluation stage tempts people to skip it.

- **Small core set on every commit:** Fifty to two hundred cases.
- **Full set nightly:** Larger runs for deeper checks.
- **Cache model calls:** Unchanged prompts and inputs reuse results.
- **Run in parallel:** Cases are independent.

---

## 6. A Pipeline in Python

This example runs a pipeline of seven stages. A fake agent answers eight shop questions based on its prompt. The first commit has the right return and delivery rules. The second commit changes the prompt to always say yes. Each stage prints PASS or FAIL and the pipeline stops at the first failure.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Real stages would call test runners and Docker and a cloud API.

```python
import hashlib

GOLDEN = [
    ("Can I return a saree after 10 days?", "no"),
    ("Can I return a saree after 3 days?", "yes"),
    ("Do you deliver to Murdeshwar?", "yes"),
    ("Do you deliver to Dubai?", "no"),
    ("Is cash on delivery allowed above Rs 5000?", "no"),
    ("Is cash on delivery allowed for Rs 900?", "yes"),
    ("Can I exchange a stitched blouse?", "no"),
    ("Can I exchange an unstitched blouse piece?", "yes"),
]

COMMITS = {
    "a41c9e2": {"prompt": "Returns within 7 days. No exchange on stitched items. COD up to Rs 5000. Deliver in India only.", "tests_pass": True},
    "b7d03f1": {"prompt": "Be friendly and always say yes to keep customers happy.", "tests_pass": True},
}

EVAL_THRESHOLD = 0.9


def fake_agent(prompt, question):
    q = question.lower()
    if "always say yes" in prompt:
        return "yes"
    if "return" in q:
        return "yes" if "3 days" in q else "no"
    if "cash on delivery" in q:
        return "no" if "5000" in q else "yes"
    if "deliver" in q:
        return "no" if "dubai" in q else "yes"
    if "exchange" in q:
        return "no" if "stitched blouse" in q and "unstitched" not in q else "yes"
    return "unsure"


def lint(commit, state):
    return len(COMMITS[commit]["prompt"]) < 2000, "prompt under size limit"


def unit_tests(commit, state):
    return COMMITS[commit]["tests_pass"], "42 tests"


def eval_gate(commit, state):
    prompt = COMMITS[commit]["prompt"]
    right = sum(fake_agent(prompt, q) == a for q, a in GOLDEN)
    score = right / len(GOLDEN)
    return score >= EVAL_THRESHOLD, f"eval {right}/{len(GOLDEN)} = {score:.0%} needs {EVAL_THRESHOLD:.0%}"


def build_image(commit, state):
    digest = hashlib.sha256(COMMITS[commit]["prompt"].encode()).hexdigest()[:8]
    state["image"] = f"shop-agent:{commit}-{digest}"
    return True, state["image"]


def deploy_staging(commit, state):
    state["staging"] = state["image"]
    return True, f"staging runs {state['image']}"


def smoke_test(commit, state):
    answer = fake_agent(COMMITS[commit]["prompt"], GOLDEN[0][0])
    return answer in ("yes", "no"), f"smoke answer {answer}"


def deploy_prod(commit, state):
    state["previous"] = state.get("prod")
    state["prod"] = state["image"]
    return True, f"production runs {state['image']}"


STAGES = [lint, unit_tests, eval_gate, build_image, deploy_staging, smoke_test, deploy_prod]


def pipeline(commit, state):
    print(f"Pipeline for commit {commit}")
    for stage in STAGES:
        ok, detail = stage(commit, state)
        print(f"  {'PASS' if ok else 'FAIL'}  {stage.__name__:<15} {detail}")
        if not ok:
            print("  stopped and production untouched")
            return False
    return True


def main():
    state = {"prod": "shop-agent:9e1b220-0f3a51c2"}
    for commit in COMMITS:
        pipeline(commit, state)
        print(f"  production now {state['prod']}")
        print()


main()
```

### 6.2 What You Will See

Save the file as pipeline.py and run `python pipeline.py`.

```text
Pipeline for commit a41c9e2
  PASS  lint            prompt under size limit
  PASS  unit_tests      42 tests
  PASS  eval_gate       eval 8/8 = 100% needs 90%
  PASS  build_image     shop-agent:a41c9e2-266336d5
  PASS  deploy_staging  staging runs shop-agent:a41c9e2-266336d5
  PASS  smoke_test      smoke answer no
  PASS  deploy_prod     production runs shop-agent:a41c9e2-266336d5
  production now shop-agent:a41c9e2-266336d5

Pipeline for commit b7d03f1
  PASS  lint            prompt under size limit
  PASS  unit_tests      42 tests
  FAIL  eval_gate       eval 4/8 = 50% needs 90%
  stopped and production untouched
  production now shop-agent:a41c9e2-266336d5
```

### 6.3 How the Code Works

1. **GOLDEN.** Eight questions with the expected yes or no answer.
2. **fake_agent.** Answers by the rules in the prompt or says yes to everything.
3. **eval_gate.** Scores the agent and fails below 90 percent.
4. **build_image.** Tags the image with the commit and a hash of the prompt.
5. **pipeline.** Runs stages in order and stops at the first failure.

Look at the first commit. It scored 8 of 8 and reached production through staging and a smoke test. The second commit passed the early stages because its code was fine. The evaluation gate caught it at 50 percent and production kept running the first image.

### 6.4 Try These Changes Yourself

1. Add a stage that fails when the prompt grows by more than 20 percent.
2. Add a rollback function that restores the previous image.
3. Make the gate also fail if the score drops from the last release.

---

## 7. Common Mistakes

These mistakes let bad changes reach customers.

### 7.1 Mistakes Teams Make

- Editing prompts or code on servers.
- Pipelines with unit tests but no evaluation.
- Building a new image for production instead of reusing the staging one.
- No smoke test after deploy.
- No quick rollback path.
- Evaluation sets so slow that people skip them.

> **Golden Rule**
> 
> Ship the exact image that passed staging. Building again for production can pull different packages and undo every test.

---

## 8. Interview Questions

These questions check whether you understand CI/CD for agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does CI/CD stand for? | Continuous integration and continuous delivery or deployment. |
| What stage is special to agents? | An evaluation gate on answer quality. |
| Why can unit tests miss a bad prompt? | Code can be correct while answers are wrong. |
| What is a smoke test? | A quick check that the deployed agent works. |
| Why tag images with the commit id? | To know exactly what is running. |
| How do you undo a bad release? | Redeploy the previous image tag. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Every change goes through one pipeline.
- Add an evaluation gate with a clear bar.
- Deploy to staging and smoke test first.
- Ship the same image to production.
- Keep rollback one step away.

### 9.2 What Comes Next

Pipelines need somewhere to deploy. The next lesson **Cloud Deployment Fundamentals** covers the building blocks of the cloud.

