# Secret Management

*AI Engineer › AI Agent Development › Deploying AI Agents to Production* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-secret-management-m25

A deployed agent holds keys to models and payment providers and databases and message gateways. An earlier lesson showed how to keep those keys away from the model and out of logs. This lesson looks at the deployment side. Where do keys live and how do they reach a running container. Who may read them and how are they changed without stopping the agent. **Secret management** in deployment means keeping keys in a secret store with versions. Each service may read only the keys it needs. Keys are injected when the container starts and never built into the image. Rotation adds a new version and keeps the old one valid until every worker has moved over. Every read is recorded in an audit log.

![A secret store keeps keys with versions. An access policy says which service reads which key. Keys are injected when the container starts. They are rotated with an overlap. Every read is audited](../images/aad-secret-management-m25/overview.png)

*Keys live in one guarded place.*

This lesson covers secret stores and access per service and safe ways to pass keys to containers. It also covers rotation without downtime. A Python example then rotates a payment key two ways and checks access rules.

---

## 1. Understanding Secret Management

These words describe how deployed systems handle keys.

- **Secret:** A value that grants access such as an API key or database password.
- **Secret store:** A service that keeps secrets encrypted with versions and access rules.
- **Least privilege:** Each service gets only the secrets it truly needs.
- **Injection:** Passing a secret to a container at start time.
- **Rotation:** Replacing a secret with a new value on a schedule or after a leak.
- **Audit log:** A record of who read which secret and when.

> 💡 **Think of It Like This**
> 
> Think of the strong room at an areca nut cooperative in Sirsi. Cash and cheque books sit inside one locked room. Each clerk has a card that opens only the drawers for his own work and every entry is signed in a register.
> 
> When a lock is changed the old key keeps working until every clerk has collected a new one. Only then is the old lock removed.
> 
> **The strong room is the secret store. Each clerk's card is least privilege. Changing the lock with an overlap is rotation without downtime.**

---

## 2. A Real Story: One Key for Everything

Sirsi is a town in Uttara Kannada district of Karnataka. It is a major market for areca nut and spices grown in the forested hills around it.

### 2.1 The Setup

An areca growers cooperative in Sirsi used agents to pay farmers after auctions and to fetch market prices. Manager Ganapati Hegde wanted farmers paid the same day. Developer Shruti Bhat kept one payment key in an env file that was copied into the container image.

### 2.2 What Went Wrong

Staging and production used the same key and so did the price agent which never needed it. A contractor's laptop with a copy of the image was stolen. The key had to be changed at once. Every service read the key only at startup so the old key was cancelled first and then each service was rebuilt and redeployed.

Farmer payouts stopped for most of an afternoon while images were rebuilt. Nobody could say which other services had ever read the key.

![One key sat in an env file inside the image. It was shared by staging and production. It leaked from a contractor laptop. Payouts stopped during rotation](../images/aad-secret-management-m25/leak.png)

*A key in the image travels everywhere the image goes.*

### 2.3 A Secret Store

Shruti moved every key into a managed secret store.

> 💡 **Step by Step**
> 
> - Keys left the image and the repository for good.
> - Staging and production got separate keys.
> - A policy let only the payout agent read the payment key.
> - Containers fetched keys at start and refreshed them every few minutes.
> - Rotation added a new version and revoked the old one later.
> - Each read was written to an audit log.

---

## 3. Getting Secrets Into Containers

There are a few common ways and some are safer than others.

| Method | Safety | Note |
|---|---|---|
| Baked into the image | Unsafe | Anyone with the image has the key |
| Env file in the repository | Unsafe | Leaks with every clone |
| Environment variable set by the platform | Fair | Visible to anyone who can inspect the container and changing it needs a restart |
| Mounted file from the secret store | Good | Can be refreshed without restart |
| Fetched by the app with its own identity | Good | Fine grained access and audit |

Common managed secret stores are AWS Secrets Manager and Google Cloud Secret Manager and Azure Key Vault. HashiCorp Vault is a popular choice for teams that run their own. On Kubernetes a tool such as the External Secrets Operator copies keys from one of these stores into the cluster.

Removing a key from an image later does not make the image safe. Each Dockerfile step is saved as its own layer. A file copied in one step and deleted in the next still sits inside the earlier layer and anyone who pulls the image can extract it. If a build step truly needs a token such as one for a private package index pass it with `RUN --mount=type=secret` so it is never written to a layer.

> **Golden Rule**
> 
> Give every service its own identity and let the secret store decide what it may read. A shared admin key turns one leak into a leak of everything.

---

## 4. Rotation Without Downtime

Most payment and model providers let you keep more than one active key at the same time. Use that to rotate safely.

![Add a new key version. Both keys stay valid. Workers refresh to the new key. Then revoke the old key](../images/aad-secret-management-m25/rotation.png)

*Overlap first and revoke last.*

1. **Add:** Create the new key and store it as a new version.
2. **Overlap:** Keep the old key valid with the provider.
3. **Refresh:** Workers reload keys on a short timer or on a signal.
4. **Confirm:** Check the audit log that every worker read the new version.
5. **Revoke:** Cancel the old key with the provider.

---

## 5. Watching Secret Use

An audit log answers questions during an incident.

- **Who read it:** Which services and people read a key.
- **When:** Reads at odd hours stand out.
- **Denied reads:** A service asking for a key it should not have.
- **Age:** Keys older than the rotation period.

