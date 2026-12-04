# API Keys

*AI Engineer › Prompting & APIs › LLM APIs Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/api-keys

The previous lesson explained authentication and showed that almost every LLM provider identifies you through an API key. This lesson goes deeper into the key itself. You will learn how to create one and store it and rotate it and what to do when one leaks.

![A long random string presented on every request with the server verifying and allowing access](../images/api-keys/1785830379592-357164066.png)

*This is exactly what an API key is: a long random string presented as proof of identity on every single request.*

---

## 1. Introduction

### 1.1 What is it?

An LLM API key is a long secret string issued by a provider such as OpenAI or Anthropic or Google. You send it with every request and the provider uses it to find your account and project. Typical keys look like sk-proj-... for OpenAI and sk-ant-... for Anthropic and AIza... for the Gemini Developer API.

The key is a bearer secret. The provider does not check who is holding it. Anyone who has the string can make requests and the bill goes to the key's owner.

### 1.2 Why does it exist?

Keys give developers a simple way to call an API from a script or a server without a browser login flow. You paste one value into an environment variable and your code works. Providers can also attach limits and permissions and usage reports to each key or to the project it belongs to.

### 1.3 Why should you learn it?

Leaked LLM keys are one of the most common and expensive mistakes in AI projects. Bots scan public GitHub repositories for keys within minutes of a push. Knowing how to store and scope and rotate keys protects both your money and your users' data.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A hotel key card opens your room without the door checking your identity. Whoever holds the card gets in. If you lose it the front desk deactivates it and gives you a new one. An API key works the same way. Possession is enough and the fix for a lost key is to revoke it and issue a new one.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A college team in Bengaluru built a resume reviewer for a hackathon and pushed the code to a public GitHub repository with the key inside a config file. The next morning the provider dashboard showed thousands of requests they never made. They had used one key for everything so revoking it also broke their demo an hour before judging.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Separate keys per project and environment and a simple rotation habit would have limited that damage to one key and kept the demo running. Good key handling is a small amount of discipline that prevents a large bill.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| API key | A long secret string that identifies your account or project to the provider |
| Project or workspace | A container in the provider console that groups keys and usage and limits |
| Restricted key | A key allowed to call only some endpoints or with read only access |
| Environment variable | A value set outside your code such as OPENAI_API_KEY that your program reads at runtime |
| Secrets manager | A service such as AWS Secrets Manager that stores secrets encrypted and controls who can read them |
| Key rotation | Replacing an old key with a new one and then revoking the old key |
| Revocation | Disabling a key so every request using it gets 401 |

### 3.2 Fundamental principles

The provider generates the key and shows it to you once. Most consoles never display the full key again so you must copy it into safe storage straight away. From then on the key is a shared secret between you and the provider.

![A server generating a long random key and giving it to the authorized client](../images/api-keys/1785830381347-499282704.png)

*This generation step is exactly how an API key relationship begins before the key is ever actually used for authentication.*

Three rules follow. Keep the key out of source code. Keep it out of anything that runs on a user's device. Give each project and environment its own key so one leak or one revocation affects only one place.

### 3.3 Important components

- The provider console where keys are created and named and scoped and revoked.
- Local storage for development such as a .env file listed in .gitignore.
- Production storage such as a secrets manager or the environment variables of your hosting platform.
- Usage dashboards and spending limits that show what each key or project is costing.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Create a project for your app in the provider console.
> - Create a key inside it with a clear name such as resume-reviewer-dev and copy it once.
> - Save it in a .env file for local work and in a secrets manager for production.
> - Your code reads the environment variable and the SDK sends the key in the right header.
> - Rotate the key on a schedule and revoke it immediately if it ever leaks.

### 4.2 Internal processing

The key should travel in a request header. Most LLM SDKs do this for you. Some APIs such as Gemini also accept the key as a key query parameter in the URL. Avoid that. URLs end up in server logs and browser history and proxy logs where the key can be read in plain text.

![The Authorization header as where a key gets sent compared with a query parameter as less secure](../images/api-keys/1785830382917-554932316.png)

*This distinction is exactly why the Authorization header is the recommended standard practice for transmitting an API key securely.*

### 4.3 Data flow

