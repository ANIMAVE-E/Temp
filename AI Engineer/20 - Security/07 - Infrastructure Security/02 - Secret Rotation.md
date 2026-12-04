# Secret Rotation

*AI Engineer › Security › Infrastructure Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/security/secret-rotation

Environment Variables covered in the previous lesson delivered a secret to a running application. This lesson covers Secret Rotation regularly replacing that delivered secret with a genuinely new one limiting the damage of any leak nobody has discovered yet.

![A secret that has sat unchanged for a very long risky time secret rotation regularly replacing that secret with a genuinely fresh one any undiscovered leaked copy of an old secret becomes useless automatically](../images/secret-rotation/1785977563967-392506455.png)

*This is exactly what secret rotation provides: regularly replacing a secret so any undiscovered leaked copy automatically becomes useless.*

---

## 1. Introduction

### 1.1 What is it?

Secret Rotation means replacing a secret such as a database password or an API key or a signing key with a new value and then turning the old value off. It is done on a schedule and also right away whenever a leak is suspected. Done well the apps that use the secret keep working through the switch.

### 1.2 Why does it exist?

Environment Variables covered in the previous lesson delivered a secret to an application. Secrets leak in quiet ways through old logs and laptops and ex employees and backups and copied config. If a secret never changes a leak from two years ago still works today. Rotation puts an expiry date on every leak including the ones nobody has found yet.

### 1.3 Why should you learn it?

AI apps hold many machine secrets such as model provider keys and vector database tokens and webhook signing keys. Each one can run up a large bill or expose user data if abused. Knowing how to swap them without downtime is a core production skill and it is what auditors ask about first.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A company that regularly changes its building access codes limits how long a lost or copied code stays useful to whoever obtained it even if the loss was never actually reported. Secret rotation gives a digital secret that same regular protective refresh.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team discovered a database credential had been accidentally exposed months earlier in an old log file and since they never rotated secrets that same old credential was still fully valid and dangerous. Regular rotation would have already made that old leak harmless.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Environment Variables covered in the previous lesson deliver a secret once. Secret Rotation is needed because that same secret staying valid forever means any undiscovered leak stays dangerous forever too.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Rotation | Replacing a secret with a new value and retiring the old one |
| Revocation | Turning a secret off immediately because it is known or suspected to be leaked |
| Rotation schedule | A defined regular interval for replacing a secret such as every 30 or 90 days |
| Grace period | A short window where both old and new secrets remain valid so apps can switch |
| Retirement | Fully invalidating an old secret once every user of it has switched |
| Key ID (kid) | A label sent with a signed token that says which signing key to use for verification |
| Dynamic secret | A credential created on demand with a short lease that expires by itself |

### 3.2 Fundamental principles

Rotation works only if the switch is safe. So there must be a moment when both secrets work. The new secret is created and tested first. Apps then move to it. Only after that is the old one retired. If anything fails before the last step the old secret still works and nothing breaks. Better still is a credential so short lived that it never needs manual rotation such as temporary cloud credentials from a role.

![Environment Variables covered in the previous lesson delivering a secret to an application compared with Secret Rotation regularly replacing that delivered secret with a new fresh one](../images/secret-rotation/1785977565819-450454540.png)

*This comparison shows exactly how secret rotation applies directly to every secret delivered through environment variables.*

### 3.3 Important components

- A secret store with versions such as CURRENT and PENDING and PREVIOUS.
- A rotation job that creates and sets and tests and finishes the new secret.
- Systems that accept two secrets at once during the grace period.
- Apps that re read the secret from the store instead of holding it forever.
- Monitoring that confirms the old secret is no longer used before it is retired.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Create: generate a new secret and store it as a pending version.
> - Set: register the new secret with the target system such as the database or the provider while the old one still works.
> - Test: log in or call the API with the pending secret.
> - Finish: mark the new secret as current. Apps pick it up on their next read.
> - Retire: after the grace period and once logs show no use of the old secret turn it off.

### 4.2 Internal processing

Inside a secret manager every secret has versions with labels. AWS Secrets Manager for example uses AWSCURRENT and AWSPENDING and AWSPREVIOUS and its rotation Lambda runs four steps named createSecret and setSecret and testSecret and finishSecret. Apps always ask for the current label so moving the label is the moment of switch. The previous version stays around so a rollback is possible.

![A secret gets issued and starts being used across production systems a defined rotation schedule triggering generating a genuinely new replacement secret checking if all systems successfully switch over to the new secret before the old one gets retired the old secret getting safely retired rendering any leaked copy useless if yes a system still using the old secret breaking unexpectedly during rotation if no](../images/secret-rotation/1785977567337-584662260.png)

