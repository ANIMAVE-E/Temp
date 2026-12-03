# Microservices Testing

*Master High Level Design › Microservices Patterns*

Source: https://algorithmxlr8.io/hld/microservices-testing

A travel booking company in Jammu runs 25 services for flights and hotels and payments and pilgrimage packages. To keep things safe the team wrote 1,200 end to end tests which people often call E2E tests. They ran in a shared staging environment that had a copy of every service.

The suite took three hours and most runs failed. A test would fail because someone else had deployed to staging or a shared test account was used up or a vendor sandbox was slow. Engineers learned to rerun failures and ignore the red. Releases went out once a week after a long and tiring check.

Then the payments team renamed a response field from amount to amount_paise. Their unit tests passed. The staging suite was already red for other reasons so nobody looked closely. In production the booking service read an empty amount and showed every ticket as free for 22 minutes. Three hours of testing had missed a change that one small check could have caught in seconds.

The team rebuilt its approach. Each service now has fast tests of its own and a contract test for every link between services. Only 12 E2E tests remain for the most important journeys. Feedback dropped from hours to minutes and releases became daily.

![A horizontal bar chart of test counts across all services with 9,000 unit tests and 800 integration tests and 300 component tests and 150 contract tests and 12 E2E tests](../images/microservices-testing/overview.png)

*Most tests stay small and fast and very few cross the whole system*

This topic explains **how to test microservices**. You will learn each level of testing and what it can and cannot find. You will also learn how contract tests replace most E2E tests and how to handle test data and environments. Finally you will see how a release pipeline fits together and why some testing must happen in production.

---

## 1. Why Microservices Are Harder to Test

A monolith has one codebase and one deployable. You can start it on a laptop and run everything together. Microservices change that.

- **Failures move to the gaps:** each service can be correct while the conversation between two is wrong.
- **Teams deploy independently:** your service must work with old and new versions of its neighbours.
- **The whole system is hard to run:** 25 services and their databases and brokers will not fit on a laptop.
- **The network is unreliable:** timeouts and partial failures need testing too.
- **Data is spread out:** setting up one scenario may need records in many services.

The natural reaction is to test everything together. That feels safe but it brings back the coupling that microservices were meant to escape. If every release needs all services in one environment then teams can no longer ship on their own.

> 💡 **Think of Building a Railway Coach**
> 
> A coach factory does not wait for a full train to test each part. Brakes are tested on a bench. Wheels are tested on a rig. Doors are tested on their own frame. Each part must also fit an agreed standard so that it joins the coach without trouble.
> 
> Only at the end does a complete train make a short test run on the track. That run is valuable but nobody would use it to discover a loose bolt.
> 
> **Unit and component tests are the bench tests. Contract tests check the agreed fittings. E2E tests are the short test run.**

---

## 2. The Levels of Testing

Mike Cohn's test pyramid says to write many small fast tests and few large slow ones. For microservices the common levels are these.

| Level | What It Tests | Dependencies | Speed |
|---|---|---|---|
| Unit | One class or function | None or test doubles | Milliseconds |
| Integration | Code with a real database or broker | Real containers | Seconds |
| Component | One whole service through its API | Other services stubbed | Seconds |
| Contract | The agreement between two services | Recorded expectations | Seconds |
| End to end | A full user journey | Everything real | Minutes |

Each level catches different problems. A unit test finds a wrong tax rule. An integration test finds a broken SQL query. A contract test finds a renamed field. An end to end test finds a journey that was never wired up. No single level replaces the others.

Toby Clemson's article on microservice testing strategies popularised this breakdown. Spotify suggested a **testing honeycomb** for services with little internal logic where integration tests matter most. Choose the shape that fits each service. A pricing engine needs many unit tests while a thin API needs more integration tests.

---

## 3. Testing One Service Well

Most of your confidence should come from testing each service alone.

### 3.1 Unit Tests

Unit tests check business rules quickly with no network and no disk. They should run in seconds so developers run them all the time. Keep them focused on logic such as fare rules and not on framework wiring.

### 3.2 Integration Tests

Mocks do not prove that a query works. An integration test talks to a real dependency. **Testcontainers** is a popular library that starts real PostgreSQL or Kafka in a throwaway Docker container for each test run. These tests catch wrong SQL and bad migrations and serialisation mistakes.

### 3.3 Component Tests

A component test starts the whole service and calls it through its public API. Its own database is real but other services are replaced by stubs using tools such as **WireMock**. You control exactly what each neighbour returns.

