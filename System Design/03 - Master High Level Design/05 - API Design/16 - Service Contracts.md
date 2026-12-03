# Service Contracts

*Master High Level Design › API Design*

Source: https://algorithmxlr8.io/hld/service-contracts

A microfinance lender in Bhagalpur gives small loans to women running dairy and tailoring businesses across Bihar. Its loan app calls an internal credit service which wraps the credit bureau. The credit service returns a score and the loan app decides whether to approve.

One month the credit team cleaned up their API. For applicants with no credit history they used to return status 200 with an empty score. Now they returned status 404 because the record was not found. Their tests passed. The loan team's tests also passed because they used a mock that still returned the old answer. In production the loan app treated every 404 as a failure and rejected the application. Over two days about 1,100 first time borrowers were turned away before a field officer in Purnia noticed the pattern.

Both teams had done their own work correctly. What failed was the **service contract** between them. It was never written down so nobody could check it. The lender now writes contracts first and runs **consumer driven contract tests** in CI. A change like the 404 now fails the credit team's build before it can be deployed.

![The loan app tests against a mock and records a contract file of what it expects which goes to a contract broker and the credit service CI replays the contract and if it passes it is safe to deploy and if it fails the deploy is blocked](../images/service-contracts/overview.png)

*The consumer's expectations become a test that the provider must pass*

This topic explains **service contracts**. You will learn what a contract contains and why contracts break silently. You will also learn the difference between contract first and code first design and which changes are breaking. Finally you will see how consumer driven contract tests and deprecation policies keep many teams moving safely.

---

## 1. What a Service Contract Is

A service contract is the promise a provider makes to its consumers. It is much more than a list of URLs.

![A service contract has four layers which are syntax for endpoints and fields and types and semantics for what null means and which status codes appear and quality for latency target and rate limits and timeouts and lifecycle for version and deprecation notice and sunset date](../images/service-contracts/layers.png)

*A contract covers shape and meaning and quality and lifecycle*

| Layer | Question It Answers | Usually Written In |
|---|---|---|
| Syntax | What does a valid request and response look like? | OpenAPI or Protobuf or AsyncAPI |
| Semantics | What does each field and status code mean? | Descriptions and examples in the spec |
| Quality | How fast and how often can I call it? | SLO documents and rate limit headers |
| Lifecycle | How long will this version live? | Versioning and deprecation policy |

The Bhagalpur bug was a semantic change. The syntax still allowed a 404 response but its meaning changed from not found as an error to not found as a normal outcome. Good contracts describe these meanings in plain words with examples.

> 💡 **Think of a Tailor and a Shop**
> 
> A clothes shop sends cut cloth to a tailor every week. They agree on simple rules. Measurements are in inches. Labels go inside the collar. A missing size means the standard medium.
> 
> One week the shop starts writing measurements in centimetres without telling the tailor. Every shirt comes back the wrong size. Nobody was careless. The unwritten rule simply changed on one side.
> 
> **The rules between the shop and the tailor are the service contract. Writing them down and checking them every week stops silent surprises.**

---

## 2. Why Contracts Break Silently

In a system with many services each team tests mostly on its own.

| Cause | What Happens |
|---|---|
| Mocks drift | Consumer tests use a fake provider that no longer matches reality |
| Provider tests check only the provider | Nobody checks what consumers actually rely on |
| Unwritten meaning | A status code or null value changes meaning |
| Hidden consumers | A team the provider does not know about depends on a field |
| Full journey tests are slow | Teams skip them or run them only before big releases |

The gap sits exactly between two teams. Unit tests on either side cannot see it. Contracts and contract tests are built to cover that gap.

---

## 3. Contract First or Code First

There are two ways to produce a contract.

| Approach | How It Works | Strengths | Weaknesses |
|---|---|---|---|
| Contract first | Write the OpenAPI or Protobuf file and review it before coding | Consumers can start early and design gets real review | Needs discipline to keep code in step |
| Code first | Write the code and generate the spec from annotations | Fast for small teams | The spec reflects accidents in the code |