---

## 6. Rotate a Key in Python

This example keeps a payment key in a small secret store with versions and an access policy. Three payout workers cache the key and refresh it every five minutes. At minute 6 a new key is added. One run revokes the old key at once. The other keeps both valid until minute 15. The price agent then tries to read the payment key and is refused.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Minutes are simulated so it runs in an instant.

```python
class SecretStore:
    def __init__(self, policy):
        self.versions = {}
        self.policy = policy
        self.audit = []

    def put(self, name, value):
        self.versions.setdefault(name, []).append(value)

    def read(self, service, name, minute):
        allowed = name in self.policy.get(service, set())
        self.audit.append((minute, service, name, "ok" if allowed else "denied"))
        if not allowed:
            raise PermissionError(f"{service} may not read {name}")
        return self.versions[name][-1]


class PaymentProvider:
    def __init__(self):
        self.valid = set()

    def accepts(self, key):
        return key in self.valid


class Service:
    def __init__(self, name, store, refresh_every):
        self.name = name
        self.store = store
        self.refresh_every = refresh_every
        self.key = None
        self.loaded_at = None

    def key_at(self, minute):
        if self.loaded_at is None or minute - self.loaded_at >= self.refresh_every:
            self.key = self.store.read(self.name, "PAYMENT_KEY", minute)
            self.loaded_at = minute
        return self.key


def simulate(strategy):
    policy = {"payout-agent": {"PAYMENT_KEY"}, "price-agent": {"MARKET_KEY"}}
    store = SecretStore(policy)
    provider = PaymentProvider()
    old = "pay_live_v1"
    store.put("PAYMENT_KEY", old)
    provider.valid.add(old)
    workers = [Service("payout-agent", store, refresh_every=5) for _ in range(3)]
    for i, w in enumerate(workers):
        w.key_at(i)
    failures = 0
    for minute in range(3, 20):
        if minute == 6:
            new = "pay_live_v2"
            store.put("PAYMENT_KEY", new)
            provider.valid.add(new)
            if strategy == "swap":
                provider.valid.discard(old)
        if strategy == "overlap" and minute == 15:
            provider.valid.discard(old)
        for w in workers:
            if not provider.accepts(w.key_at(minute)):
                failures += 1
    return failures, store


def main():
    for strategy in ("swap", "overlap"):
        failures, store = simulate(strategy)
        label = "revoke old key at once" if strategy == "swap" else "keep both keys until all workers refresh"
        print(f"Rotation by {label}: {failures} failed payouts")
    print()
    _, store = simulate("overlap")
    try:
        store.read("price-agent", "PAYMENT_KEY", 20)
    except PermissionError as exc:
        print("Access check:", exc)
    print("Last audit entries:")
    for entry in store.audit[-3:]:
        print("  minute {:>2}  {:<13} {:<12} {}".format(*entry))


main()
```

### 6.2 What You Will See

Save the file as secret_rotation.py and run `python secret_rotation.py`.

```text
Rotation by revoke old key at once: 5 failed payouts
Rotation by keep both keys until all workers refresh: 0 failed payouts

Access check: price-agent may not read PAYMENT_KEY
Last audit entries:
  minute 16  payout-agent  PAYMENT_KEY  ok
  minute 17  payout-agent  PAYMENT_KEY  ok
  minute 20  price-agent   PAYMENT_KEY  denied
```

### 6.3 How the Code Works

1. **SecretStore.** Holds versions and checks the policy and writes the audit log.
2. **PaymentProvider.** Accepts only keys that are currently valid.
3. **Service.key_at.** Reloads the key when the cached copy is old enough.
4. **simulate.** Adds a new key at minute 6 and revokes the old one at once or later.
5. **main.** Compares both strategies and shows a denied read.

Look at the swap run. Workers still held the old cached key after it was cancelled so five payouts failed. With an overlap every worker moved to the new key before the old one was revoked and nothing failed. The audit log shows the price agent was denied the payment key.

### 6.4 Try These Changes Yourself

1. Make workers refresh every ten minutes and find the shortest safe overlap.
2. Give the price agent its own market key and read it.
3. Print every worker that still holds the old key before revoking.

---

## 7. Common Mistakes

These mistakes make leaks bigger and rotation painful.

### 7.1 Mistakes Teams Make

- Keys in images or repositories.
- One key shared across environments.
- Every service allowed to read every key.
- Keys read only at startup.
- Revoking the old key before workers move to the new one.
- No audit of who read what.

> **Golden Rule**
> 
> Rotate keys on a schedule and not only after a leak. A rotation that runs every month is one that works smoothly on the bad day.

---

## 8. Interview Questions

These questions check whether you understand secret management in deployment.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why not put keys in the image? | Anyone with the image can read them. |
| What is least privilege? | Each service reads only the keys it needs. |
| How do you rotate without downtime? | Add the new key and revoke the old one after workers refresh. |
| Why separate staging and production keys? | A staging leak must not expose production. |
| What does an audit log show? | Which service read which secret and when. |
| Why refresh keys while running? | So rotation needs no restart. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Keep keys in a secret store and never in images.
- Separate keys per environment.
- Allow each service only its own keys.
- Rotate with an overlap.
- Audit every read.

### 9.2 What Comes Next

Building and checking and shipping should happen the same way every time. The next lesson **CI/CD for Agent Applications** covers automated pipelines.