Rotation replaces a key without downtime. Create the new key while the old one still works. Deploy the new key to every service. Check that traffic on the old key has stopped in the usage dashboard. Only then revoke the old key. A leaked key stops working the moment it is revoked.

![An old key rotating into a new key with the old key revoked](../images/api-keys/1785830384484-264708840.png)

*This rotation practice is exactly what limits the damage a leaked or compromised API key can cause over time.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

At runtime the flow is short. Your backend reads the key from its environment and the SDK adds it to the request header. The provider gateway looks it up and attaches your project and limits before the model runs.

![A client sending an API key in a header and a server looking up and verifying the key](../images/api-keys/1785830385988-338196827.png)

*This end-to-end view is exactly how API key authentication fits within the broader client-server request flow covered throughout this course.*

### 5.2 Component interaction

- The previous lesson Authentication explained which header each provider expects the key in.
- The next lesson Rate Limiting shows how providers cap requests and tokens per minute for each project or organisation.
- Quotas later in this module cover spending limits and monthly caps that protect you if a key is misused.

### 5.3 Scalability considerations

A small project can live with one key per environment. A larger team should create one key per service so usage and cost can be tracked per service and a single key can be rotated without touching the others. Some teams put an internal LLM gateway such as LiteLLM Proxy in front of the providers. The gateway holds the real provider keys and hands each team its own virtual key with its own budget.

### 5.4 Where it fits in production

In production the key is injected at deploy time from a secrets manager or the hosting platform's secret settings. It is never baked into a Docker image or committed to Git. Only the backend reads it.

---

## 6. Examples

### 6.1 Beginner example

For local development keep the key in a .env file and load it with python-dotenv.

```bash
OPENAI_API_KEY=sk-proj-your-real-key-here
```

```python
from dotenv import load_dotenv
from openai import OpenAI

load_dotenv()

client = OpenAI()
response = client.responses.create(model="gpt-5-mini", input="Give one tip for keeping API keys safe")
print(response.output_text)
```

load_dotenv copies the values from .env into the environment and OpenAI() then finds OPENAI_API_KEY on its own. Add .env to .gitignore before the first commit. This call needs a real key and network access so no output is shown.

### 6.2 Intermediate example

This simulation shows zero downtime rotation. Two servers use the old key. A new key is created and rolled out one server at a time and the old key is revoked only at the end.

```python
class FakeProvider:
    def __init__(self):
        self.active = {"key-old"}

    def create_key(self, name):
        self.active.add(name)
        return name

    def revoke(self, name):
        self.active.discard(name)

    def call(self, key):
        return 200 if key in self.active else 401


provider = FakeProvider()
servers = {"server-a": "key-old", "server-b": "key-old"}


def health():
    return {name: provider.call(key) for name, key in servers.items()}


print("1 before rotation:", health())
new_key = provider.create_key("key-new")
servers["server-a"] = new_key
print("2 one server updated:", health())
servers["server-b"] = new_key
print("3 all servers updated:", health())
provider.revoke("key-old")
print("4 old key revoked:", health())
print("5 old key now gets:", provider.call("key-old"))
```

Output:

```text
1 before rotation: {'server-a': 200, 'server-b': 200}
2 one server updated: {'server-a': 200, 'server-b': 200}
3 all servers updated: {'server-a': 200, 'server-b': 200}
4 old key revoked: {'server-a': 200, 'server-b': 200}
5 old key now gets: 401
```

Every health check returns 200 during the rotation. Only after both servers use the new key is the old one revoked so it now gets 401. If you revoked first and deployed later your app would fail for every user in between.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production AI app keeps separate projects for development and staging and production in the provider console. Each service has its own key stored in a secrets manager. Keys are rotated every few months and any key that shows up in a commit or a log is revoked within minutes. Spending limits on each project cap the damage if something slips through.

---

## 7. Code Implementation

### 7.1 Complete implementation

Many 401 errors come from simple copy mistakes. This checker catches the common ones before your app makes a single call. It runs without network access.

