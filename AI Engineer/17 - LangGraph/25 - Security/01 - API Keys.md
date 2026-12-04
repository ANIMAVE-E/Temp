# API Keys

*AI Engineer › LangGraph › Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/api-keys-2

Module 23's Authentication topic covered checking who is calling this course's own API endpoints. API Keys covers a different secret. It is the LLM provider's own API key for OpenAI or Anthropic that this service holds and must protect. Anyone who steals it can run up charges on your account and use your rate limits. The damage is not limited to this service's endpoints.

These are two separate keys with two separate purposes. Mixing them up or protecting one while neglecting the other is a common security gap. This lesson opens Module 25 on Security and every deployment option from Module 24 needs the ideas here.

![API Keys the LLM provider own key never the client-facing key from Module 23](../images/api-keys-2/1786094200605-153424790.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer accidentally committed their OpenAI API key into a public GitHub repository while building a LangGraph prototype. Automated scanners run by attackers watch public commits all the time. Within hours someone was using the key and an unexpected bill built up before the key was revoked. The fix was simple. They revoked the key and created a new one and moved it to an environment variable. The incident still cost real money and a day of cleanup.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A leaked LLM provider key lets anyone make calls billed straight to the account holder. That is a more direct financial risk than a leaked client facing key for your own service.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Protecting the LLM provider's own API key separately from Module 23's client facing authentication key stops other people from running up charges on your account.

---

## 2. Core Concepts

### 2.1 Two distinct keys two distinct purposes

Module 23's API key decides who is allowed to call this service's own endpoints. The provider API key which is this topic's focus is what this service uses to prove itself to OpenAI or Anthropic. Your users should never see or need the provider key. They talk to your service and your service talks to the provider.

### 2.2 Never in source code ever

The provider API key must never appear in committed source code which was the mistake in this topic's real-life example. Load it from an environment variable or a secrets manager. It must also never reach a browser or a mobile app bundle because anyone can open those files and read the key. Calls to the model always go through your backend.

### 2.3 Scoped minimal-permission keys

Providers let you limit what a key can do. OpenAI keys belong to a project and can be given restricted permissions and the project can have a monthly budget. Anthropic keys belong to a workspace that can have its own spend limit. Use a separate key for each environment and each service such as development staging and production so a leak affects only one of them and is easy to trace.

### 2.4 Rotation as a routine practice

Rotation means creating a new key deploying it and then revoking the old one. Do it on a schedule and immediately when a leak is suspected. Removing a leaked key from git history is not enough. Once a key has been pushed publicly assume it is compromised and revoke it.

| Key | Purpose | Who holds it |
|---|---|---|
| Module 23's API key | Verifies who may call this service's endpoints | Your clients |
| Provider API key this topic | Verifies this service to OpenAI or Anthropic | Only your backend |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow protecting the provider API key**
> 
> - Create a provider API key in the provider's dashboard for one project and one environment.
> - Store it in an environment variable or a secrets manager and add .env to .gitignore.
> - Load it at runtime and fail at startup if it is missing.
> - Set a budget or spend limit on the project or workspace.
> - Rotate it on a schedule and revoke it immediately if a leak is suspected.

![A client using Module 23 API key to verify to this service versus this service using a provider API key to verify to OpenAI](../images/api-keys-2/1786094202737-275147018.png)

---

## 4. Architecture & System Design

### 4.1 Two separate trust boundaries

Module 23's key sits at the boundary between an external client and this service. The provider key sits at a separate boundary between this service and the LLM provider. Only the backend crosses the second boundary so the provider key never needs to leave the server.

---

## 5. Examples

### 5.1 A simple example

Loading a provider API key from a .env file during development with python-dotenv. The script prints only the last four characters so the key never ends up in logs.

```python
import os

from dotenv import load_dotenv

load_dotenv()

api_key = os.environ.get("OPENAI_API_KEY")
if not api_key:
    raise RuntimeError("OPENAI_API_KEY is not set")

print(f"Loaded OpenAI key ending in ...{api_key[-4:]}")
```

### 5.2 A slightly bigger example

Catching a leaked key before it is committed with a pre-commit hook that runs gitleaks. Run pre-commit install once and the scan runs on every git commit. Run pre-commit autoupdate to move to the latest gitleaks release.

```yaml
repos:
  - repo: https://github.com/gitleaks/gitleaks
    rev: v8.18.0
    hooks:
      - id: gitleaks
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A common setup in companies looks like this. A secret scanning step runs in the CI pipeline and GitHub push protection is turned on for the repository. When a developer leaves a provider key in a configuration file the push is blocked before the key ever reaches the remote. That stops the incident from this topic's real-life example before it can happen.

---

## 6. Code Implementation

Loading a provider API key from an environment variable and failing clearly if it is missing. ChatOpenAI also reads OPENAI_API_KEY on its own but the explicit check gives a clear error at startup instead of a confusing one on the first request.

```python
import os

from langchain_openai import ChatOpenAI

api_key = os.environ.get("OPENAI_API_KEY")
if not api_key:
    raise RuntimeError("OPENAI_API_KEY is not set")

model = ChatOpenAI(model="gpt-5-mini", api_key=api_key)
```

---

## 7. Libraries & Ecosystem

- python-dotenv for loading environment variables from a local .env file during development.
- gitleaks TruffleHog or git-secrets for scanning a repository for committed API keys.
- GitHub secret scanning and push protection which block known key formats on push. Providers such as OpenAI also work with GitHub to disable keys found in public repositories but you should not count on that.
- Secret Management the next topic which covers dedicated tools for storing this key more safely than a plain environment variable.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Prevents the direct financial risk of a leaked provider key which is exactly this topic's real-life example.
- Restricted keys and spend limits shrink the damage from any single leaked credential.
- Routine rotation limits how long a compromised key stays usable.

### 8.2 Limitations

- A plain environment variable can still be read by anyone with access to the server or the deployment settings. Secret Management the next topic addresses this.
- Rotation needs coordinated updates in every environment that uses the key.
- Environment variables can leak through crash reports or debug pages that print the whole environment.

### 8.3 Alternatives to consider

For a team that needs central storage access auditing and automatic rotation beyond a plain environment variable Secret Management the next topic covers dedicated tooling for that.

---

## 9. Best Practices

- Never commit a provider API key to source code and keep .env in .gitignore.
- Never ship the provider key in frontend or mobile code. Route model calls through your backend.
- Use one key per service and environment and set a budget or spend limit on each project.
- Add automated secret scanning to the CI pipeline and turn on push protection.

---

## 10. Real Company Usage

Every production LangGraph deployment holds at least one provider API key. Teams protect it with the same care as a database password.

Teams commonly add secret scanning to CI and turn on push protection to catch the kind of accidental commit described in this topic's real-life example.

Keeping Module 23's client facing key and this topic's provider key clearly separate in code and in documentation stops a team from securing one while forgetting the other.

---

## 11. Hands-on Project

Here is a script with a correct provider API key setup. It fails loudly when the key is missing instead of carrying on with a broken configuration.

```python
import os

from langchain_openai import ChatOpenAI


def get_model() -> ChatOpenAI:
    api_key = os.environ.get("OPENAI_API_KEY")
    if not api_key:
        raise RuntimeError(
            "OPENAI_API_KEY is not set. Export it in your shell or put it in a .env file "
            "that is listed in .gitignore. Never hardcode it in source code."
        )
    return ChatOpenAI(model="gpt-5-mini", api_key=api_key)


if __name__ == "__main__":
    model = get_model()
    response = model.invoke("Say hello in one word")
    print(response.content)
```

Run it once without the variable set. The last line of the error shows exactly what is wrong.

```text
RuntimeError: OPENAI_API_KEY is not set. Export it in your shell or put it in a .env file that is listed in .gitignore. Never hardcode it in source code.
```

Then set the variable and run it again. The model replies with a one word greeting which confirms the safe loading pattern works end to end.

---

## 12. Production Tips & Debugging

- Fail loudly at startup if a required provider API key is missing as the hands-on script does.
- Never log the full key. Log only the last four characters when you need to know which key is loaded.
- If a key leaks revoke it first and then create a new one. Check the provider's usage page for calls you did not make.
- Move to Secret Management the next topic once a team needs central storage and rotation beyond environment variables.

> **Common mistake**
> 
> Pasting a provider API key into a configuration file for convenience during local development and then forgetting to remove it before pushing to a shared or public repository. That is exactly the incident from this topic's real-life example.

---

## 13. Summary

Protecting the LLM provider's own API key separately from Module 23's client facing authentication key stops other people from running up charges on your account.

- The provider key must never appear in committed source code or in frontend code. Load it from an environment variable or secrets manager.
- Restricted keys spend limits and routine rotation all limit the damage from a leaked key.
- The next topic Secret Management covers dedicated tooling for storing this and other secrets more safely than a plain environment variable.

