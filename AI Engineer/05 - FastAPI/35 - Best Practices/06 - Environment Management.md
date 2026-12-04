# Environment Management

*AI Engineer › FastAPI › Best Practices* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/environment-management

The Configuration module covered Environment Variables and .env Files and Settings Management one at a time. This topic joins them into one plan for running the same app in development and staging and production. It also uses the deployment platforms from the Deployment module where these settings are actually injected.

The rule is simple. One codebase and one Docker image run everywhere. Only configuration changes between environments. Code never checks which server it is on to decide what to do. Settings decide that and settings come from the environment.

![A Settings class handling dev staging and production correct configuration per environment](../images/environment-management/1786062364541-853327353.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A logistics start up in Ahmedabad kept a staging branch and a production branch with different settings files committed in each. A hotfix for a payment bug was merged into production but not into staging. The next release from staging brought the bug back. The team moved to one main branch and one Docker image. Each environment now gets its own variables from the deployment platform and the same image is promoted from staging to production after testing.

### 1.2 The business problem

> 💡 **The business problem**
> 
> When environments run different code a test in staging proves little about production. Fixes get lost between branches. Secrets end up committed in settings files. Bugs appear only in production because a setting there was never tried anywhere else.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Running identical code with different configuration makes staging a real rehearsal for production. It keeps secrets out of Git. It also lets the app check its own settings at startup so a missing or unsafe value fails the deploy instead of failing a customer.

---

## 2. Core Concepts

### 2.1 One codebase and many environments

Development and staging and production run the same code and ideally the same built Docker image. This is the config principle of the Twelve Factor App methodology. The image you tested in staging is the one you deploy to production. Only the injected variables differ.

### 2.2 Environment-specific settings

Database URLs and debug flags and log levels and API keys differ per environment. A pydantic-settings class reads them from the environment with types and defaults. An ENVIRONMENT setting declared as a Literal accepts only development or staging or production so a typo such as prod fails at startup.

### 2.3 Secrets management per environment

Development can use a local .env file that is listed in .gitignore. Commit a .env.example with every key and safe dummy values so new developers know what to set. Staging and production should get secrets from the platform's secret settings or from a secrets manager such as AWS Secrets Manager or Google Secret Manager or HashiCorp Vault. Declare secret fields as SecretStr so they print as stars in logs and error messages.

### 2.4 Staging as a production mirror

Staging should look like production in everything except real customers. Same image and same database engine and similar settings and a copy of the data shape with fake or masked data. If staging uses SQLite while production uses PostgreSQL then staging cannot catch PostgreSQL bugs.

### 2.5 Which value wins

pydantic-settings reads values in a fixed order. Arguments passed to Settings in code win first. Real environment variables come next. Then values from the .env file. Then defaults in the class. So a variable set by Render or Railway or ECS always overrides a stray .env file in the image. Knowing this order saves hours when a value is not what you expect.

| Environment | Purpose | Where secrets come from |
|---|---|---|
| Development | Fast local work on a laptop | A local .env file that is never committed |
| Staging | A close copy of production for final testing | Platform secret settings or a secrets manager |
| Production | Real users and real data | A secrets manager or platform secret settings with limited access |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow managing multiple environments**
> 
> - Put every setting in one Settings class with types and safe defaults for development.
> - Add an ENVIRONMENT field limited to development and staging and production.
> - Commit .env.example and add .env to .gitignore.
> - Add a startup check that refuses unsafe production values such as DEBUG set to true.
> - Set staging and production variables in the deployment platform or a secrets manager.
> - Build one image and promote it from staging to production after testing.

![Development staging and production the same code running across all three](../images/environment-management/1786062366527-330785095.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The CI pipeline builds one image and tags it with the Git commit. The staging deploy runs that image with staging variables. After tests pass the production deploy runs the very same image tag with production variables. Secrets reach the container as environment variables at runtime and are never baked into the image.

![A secret never in source code always from environment variables or a secrets manager](../images/environment-management/1786062368189-745894812.png)

Inside the app a get_settings function wrapped in lru_cache builds the Settings object once. Routes receive it through Depends. Tests replace it with app.dependency_overrides so each test can try a different configuration without touching real environment variables.

---

## 5. Examples

### 5.1 A simple example

This shows the order in which pydantic-settings picks values. The .env file sets two values. A real environment variable overrides one of them. The third value falls back to its default.

```python
import os

from pydantic_settings import BaseSettings, SettingsConfigDict

with open("demo.env", "w") as f:
    f.write("LOG_LEVEL=DEBUG\nDATABASE_URL=sqlite:///./dev.db\n")


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file="demo.env")

    log_level: str = "INFO"
    database_url: str = "sqlite:///./default.db"
    environment: str = "development"


os.environ["LOG_LEVEL"] = "WARNING"
s = Settings()
print(s.log_level, s.database_url, s.environment)
```

Output:

```text
WARNING sqlite:///./dev.db development
```

### 5.2 A slightly bigger example

A GitHub Actions workflow can deploy the same image to each environment. GitHub Environments keep separate secrets for staging and production and can require an approval before the production job runs.

```yaml
name: deploy
on:
  push:
    branches: [main]

jobs:
  staging:
    runs-on: ubuntu-latest
    environment: staging
    steps:
      - run: ./deploy.sh "$IMAGE_TAG"
        env:
          IMAGE_TAG: ${{ github.sha }}
          DATABASE_URL: ${{ secrets.DATABASE_URL }}

  production:
    needs: staging
    runs-on: ubuntu-latest
    environment: production
    steps:
      - run: ./deploy.sh "$IMAGE_TAG"
        env:
          IMAGE_TAG: ${{ github.sha }}
          DATABASE_URL: ${{ secrets.DATABASE_URL }}
```

Both jobs read secrets.DATABASE_URL but each gets the value stored in its own GitHub Environment. The image tag is the same commit in both jobs so production runs exactly what staging tested. deploy.sh stands for whatever deploy step your platform uses.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> The Twelve Factor App methodology written by engineers at Heroku made this practice widely known. It asks apps to keep config in environment variables and to treat each deploy as one build plus one set of config. Managed platforms such as Render and Railway and Heroku and AWS ECS all inject settings as environment variables for this reason.

---

## 6. Code Implementation

Save this as settings.py. It uses the current pydantic-settings style with model_config instead of the old inner Config class. The validator refuses unsafe production settings at startup.

```python
from functools import lru_cache
from typing import Literal

from pydantic import SecretStr, model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8", extra="ignore")

    environment: Literal["development", "staging", "production"] = "development"
    database_url: str = "sqlite:///./local.db"
    debug: bool = False
    log_level: Literal["DEBUG", "INFO", "WARNING", "ERROR"] = "INFO"
    secret_key: SecretStr = SecretStr("dev-only-secret")

    @model_validator(mode="after")
    def check_production(self):
        if self.environment == "production":
            if self.debug:
                raise ValueError("DEBUG must be false in production")
            if self.secret_key.get_secret_value() == "dev-only-secret":
                raise ValueError("SECRET_KEY must be set in production")
            if self.database_url.startswith("sqlite"):
                raise ValueError("Production needs a real database")
        return self


@lru_cache
def get_settings() -> Settings:
    return Settings()
```

Environment variable names match field names without caring about case. So ENVIRONMENT and DEBUG and DATABASE_URL in the platform fill environment and debug and database_url here.

---

## 7. Libraries & Ecosystem

- pydantic-settings from the Settings Management topic with SettingsConfigDict and SecretStr.
- python-dotenv style .env files for local development only.
- GitHub Actions Environments or GitLab CI environments for per environment secrets and approvals.
- AWS Secrets Manager and Google Secret Manager and HashiCorp Vault and Doppler for production secrets.
- The platform variable settings of Render and Railway and ECS from the Deployment module.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- One codebase and one image remove a whole class of works in staging but not in production bugs.
- Secrets stay out of Git and out of the image.
- Typed settings with validation fail fast at startup instead of at the first request.
- Configuration differences are easy to compare and review.

### 8.2 Limitations

- A staging environment that truly mirrors production costs money and effort to run.
- Configuration can still drift between environments if nobody compares them.
- Too many feature flags in settings can make behaviour hard to predict.

### 8.3 Alternatives to consider

A small team without a staging environment can rely on careful local testing plus preview environments for each pull request as offered by Render and Railway. Gradual rollouts that send a small share of traffic to a new version are another safety net. Both are cheaper than a full staging copy but catch fewer problems.

---

## 9. Best Practices

- Build one image and promote it through environments without rebuilding.
- Keep every setting in one typed Settings class and validate production values at startup.
- Commit .env.example and never commit .env.
- Use SecretStr for secrets so they never appear in logs.
- Load settings once through a cached get_settings and inject them with Depends.

---

## 10. Real Company Usage

The Twelve Factor App at 12factor.net is the most cited public guide for this practice. GitHub documents Environments with their own secrets and protection rules for exactly this staging and production split.

A frequent cause of production incidents is configuration that differs from what was tested. That is why teams keep staging close to production and review configuration changes like code.

---

## 11. Hands-on Project

Save the settings.py from section 6 and this file next to it. Run it from a folder with no .env file and no ENVIRONMENT or DEBUG or LOG_LEVEL variables set.

```python
import os

from fastapi import Depends, FastAPI
from fastapi.testclient import TestClient
from pydantic import ValidationError

from settings import Settings, get_settings

app = FastAPI()


@app.get("/environment-check")
def environment_check(settings: Settings = Depends(get_settings)):
    return {"environment": settings.environment, "debug": settings.debug, "log_level": settings.log_level}


client = TestClient(app)
print(client.get("/environment-check").json())

app.dependency_overrides[get_settings] = lambda: Settings(environment="staging", log_level="WARNING")
print(client.get("/environment-check").json())
app.dependency_overrides.clear()

os.environ["ENVIRONMENT"] = "production"
os.environ["DEBUG"] = "true"
try:
    Settings()
except ValidationError as e:
    print(e.errors()[0]["msg"])
```

Output:

```text
{'environment': 'development', 'debug': False, 'log_level': 'INFO'}
{'environment': 'staging', 'debug': False, 'log_level': 'WARNING'}
Value error, DEBUG must be false in production
```

The first call uses the development defaults. The second swaps settings through dependency_overrides with no environment variables involved. The last part shows the startup check stopping an unsafe production configuration. Now create a .env file with LOG_LEVEL set to DEBUG and run it again to see the first line change.

---

## 12. Production Tips & Debugging

- If a bug appears only in production compare its variables with staging first.
- If a value is not what you expect remember the order. Code arguments then environment variables then the .env file then defaults.
- If a setting change does not show up get_settings is cached. Restart the app.
- If a secret shows up in logs change the field to SecretStr and rotate the secret.

> **Common mistake**
> 
> Keeping separate branches or if environment equals production checks scattered through the code. Each one is a place where staging stops testing what production runs. Put the difference in a setting and let the same code read it.

---

## 13. Summary

Environment management means one codebase and one image with different configuration per environment. Typed settings with validation and secrets from the platform keep it safe.

- Promote the same image from staging to production.
- Use model_config with SettingsConfigDict and SecretStr and a startup validator.
- Keep .env for development only and commit .env.example.
- The next topic covers Clean Code and brings together writing style practices from throughout this course.