Contract first works best when several teams or outside partners consume the API. The spec is reviewed like code and both sides generate clients and server stubs from it. The **OpenAPI and API Documentation Standards** topic explains how to write such specs.

### 3.1 Contracts for Events

Message based systems need contracts too. AsyncAPI describes topics and message shapes in the same spirit as OpenAPI. A schema registry checks every new message version. The **Schema Registry and Schema Evolution** topic covers event contracts in depth.

---

## 4. Breaking and Non-Breaking Changes

A change is breaking if any existing consumer could fail because of it.

| Change | Breaking? | Why |
|---|---|---|
| Add an optional response field | No | Tolerant consumers ignore unknown fields |
| Add an optional request field | No | Old callers simply do not send it |
| Add a required request field | Yes | Old callers do not send it |
| Remove or rename a response field | Yes | Consumers reading it fail |
| Change a field type | Yes | Parsing fails or values change |
| Change a status code meaning | Yes | Error handling takes the wrong path |
| Tighten validation | Yes | Requests that worked yesterday are rejected |
| Add a new enum value | Maybe | Strict consumers may crash on an unknown value |

### 4.1 The Tolerant Reader

Consumers can make many changes safe by reading tolerantly. Ignore fields you do not use. Treat unknown enum values as a safe default such as other. Do not fail when a new optional field appears. This idea follows Postel's law which says be conservative in what you send and liberal in what you accept.

---

## 5. Consumer Driven Contract Testing

In consumer driven contracts each consumer writes down exactly what it needs. The provider must keep all of those needs working.

1. The loan app writes a test against a mock credit service. The test records each request and the response it expects.
2. The recording becomes a contract file and is published to a contract broker.
3. The credit service CI downloads every consumer contract and replays the requests against the real service.
4. If any expected response no longer matches the build fails.
5. Before deploying the provider asks the broker whether every consumer contract passes for this version.

Pact is the most widely used tool for the job. Its broker answers the question of whether a version can be deployed. Spring Cloud Contract offers a similar flow for Java teams.

### 5.1 Contract Tests and End-to-End Tests

| Aspect | Contract Tests | End-to-End Tests |
|---|---|---|
| What they check | The agreement between two services | A full user journey |
| Speed | Seconds | Minutes to hours |
| Environment | Each service alone | All services deployed together |
| Failure points to | The exact field or status that broke | Somewhere in the journey |
| Best use | Every pull request | A few critical journeys |

Contract tests do not replace journey tests. They let teams run far fewer of them. The **Microservices Testing** topic places both in the testing pyramid.

---

## 6. Automated Checks in CI

Machines can catch many breaking changes before people review them.

- **OpenAPI diff tools:** tools such as oasdiff compare the new spec with the old one and flag removed fields or new required parameters.
- **Buf breaking:** checks Protobuf files for changed field numbers and removed fields.
- **Schema registry checks:** reject incompatible event schemas.
- **Contract broker checks:** block a deploy if any consumer contract fails.
- **Linting rules:** enforce naming and error formats across all APIs.

Put these checks in the provider's pipeline. The team that makes the change should see the failure first.

---

## 7. Versioning and Deprecation

Sometimes a breaking change is truly needed. The contract should say how it will happen.

![A proposed change is checked for whether it breaks an existing consumer and if not it is merged and the updated spec is published and if it does break the team asks whether it can be made additive and if yes adds the new field and keeps the old one otherwise it releases a new version and sunsets the old one after notice](../images/service-contracts/change.png)

*Prefer additive changes and version only when there is no other way*

- **Prefer additive changes:** add a new field such as score status instead of changing the meaning of an old one.
- **Announce deprecation:** mark old fields and endpoints as deprecated in the spec.
- **Give notice:** internal APIs often give 30 to 90 days and public APIs often give 6 to 12 months.
- **Send headers:** the Sunset header from RFC 8594 tells clients the date an endpoint will stop working.
- **Measure usage:** log which consumers still call old versions and contact them directly.

The **API Versioning Strategies** topic compares URL versions and header versions and dated versions.

---

## 8. Non-Functional Terms

A contract should also promise how the service behaves under load.