*This flow is exactly the practical process behind regularly replacing a secret while keeping every system working smoothly.*

### 4.3 Data flow

Data flows from the rotation job to the target system and the secret store. Apps read from the store with a short cache so they see the new value within minutes. For databases a common pattern is two users that take turns. While app_user_a is active the job changes the password of app_user_b and then switches the app to b. This avoids any moment when a live password changes under a running connection pool.

![Why secret rotation matters even for a secret that seems perfectly safe including a secret potentially already being leaked without anyone currently knowing limiting the window of real damage from any undiscovered past leak and applying directly to every secret delivered through Environment Variables covered in the previous lesson](../images/secret-rotation/1785977569132-684199129.png)

*Recognizing these benefits together is exactly why secret rotation matters as an ongoing discipline not a reaction to a known leak.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A scheduler such as a cloud rotation feature or a cron job triggers the rotation function. The function talks to the secret store and the target system. Apps read secrets at start and refresh them on a timer or on an authentication failure. Alerts fire if rotation fails or if the retired secret is still being used.

![A rotation schedule triggering automatically at a defined regular interval a new secret getting generated and distributed to every system that needs it systems switching over to the new secret while the old one remains briefly valid the old secret getting fully retired closing any window a past leak could have exploited](../images/secret-rotation/1785977570897-462349808.png)

*This end-to-end view is exactly how secret rotation automatically closes the risk window of any undiscovered past leak.*

### 5.2 Component interaction

- Scheduler to rotation function: start a rotation on schedule or on demand after a leak.
- Rotation function to target system: add the new credential and later remove the old one.
- Rotation function to secret store: write the pending version and move the current label.
- Apps to secret store: read the current version and refresh it regularly.
- Logs to rotation function: confirm the old credential has stopped being used before retirement.

### 5.3 Scalability considerations

Manual rotation does not scale past a handful of secrets. Automate it per secret type and keep an inventory of every secret with its owner and last rotation date. Short lived credentials such as IAM roles and Vault dynamic secrets scale best because there is nothing to rotate by hand.

### 5.4 Where it fits in production

Rotation lives in the secret manager or a small job next to it. The application side only needs to read secrets from the store and refresh them. It should also retry once with a fresh secret after an authentication error.

---

## 6. Examples

### 6.1 Beginner example

An API you run can rotate customer keys without breaking them. Store only a hash of each key with an expiry. When a new key is issued shorten the old key's expiry to a grace period of seven days.

```python
import hashlib
import secrets

def fingerprint(key):
    return hashlib.sha256(key.encode()).hexdigest()

valid_keys = {}

def issue_key(now, lifetime_days):
    key = "sk_live_" + secrets.token_urlsafe(24)
    valid_keys[fingerprint(key)] = now + lifetime_days
    return key

def is_valid(key, now):
    expires = valid_keys.get(fingerprint(key))
    return expires is not None and now < expires

day = 0
old_key = issue_key(day, lifetime_days=90)

day = 80
new_key = issue_key(day, lifetime_days=90)
valid_keys[fingerprint(old_key)] = day + 7
print("Day 80  old:", is_valid(old_key, day), "new:", is_valid(new_key, day))

day = 88
print("Day 88  old:", is_valid(old_key, day), "new:", is_valid(new_key, day))

```

Output:

```text
Day 80  old: True new: True
Day 88  old: False new: True

```

### 6.2 Intermediate example

Signing keys rotate with a key ID. New tokens are signed with the new key and carry its kid. Old tokens still verify with the old key until it is removed. This is how JWT signing keys are rotated in JWKS endpoints.

```python
import hashlib
import hmac
import secrets

signing_keys = {"k1": secrets.token_bytes(32)}
current_kid = "k1"

def sign(message):
    tag = hmac.new(signing_keys[current_kid], message.encode(), hashlib.sha256).hexdigest()
    return {"kid": current_kid, "message": message, "tag": tag}

def verify(token):
    key = signing_keys.get(token["kid"])
    if key is None:
        return False
    expected = hmac.new(key, token["message"].encode(), hashlib.sha256).hexdigest()
    return hmac.compare_digest(expected, token["tag"])

old_token = sign("user=42")

signing_keys["k2"] = secrets.token_bytes(32)
current_kid = "k2"
new_token = sign("user=42")
print("After rotation  old token:", verify(old_token), "new token:", verify(new_token), "new kid:", new_token["kid"])

del signing_keys["k1"]
print("After retiring k1  old token:", verify(old_token), "new token:", verify(new_token))

```

