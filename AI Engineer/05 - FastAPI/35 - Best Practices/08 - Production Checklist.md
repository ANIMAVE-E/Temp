# Production Checklist

*AI Engineer › FastAPI › Best Practices* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/production-checklist

This final topic of the FastAPI course brings every module together into one practical checklist. It is the last thing a team reviews honestly before a real launch.

Nothing here is new. Every item points back to a module you have already studied. What this topic adds is the habit of checking all of them together and in order so that nothing slips through on launch day.

![Every module from this course brought together into one checklist that is ready for launch](../images/production-checklist/1786062475515-340003970.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A small team in Pune was a day away from launching an EdTech API. They sat down with a checklist covering security and reliability and observability. Two gaps showed up within the first ten minutes. The /docs page and the full /openapi.json schema were still public in production which they had planned to hide after the Custom Documentation topic. Their database connection pool was still at the library default which would have run out of connections during the launch day traffic spike. Both were fixed in an hour instead of being discovered by users.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A production launch has many moving parts: secrets and network rules and databases and workers and logs. Reviewing them from memory almost always misses something. The missed item usually surfaces only after real users are affected and at that point fixing it costs far more than checking it would have.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A structured checklist turns launch readiness from a feeling into a set of yes or no answers. Each answer is tied to a specific module from this course so the team knows exactly where to look when an item fails.

---

## 2. Core Concepts

### 2.1 Security checks

Every secret such as the database URL or JWT signing key comes from environment variables and is never committed to Git. HTTPS is enforced at Nginx or the platform. The /docs and /redoc pages and the raw /openapi.json schema are hidden or protected. CORS allows only your own frontend origins. Rate limiting protects public and login routes. These come from the Configuration and Middleware and Authentication and API Documentation and Performance modules.

### 2.2 Reliability checks

Database migrations are applied with Alembic and a downgrade has been tried at least once. The app runs under a supervisor such as Gunicorn with Uvicorn workers or a container platform that restarts crashed processes. The connection pool size fits both your traffic and the database connection limit. Backups exist and a restore has actually been tested. These come from the Database Migration and Deployment and Performance modules.

### 2.3 Observability checks

Structured logs record each request and error. A global exception handler returns clean error responses while logging the full details. A /health endpoint lets the load balancer and uptime monitor know the app is alive. An error tracking service raises an alert when exceptions spike. These come from the Logging and Exception Handling modules.

### 2.4 Testing and process checks

The pytest suite passes. CI runs it on every push and blocks a deploy that fails. Code has been reviewed against the clean code habits from the previous topic. A rollback plan exists so the team knows what to do if the release goes wrong. These come from the Testing and Deployment and Best Practices modules.

| Category | Source modules |
|---|---|
| Security | Configuration Middleware Authentication API Documentation Performance |
| Reliability | Database Migration Deployment Performance Relationships |
| Observability | Logging Exception Handling |
| Testing and process | Testing Deployment Best Practices |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using a production checklist**
> 
> - Review security items: secrets and HTTPS and docs exposure and CORS and rate limiting.
> - Review reliability items: migrations and process supervision and connection pooling and backups.
> - Review observability items: logging and error tracking and health checks.
> - Confirm the test suite passes in CI and write down the rollback plan before the release.

![Checklist categories security reliability and observability drawn from across this entire course](../images/production-checklist/1786062477491-848451133.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Each check either passes or points to a concrete fix. Only when every category passes does the release go out. The point is to launch based on evidence rather than a hopeful guess.

![Verifying everything before launch leading to a confident launch](../images/production-checklist/1786062479170-706565646.png)

---

## 5. Examples

### 5.1 A simple example

For a first small launch the most common blocker is a missing setting. A short script can confirm that every required environment variable is present before the app starts. Here JWT_SECRET was never set so the script stops the launch.

```python
import os

REQUIRED_SETTINGS = ["DATABASE_URL", "JWT_SECRET", "ALLOWED_ORIGINS"]

os.environ["DATABASE_URL"] = "postgresql://app:secret@db:5432/shop"
os.environ["ALLOWED_ORIGINS"] = "https://shop.example.in"

missing = [name for name in REQUIRED_SETTINGS if not os.getenv(name)]

if missing:
    print("Not ready to launch. Missing settings:", ", ".join(missing))
else:
    print("All required settings are present")
```

Output: Not ready to launch. Missing settings: JWT_SECRET

### 5.2 A slightly bigger example

A larger application can turn several checklist items into an automated smoke test. Save the Hands-on Project app below as main.py and run this script next to it. It starts the app in production mode with TestClient and checks the health endpoint and docs exposure and CORS rules in a few seconds.

```python
import os

os.environ["ENVIRONMENT"] = "production"
os.environ["ALLOWED_ORIGINS"] = "https://shop.example.in"

from fastapi.testclient import TestClient

from main import app

client = TestClient(app)


def cors_allows(origin: str) -> bool:
    response = client.options(
        "/health",
        headers={"Origin": origin, "Access-Control-Request-Method": "GET"},
    )
    return response.headers.get("access-control-allow-origin") == origin


checks = {
    "health returns 200": client.get("/health").status_code == 200,
    "docs hidden": client.get("/docs").status_code == 404,
    "redoc hidden": client.get("/redoc").status_code == 404,
    "openapi schema hidden": client.get("/openapi.json").status_code == 404,
    "own frontend allowed by CORS": cors_allows("https://shop.example.in"),
    "unknown site blocked by CORS": not cors_allows("https://evil.example.com"),
}

for name, passed in checks.items():
    print("PASS" if passed else "FAIL", name)
```

Output once main.py is in place: six lines each starting with PASS. If you forget openapi_url=None in main.py the openapi schema check prints FAIL.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Google popularised the idea of a written launch checklist in its Site Reliability Engineering book which is free to read online. Its Launch Coordination Checklist covers architecture and capacity and failure modes and monitoring and rollout. The same book describes blameless postmortems where each incident ends with action items. Teams that follow this model add those action items to their own checklist so a past mistake becomes a permanent check.

---

## 6. Code Implementation

The complete production readiness checklist with every item mapped to the module that covers it.

```text
Production Readiness Checklist

Security
- [ ] Every secret comes from environment variables and none is committed to Git (Configuration module)
- [ ] HTTPS enforced at Nginx or the hosting platform (Middleware and Deployment modules)
- [ ] /docs and /redoc and /openapi.json hidden or protected in production (API Documentation module)
- [ ] Rate limiting on public and login endpoints (Performance module)
- [ ] CORS uses an explicit origin list and never a wildcard with credentials (Middleware module)
- [ ] Passwords hashed and JWT expiry set (Authentication module)

Reliability
- [ ] Database migrations applied and a downgrade path tested (Database Migration module)
- [ ] Process supervision with Gunicorn workers or a container platform that restarts crashed processes (Deployment module)
- [ ] Connection pool size matched to expected traffic and database limits (Performance module)
- [ ] Cascade and foreign key behaviour reviewed (Relationships module)
- [ ] Database backups scheduled and one restore actually tried

Observability
- [ ] Structured request and error logging in place (Logging module)
- [ ] A /health endpoint that the load balancer or uptime monitor calls
- [ ] Global exception handler returns clean errors and logs the details (Exception Handling module)
- [ ] An error tracking service such as Sentry sends alerts

Testing and Process
- [ ] Full pytest suite passing (Testing module)
- [ ] CI/CD pipeline runs tests before every deploy (Deployment module)
- [ ] Code reviewed for clean and well typed code (Best Practices module)
- [ ] A rollback plan written down for this release
```

---

## 7. Libraries & Ecosystem

- Every tool from the 35 FastAPI modules of this course comes together here.
- CI/CD pipelines such as GitHub Actions can automate several items like tests and the smoke test above.
- Error tracking tools such as Sentry and uptime monitors that call your /health endpoint.
- Incident reviews that feed new items back into the checklist over time.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Catches gaps before launch rather than through an incident.
- Gives the team confidence based on evidence before a live launch.
- A living checklist improves over time as incidents reveal new gaps.

### 8.2 Limitations

- A checklist cannot catch every possible issue. It is a strong safeguard and not a guarantee.
- A checklist that is never updated slowly loses its value.
- Ticking boxes without actually verifying each item defeats the purpose.

### 8.3 Alternatives to consider

A checklist works best alongside automation. Anything that can be tested in code such as docs exposure or a health check should move into CI. Keep the written checklist for items that need human judgement such as reviewing the rollback plan.

---

## 9. Best Practices

- Treat every item as real verification and not a box to rush through.
- Update the checklist every time an incident reveals a gap it missed.
- Run the full checklist before every significant release and not just the first one.
- Move every item that can be checked in code into an automated test.

---

## 10. Real Company Usage

The Google SRE book describes a Launch Coordination Checklist used by Google's launch coordination engineers and its questions are a useful template for any team.

Blameless postmortems which the same book describes are widely used across the industry and each one usually ends with action items that become new checks.

The Twelve-Factor App guidelines for storing config in the environment and treating logs as event streams are a common base for the security and observability items above.

---

## 11. Hands-on Project

Apply the checklist to a FastAPI app from this course. Start with this main.py which hides all three documentation URLs in production and restricts CORS and exposes a health endpoint.

```python
import os

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

is_production = os.getenv("ENVIRONMENT") == "production"
allowed_origins = os.getenv("ALLOWED_ORIGINS", "http://localhost:3000").split(",")

app = FastAPI(
    docs_url=None if is_production else "/docs",
    redoc_url=None if is_production else "/redoc",
    openapi_url=None if is_production else "/openapi.json",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=allowed_origins,
    allow_credentials=True,
    allow_methods=["GET", "POST"],
    allow_headers=["Authorization", "Content-Type"],
)


@app.get("/health")
def health_check() -> dict[str, str]:
    return {"status": "ok"}
```

Then run the smoke test from example 5.2 against it. Every line should print PASS. Notice openapi_url: hiding only /docs and /redoc still leaves the full schema public at /openapi.json. Finish by walking through the full checklist above for the rest of the items and fixing each gap you find.

---

## 12. Production Tips & Debugging

- Revisit the checklist after every incident and add the gap it revealed.
- Automate as many items as possible through CI/CD so fewer depend on memory.
- Keep the checklist in the repository next to the code so changes are reviewed like code.

> **Common mistake**
> 
> Treating the checklist as a one time exercise before the first launch and never updating it again. The application keeps changing and so do the lessons learned from incidents.

---

## 13. Summary

A structured production checklist built from every module of this course catches gaps before launch rather than after.

- Security and reliability and observability and testing together form the complete picture.
- Automate what you can and keep the checklist a living document updated after every incident.
- This completes the FastAPI course: 35 modules and 180 topics from the basics through production readiness.

