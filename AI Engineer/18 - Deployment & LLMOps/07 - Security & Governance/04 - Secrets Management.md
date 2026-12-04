# Secrets Management in MCP

*AI Engineer › Deployment & LLMOps › Security & Governance* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/secrets-management

Earlier lessons covered API keys and OAuth tokens. Both are secrets and both are only as safe as the place they are kept. This lesson covers secrets management the practice of storing and delivering and rotating credentials so they never sit in source code or logs.

![A raw secret being encrypted into a vault then read by a server at runtime](../images/secrets-management/1785830694659-263655105.png)

*This is exactly what secrets management does: it keeps a raw secret encrypted at rest and only exposes it to a server that is actually authorized to read it.*

---

## 1. Introduction

### 1.1 What is it?

Secrets management is the practice of keeping credentials such as API keys and database passwords and OAuth client secrets and signing keys in one protected place. Code receives them only at runtime. Every read is controlled and recorded. Each secret can be replaced (rotated) without changing code.

### 1.2 Why does it exist?

Leaked credentials are one of the most common starting points for breaches. A key pasted into code ends up in Git history and in every clone and fork and CI log of that repository. Deleting the line later does not remove it from history. Secrets management exists so that the key never enters the code in the first place and so that a leaked key can be replaced in minutes.

### 1.3 Why should you learn it?

Every MCP server holds some secret. A local stdio server needs the API key of the service it wraps. A remote server needs its database password and the keys to check OAuth tokens and the tokens it uses to call upstream APIs. Handling these well is a basic production skill and a common interview topic.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A house key left under the doormat is easy to find and use but it is also easy for the wrong person to find. A locked safe with a combination known only to authorized people is the far safer equivalent and that is what a secrets vault provides for credentials.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A database password committed to a public GitHub repository can be found by automated scanners within minutes. Attackers run bots that watch public commits for exactly this. Removing the commit afterwards is not enough because the secret is already copied. The only fix is to rotate the password. Secrets management prevents the leak by keeping credentials out of source code entirely.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> API keys and OAuth tokens from earlier lessons are only as safe as the storage protecting them. A perfect OAuth flow means nothing if the client secret sits in a config file that everyone can read. Secrets management is what keeps those credentials safe once they exist.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Secret | Any value that grants access such as an API key or password or token or private key |
| Secrets manager | A service that stores secrets encrypted and controls and logs who can read them |
| Environment variable | A value given to a process when it starts. The usual way to pass a secret to an app without hardcoding it |
| Rotation | Replacing a secret with a new value and retiring the old one |
| Dynamic secret | A credential created on demand for one client with a short lease that expires on its own |
| Secret scanning | Automatic search of code and commits for strings that look like credentials |

### 3.2 Fundamental principles

A secret hardcoded in source code is visible to anyone with repository access and stays in Git history forever. A secret kept in a secrets manager stays encrypted. Only identities with permission can read it and every read is logged.

![A secret hardcoded in source code compared with a secret stored in a secrets vault](../images/secrets-management/1785830696519-569296363.png)

*This comparison is exactly why hardcoding is considered a serious mistake: it turns a private credential into something visible to anyone who can read the code.*

### 3.3 Important components

- The secrets store keeps values encrypted at rest. Managed services usually encrypt with keys held in a key management service (KMS).
- The access policy decides which service or role may read which secret. A server should only be able to read the secrets it actually uses.
- The delivery path gets the secret into the running process. This is usually an environment variable set by the platform or a read through the store's SDK at startup.
- Rotation replaces a secret on a schedule or after a suspected leak without a code change.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - An operator stores the secret in the secrets manager and never in the repository.
> - The store encrypts it at rest and records which roles may read it.
> - When the server starts the platform injects the secret as an environment variable or the server reads it through the store's SDK using its own cloud identity.
> - The server keeps the value in memory only. It never writes it to disk or logs or error messages.

### 4.2 Internal processing

Notice the chicken and egg problem in step 3. The server needs a credential to read from the secrets manager. Managed platforms solve it with workload identity. An AWS IAM role or a Google service account or an Azure managed identity is attached to the machine or container so the server can read its secrets with no stored password at all.

![A developer storing a secret in a vault the vault encrypting it and a server fetching the secret at startup](../images/secrets-management/1785830697949-714691090.png)

*This flow is exactly the standard secrets management pattern keeping the credential encrypted at rest and only exposed to a server that actually needs it.*

### 4.3 Data flow