| Term | Example |
|---|---|
| Latency target | 99 percent of calls under 300 ms |
| Availability target | 99.9 percent per month |
| Rate limit | 50 requests a second per consumer |
| Timeouts | Consumers should time out after 2 seconds |
| Idempotency | Requests with the same key are applied once |
| Pagination limits | At most 100 items per page |

These terms let consumers set sensible timeouts and retries. The topic on SLOs and SLIs and SLAs explains how such targets are measured.

---

## 9. A Worked Example

Here is the Bhagalpur lender after the change.

> 💡 **Dry Run**
> 
> - **Services:** 14 internal services and 3 external partner APIs.
> - **Before:** no written contracts. The 404 change rejected about 1,100 first time borrowers over two days.
> - **Contract first:** every API now has an OpenAPI file reviewed by provider and consumer teams.
> - **Semantics:** the spec says that no history returns 200 with score status no history and score empty.
> - **Consumer contracts:** the loan app and the collections app each publish Pact contracts for the credit service.
> - **Provider CI:** runs 46 consumer interactions in about 40 seconds.
> - **Diff check:** oasdiff blocks removed fields and new required parameters.
> - **Caught in six months:** 9 breaking changes stopped in CI including another status code change.
> - **Deprecation:** internal endpoints get 60 days notice and a Sunset header.
> - **Result:** no contract related incident since the change and end to end test time fell from 50 minutes to 12.

| Measure | No Contracts | Contracts and Contract Tests |
|---|---|---|
| Breaking changes reaching production | Several a quarter | None in six months |
| Borrowers wrongly rejected | About 1,100 in one incident | None |
| End to end test suite | About 50 minutes | About 12 minutes |
| Time to find who uses a field | Days of asking around | One broker query |

---

## 10. Real World Examples

Many organisations treat contracts as seriously as code.

| Example | Practice |
|---|---|
| Stripe | Dated API versions so each account stays on the contract it signed up with |
| Google API Improvement Proposals | Published rules for what counts as a breaking change |
| Pact users in banking and retail | Consumer driven contracts across hundreds of services |
| Buf users | Breaking change checks for Protobuf on every pull request |
| GitHub | Announces API deprecations with notice periods and change logs |

---

## 11. Common Mistakes

These mistakes let contracts break quietly.

- **Unwritten contracts:** nothing can be checked.
- **Specs that only list fields:** meaning and status codes are left out.
- **Hand written mocks:** they drift away from the real provider.
- **Strict readers:** consumers crash on harmless new fields.
- **Changing meaning in place:** add a new field instead.
- **No deprecation plan:** old versions live forever or vanish without warning.
- **Checks only in the consumer pipeline:** the provider never sees the failure.

---

## 12. Questions Interviewers Ask

Service contracts come up in microservices and API design rounds.

- **What is a service contract?** The promise a provider makes about syntax and meaning and quality and lifecycle.
- **Contract first or code first?** Contract first when several teams or partners consume the API.
- **What is a breaking change?** Any change that can make an existing consumer fail.
- **Is adding a field safe?** Adding an optional response field is safe for tolerant readers.
- **What are consumer driven contracts?** Consumers record expectations and the provider replays them in CI.
- **Do contract tests remove the need for journey tests?** No. They reduce how many you need.
- **How do you retire an old version?** Deprecate and notify and send a Sunset header and track usage.
- **Which tools help?** OpenAPI and AsyncAPI and Pact and oasdiff and Buf.

> **Golden Rule**
> 
> Write the contract before the code and include what each status and field means. Let consumers record their expectations and make the provider's build fail when it breaks them.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Contract | Syntax plus semantics plus quality plus lifecycle |
| Silent breaks | Mocks drift and meaning changes |
| Contract first | Review the spec before code |
| Events | AsyncAPI and a schema registry |
| Safe change | Add optional fields |
| Breaking change | Remove or rename or retype or new meaning |
| Tolerant reader | Ignore unknown fields |
| Consumer driven | Consumers record and providers replay |
| Pact | Most used contract testing tool |
| CI checks | oasdiff and Buf and broker checks |
| Deprecation | Notice and Sunset header and usage tracking |
| Quality terms | Latency and limits and timeouts |
