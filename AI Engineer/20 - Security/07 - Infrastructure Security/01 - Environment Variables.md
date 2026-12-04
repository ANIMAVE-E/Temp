# Environment Variables

*AI Engineer › Security › Infrastructure Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/security/environment-variables

Module 6 AI/LLM Security covered protecting AI-specific components like prompts tools and retrieval pipelines. This new module Infrastructure Security starts with Environment Variables delivering sensitive configuration values without ever hardcoding them into source code.

![A secret value like a database password needing to reach an application safely environment variables delivering that secret without ever hardcoding it into source code sensitive configuration kept genuinely out of version control and source files](../images/environment-variables/1785977473365-911181800.png)

*This is exactly what environment variables provide: delivering sensitive configuration to an application without ever hardcoding it into source code.*

---

## 1. Introduction

### 1.1 What is it?

An environment variable is a named text value that the operating system gives to a process when it starts. Every process has its own set and child processes inherit a copy. Applications read values such as DATABASE_URL or OPENAI_API_KEY from this set instead of keeping them in source code. That lets the same code run with a test key on a laptop and a production key on a server.

### 1.2 Why does it exist?

Secrets Management covered earlier in the MCP and LangGraph tracks is the wider system that stores and hands out secrets. Environment variables are the most common last step of that chain. A vault or the deployment platform puts the secret into the process environment and the app reads it at startup. The Twelve Factor App method made this pattern popular by asking apps to keep config in the environment.

### 1.3 Why should you learn it?

Environment variables are easy to use and just as easy to leak. They show up in crash pages and debug endpoints and CI logs and docker inspect output and in every subprocess an AI agent starts. Knowing where they leak matters as much as knowing how to read them. This lesson covers both and opens the Infrastructure Security module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A hotel room key gets configured fresh for each new guest rather than being permanently built into the door itself letting the same door serve many different guests safely. Environment variables configure an application's secrets that same flexible external way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team accidentally committed a database password directly in their source code and it stayed exposed in version control history even after being removed from the latest version. Switching to environment variables meant the codebase itself never contained the real secret at all.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Secrets Management covered earlier describes the broader system. Environment Variables are needed as the practical everyday mechanism actually getting secrets from that system into a running application safely.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Environment variable | A named text value given to a process by the operating system at start |
| Runtime injection | Providing a value to an application when it starts not when it is written |
| Environment-specific configuration | Different values for the same variable across development staging and production |
| .env file | A local file of KEY=value lines loaded into the environment during development and never committed |
| Inheritance | Child processes get a copy of the parent's environment including its secrets |
| Secret file mount | A secret written to a file such as /run/secrets/db_password instead of an environment variable |
| Build time variable | A value baked into a build output such as a frontend bundle or a Docker image layer where anyone with the artifact can read it |

### 3.2 Fundamental principles

Keep config that changes between deployments outside the code. Read it once at startup and validate it so a missing value fails fast. Treat every environment variable that holds a secret as sensitive data. It must not be printed or logged or sent to the browser or passed to child processes that do not need it.

![Secrets Management covered earlier being the broader system storing and distributing secrets securely compared with Environment Variables being one specific common mechanism for delivering those secrets to an application](../images/environment-variables/1785977475381-706124594.png)

*This comparison shows exactly how environment variables serve as one practical delivery mechanism within the broader secrets management system.*

### 3.3 Important components

- A source for values: a vault or cloud secret manager or the platform's settings page.
- An injector: the deployment platform or Kubernetes or Docker or a local .env loader.
- A typed settings object in the app that reads and validates every variable at startup.
- Guards that keep values out of logs and error pages and subprocesses and client bundles.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The secret is stored in a secret manager or the platform's encrypted settings.
> - At deploy time the platform starts the process with the secret in its environment.
> - The app builds a settings object at startup and stops with a clear error if a required value is missing.
> - Code uses the settings object and never reads os.environ all over the codebase.
> - Logs and error pages show only that a value is set and never the value itself.

### 4.2 Internal processing

On Linux the environment is a block of KEY=value strings copied into the process when it starts. Python exposes it as os.environ. Changes made inside a running process affect only that process and its future children. Other processes cannot see the environment unless they run as the same user or as root. For example a same user process can read /proc/PID/environ. That is why a secret in an environment variable is only as safe as the server and user it runs as.

