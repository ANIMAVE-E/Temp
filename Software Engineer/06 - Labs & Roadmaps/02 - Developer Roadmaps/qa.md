# QA Engineer

*role roadmap* · about 360 hours · Web Development

> Step by step guide to becoming a modern QA engineer in 2026

Source: https://roadmap.algorithmxlr8.io/qa

A QA engineer protects the quality of a product. You design tests, find bugs early, automate checks and help the team ship with confidence instead of fear.
Modern QA is not only clicking through screens. It combines product thinking, testing theory, scripting and pipeline work, and it is shared with developers who now write many tests themselves.

## 1. Testing Fundamentals

### Overview

Learn what testing is for, what it cannot prove and the vocabulary every team uses.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-unit-tests

- *article*: [Software testing](https://en.wikipedia.org/wiki/Software_testing)

### Why we test

Testing reduces risk and gives information. It cannot show that no bugs exist.

### Seven testing principles

Early testing, defect clustering and the pesticide paradox explain why good test plans evolve.

- *official*: [ISTQB](https://www.istqb.org/)

### Verification and validation

Did we build it right and did we build the right thing.

### Quality assurance and control

Process prevention versus product detection.

- *article*: [Quality assurance](https://en.wikipedia.org/wiki/Quality_assurance)

## 2. SDLC and Agile

### Overview *(rec)*

Know where testing fits in how software is built.

- *article*: [Software development process](https://en.wikipedia.org/wiki/Software_development_process)

### Waterfall and V model

Linear lifecycles with test phases mapped to design phases.

### Scrum and Kanban

Testing inside short iterations and continuous flow.

- *official*: [Scrum Guide](https://scrumguides.org/)

### Shift left testing

Test requirements and designs before code exists.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-shift-left-testing

### Definition of done

Agree what quality means for a finished story.

### Shift right and testing in production *(opt)*

Learn from real traffic safely.

## 3. Test Types

### Overview *(rec)*

Different goals need different tests.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-integration-tests

### Functional testing

Check features behave as specified.

### Regression testing

Re run checks to catch new breakage in old features.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-regression-tests

### Smoke and sanity

Quick checks that a build is worth deeper testing.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-smoke-tests

### Non functional testing

Performance, security, usability and accessibility.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/sre-load-testing

### Exploratory testing

Learn the product while you test it with curiosity and notes.

- *article*: [Exploratory testing](https://en.wikipedia.org/wiki/Exploratory_testing)

### Acceptance testing *(opt)*

Confirm the product meets business needs.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-end-to-end-tests

## 4. Test Design

### Overview *(rec)*

Good test cases find more bugs with fewer runs.

- *article*: [Test case](https://en.wikipedia.org/wiki/Test_case)

### Equivalence partitioning

Group inputs that behave the same and test one from each group.

### Boundary value analysis

Bugs love the edges of valid ranges.

### Decision tables

Cover combinations of rules and conditions.

### State transition testing

Cover valid and invalid moves between states.

### Risk based testing

Spend effort where failure hurts most.

### Pairwise testing *(opt)*

Cover input combinations with far fewer cases.

## 5. Test Management

### Overview *(rec)*

Plan, track and report your work clearly.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-test-reports

### Test plans and strategy

Scope, approach, risks and exit criteria.

### Bug reports

Clear steps, expected and actual results, evidence and severity.

### Test case tools

TestRail, Xray or Zephyr to organize cases and runs.

### Metrics and reporting

Coverage, defect trends and escape rate with context.

Lesson: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-test-coverage

### Traceability *(opt)*

Link requirements to tests to find gaps.

### More

#### checkpoint

Checkpoint: Manual tester. You can design test cases from requirements and write bug reports developers act on.

## 6. Web Basics

### Overview *(rec)*

You cannot test what you do not understand.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/http-basics

- *official*: [MDN: Learn web development](https://developer.mozilla.org/en-US/docs/Learn)

### HTML and CSS

Read page structure and selectors.

### HTTP and browsers

Requests, status codes and dev tools.

Lesson: https://algorithmxlr8.io/languages/javascript/module-18-http-apis/js-http-basics

- *official*: [MDN: HTTP](https://developer.mozilla.org/en-US/docs/Web/HTTP)

### JavaScript basics

Read front end code and understand async behavior.

Lesson: https://algorithmxlr8.io/languages/javascript/module-1-javascript-basics/js-introduction-to-javascript

### Cookies and storage

Sessions, local storage and cache effects on tests.

Lesson: https://algorithmxlr8.io/languages/javascript/module-17-browser-apis/js-cookies

## 7. Programming for Testers

### Overview *(rec)*

A language turns you into a builder of tools.

### JavaScript or TypeScript

Matches Playwright and Cypress and the front end.

Lesson: https://algorithmxlr8.io/languages/javascript/module-1-javascript-basics/js-introduction-to-javascript

- *official*: [TypeScript Handbook](https://www.typescriptlang.org/docs/handbook/intro.html)

### Python

Popular for scripting and API tests.

Lesson: https://algorithmxlr8.io/languages/python/module-1-introduction-to-python/python-what-is-python

- *official*: [Python docs](https://docs.python.org/3/)

### Java

Common with Selenium and in enterprise teams.

Lesson: https://algorithmxlr8.io/languages/java/module-1-introduction-to-java/what-is-java

### Clean test code

Small functions, clear names and no copy paste.

Lesson: https://algorithmxlr8.io/lld/unit-testing-and-testability

### Regular expressions *(opt)*

Match text in logs and responses.

Lesson: https://algorithmxlr8.io/languages/python/module-12-strings-deep-dive/python-introduction-to-regular-expressions

## 8. Version Control

### Overview *(rec)*

Test code is code. Keep it in Git.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/what-is-version-control

- *official*: [Git documentation](https://git-scm.com/doc)

### Git basics

Commit, branch and open pull requests.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/file-lifecycle

### Code review

Review test code and get yours reviewed.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/code-reviews

### Working in a monorepo

Keep tests close to the code they check.

## 9. UI Test Automation

### Overview *(rec)*

Drive a real browser like a user.

Lesson: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-playwright

- *official*: [Playwright](https://playwright.dev/docs/intro)

### Playwright

Fast and reliable cross browser tests with auto waiting.

Lesson: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-playwright

### Cypress *(alt)*

Developer friendly runner with great debugging.

- *official*: [Cypress](https://docs.cypress.io/)

### Selenium WebDriver *(alt)*

The long standing standard with wide language support.

- *official*: [Selenium](https://www.selenium.dev/documentation/)

### Locators and selectors

Prefer roles and test ids over fragile CSS paths.

### Page object model

Organize page logic so tests stay readable.

### Flaky tests

Find causes like timing and shared data and fix them instead of retrying forever.

## 10. API Testing

### Overview *(rec)*

Faster and more stable than UI tests.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-api-testing

- *article*: [API](https://en.wikipedia.org/wiki/API)

### Postman

Explore and script requests and collections.

- *official*: [Postman](https://learning.postman.com/docs/)

### REST and status codes

Know methods and response codes.

Lesson: https://algorithmxlr8.io/languages/javascript/module-18-http-apis/js-status-codes

### Automated API checks

Use Playwright, REST Assured or pytest with requests.

### Contract testing

Pact checks that consumers and providers agree.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-contract-testing

- *official*: [Pact](https://docs.pact.io/)

### GraphQL testing *(opt)*

Test queries and schemas.

### More

#### checkpoint

Checkpoint: Automation engineer. You can automate UI and API checks and keep them stable.

## 11. Mobile Testing

### Overview *(rec)*

Phones add devices and gestures to think about.

### Device and OS coverage

Choose a realistic matrix of devices.

### Appium

Automate native and hybrid apps across platforms.

- *official*: [Appium](https://appium.io/docs/en/latest/)

### Emulators and real devices

Know the trade offs and use device clouds.

### Mobile specific risks *(opt)*

Interrupts, permissions, networks and battery.

## 12. Performance Testing

### Overview *(rec)*

Find limits before users do.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/sre-load-testing

- *article*: [Software performance testing](https://en.wikipedia.org/wiki/Software_performance_testing)

### Load and stress testing

Model realistic traffic and push past limits.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/sre-stress-testing

### k6

Write load tests in JavaScript.

- *official*: [k6](https://grafana.com/docs/k6/latest/)

### JMeter and Locust

Popular alternatives with strong communities.

- *official*: [Apache JMeter](https://jmeter.apache.org/usermanual/index.html)

### Reading results

Percentiles, error rates and bottlenecks.

## 13. Security and Accessibility

### Overview *(rec)*

Quality includes safety and inclusion.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-owasp-top-10-overview

- *official*: [OWASP Top Ten](https://owasp.org/www-project-top-ten/)

### Basic security checks

Inputs, auth, sessions and common vulnerabilities.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-dast

### OWASP ZAP

A free scanner for finding web issues.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-dast

- *official*: [ZAP](https://www.zaproxy.org/docs/)

### Accessibility testing

Keyboard, screen reader and contrast checks.

- *official*: [W3C WCAG overview](https://www.w3.org/WAI/standards-guidelines/wcag/)

### axe and Lighthouse

Automated checks that catch common problems.

## 14. Databases and Tools

### Overview *(rec)*

Verify data and use the right tool for the job.

### SQL for testers

Query data to confirm results and set up test data.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-select

- *article*: [SQL](https://en.wikipedia.org/wiki/SQL)

### Test data management

Create isolated and repeatable data.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-test-data

### Logs and debugging

Read logs and browser dev tools to pin down bugs.

Lesson: https://algorithmxlr8.io/languages/python/module-22-error-handling-and-debugging/python-debugging-with-pdb

### Mocking and service virtualization *(opt)*

Replace slow or unavailable dependencies.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-mock-service

## 15. CI and CD

### Overview *(rec)*

Tests that nobody runs are worth nothing.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-why-cicd

- *official*: [GitHub Actions](https://docs.github.com/en/actions)

### Pipelines

Run tests on every pull request.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-pipeline-stages

### Docker for testing

Reproducible environments for tests.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-testcontainers

- *official*: [Docker documentation](https://docs.docker.com/)

### Quality gates

Block merges when critical checks fail.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-fail-fast

### Test reports

Publish results, traces and videos for failures.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-test-reports

### Parallel execution *(opt)*

Shorten feedback time by splitting suites.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-test-parallelization

## 16. Test Strategy and Growth

### Overview *(rec)*

Think about the whole system and your own path.

### Test pyramid

Many fast unit tests and fewer slow end to end tests.

- *article*: [Test pyramid](https://martinfowler.com/articles/practical-test-pyramid.html)

### Shift to quality engineering

Coach developers and share ownership of quality.

### Observability for testers

Use monitoring to find issues in production.

Lesson: https://algorithmxlr8.io/hld/topic/three-pillars-of-observability

### AI assisted testing

Use AI to draft tests and ideas then review carefully.

### Certifications *(opt)*

ISTQB can help early in a career.

### More

#### checkpoint

Checkpoint: Quality engineer. You can shape a test strategy and keep quality visible across the whole pipeline.

## FAQ

**Do I need to code to work in QA?**

Manual testing roles exist, but most good jobs now expect automation. You do not need advanced computer science. Being able to read code and write clear scripts in one language opens most doors.

**Which automation tool should I learn first?**

Playwright is a strong default for web testing in 2026 because it is fast and reliable. Selenium and Cypress are also common. Learn one tool well and the ideas transfer to the others.

**What is the difference between QA and testing?**

Testing finds problems in a product. QA is wider and covers the process that prevents problems, such as reviews, clear requirements and quality gates. A QA engineer does both.

**Is AI going to replace testers?**

AI helps generate test ideas and draft scripts, but someone still has to judge risk, understand users and check that the results are correct. Testers who use AI tools well are more effective.

## Related roadmaps

- [frontend](frontend.md)
- [javascript](javascript.md)
- [devops](devops.md)