Output:

```text
After rotation  old token: True new token: True new kid: k2
After retiring k1  old token: False new token: True

```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In late 2023 attackers broke into Okta's support system and took files that held customer session tokens. Okta revoked those tokens. Cloudflare later found that an attacker had used credentials exposed through that breach that had not been rotated and it then rotated more than five thousand production credentials. One missed rotation was enough for the attacker to get in.

---

## 7. Code Implementation

### 7.1 Complete implementation

This simulation follows the four step rotation used by AWS Secrets Manager. The secret store and database are small in memory classes so the code runs anywhere.

```python
import secrets

class FakeDatabase:
    def __init__(self, password):
        self.accepted = {password}

    def set_password(self, new_password, keep_old):
        if not keep_old:
            self.accepted.clear()
        self.accepted.add(new_password)

    def retire(self, password):
        self.accepted.discard(password)

    def login(self, password):
        return password in self.accepted

class SecretStore:
    def __init__(self, value):
        self.versions = {"CURRENT": value}

    def get(self, label="CURRENT"):
        return self.versions.get(label)

def rotate(store, db):
    store.versions["PENDING"] = secrets.token_urlsafe(24)
    print("1 create: new version stored as PENDING")
    db.set_password(store.get("PENDING"), keep_old=True)
    print("2 set: database accepts old and new")
    if not db.login(store.get("PENDING")):
        raise RuntimeError("new secret failed, CURRENT left unchanged")
    print("3 test: login with PENDING works")
    store.versions["PREVIOUS"] = store.versions["CURRENT"]
    store.versions["CURRENT"] = store.versions.pop("PENDING")
    print("4 finish: PENDING promoted to CURRENT")

if __name__ == "__main__":
    first = secrets.token_urlsafe(24)
    db = FakeDatabase(first)
    store = SecretStore(first)
    app_cached_secret = store.get()

    rotate(store, db)
    print("App with cached old secret still works:", db.login(app_cached_secret))
    app_cached_secret = store.get()
    print("App refreshed and uses new secret:", db.login(app_cached_secret))

    db.retire(store.get("PREVIOUS"))
    print("Old secret after retirement:", db.login(store.get("PREVIOUS")))

```

Output:

```text
1 create: new version stored as PENDING
2 set: database accepts old and new
3 test: login with PENDING works
4 finish: PENDING promoted to CURRENT
App with cached old secret still works: True
App refreshed and uses new secret: True
Old secret after retirement: False

```

### 7.2 Code explanation

- FakeDatabase can accept two passwords at once which gives the grace period.
- rotate creates a PENDING version then sets it on the database while keeping the old one then tests it and only then promotes it to CURRENT.
- If the test fails the function raises before promotion so CURRENT still points at a working secret.
- The app with a cached old secret keeps working until it refreshes which shows why retirement must wait.
- Retiring PREVIOUS at the end makes any leaked copy of the old secret useless.

### 7.3 Best coding practices

- Never print or log the secret value even in a rotation script. Log the version ID instead.
- Test the new secret before promoting it.
- Retire the old secret only after logs show nothing still uses it.
- Make apps refresh secrets on a timer and after an authentication failure.
- Prefer short lived credentials over long lived ones that need rotation.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- AWS Secrets Manager with managed rotation for RDS and custom rotation Lambdas.
- HashiCorp Vault dynamic secrets that create database users with a lease and remove them when it ends.
- Google Cloud Secret Manager rotation schedules that send Pub/Sub notifications to your rotation code.
- Azure Key Vault rotation policies for keys and near expiry events for secrets.

### 8.2 Frameworks

Cloud IAM roles and workload identity give apps temporary credentials that expire on their own within hours. Kubernetes can update mounted secret files without a restart. These remove most manual rotation work.

### 8.3 Tools

Secret scanners such as gitleaks and GitHub secret scanning tell you which secret leaked so you can rotate it at once. Cloud audit logs such as CloudTrail show whether an old key is still being used before you retire it.

### 8.4 When to use each

Use scheduled rotation for long lived secrets you cannot avoid such as third party API keys. Use immediate revocation and rotation when a leak is suspected. Use dynamic or role based credentials wherever the platform supports them.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Puts a time limit on every leak including ones nobody has found.
- Makes emergency rotation after a known leak a routine task instead of a panic.
- Removes access that former staff or old laptops still hold.
- Satisfies audit and compliance requirements for credential lifetime.

### 9.2 Drawbacks

- Manual rotation is easy to forget or delay without automation.
- A poorly coordinated rotation can break a system still using the old secret.
- Some third party providers do not support two active keys which forces a short outage or careful timing.
- Very frequent rotation adds load and more chances for failure.