![An application starts up and needs access to sensitive configuration values environment variables injecting those values at runtime outside the application's source code checking if the environment variables themselves are properly protected from unauthorized access sensitive values staying genuinely separate from source code and version control if yes exposed environment variables leaking the very secrets they were meant to protect if no](../images/environment-variables/1785977476981-98741921.png)

*This flow is exactly the practical process behind delivering secrets to an application without embedding them in source code.*

### 4.3 Data flow

Values flow one way. The secret manager or platform writes them into the environment of a new process. The app reads them into settings. From there they must not flow further. Common accidental flows are a debug page that prints all environment variables and a logging line that prints the settings object and a subprocess or agent tool that inherits the full environment and a frontend build that embeds a variable with a public prefix such as NEXT_PUBLIC_ or VITE_ into JavaScript every visitor downloads.

![Why environment variables matter for keeping secrets out of source code including hardcoded secrets in source code getting exposed the moment that code is ever shared letting the same codebase run safely across different environments with different secrets and applying Secrets Management covered earlier specifically to application startup configuration](../images/environment-variables/1785977478697-124370896.png)

*Recognizing these benefits together is exactly why environment variables are the standard everyday mechanism for keeping secrets out of source code.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In production the secret lives in a manager such as AWS Secrets Manager or Google Secret Manager or HashiCorp Vault. The platform such as Elastic Beanstalk or Kubernetes or ECS pulls it and starts the container with it in the environment or as a mounted file. The app reads it into a typed settings object. The repository holds only a .env.example file with variable names and dummy values.

![Sensitive configuration values getting stored outside the application's source code repository environment variables injecting those values into the running application at deployment time the application reading configuration from the environment never from hardcoded source values source code staying safe to share since it never contains real sensitive values](../images/environment-variables/1785977480261-52487856.png)

*This end-to-end view is exactly how environment variables keep secrets separate from source code throughout the deployment lifecycle.*

### 5.2 Component interaction

- Secret manager to platform: the platform fetches the current value at deploy or start time.
- Platform to process: the value is placed in the environment or in a mounted secret file.
- Process to child processes: the environment is inherited unless you pass a trimmed one.
- Process to logs and errors: only presence or a masked value should ever cross this line.

### 5.3 Scalability considerations

With many services the problem is keeping names and values consistent. Use the same variable names in every environment and keep the values in a central manager. Add a startup check so a service with a missing value fails at deploy instead of on the first real request.

### 5.4 Where it fits in production

Environment variables are set by the deployment platform when the container or process starts. A changed value usually needs a restart or redeploy because the process read it once at start. Plan for that in the next lesson on Secret Rotation.

---

## 6. Examples

### 6.1 Beginner example

Read a value with os.environ.get or os.getenv. Both return None when the variable is not set and getenv can take a default. Environment values are always strings so convert flags and numbers yourself. The output below is from a run where neither variable was set.

```python
import os

api_key = os.environ.get("OPENAI_API_KEY")
if api_key is None:
    print("OPENAI_API_KEY is not set")
else:
    print("Key loaded, length:", len(api_key))

debug = os.getenv("APP_DEBUG", "false").lower() == "true"
print("Debug mode:", debug)

```

Output:

```text
OPENAI_API_KEY is not set
Debug mode: False

```

### 6.2 Intermediate example

During development a .env file saves you from exporting values by hand. python-dotenv loads it into os.environ. By default it does not override a variable that is already set so a real production value wins over the local file.

```python
import os
import tempfile
from dotenv import load_dotenv

with tempfile.TemporaryDirectory() as folder:
    env_file = os.path.join(folder, ".env")
    with open(env_file, "w") as f:
        f.write("APP_ENV=development\nDATABASE_URL=postgresql://dev:dev@localhost:5432/shop\n")

    os.environ["APP_ENV"] = "production"
    load_dotenv(env_file)
    print("APP_ENV:", os.environ["APP_ENV"])
    print("DATABASE_URL set:", "DATABASE_URL" in os.environ)

```

Output:

```text
APP_ENV: production
DATABASE_URL set: True

```

Environment variables also flow into child processes. This short example shows why an AI agent's shell or code tool should get a trimmed environment.

```python
import os
import subprocess
import sys

os.environ["DB_PASSWORD"] = "s3cret"
child = [sys.executable, "-c", "import os; print(os.environ.get('DB_PASSWORD'))"]

inherited = subprocess.run(child, capture_output=True, text=True)
print("Child with full env sees:", inherited.stdout.strip())

safe_env = {"PATH": os.environ.get("PATH", "")}
trimmed = subprocess.run(child, capture_output=True, text=True, env=safe_env)
print("Child with trimmed env sees:", trimmed.stdout.strip())

```

Output:

```text
Child with full env sees: s3cret
Child with trimmed env sees: None

```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Leaked keys in public code are a constant problem. GitHub runs secret scanning and push protection because developers push API keys and cloud credentials to repositories every day. Attackers run bots that scan public commits within minutes and cloud providers such as AWS are notified by GitHub when one of their key formats appears. Reading keys from the environment and keeping .env in .gitignore is the simplest way to stay out of those leaks.

---

## 7. Code Implementation

### 7.1 Complete implementation

For a real app use a typed settings class. pydantic-settings reads environment variables into typed fields and fails at startup when a required one is missing. SecretStr hides the value when the object is printed or logged.

```python
import os
from pydantic import SecretStr, ValidationError
from pydantic_settings import BaseSettings, SettingsConfigDict

class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_prefix="APP_")
    env: str = "development"
    database_url: SecretStr
    openai_api_key: SecretStr
    request_timeout_seconds: int = 30

def load_settings():
    try:
        return Settings()
    except ValidationError as error:
        missing = [".".join(map(str, e["loc"])) for e in error.errors()]
        raise SystemExit(f"Startup stopped. Missing or invalid settings: {missing}")

if __name__ == "__main__":
    os.environ["APP_DATABASE_URL"] = "postgresql://app:s3cret@db:5432/shop"
    try:
        load_settings()
    except SystemExit as stop:
        print(stop)

    os.environ["APP_OPENAI_API_KEY"] = "sk-test-1234567890"
    os.environ["APP_REQUEST_TIMEOUT_SECONDS"] = "10"
    settings = load_settings()
    print(settings)
    print("Timeout type:", type(settings.request_timeout_seconds).__name__)
    print("Real key length:", len(settings.openai_api_key.get_secret_value()))

```

Output:

```text
Startup stopped. Missing or invalid settings: ['openai_api_key']
env='development' database_url=SecretStr('**********') openai_api_key=SecretStr('**********') request_timeout_seconds=10
Timeout type: int
Real key length: 18

```

### 7.2 Code explanation

- env_prefix="APP_" means the field database_url is read from APP_DATABASE_URL.
- Fields with no default such as openai_api_key are required. The first load stops with a clear message that names the missing setting.
- request_timeout_seconds arrives as the string "10" and pydantic converts it to an int.
- Printing the settings shows asterisks for SecretStr fields so an accidental log line does not leak them.
- get_secret_value returns the real string and should be called only where the secret is used.

### 7.3 Best coding practices

- Never hardcode a secret in source code. Read it from the environment or a secret file.
- Validate all settings at startup and fail clearly if a required one is missing.
- Commit a .env.example with names only and keep .env in .gitignore.
- Pass a minimal environment to subprocesses and agent tools that run untrusted code.
- Never put secrets in variables with a public frontend prefix such as NEXT_PUBLIC_ or VITE_.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- os.environ and os.getenv in the Python standard library.
- python-dotenv for loading .env files during development.
- pydantic-settings for typed and validated settings with SecretStr.
- direnv for loading per project variables in the shell.

### 8.2 Frameworks

Docker accepts variables with -e or --env-file and Compose supports env_file and secrets. Kubernetes injects Secrets as environment variables or as mounted files. Both docker inspect and kubectl describe pod can reveal values set as plain environment variables to anyone with access so restrict who can run them. Container Security later in this module goes deeper.

### 8.3 Tools

Secret managers include AWS Secrets Manager and Parameter Store and Google Secret Manager and Azure Key Vault and HashiCorp Vault. Scanners such as gitleaks and trufflehog and GitHub secret scanning catch secrets that slipped into commits.

### 8.4 When to use each

Use plain environment variables for most config and for secrets in simple deployments. Use mounted secret files when you want to avoid inheritance and accidental dumps of the environment. Use a secret manager as the source of truth in production. Use .env files only on your own machine.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Keeps secrets out of source code and version history.
- Lets one build run in development and staging and production with different values.
- Supported by every language and platform with no extra library.
- Changing a value needs no code change only a restart.

### 9.2 Drawbacks

- Values are plain text in the process and are inherited by every child process.
- They leak easily through debug pages and logs and crash reports and docker inspect.
- There is no built in type checking or access control or audit trail.
- A new value usually needs a restart to take effect.

### 9.3 Trade-offs

Environment variables trade some management overhead for essential protection against hardcoded secrets in source code.

### 9.4 Common mistakes

- Hardcoding a secret in source code even temporarily during development.
- Committing a .env file or putting secrets in a Dockerfile ENV line where they stay in the image layers.
- Logging the settings object or os.environ while debugging.
- Putting an API key in a NEXT_PUBLIC_ or VITE_ variable so it ships to every browser.
- Letting an AI agent's code execution tool inherit the server's full environment.

---

## 10. Best Practices

### 10.1 Industry standards

The Twelve Factor App asks apps to store config in the environment. The OWASP Secrets Management Cheat Sheet adds that secrets should come from a dedicated secret manager and that environment variables should be treated as sensitive because of how easily they leak.

### 10.2 Optimization techniques

Read and validate settings once at startup into one object. Pass that object around instead of calling os.environ everywhere. This makes missing values obvious and makes tests easy because you can build settings with test values.

### 10.3 Performance recommendations

Reading environment variables is almost free. The real cost is a slow failure. Validating at startup turns a bad deploy into an instant clear error instead of a broken request an hour later.

---

## 11. Real Company Usage

### 11.1 Heroku

Heroku made environment variables the standard way to configure apps through config vars and its engineers wrote the Twelve Factor App that described the practice.

### 11.2 GitHub Actions

GitHub Actions stores encrypted secrets and exposes them to workflow steps as environment variables. It masks the values in logs when they are printed directly.

### 11.3 Vercel and Next.js

Vercel and Next.js only expose variables with the NEXT_PUBLIC_ prefix to the browser. Every other variable stays on the server which is why a secret must never use that prefix.

### 11.4 AWS

AWS Elastic Beanstalk and ECS let you set environment properties or pull values from Secrets Manager and Parameter Store when the container starts.

### 11.5 Kubernetes

Kubernetes Secrets can be injected as environment variables or mounted as files and the Kubernetes docs note that mounted files can be updated without a restart.

### 11.6 GitHub secret scanning

GitHub secret scanning works with partners such as AWS and OpenAI to detect and revoke keys pushed to public repositories.

### 11.7 Production architecture

A typical production architecture injects environment variables securely at deployment time keeping source code entirely free of real secrets.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Move every secret of a small FastAPI or LLM app into environment variables with a typed settings class.

### 12.2 Step-by-step implementation

1. Search the code for hardcoded keys and URLs with a tool such as gitleaks.
2. Create a pydantic-settings class with SecretStr fields for every secret.
3. Add a .env file for local use and a .env.example with names only and add .env to .gitignore.
4. Run the app with a missing variable and confirm it stops with a clear message.
5. Print the settings object and confirm no secret appears.
6. Make any subprocess or tool runner use a trimmed environment.

### 12.3 Production-ready approach

A production-ready approach reads every sensitive value from the environment injected securely by a dedicated secrets management platform.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a value with a trailing newline or space copied from a dashboard which makes authentication fail. Another is a boolean flag read as a string where "false" is truthy in Python because any non empty string is true.

### 13.2 Debugging techniques

Check whether a variable is set and its length without printing it. For example print the length or the first four characters only. Compare names exactly since variables are case sensitive on Linux.

### 13.3 Monitoring

Monitor for application startup failures caused by missing required environment variables.

### 13.4 Logging

Never log the actual value of a sensitive environment variable only whether it was successfully set.

### 13.5 Security

Environment Variables connect to Secrets Management covered earlier and Secret Rotation covered next. They also matter for AI agents. A code execution tool that inherits the server environment can read every API key so give such tools a minimal environment.

### 13.6 Cost optimization

Keeping secrets out of source code avoids the potentially severe cost of a leaked credential in shared or public code.

---

## 14. Summary

### 14.1 Key takeaways

- Environment Variables deliver configuration and secrets to a process without hardcoding them in source code.
- They are inherited by child processes and leak easily through logs and debug pages and frontend builds.
- Read them once into a typed and validated settings object.

### 14.2 Important points to remember

- Never hardcode a secret directly in source code.
- Never log the actual value of a sensitive environment variable.
- The next lesson covers Secret Rotation regularly replacing secrets to limit the damage of any leak.

### 14.3 Quick revision

Environment Variables deliver sensitive configuration to a running application without ever hardcoding it into source code. The next lesson covers Secret Rotation regularly replacing secrets to limit the damage of any leak.