Rotation should not break running servers. A safe rotation creates the new secret first and lets both old and new values work for an overlap window. Servers pick up the new value through a restart or a cache refresh. Only then is the old value revoked. Revoking first and updating later causes an outage.

![An old secret being revoked while a new secret is issued during rotation](../images/secrets-management/1785830699406-880598518.png)

*This rotation pattern is exactly what limits how long a leaked or compromised secret stays useful to an attacker.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A server asks the secrets manager for a secret using its workload identity. The store checks its access policy and returns the decrypted value over TLS. The read is written to the store's audit log.

![A server requesting a secret from a vault that returns it decrypted over TLS](../images/secrets-management/1785830700939-723697297.png)

*This end-to-end view is exactly how secrets management fits within the broader authentication and security architecture covered throughout this module.*

### 5.2 Component interaction

- API keys and OAuth covered earlier in this module produce the secrets that this lesson protects.
- In the MCP track the next lesson covers permission management which decides what an authenticated identity may do.
- The secure communication lesson later in this module covers protecting secrets while they travel and not only while they are stored.

### 5.3 Scalability considerations

If every request reads from the secrets manager the store becomes a bottleneck and a single point of failure. Most managed stores also charge per API call. Read secrets once at startup or cache them in memory with a time limit so a rotation is still picked up.

### 5.4 Where it fits in production

For local stdio MCP servers the client passes secrets as environment variables. In Claude Desktop for example each server entry in claude_desktop_config.json has an env block. The MCP specification says stdio servers should take credentials from the environment. Remote MCP servers in production read their secrets from a managed store through workload identity.

---

## 6. Examples

### 6.1 Beginner example

Reading a secret from an environment variable and refusing to start if it is missing. Failing fast at startup is much better than failing on the first user request.

```python
import os
import sys

def require_secret(name):
    value = os.environ.get(name)
    if not value:
        sys.exit(f"Missing required secret {name}. Set it in the environment before starting.")
    return value

os.environ["WEATHER_API_KEY"] = "wk_live_8f3a91c2d4e5"

api_key = require_secret("WEATHER_API_KEY")
print("Loaded WEATHER_API_KEY ending in", api_key[-4:])
print("Key length:", len(api_key))

try:
    require_secret("DATABASE_URL")
except SystemExit as error:
    print("Startup stopped:", error)
```

```text
Loaded WEATHER_API_KEY ending in d4e5
Key length: 20
Startup stopped: Missing required secret DATABASE_URL. Set it in the environment before starting.
```

The line that sets os.environ only stands in for the shell or the platform. In real use you run export WEATHER_API_KEY=... or let the deploy platform set it. Printing only the last four characters is a safe way to confirm which key is loaded.

### 6.2 Intermediate example

Caching a secret with a time limit so a rotation is picked up. The fake vault counts its reads so you can see the cache at work.

```python
class FakeVault:
    def __init__(self):
        self.versions = {"PAYMENTS_KEY": ["key-v1"]}
        self.reads = 0

    def read(self, name):
        self.reads += 1
        return self.versions[name][-1]

    def rotate(self, name, new_value):
        self.versions[name].append(new_value)


class SecretCache:
    def __init__(self, vault, ttl_seconds):
        self.vault = vault
        self.ttl = ttl_seconds
        self.cache = {}

    def get(self, name, now):
        value, fetched_at = self.cache.get(name, (None, None))
        if value is None or now - fetched_at >= self.ttl:
            value = self.vault.read(name)
            self.cache[name] = (value, now)
        return value

    def invalidate(self, name):
        self.cache.pop(name, None)


vault = FakeVault()
cache = SecretCache(vault, ttl_seconds=300)

print("t=0    ", cache.get("PAYMENTS_KEY", now=0))
print("t=60   ", cache.get("PAYMENTS_KEY", now=60))
vault.rotate("PAYMENTS_KEY", "key-v2")
print("t=120  ", cache.get("PAYMENTS_KEY", now=120), "(still cached)")
print("t=300  ", cache.get("PAYMENTS_KEY", now=300), "(ttl expired so refetched)")
vault.rotate("PAYMENTS_KEY", "key-v3")
cache.invalidate("PAYMENTS_KEY")
print("t=310  ", cache.get("PAYMENTS_KEY", now=310), "(401 from upstream so cache dropped)")
print("vault reads:", vault.reads)
```