- Check normal flows through the real API layer.
- Make a stub return 500 or respond slowly and confirm the fallback works.
- Check that events are published with the right shape.

Component tests give strong confidence and need no shared environment. A stub has one weakness however. It can drift away from how the real service behaves. Contract tests close that gap.

---

## 4. Contract Testing

A contract test checks that two services agree about how they talk without running them together. This is the key technique for microservices.

### 4.1 Consumer Driven Contracts

In consumer driven contract testing the caller writes down what it needs. Tools such as **Pact** record each expected request and response from the consumer's tests into a contract file. The provider then replays that contract against its real code.

![Booking CI publishes a contract with amount as a number to the Pact broker and Payments CI fetches contracts and replays them against the real payments service and verification fails because amount was renamed so can-i-deploy says no and the release stops](../images/microservices-testing/contract.png)

*A contract test stops a breaking change before release*

1. The Booking team tests its client against a Pact mock and generates a contract.
2. The contract goes to a shared **Pact Broker**.
3. Payments CI fetches contracts from all consumers and verifies each one against its real code.
4. Results go back to the broker.
5. Before any deploy the **can-i-deploy** command checks whether this version works with what is live.

Payments now learns in its own pipeline that amount is still needed. Neither team needs a shared environment or a meeting. The provider can also see exactly which fields each consumer uses so unused fields can be removed with confidence.

### 4.2 Contracts for Events

The same risk exists with Kafka messages. A consumer can break when a producer changes an event. Pact supports message contracts. Many teams also use a **schema registry** with Avro or Protobuf which rejects incompatible schema changes at publish time.

### 4.3 What Contracts Do Not Cover

A contract tests the shape of a conversation and not the meaning of the business logic. It will not tell you that a refund was calculated wrongly. Provider teams must keep that logic covered with their own tests. Also keep contracts loose. Check only the fields you use so harmless additions do not break anyone.

---

## 5. End to End Tests

Full journey checks are valuable but expensive. They need many services running and they fail for reasons that have nothing to do with your change.

### 5.1 The Maths of Flaky Tests

Suppose each test has a tiny 0.1 percent chance of failing at random. Across 1,200 tests the chance that all pass is 0.999 to the power 1,200 which is about 30 percent. So 7 of 10 runs fail even though nothing is wrong. Engineers soon stop trusting the suite. With 12 tests the same maths gives almost 99 percent.

### 5.2 Keep Only the Journeys That Matter

- Pick a small number of journeys where failure would hurt the business such as search then book then pay.
- Give each test a clear owner.
- Quarantine flaky tests quickly and fix them or delete them.
- Make a failing journey block the release only if it is reliable.
- Never use E2E tests to cover rules that a smaller test can check.

---

## 6. Environments and Test Data

A single shared staging environment is a common bottleneck. Everyone deploys into it and everyone breaks it.

| Approach | How It Works | Trade Off |
|---|---|---|
| Shared staging | One environment for all teams | Cheap but crowded and often broken |
| Ephemeral environments | A fresh short lived copy for each pull request | Clean but costly for large systems |
| Service plus stubs | Only your service with stubs around it | Fast but relies on good contracts |
| Routing in a shared cluster | Test requests are sent to your version by a header | Efficient but needs a tracing and routing setup |

### 6.1 Test Data

- **Create data in the test:** each test builds what it needs so tests do not fight over shared accounts.
- **Use unique ids:** a random user per run allows tests to run in parallel.
- **Clean up:** drop throwaway containers or delete data after the run.
- **Never copy raw production data:** mask personal details first.

---

## 7. Testing in Production

Some problems appear only with real traffic and real scale. Careful testing in production is therefore part of a mature strategy.

| Technique | How It Works | Good For |
|---|---|---|
| Canary release | Send a small share of traffic to the new version | Catching errors with a small blast radius |
| Shadow traffic | Copy live requests to the new version and ignore its replies | Comparing behaviour without user impact |
| Feature flags | Deploy code switched off and enable it gradually | Separating deploy from release |
| Synthetic monitoring | Scripts run key journeys all day | Noticing breakage before users do |
| Chaos experiments | Inject failures on purpose | Proving fallbacks really work |

Each one needs good observability and a fast rollback. Shadow traffic must never cause real side effects such as charging a card twice. The **Chaos Engineering and Fault Injection** topic covers failure testing while the **Graceful Degradation** topic explains what those tests should prove.

---

## 8. A Pipeline That Fits Together

