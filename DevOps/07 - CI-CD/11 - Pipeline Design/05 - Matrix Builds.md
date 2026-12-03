# Matrix Builds

*CI/CD › Pipeline Design*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-matrix-builds

Advik looked after the Python SDK at a payments startup in Hyderabad. About 300 merchants installed it with pip to accept UPI and card payments from their own backends. The README promised support for Python 3.10 to 3.13 on Linux and Windows. The CI pipeline, though, ran the tests on exactly one setup: Python 3.12 on Ubuntu.

Version 2.4.0 went out on a Tuesday evening. By Wednesday morning there were 41 support tickets. A small cleanup had replaced `timezone.utc` with `from datetime import UTC`, which only exists from Python 3.11. Every merchant still on 3.10 got an import error the moment their app started. Two Windows merchants hit a second bug where a file path was built with a forward slash. Advik spent six hours on calls and pushed a hotfix. The tests had been green the whole time, because they never ran on the setups that broke.

![Map of this topic. A black header node reads Matrix Builds and points to six parts. What a matrix is, one job with many combinations. Dynamic matrices, combinations from JSON. GitHub Actions syntax, strategy and matrix. GitLab and Jenkins, parallel matrix and axes. Include and exclude, which shape the grid. Limits and interviews, covering cost, caps and questions.](../images/ci-cd-matrix-builds/1796034489481-403498140.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Matrix Build Is

> 💡 **In one line**
> 
> A matrix build is one job definition that the CI system expands into many parallel jobs, one for each combination of values you list, such as every operating system crossed with every language version.

In the last topic you split different work into parallel jobs. A matrix is the other case: the *same* work on different setups. Instead of copying a test job eight times and changing two lines in each, you write it once and list the values that change. Those lists are called **axes** or variables, and the CI system runs the **cross product** of them.

Two axes with 2 and 4 values give 8 jobs. Add a third axis with 3 values and you get 24. That growth is the main thing to watch with matrices.

> Your users do not run your laptop's setup. A matrix tests the setups they actually run.

---

## 2. Your First Matrix in GitHub Actions

A matrix lives under `strategy.matrix` in a job. Each key is an axis, and you read the current value with the `matrix` context. This is the workflow Advik added at `.github/workflows/test.yml`.

```yaml
name: test
on:
  pull_request:
  push:
    branches: [main]

jobs:
  test:
    runs-on: ${{ matrix.os }}
    strategy:
      fail-fast: false
      max-parallel: 6
      matrix:
        os: [ubuntu-24.04, windows-2025]
        python: ["3.10", "3.11", "3.12", "3.13"]
        include:
          - os: macos-15
            python: "3.13"
        exclude:
          - os: windows-2025
            python: "3.10"
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: ${{ matrix.python }}
          cache: pip
      - run: pip install -e ".[test]"
      - run: pytest -q
```

*Two axes give 8 combinations. include adds one macOS job and exclude removes one Windows job, so 8 jobs run.*

- **runs-on: ${{ matrix.os }}:** the runner itself comes from the matrix, so the same steps run on Linux, Windows and macOS.
- **python: ["3.10", ...]:** versions are quoted strings. Unquoted, YAML reads 3.10 as the number 3.1 and setup-python installs the wrong version.
- **fail-fast:** defaults to true, which cancels the other matrix jobs as soon as one fails. Advik sets it to false to see every broken setup in one run.
- **max-parallel:** caps how many matrix jobs run at once. Useful when a matrix hits a shared test server or a rate limited API.

GitHub names each job after its values, such as `test (ubuntu-24.04, 3.10)`. When 2.4.0 is tested this way, the 3.10 jobs fail at import time. This is the log line from the Ubuntu 3.10 job; the path is where setup-python installs Python on the hosted runner, and yours may differ.

```plaintext
ImportError while loading conftest '/home/runner/work/payments-sdk/payments-sdk/tests/conftest.py'.
tests/conftest.py:3: in <module>
    from paysdk.client import Client
src/paysdk/client.py:2: in <module>
    from datetime import UTC
E   ImportError: cannot import name 'UTC' from 'datetime' (/opt/hostedtoolcache/Python/3.10.19/x64/lib/python3.10/datetime.py)
Error: Process completed with exit code 4.
```

Exit code 4 is pytest's code for a usage or collection error, which is what an import failure in `conftest.py` produces. The bug that cost six hours of calls shows up in under a minute.

---

## 3. Shaping the Grid With include and exclude

![Matrix expansion diagram. A black node, one job definition, test with a matrix, points to two yellow axis nodes: the os axis with ubuntu and windows, and the python axis with 3.10, 3.11, 3.12 and 3.13. Both point to cross product, 2 times 4 is 8 jobs. The cross product points to include, which adds macOS with 3.13, and to exclude, which drops windows with 3.10. Both lead to a black node, 8 jobs run in parallel, each with its own name.](../images/ci-cd-matrix-builds/1796034490233-537811091.png)

*The matrix starts as a full cross product, then include and exclude adjust it.*

The full cross product is often more than you need. Two keys let you trim or extend it.

| Key | What it does | Typical use |
|---|---|---|
| `exclude` | Removes any combination that matches all listed values | Skip a version that a platform does not support |
| `include` with new values | Adds a whole new combination as an extra job | Test macOS only on the newest version |
| `include` with existing values | Adds extra keys to matching combinations | Set `experimental: true` for one version |
| `fail-fast` | Cancels the rest when one job fails, default true | Set false when you want the full picture |
| `max-parallel` | Limits jobs running at the same time | Protect a shared resource or runner pool |
| `continue-on-error` | Lets a job fail without failing the run | Pair with an experimental flag for a preview version |

GitHub processes `exclude` first and `include` after it, so an include can add back something an exclude removed. A single matrix can create at most 256 jobs per workflow run.

---

## 4. Dynamic Matrices From JSON

Sometimes the list of values is not known when you write the YAML. A monorepo might want to build only the services that changed in this pull request. For that, one job computes the list and prints it as JSON, and the next job reads it with `fromJSON`.

```yaml
name: build-changed
on: pull_request

jobs:
  setup:
    runs-on: ubuntu-24.04
    outputs:
      services: ${{ steps.find.outputs.services }}
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0
      - id: find
        run: |
          base="origin/${{ github.base_ref }}"
          list=$(git diff --name-only "$base...HEAD" -- services | cut -d/ -f2 | sort -u | jq -R . | jq -sc .)
          echo "services=$list" >> "$GITHUB_OUTPUT"

  build:
    needs: setup
    if: needs.setup.outputs.services != '[]'
    runs-on: ubuntu-24.04
    strategy:
      matrix:
        service: ${{ fromJSON(needs.setup.outputs.services) }}
    steps:
      - uses: actions/checkout@v4
      - run: docker build -t "${{ matrix.service }}" "services/${{ matrix.service }}"
```

*setup writes a JSON list like ["api","web"] to its output. build turns it into a matrix, and skips itself when nothing changed.*

![Dynamic matrix flow in three rows. First row: the setup job finds changed services, then its job output is a JSON list of names, highlighted yellow. Second row: fromJSON in the matrix turns the text into a list, highlighted yellow, then the build job runs one copy per service. Third row: build api runs, build web runs, and a black node shows the auth service unchanged, so it gets no job at all.](../images/ci-cd-matrix-builds/1796034490872-802458660.png)

*Only the services touched by the pull request get a job.*

> **Note**
> 
> An empty matrix is an error in GitHub Actions. That is why the build job checks `needs.setup.outputs.services != '[]'` before it runs.

---

## 5. Matrices in GitLab CI and Jenkins

#### GitLab CI

GitLab uses `parallel: matrix`. Each list item is a set of variables, and GitLab creates one job per combination, up to 200 jobs for one matrix.

```yaml
test:
  stage: test
  image: python:${PYTHON_VERSION}
  parallel:
    matrix:
      - PYTHON_VERSION: ["3.10", "3.11", "3.12", "3.13"]
  script:
    - pip install -e ".[test]"
    - pytest -q
```

*.gitlab-ci.yml: four jobs, each in a different official Python image.*

GitLab shows these jobs with their values in the name, for example `test: [3.12]`.

#### Jenkins

Declarative Jenkins pipelines have a `matrix` directive with `axes` and optional `excludes`.

```groovy
pipeline {
  agent none
  stages {
    stage('Test') {
      matrix {
        axes {
          axis {
            name 'PYTHON'
            values '3.10', '3.11', '3.12', '3.13'
          }
        }
        agent { docker { image "python:${PYTHON}" } }
        stages {
          stage('pytest') {
            steps { sh 'pip install -e ".[test]" && pytest -q' }
          }
        }
      }
    }
  }
}
```

*Jenkins runs one branch per axis value, each inside its own Python container.*

---

## 6. How Big Should a Matrix Be?

Every cell is a real job with real minutes. Advik's first draft had 4 Python versions, 3 operating systems and 2 dependency sets, which is 24 jobs on every push. macOS minutes on hosted runners are billed at a higher rate than Linux on private repositories, so this adds up quickly.

- **Test what users run:** pick axes from real data, such as pip download stats or support tickets, not from what is possible.
- **Full grid on main, slim grid on pull requests:** run every cell after merge or nightly, and a smaller set on each push.
- **Edges first:** the oldest and newest supported versions catch most problems, so they matter more than the middle ones.

> 💡 **The real goal**
> 
> A matrix is not about running more jobs. It is about turning the promise in your README, "supports Python 3.10 to 3.13 on Linux and Windows", into something a machine checks on every change.

---

## 7. Advik's Release Process, Fixed

1. **List the promise:** write down every supported version and platform from the README.
2. **Build the matrix:** `os` and `python` axes with quoted versions, plus one macOS job through include.
3. **Turn off fail-fast for releases:** see every broken cell in one run instead of fixing them one by one.
4. **Mark previews as experimental:** add the Python 3.15 beta with `allow-prereleases: true` in setup-python and `continue-on-error` so early warnings do not block merges.
5. **Make it required:** add the matrix jobs as required status checks in the branch protection rule for main.
6. **Fix the bug for real:** go back to `timezone.utc` and build paths with `pathlib`, then release 2.4.1.

Release 2.4.1 passed all 8 jobs in about 4 minutes of wall time. Over the next three months the matrix blocked two more pull requests that would have broken Python 3.10 users, and the support inbox stayed quiet.

---

## 8. Common Myths

**✅ Pros**

- Reality: a matrix runs the same steps on every combination; different work belongs in separate jobs.
- Reality: three axes of four values is 64 jobs, so every axis multiplies cost.
- Reality: fail-fast is on by default and hides other failures unless you turn it off.
- Reality: matrix values can be computed at runtime with fromJSON.

**❌ Cons**

- Myth: a matrix is just another word for parallel jobs.
- Myth: adding one more axis only adds a few jobs.
- Myth: a matrix always shows you every failing combination.
- Myth: matrix values must be hardcoded in the YAML file.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing python: [3.10, 3.11] | YAML reads 3.10 as 3.1 and the wrong version installs | Quote every version string |
| Testing every combination on every push | Minutes and queue time explode | Slim matrix on pull requests, full matrix on main or nightly |
| Leaving fail-fast on while debugging | Other jobs get cancelled and hide bugs | Set fail-fast: false when you need the full picture |
| Feeding an empty list to fromJSON | The workflow fails with an empty matrix error | Skip the job with an if check on the output |
| Requiring a renamed matrix job | Branch protection waits forever for an old job name | Update required checks when axes change |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a matrix build? | One job definition expanded into a cross product of values, run in parallel |
| How do include and exclude work? | Exclude removes matching combinations; include adds new ones or extra keys |
| What does fail-fast do? | Default true, cancels other matrix jobs on first failure; turn off to see all |
| How would you build only changed services? | Setup job outputs JSON, matrix uses fromJSON, guard against an empty list |
| How do you control matrix cost? | Pick axes from real usage, test edges, slim grid on pull requests, max-parallel |

#### A weak answer and a strong one

> A matrix runs tests on many versions at the same time.

> A matrix expands one job into every combination of its axes. For a Python SDK I used os and python axes, quoted the versions so 3.10 stayed 3.10, excluded a combination we did not support and added a single macOS job with include. I turned off fail-fast for releases so we saw every broken cell. It caught an import that only failed on Python 3.10 before it reached customers.

The strong answer shows the syntax, a known trap and a real outcome. That combination is what separates someone who has used matrices from someone who has read about them.

---

## 11. Try This Today

Public repositories get free minutes on GitHub hosted runners, so this costs nothing.

- **Create:** a tiny Python package with one function that uses `from datetime import UTC` and one pytest test.
- **Add a matrix:** with `python: ["3.10", "3.12"]` and `os: [ubuntu-24.04, windows-2025]`, and push.
- **Watch it fail:** on 3.10, then set `fail-fast: false` and push again to see both 3.10 jobs fail together.
- **Fix and extend:** switch to `timezone.utc`, then add a macOS job using `include`.

---

## 12. Key Takeaways

- A matrix expands one job into one parallel job per combination of its axes.
- Quote version numbers, because YAML turns 3.10 into 3.1.
- exclude trims the cross product and include adds combinations or extra keys.
- fail-fast is on by default; turn it off when you need to see every failure.
- fromJSON builds a matrix at runtime, and GitLab and Jenkins offer parallel matrix and axes.
- Next up is **Conditional Execution**, which shows how to run or skip jobs and steps based on branches, events, file changes and earlier results.
