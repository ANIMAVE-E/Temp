# Git in Microservices

*Git › 18: System Design + Git*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/git-in-microservices

Microservices deploy independently, so their repositories usually are too. The interesting question is what happens to the things they share.

---

## 1. A Repository per Service

![Independent service repositories with shared contracts](../images/git-in-microservices/1785586812985-75807517.png)

```bash
github.com/company/service-payments
github.com/company/service-orders
github.com/company/contracts        # shared API schemas
```

Each service gets its own history, pipeline, version and permissions. That matches how they are deployed, which is the point.

---

## 2. The Shared Contract Problem

```bash
# contracts repository, versioned
openapi/orders-v1.yaml
proto/payments.proto
```

Two services that talk to each other agree on a schema. Putting that schema in its own versioned repository is what stops them drifting apart silently.

---

## 3. A Real-Life Analogy

Separate companies with a signed interface agreement.

Each runs itself however it likes. The agreement is the only thing both must honour, and changing it is a negotiation.

---

## 4. Changes That Span Services

```bash
# 1. add the new field to the contract, backwards compatible
# 2. deploy the producer
# 3. deploy the consumer
# 4. remove the old field, a release later
```

You cannot deploy several services atomically. Every cross service change has to be backwards compatible for at least one step.

---

## 5. Shared Libraries

```bash
# published, versioned packages
"@company/logging": "^2.1.0"
```

Copying a utility into every service means fixing a bug five times. Publishing it means five upgrade pull requests. Both are worse than they sound and versioning is usually the lesser evil.

---

## 6. Templating New Services

```bash
gh repo create service-billing --template company/service-template
```

Twenty services with twenty different CI configurations is a maintenance problem. A template repository keeps new ones consistent from the start.

---

## 7. Consider a Monorepo Anyway

Independent deployment does not require independent repositories. Several large organisations run hundreds of services out of one repository, and it makes cross cutting changes much easier.

The trade is repository tooling against coordination overhead. Neither answer is wrong.

---