Each stage should give the fastest useful answer. Run small tests early and leave large ones for later.

![Six stages from unit and integration tests on a pull request to component and contract tests at merge to can-i-deploy then 12 journey tests in staging then a canary with 5 percent of real traffic and a full rollout with synthetic checks](../images/microservices-testing/pipeline.png)

*Each stage answers a bigger question with a slower test*

Keep the pull request stage under about 10 minutes so developers wait for it. If a service needs longer then split the tests into parallel jobs. The goal is that one team can take a change to production without waiting for any other team.

---

## 9. A Worked Example

Here is the Jammu company before and after the change.

> 💡 **Dry Run**
> 
> - **Old suite:** 1,200 E2E tests took 3 hours in one shared staging environment.
> - **Random failures:** at 0.1 percent per test only about 30 percent of runs passed cleanly. Each rerun cost another 3 hours.
> - **Release pace:** one big release a week and about 14 bugs a month reached production.
> - **New contract tests:** 25 services have about 60 links. At 2 or 3 interactions per link that is about 150 tests running in about 2 minutes.
> - **New component tests:** about 300 tests across services at about 12 per service.
> - **The field rename again:** a repeat of the amount change now fails in Payments CI within 5 minutes.
> - **Remaining journeys:** 12 E2E tests take about 9 minutes and pass cleanly about 98.8 percent of the time.
> - **Canary:** new versions take 5 percent of traffic for 15 minutes and roll back automatically if errors rise.
> - **Result:** a pull request gets an answer in about 11 minutes and production bugs fall to about 3 a month.

| Measure | Mostly End to End | Balanced Strategy |
|---|---|---|
| Pipeline time | About 3 hours | About 11 minutes to merge |
| Runs that pass cleanly | About 30 percent | About 98.8 percent |
| Release pace | Weekly | Daily per service |
| Bugs reaching production | About 14 a month | About 3 a month |
| Shared environment needed | For every change | Only for journey tests |

---

## 10. Real World Examples

Several companies have shared their methods.

| Company or Tool | What They Do |
|---|---|
| Google | Groups tests by size and warned against relying heavily on E2E tests |
| Spotify | Proposed the testing honeycomb with a focus on integration tests |
| Netflix | Uses Chaos Monkey and canary analysis to test in production |
| GitHub | Built Scientist to compare old and new code paths on real traffic |
| Pact | An open source tool for consumer driven contract tests |

---

## 11. Common Mistakes

These mistakes make testing slow and also give false confidence.

- **Too many E2E tests:** slow and flaky suites that nobody trusts.
- **Everything mocked:** unit tests pass while real queries and calls fail.
- **No contract tests:** breaking API changes reach production unnoticed.
- **Contracts that check everything:** tight contracts fail on harmless changes.
- **Ignoring flaky tests:** a red pipeline becomes normal and real failures slip past.
- **Sharing test accounts:** parallel tests interfere with each other.
- **Skipping failure tests:** only happy paths are checked so timeouts surprise you in production.
- **No rollback plan:** canaries help only if a bad version can be removed quickly.

---

## 12. Questions Interviewers Ask

Testing questions often come up in senior interviews. These answers cover the usual follow ups.

- **What testing strategy suits microservices?** Many unit and integration tests for each service and contract tests between services and a few journey tests.
- **What is a contract test?** A check that a consumer and provider agree on their API without running together.
- **Why is it consumer driven?** The consumer states what it really uses so the provider knows what must stay stable.
- **Why not rely on E2E tests?** They are slow and flaky and they couple teams through a shared environment.
- **What is a component test?** Testing one whole service through its API with other services stubbed.
- **How do you test in production safely?** Canary releases and shadow traffic and feature flags with quick rollback.
- **How do you test event consumers?** Message contracts or a schema registry that blocks incompatible changes.

> **Golden Rule**
> 
> Test each service alone and test every agreement between services. Keep only a few full journeys and let them confirm what smaller tests have already proved.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Core problem | Bugs live in the gaps between services |
| Pyramid | Many small tests and few large ones |
| Unit | Business rules in milliseconds |
| Integration | Real database with Testcontainers |
| Component | One service with stubbed neighbours |
| Contract | Pact with a broker and can-i-deploy |
| Events | Schema registry or message contracts |
| End to end | A few critical journeys only |
| Flakiness | Small random failure rates multiply |
| Environments | Avoid one crowded staging |
| Production | Canary and shadow and flags and synthetics |
| Goal | One team can ship alone |