### 9.3 Trade-offs

Secret rotation trades some coordination effort for meaningful ongoing protection against undiscovered leaks.

### 9.4 Common mistakes

- Never rotating secrets at all.
- Changing a secret in place with no grace period so running apps fail at once.
- Rotating the secret but forgetting a cron job or a second service that still has the old value.
- Printing the new secret in rotation logs.
- Forcing users to change their own passwords on a schedule which NIST now advises against. Rotation is for machine secrets and for passwords after a known compromise.

---

## 10. Best Practices

### 10.1 Industry standards

The OWASP Secrets Management Cheat Sheet recommends automated rotation and short lived secrets. NIST SP 800-63B advises against forced periodic changes of user passwords but still requires a change when compromise is suspected. PCI DSS asks for cryptographic keys to be changed at the end of their defined period.

### 10.2 Optimization techniques

Use the two user pattern for databases and the key ID pattern for signing keys. Both give a clean grace period.

### 10.3 Performance recommendations

Cache secrets in the app for a few minutes rather than reading the store on every request. Refresh early and retry once on an authentication error so a rotation never shows up as user facing errors.

---

## 11. Real Company Usage

### 11.1 AWS Secrets Manager

AWS Secrets Manager offers managed rotation for Amazon RDS and other databases and runs custom rotation through Lambda functions with the four step model.

### 11.2 HashiCorp Vault

HashiCorp Vault issues dynamic database credentials with a lease. When the lease ends Vault deletes the user so there is nothing to rotate by hand.

### 11.3 Stripe

Stripe lets you roll an API key and keep the old one working for a chosen time so you can deploy the new key before the old one stops.

### 11.4 GitHub

GitHub supports expiry dates on personal access tokens and warns users before a token expires.

### 11.5 Google Cloud

Google Cloud Secret Manager stores a rotation schedule on a secret and sends a notification when rotation is due so your own function performs it.

### 11.6 Kubernetes

Kubernetes updates secrets mounted as files in running pods after a short delay. Secrets passed as environment variables need a pod restart to change.

### 11.7 Production architecture

A typical production architecture automates secret rotation on a defined schedule with a brief grace period ensuring smooth transitions.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a rotation job for the OpenAI or vector database key of a small LLM app.

### 12.2 Step-by-step implementation

1. Store the key in a secret manager or a JSON file standing in for one with CURRENT and PREVIOUS versions.
2. Make the app read the key through a helper that caches it for five minutes.
3. Write a rotate function that creates and tests a new key before promoting it.
4. Add a retry that refreshes the key once after a 401.
5. Retire the old key only after a test run shows no requests use it.
6. Log only version IDs and never the key.

### 12.3 Production-ready approach

A production-ready approach automates rotation on a defined schedule through a secrets management platform with a grace period ensuring smooth safe transitions.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an app that reads the secret once at startup and never again. It keeps working until the old secret is retired and then fails. Another is a rotation job that changes the database password but fails to save the new value in the store which locks everyone out.

### 13.2 Debugging techniques

When a failure follows a rotation check which version each service is using and when it last refreshed. Compare the time of the first error with the retirement time. Roll back by moving the CURRENT label to PREVIOUS if needed.

### 13.3 Monitoring

Monitor rotation events and confirm every dependent system successfully picks up new secrets on schedule.

### 13.4 Logging

Log rotation events including timing and affected systems without ever logging the secret value itself.

### 13.5 Security

Secret Rotation connects to Environment Variables covered in the previous lesson and Secrets Management covered earlier in the MCP and LangGraph tracks. Rotation is also the first step of incident response whenever a secret appears in a log or a repository.

### 13.6 Cost optimization

Automated rotation prevents the potentially severe cost of an undiscovered leaked credential remaining valid indefinitely.

---

## 14. Summary

### 14.1 Key takeaways

- Secret Rotation regularly replaces a secret with a genuinely new one.
- A secret could already be leaked without anyone currently knowing.
- It applies directly to every secret delivered through Environment Variables covered in the previous lesson.

### 14.2 Important points to remember

- Automate rotation on a defined regular schedule.
- Use a brief grace period to avoid breaking dependent systems.
- The next lesson covers Dependency Security protecting against vulnerabilities in third-party code your project relies on.

### 14.3 Quick revision

Secret Rotation regularly replaces a secret with a genuinely new one limiting the damage of any leak nobody has discovered yet. The next lesson covers Dependency Security protecting against vulnerabilities in third-party code your project relies on.