```text
t=0     key-v1
t=60    key-v1
t=120   key-v1 (still cached)
t=300   key-v2 (ttl expired so refetched)
t=310   key-v3 (401 from upstream so cache dropped)
vault reads: 3
```

Five lookups needed only three vault reads. The cache also shows why rotation needs an overlap window. Between t=120 and t=300 the server still used key-v1 after key-v2 existed. Dropping the cache when the upstream API returns 401 is a useful extra safety net.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A remote MCP server on AWS keeps its upstream API key in AWS Secrets Manager. The ECS task role is the only identity allowed to read it. The value is injected as an environment variable when the task starts. A rotation Lambda creates a new key every ninety days and the old key stays valid until the next deployment finishes.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small MCP server that loads its API key with pydantic-settings. SecretStr hides the value whenever the settings object is printed. A logging filter replaces the key with [REDACTED] in case it slips into a log line.

```python
import asyncio
import logging
import os

from mcp import Client
from mcp.server.mcpserver import MCPServer
from pydantic import SecretStr
from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    weather_api_key: SecretStr
    weather_base_url: str = "https://api.weather.example.in"


class RedactSecrets(logging.Filter):
    def __init__(self, secrets):
        super().__init__()
        self.secrets = [s for s in secrets if s]

    def filter(self, record):
        message = record.getMessage()
        for secret in self.secrets:
            message = message.replace(secret, "[REDACTED]")
        record.msg, record.args = message, None
        return True


os.environ.setdefault("WEATHER_API_KEY", "wk_live_8f3a91c2d4e5")
settings = Settings()

logging.basicConfig(level=logging.INFO, format="%(levelname)s %(message)s")
log = logging.getLogger("weather")
log.addFilter(RedactSecrets([settings.weather_api_key.get_secret_value()]))

mcp = MCPServer("weather")


@mcp.tool()
def forecast(city: str) -> str:
    key = settings.weather_api_key.get_secret_value()
    url = f"{settings.weather_base_url}/v1/forecast?city={city}&key={key}"
    log.info("calling %s", url)
    return f"{city}: 31 C and humid"


async def main():
    print("settings repr:", settings)
    async with Client(mcp) as client:
        result = await client.call_tool("forecast", {"city": "Chennai"})
        print("tool result:", result.content[0].text)


if __name__ == "__main__":
    asyncio.run(main())
```

### 7.2 Code explanation

- Settings reads WEATHER_API_KEY from the environment because pydantic-settings matches field names to environment variables without caring about case. A missing key raises a validation error at startup.
- SecretStr prints as ********** so the key does not leak through print or a traceback. get_secret_value() is the one explicit place where the real value is read.
- RedactSecrets is a logging filter that replaces any known secret in a log message. Here the URL contains the key yet the log shows [REDACTED].
- os.environ.setdefault only makes the demo runnable. Remove it in real code so a missing key stops the server.
- Running the file prints the following.

```text
settings repr: weather_api_key=SecretStr('**********') weather_base_url='https://api.weather.example.in'
INFO calling https://api.weather.example.in/v1/forecast?city=Chennai&key=[REDACTED]
tool result: Chennai: 31 C and humid
```

### 7.3 Best coding practices

- Never hardcode a secret in source code even in a quick test. Keep .env files in .gitignore and commit only a .env.example with empty values.
- Fail at startup when a required secret is missing.
- Wrap secrets in a type like SecretStr so they cannot be printed by accident.
- Use a managed secrets store in production rather than a homemade one.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Managed stores: AWS Secrets Manager and Google Secret Manager and Azure Key Vault.
- HashiCorp Vault and its open source fork OpenBao for self hosted setups and dynamic database credentials.
- pydantic-settings and python-dotenv for loading configuration and secrets in Python apps.
- Kubernetes Secrets. They are only base64 encoded by default so turn on encryption at rest or sync them from a real secrets manager.

### 8.2 Frameworks

Deployment platforms such as GitHub Actions and Kubernetes and AWS ECS can inject secrets from a store into the process environment at deploy time. The External Secrets Operator syncs secrets from a cloud store into Kubernetes.

### 8.3 Tools

Secret scanners such as gitleaks and TruffleHog and detect-secrets find credentials in code and Git history. GitHub secret scanning with push protection blocks many known key formats before the push is accepted. Run a scanner in a pre-commit hook and in CI.

### 8.4 When to use each