```python
EXPECTED_PREFIX = {
    "OPENAI_API_KEY": "sk-",
    "ANTHROPIC_API_KEY": "sk-ant-",
    "GEMINI_API_KEY": "AIza",
}


def mask(value):
    return value[:7] + "****" if len(value) > 11 else "****"


def check_key(name, value):
    if not value:
        return "missing. Set it in your environment or .env file"
    if value != value.strip() or value[0] in "\"'":
        return "has spaces or quotes around it. Remove them"
    if name == "OPENAI_API_KEY" and value.startswith("sk-ant-"):
        return "is an Anthropic key. It will get 401 from OpenAI"
    if not value.startswith(EXPECTED_PREFIX[name]):
        return f"does not start with {EXPECTED_PREFIX[name]}. Check you copied the right key"
    if "your" in value.lower() or "xxxx" in value.lower():
        return "is still a placeholder"
    return f"looks fine ({mask(value)})"


if __name__ == "__main__":
    samples = {
        "OPENAI_API_KEY": "sk-ant-api03-copied-from-the-wrong-console",
        "ANTHROPIC_API_KEY": " sk-ant-api03-trailing-space-key ",
        "GEMINI_API_KEY": "AIzaSyDemoKeyForThisLessonOnly123456789",
    }
    for name, value in samples.items():
        print(name, check_key(name, value))
    print("OPENAI_API_KEY", check_key("OPENAI_API_KEY", ""))
```

Output:

```text
OPENAI_API_KEY is an Anthropic key. It will get 401 from OpenAI
ANTHROPIC_API_KEY has spaces or quotes around it. Remove them
GEMINI_API_KEY looks fine (AIzaSyD****)
OPENAI_API_KEY missing. Set it in your environment or .env file
```

### 7.2 Code explanation

- EXPECTED_PREFIX holds the usual starting characters of each provider's keys. Anthropic keys also start with sk- so the code checks for sk-ant- inside OPENAI_API_KEY first.
- check_key reports a missing key and stray spaces or quotes and a key from the wrong provider and leftover placeholders.
- mask shows only the first seven characters so the checker can run at app startup without printing the secret.
- In a real app call check_key on os.environ values at startup and stop with a clear message if anything is wrong.

### 7.3 Best coding practices

- Read keys from environment variables. Never write a real key in code or notebooks.
- Add .env to .gitignore and commit a .env.example with placeholder values instead.
- Fail fast at startup if a required key is missing.
- If your own product issues API keys to customers store only a hash of each key like a password and show the full key once at creation.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- python-dotenv loads a .env file into environment variables for local development.
- The official openai and anthropic and google-genai SDKs read their keys from standard environment variables.
- Cloud secret stores such as AWS Secrets Manager and Google Secret Manager and Azure Key Vault hold production keys.

### 8.2 Frameworks

Settings libraries such as pydantic-settings read keys from the environment into a typed settings object and can mark them as SecretStr so they are hidden when printed or logged.

### 8.3 Tools

GitHub secret scanning and gitleaks and trufflehog detect keys in commits. Run one as a pre-commit hook so a key is caught before it ever leaves your laptop.

### 8.4 When to use each

Use a .env file only on your own machine. Use your hosting platform's secret settings or a secrets manager for anything deployed. Use an internal gateway with virtual keys when many teams share one provider account.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Keys are the simplest way to start calling an LLM API.
- Per project keys make cost and usage easy to track.
- A single key can be revoked in seconds without affecting others.

### 9.2 Drawbacks

- A leaked key works for anyone until you revoke it.
- Provider API keys usually do not expire on their own so rotation has to be a deliberate habit.
- Keys cannot safely be used from browsers or mobile apps.

### 9.3 Trade-offs

Keys trade security for simplicity. For most backend apps that trade is fine as long as keys stay server side and are scoped and rotated. When you need short lived credentials use cloud identity on Vertex AI or Azure or Bedrock instead.

### 9.4 Common mistakes

- Committing a key in code or a notebook output or a .env file.
- Putting the key in frontend JavaScript or a mobile app bundle.
- Sharing one key across development and production and every teammate.
- Revoking the old key before every service has the new one.
- Passing the key in a URL query parameter where logs capture it.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is one key per service and environment and storage in a secrets manager and rotation on a schedule plus immediate revocation on any leak. Spending limits and budget alerts are set on every project.

### 10.2 Optimization techniques

