# Unit Testing

*CI/CD › CI Pipeline*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-unit-testing

Aadhya was a backend engineer at a freight booking company in Chennai. Their Go service worked out what to charge for each truck trip: a rate per kilometre based on the load weight. In March, a developer added a new 15 tonne truck category and, in a hurry, widened the medium slab from 10,000 kg to 15,000 kg. Trucks carrying 10 to 15 tonnes were now billed at ₹58 a km instead of ₹75.

Nobody noticed for 9 days. The finance team caught it during month end: 612 trips under billed by about ₹4.2 lakh, and every customer had to be sent a revised invoice. The painful part was that the repository had 38 unit tests, and one of them checked exactly this slab. The CI pipeline only had two stages, build and deploy. Tests ran when someone remembered to type `go test` on a laptop, and that week nobody did. Aadhya was asked to make sure this could never happen silently again.

![Map of this topic. A black header node says Unit Testing and points to six parts in a dashed box. Top row: what a unit test is, one small piece alone, in yellow. Where it sits, right after the build. Writing useful tests, table tests and edges. Bottom row: the pipeline gate, exit code blocks the merge, in yellow. Reports and speed, JUnit XML, minutes not hours. Interview questions, what they really ask, in grey.](../images/ci-cd-unit-testing/1796034183059-59476910.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Unit Testing Means in a Pipeline

> 💡 **In one line**
> 
> A unit test checks one small piece of code, usually a single function or class, on its own with no network, database or disk, and the unit test stage in CI runs all of them automatically on every change so a broken piece fails the build within minutes.

A unit test feeds known inputs to a function and checks the output. `RatePerKm(12000)` must return 75. If it returns 58, the test fails. That is the whole idea. What makes it powerful in CI is that it runs on every push and every pull request, without anyone remembering to do it.

Three properties make unit tests fit the early part of a pipeline:

- **Fast:** thousands run in seconds because nothing waits on a network or a database.
- **Isolated:** each test sets up its own data, so tests do not depend on each other or on order.
- **Repeatable:** the same commit gives the same result on a laptop, a runner or a colleague's machine.

This topic is about wiring unit tests into the CI pipeline as a stage. Module 5 goes deeper into writing tests, mocks and fixtures.

---

## 2. Where the Unit Test Stage Sits

![CI pipeline in three rows of two. First row: checkout of the exact commit of the PR, then vet and build, which asks does it compile. Second row: unit tests, seconds to a few minutes, highlighted in yellow, then integration tests with a real database, slower. Third row: package the image only if tests pass, then deploy to staging as a trusted build, shown in black.](../images/ci-cd-unit-testing/1796034183790-236204889.png)

*Unit tests run right after the build and before anything slow or expensive.*

The order follows one rule: run the cheapest checks that catch the most bugs first. If the code does not compile, there is nothing to test. If a pure function is wrong, there is no point starting a database for integration tests or building and pushing a 400 MB image. Failing at the unit stage costs a minute. Failing after a deploy costs hours.

| Stage | Typical time | Needs | Catches |
|---|---|---|---|
| Vet and build | Under 1 minute | Compiler only | Syntax errors, type errors, obvious mistakes |
| Unit tests | Seconds to 5 minutes | Compiler and test runner | Wrong logic in functions and classes |
| Integration tests | 5 to 20 minutes | Database, queues, containers | Parts that do not work together |
| End to end tests | 15 minutes or more | Full deployed environment | Broken user journeys |

---

## 3. Writing a Unit Test Worth Running

Here is the function at the centre of Aadhya's incident, as it should have been. It lives in `freight.go`:

```go
package freight

import "errors"

var ErrInvalidWeight = errors.New("weight must be positive")

func RatePerKm(weightKg int) (int, error) {
	switch {
	case weightKg <= 0:
		return 0, ErrInvalidWeight
	case weightKg <= 5000:
		return 42, nil
	case weightKg <= 10000:
		return 58, nil
	default:
		return 75, nil
	}
}

func Charge(weightKg, distanceKm int) (int, error) {
	rate, err := RatePerKm(weightKg)
	if err != nil {
		return 0, err
	}
	return rate * distanceKm, nil
}
```

*freight.go: rupees per km by weight slab, and the total charge for a trip.*

Go teams usually write **table driven tests**: a list of cases and one loop. Look at which weights are chosen. Both sides of every slab edge are there, because bugs love boundaries.

```go
package freight

import (
	"errors"
	"testing"
)

func TestRatePerKm(t *testing.T) {
	tests := []struct {
		name   string
		weight int
		want   int
	}{
		{"small load", 1200, 42},
		{"edge of small slab", 5000, 42},
		{"just above small slab", 5001, 58},
		{"edge of medium slab", 10000, 58},
		{"just above medium slab", 10001, 75},
		{"heavy truck", 12000, 75},
	}
	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			got, err := RatePerKm(tc.weight)
			if err != nil {
				t.Fatalf("unexpected error: %v", err)
			}
			if got != tc.want {
				t.Errorf("RatePerKm(%d) = %d, want %d", tc.weight, got, tc.want)
			}
		})
	}
}

func TestRatePerKmRejectsZeroWeight(t *testing.T) {
	_, err := RatePerKm(0)
	if !errors.Is(err, ErrInvalidWeight) {
		t.Fatalf("got %v, want ErrInvalidWeight", err)
	}
}

func TestCharge(t *testing.T) {
	got, err := Charge(12000, 350)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if got != 26250 {
		t.Errorf("Charge(12000, 350) = %d, want 26250", got)
	}
}
```

*freight_test.go: six slab cases around both edges, one error case, and one full charge.*

- **t.Run:** gives each case its own name in the output, so a failure tells you exactly which slab broke.
- **t.Errorf vs t.Fatalf:** Errorf records a failure and carries on; Fatalf stops the test at once, used when continuing makes no sense.
- **errors.Is:** checks the error by identity instead of comparing message text, so a reworded message does not break the test.

---

## 4. Running the Tests and Reading the Output

Inside the repository, one command runs every test in every package. `-count=1` turns off Go's test cache so CI always really runs them, `-race` turns on the data race detector and `-cover` prints coverage.

```bash
go test -count=1 -race -cover ./...
```

On a laptop with Go 1.27 the passing run looks like this; your timing will differ:

```plaintext
ok  	example.com/freight	1.433s	coverage: 88.9% of statements
```

Now the March change, widening the medium slab to 15,000 kg, run against the same tests:

```plaintext
--- FAIL: TestRatePerKm (0.00s)
    --- FAIL: TestRatePerKm/just_above_medium_slab (0.00s)
        freight_test.go:28: RatePerKm(10001) = 58, want 75
    --- FAIL: TestRatePerKm/heavy_truck (0.00s)
        freight_test.go:28: RatePerKm(12000) = 58, want 75
--- FAIL: TestCharge (0.00s)
    freight_test.go:47: Charge(12000, 350) = 20300, want 26250
FAIL
FAIL	example.com/freight	0.457s
FAIL
```

The failures tell the whole story: loads just over 10 tonnes and at 12 tonnes got 58 instead of 75, and a 350 km trip was ₹5,950 short. The bug that took finance 9 days to find is visible in under a second.

| Language | Common framework | Command in CI | JUnit XML report |
|---|---|---|---|
| Go | testing package | go test -count=1 ./... | gotestsum --junitfile unit.xml |
| Java | JUnit 5 | mvn test or ./gradlew test | Written automatically to target/surefire-reports or build/test-results |
| Python | pytest | pytest -q | pytest --junitxml=unit.xml |
| JavaScript | Jest or Vitest | npx jest --ci or npx vitest run | jest-junit reporter or vitest --reporter=junit |

---

## 5. The Gate: Exit Codes

CI systems do not read test output. They read one number, the exit code of the command. Every test runner in the table above exits with 0 when all tests pass and with a non zero code when any fail. That single number turns a test suite into a gate.

![Exit code gate from top to bottom. The test runner finishes, such as go test, pytest or mvn test. A yellow decision asks whether any test failed. If yes, exit code 1, and the step and job turn red, shown in grey, then the required check fails and the merge button is blocked, also grey. If no, exit code 0 and the job turns green, then the next stage runs and merge is allowed, shown in black.](../images/ci-cd-unit-testing/1796034184438-745015329.png)

*A non zero exit code fails the step, the job and the required check.*

To make the gate real, mark the unit test job as a **required status check** in the branch protection rules (or a ruleset) for `main`. Now a red unit test job physically blocks the merge button.

> **Note**
> 
> The most common way teams break this gate is `continue-on-error: true` on the test step in GitHub Actions, or `allow_failure: true` in GitLab, added once to get past a flaky test and never removed. Search your pipeline files for both today.

---

## 6. The Unit Test Stage in GitHub Actions and GitLab

This is the workflow Aadhya added. It vets and builds first, then runs the tests and always uploads the JUnit report, even when tests fail, because that is exactly when you need it.

```yaml
name: ci

on:
  pull_request:
    branches:
      - main
  push:
    branches:
      - main

jobs:
  build-and-test:
    runs-on: ubuntu-24.04
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-go@v5
        with:
          go-version-file: go.mod
      - name: Vet and build
        run: |
          go vet ./...
          go build ./...
      - name: Unit tests
        run: |
          go install gotest.tools/gotestsum@v1.12.0
          gotestsum --junitfile reports/unit.xml -- -race -count=1 -cover ./...
      - name: Upload test report
        if: always()
        uses: actions/upload-artifact@v4
        with:
          name: unit-test-report
          path: reports/unit.xml
```

*.github/workflows/ci.yml: one job, build before test, report uploaded with if: always().*

- **go-version-file:** reads the Go version from `go.mod`, so CI and laptops use the same version.
- **timeout-minutes:** kills a hung test after 15 minutes instead of the 6 hour default.
- **if: always():** uploads the report even after a failure; without it the upload step is skipped.

The same stage in GitLab CI. The `reports: junit` keyword makes GitLab show failed tests right inside the merge request.

```yaml
stages:
  - build
  - test

build:
  stage: build
  image: golang:1.27
  script:
    - go vet ./...
    - go build ./...

unit-test:
  stage: test
  image: golang:1.27
  script:
    - go install gotest.tools/gotestsum@v1.12.0
    - gotestsum --junitfile report.xml -- -race -count=1 ./...
  artifacts:
    when: always
    reports:
      junit: report.xml
```

*.gitlab-ci.yml: separate build and test stages, JUnit report attached even on failure.*

> 💡 **Speed is a feature**
> 
> A unit stage that takes 25 minutes gets skipped, worked around or ignored. Keep it under about 5 minutes: cache dependencies, run packages in parallel (Go does this by default), and move anything that needs a real database to the integration stage. Fast tests are the ones people actually trust.

---

## 7. Common Myths

**✅ Pros**

- Reality: tests only protect you when CI runs them on every change automatically.
- Reality: a fast, focused suite of edge cases beats hundreds of slow, shallow tests.
- Reality: high coverage can still miss the one boundary that matters, like 10,000 kg.
- Reality: flaky tests should be fixed or quarantined, not silenced with allow failure.

**❌ Cons**

- Myth: having tests in the repo means the code is tested.
- Myth: more tests always means a safer pipeline.
- Myth: 90% coverage means the logic is correct.
- Myth: a test that fails sometimes is fine to mark as optional.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Tests not in the pipeline | Bugs merge when nobody runs them locally | Add a unit test stage on every PR |
| continue-on-error on tests | Red tests, green pipeline | Let failures fail and fix flaky tests |
| Unit tests hitting real databases | Slow, flaky, order dependent runs | Keep units pure; move DB tests to integration |
| Testing only happy paths | Boundary bugs slip through | Test both sides of every limit |
| Report upload without if: always() | No report exactly when tests fail | Always upload the JUnit file |
| Relying on Go's test cache in CI | Cached results hide real reruns | Use -count=1 in CI |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Where do unit tests go in a CI pipeline? | After build, before integration and packaging; cheapest checks first |
| How does CI know tests failed? | Non zero exit code fails the step, the job and the required check |
| Unit vs integration test? | Unit is one piece alone, no network or DB; integration checks parts together |
| Your unit stage takes 30 minutes. What do you do? | Find slow tests, move DB tests out, cache, parallelise, set a time budget |
| A test fails 1 in 10 runs. What now? | Treat as a bug, quarantine with a ticket, never silence with allow failure |

#### A weak answer and a strong one

> We write unit tests with JUnit and run them before deploying.

> Unit tests run as a required stage on every pull request, right after the build. The runner's exit code is the gate, and branch protection blocks the merge if the job is red. We publish JUnit XML so failures show in the PR, keep the stage under five minutes, and always test both sides of business limits. In one incident a slab change under billed 612 trips; the existing test would have caught it in a second if CI had been running it.

The strong answer explains the mechanism, the placement and the speed budget, then backs it up with a real outcome.

---

## 10. Try This Today

This costs nothing. GitHub Actions minutes are free on public repositories.

1. Install Go, create a folder, run `go mod init example.com/freight` and add the two files from section 3.
2. Run `go test -count=1 -v ./...` and read each named subtest in the output.
3. Change the `10000` slab to `15000`, run again and see the failure, then run `echo $?` to see the exit code 1.
4. Push the repo to GitHub with the workflow from section 6 and open a pull request with the broken change.
5. In Settings, add a branch rule for `main` that requires the *build-and-test* check, and watch the merge button get blocked.
6. Download the *unit-test-report* artifact and open the XML to see what CI tools read.

Aadhya's pipeline now runs 41 unit tests in about 50 seconds on every pull request. Two months later a developer changed the slab table again for a new 20 tonne category and got it wrong at the edge. The pull request went red in under two minutes, the developer fixed it before lunch, and finance never heard about it.

---

## 11. Key Takeaways

- A unit test checks one small piece of code on its own, with no network or database.
- In CI, unit tests run right after the build and before slow, expensive stages.
- The runner's exit code is the gate; make the job a required check so red blocks the merge.
- Test both sides of every boundary, and keep the stage fast enough that nobody wants to skip it.
- Publish JUnit XML with if: always() and never hide failures with continue-on-error.
- Next up is **Integration Testing**, which covers the next stage: checking that your code works with a real database, cache and other services inside the pipeline.
