# Release Strategy for Microservices

*Git › 18: System Design + Git*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/release-strategy-for-microservices

The point of microservices is that each one ships on its own schedule. That only works if the interfaces between them are handled carefully.

---

## 1. Independent Releases

![A service releasing independently behind a versioned contract](../images/release-strategy-for-microservices/1785586812988-839431525.png)

```bash
# each service has its own tags and its own pipeline
git tag -a payments-v2.1.0
git tag -a orders-v1.8.3
```

If two services must be released together, they are one service with extra network calls between them.

---

## 2. Backwards Compatible Changes Only

```json
// adding a field is safe
{ "id": 1, "name": "x", "email": "y" }

// removing or renaming one is not
{ "id": 1, "fullName": "x" }
```

You cannot deploy the producer and every consumer at the same instant. Every change has to work with the old version running alongside it.

---

## 3. A Real-Life Analogy

Changing a form that other departments already have printed copies of.

Adding an optional box is fine. Renaming a field means every copy in circulation becomes wrong, so you support both for a while.

---

## 4. Expand Then Contract

```bash
# 1. add the new field, keep the old one
# 2. deploy the producer
# 3. move consumers to the new field
# 4. remove the old field, a release later
```

Four deploys where one would have done, and every step is safe and reversible. This is the pattern for any interface change, including databases.

---

## 5. Contract Testing

```bash
npx pact-broker publish
# the consumer's expectations are tested against the producer
```

Contract tests catch a breaking change before it is deployed rather than in production. On a system with more than a handful of services they pay for themselves quickly.

---

## 6. Version the API

```bash
/api/v1/orders
/api/v2/orders

Accept: application/vnd.company.v2+json
```

An explicit version lets old and new consumers coexist. Removing v1 becomes a scheduled piece of work rather than a surprise.

---

## 7. Know What Is Running

```bash
gh api repos/:owner/:repo/deployments
curl https://payments.internal/version
```

With thirty services, nobody remembers what is deployed where. A version endpoint and a deployment record are what make an incident tractable.

---