Automate rotation where you can. A small script or scheduled job can create the new key and update the secret and redeploy and then remind a human to revoke the old key after checking the dashboard.

### 10.3 Performance recommendations

Read the key once at startup and build one SDK client that you reuse. Fetching the secret from a secrets manager on every request adds latency and cost.

---

## 11. Real Company Usage

### 11.1 Google

Gemini API keys created in Google AI Studio belong to a Google Cloud project. In the Cloud console you can restrict a key so it can call only the Generative Language API.

### 11.2 OpenAI

OpenAI keys live inside projects. A key can be given all permissions or restricted or read only access. Service account keys belong to the project rather than a person so they keep working when someone leaves the team.

### 11.3 Meta

Meta's open Llama models are offered by many hosts such as Groq and Together AI. Each host issues its own API keys and many expose an OpenAI compatible API so switching hosts mainly means changing the base URL and the key.

### 11.4 Anthropic

Anthropic keys are created in the Claude Console inside workspaces. Each workspace can have its own spend and rate limits so a key in a test workspace cannot use up production capacity.

### 11.5 Amazon

Amazon Bedrock offers short term API keys that expire after a few hours and long term keys tied to an IAM user. AWS recommends short term keys or normal IAM credentials for production.

### 11.6 Microsoft

Every Azure OpenAI resource has two keys called KEY1 and KEY2. You can move your apps to KEY2 and regenerate KEY1 which makes rotation possible with no downtime.

### 11.7 Production architecture

A typical production setup stores each provider key in a secrets manager and injects it into the backend at deploy time. Keys are scoped per service and environment with spending limits and usage alerts. A documented rotation runbook makes a leak a ten minute fix rather than an outage.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Set up a small Python project that loads its LLM key safely and checks it at startup and can rotate keys without downtime.

### 12.2 Step-by-step implementation

1. Create a project and a key named for this app in the provider console.
2. Create .env with the key and add .env to .gitignore. Commit a .env.example with a placeholder.
3. Load the key with python-dotenv and run the check_key function from section 7 at startup.
4. Install gitleaks or enable GitHub secret scanning and try committing a fake key to see it caught.
5. Practise a rotation. Create a second key and switch the app to it and confirm requests work and then revoke the first key.

### 12.3 Production-ready approach

A production ready version reads the key from a secrets manager and uses pydantic-settings with SecretStr. It has spending limits on the project and an alert on any 401 from the provider plus a written runbook for leaks.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A frequent bug is a key that works locally but fails after deploy because the variable was set in a local .env file and never added to the server. Another is a key copied with a trailing newline or quotes which the provider treats as a different key.

### 13.2 Debugging techniques

On a 401 print the variable name and its masked prefix and length. Compare the prefix with the provider you are calling. Check that the project the key belongs to still exists and the key has not been revoked or restricted from that endpoint.

### 13.3 Monitoring

Watch the usage dashboard for each key or project. A sudden spike at an odd hour or traffic from a model you never use is a strong sign that a key has leaked.

### 13.4 Logging

Never log the key. Log the key's name or masked prefix and the request ID instead so you can trace usage without exposing the secret.

### 13.5 Security

If a key leaks revoke it first and investigate later. Removing it from Git history does not help because it may already be copied. Then create a new key and redeploy and check the usage logs for what the attacker did.

### 13.6 Cost optimization

Set a monthly budget and alert thresholds on every project. A leaked key with no limit can burn through a large amount in a single night.

---

## 14. Summary

### 14.1 Key takeaways

- An LLM API key is a bearer secret that bills every request to its owner.
- Keep keys in environment variables or a secrets manager and never in code or client apps.
- Use separate keys per project and environment and service.
- Rotate by creating and deploying the new key first and revoking the old key last.

### 14.2 Important points to remember

- Send keys in headers and never in URLs.
- Revoke a leaked key immediately and set spending limits on every project.
- The next lesson covers rate limiting and how providers cap requests and tokens per minute.

### 14.3 Quick revision

An API key identifies your project to an LLM provider and whoever holds it can spend your money. Store it outside code and keep it server side and scope it per environment. Rotate with the new key first and the old key revoked last. The next lesson covers rate limiting.