Use your cloud's managed store when everything runs on one cloud. Use Vault or OpenBao when you span several clouds or need dynamic short lived credentials. Use plain environment variables for local development and local stdio MCP servers.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Keeping secrets out of code removes the most common source of credential leaks.
- Central rotation lets you replace a compromised key quickly without a code change.
- Access logs on the store show exactly which service read which secret and when.

### 9.2 Drawbacks

- The secrets store becomes a critical dependency. If it is down servers may fail to start.
- Setting up access policies and workload identity and rotation takes real effort.

### 9.3 Trade-offs

Secrets management adds some operational work in return for a large drop in leak risk and a fast way to recover when a leak does happen.

### 9.4 Common mistakes

- Hardcoding a secret in a temporary or test change that later gets committed.
- Deleting a leaked key from the latest commit but not rotating it. It is still in Git history.
- Printing the settings object or the full request URL in logs and exposing the key.
- Never rotating so one leaked credential works for years.

---

## 10. Best Practices

### 10.1 Industry standards

The OWASP Secrets Management Cheat Sheet and the twelve factor app guidance on config both say the same thing. Keep secrets out of code and give them to the app through its environment or a dedicated store. Grant each service access only to its own secrets.

### 10.2 Optimization techniques

Read secrets once at startup or cache them in memory with a time limit of a few minutes rather than calling the store on every request.

### 10.3 Performance recommendations

Keep secret reads off the hot request path. A slow or rate limited secrets store should only ever delay startup and never a user request.

---

## 11. Real Company Usage

### 11.1 Where it shows up in practice

- AWS Secrets Manager and Google Secret Manager and Azure Key Vault are the managed stores of the three big clouds. AWS Secrets Manager can rotate secrets automatically with a Lambda function.
- HashiCorp Vault popularised dynamic secrets. It can create a database user for one service with a short lease and delete it when the lease ends.
- GitHub secret scanning works with partner services such as AWS and OpenAI. When a recognised key is pushed to a public repository the partner is notified and can revoke it.
- MCP clients such as Claude Desktop pass secrets to local stdio servers through an env block in their config file.

### 11.2 Production architecture

A typical production system keeps every credential in a managed store. Each service reads only its own secrets through workload identity. Values reach the process at startup and rotation runs on a schedule with an overlap window. Secret scanning runs in CI to catch mistakes early.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an MCP server that loads its API key safely and never leaks it through print or logs.

### 12.2 Step-by-step implementation

1. Create a Settings class with pydantic-settings and a SecretStr field for the key.
2. Add a logging filter that redacts the key and check that a log line containing the key shows [REDACTED].
3. Add a cached getter with a time limit and simulate a rotation to see when the new value is picked up.
4. Start the server without the environment variable and confirm it refuses to start with a clear message.

### 12.3 Production-ready approach

A production ready approach loads secrets from a managed store with workload identity. It keeps them in SecretStr fields and redacts them from logs. It rotates them with an overlap window and runs gitleaks or GitHub push protection on every commit.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is caching a secret forever. After rotation the old value is revoked and the server starts failing with 401 errors until someone restarts it.

### 13.2 Debugging techniques

When authentication fails right after a rotation check which version of the secret the running process holds. Compare the last four characters with the current value in the store. Then check whether the old value was revoked before every instance reloaded.

### 13.3 Monitoring

Watch the store's access logs for reads from unexpected identities and for failed reads. Alert on secrets that have not been rotated within their planned period.

### 13.4 Logging

Log that a secret was loaded and which version or last four characters but never the full value. Remember that exception messages and request URLs and debug dumps can contain secrets too.

### 13.5 Security

Give each service access to only the secrets it needs. Encrypt secrets at rest and rotate them on a schedule. Treat any secret that reached a repository or a log as leaked and rotate it at once.

### 13.6 Cost optimization

Managed stores usually charge per secret per month and per API call. Caching reads in memory keeps the call count and the bill low.

---

## 14. Summary

### 14.1 Key takeaways

- Secrets belong in a secrets store or the environment and never in source code.
- Rotation with an overlap window limits how long a leaked secret is useful without causing outages.
- Fail fast when a secret is missing and never let one reach a log.

### 14.2 Important points to remember

- Use workload identity so services read secrets without a stored master password.
- Cache with a time limit so rotation is picked up.
- In the MCP track the next lesson covers permission management which controls what an identity may do.

### 14.3 Quick revision

Secrets management keeps credentials encrypted in a dedicated store and hands them to processes at runtime. Access is limited per service and logged. Secrets are rotated with an overlap window and kept out of code and logs.

