# App Engine

*Google Cloud › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-app-engine

Yuvan was the only backend developer at an edtech startup in Kochi that ran mock board exams for about 300 coaching centres across Kerala and Tamil Nadu. Results were served by a small Flask app on one e2-medium VM. For eleven months of the year it handled a few hundred visits a day and nobody thought about it.

On results day, 60,000 students opened the link at 10 AM. CPU hit 100% within two minutes, gunicorn workers piled up, and the VM stopped answering. Yuvan spent 2 hours and 10 minutes resizing the VM, restarting services and replying to angry coaching centre owners on WhatsApp. The founder asked for one thing before the next results day in three months: the app must handle the spike on its own, and the company should not pay for a big server that sits idle the rest of the year. The tool Yuvan picked was **App Engine**.

![Map of this topic. At the top is App Engine. Below it are six parts: what App Engine is, where you upload code and get a URL. Standard or Flexible, and where Cloud Run fits. How a request flows from the front end to an instance. The app.yaml file with runtime, scaling and handlers. Versions and traffic, covering deploy, split and roll back. And interview questions, what they really ask.](../images/gcp-app-engine/1796034525260-894232241.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What App Engine Actually Is

> 💡 **In one line**
> 
> App Engine is Google Cloud's fully managed platform as a service for web apps and APIs: you upload your code with a small app.yaml file, and Google builds it, runs it on instances it manages, scales it with traffic (down to zero in the standard environment) and serves it on an HTTPS URL.

App Engine was Google Cloud's first compute product, launched in 2008, long before Cloud Run or GKE. There are no servers to patch, no load balancer to configure and no container to build. You write a normal Python, Java, Node.js, Go, PHP or Ruby app that listens on the port in the `PORT` environment variable, and App Engine handles the rest.

A few rules shape everything. Each Google Cloud project has exactly **one App Engine application**. Its region is chosen once, when you create it, and can never be changed. An application holds one or more **services** (the first one is always called `default`), and each service has **versions**, one for every deploy.

---

## 2. Standard, Flexible, or Cloud Run

App Engine has two environments, and both now sit next to Cloud Run, which Google recommends for most new container based apps. Knowing the difference saves a wrong first choice.

|  | App Engine standard | App Engine flexible | Cloud Run |
|---|---|---|---|
| What you deploy | Source code for a supported runtime | Source code or a Dockerfile | A container image or source |
| Runs on | Google managed sandboxed instances | Docker containers on Compute Engine VMs | Google managed containers |
| Scale to zero | Yes | No, at least one instance runs | Yes |
| New instance start | Usually seconds | Minutes | Usually seconds |
| Free usage | 28 F instance hours a day | None | Monthly free requests and CPU time |
| Good for | Spiky web apps on a standard runtime | Apps needing custom system packages | Most new container based services |

Yuvan's app was plain Flask with no unusual libraries, and the traffic was a huge spike followed by near silence. App Engine standard fit exactly: scale up fast, then scale back to zero and cost almost nothing.

---

## 3. How a Request Reaches Your Code

![Request flow in two rows. First row: a student browser sends an HTTPS request to the Google Front End, which ends TLS and picks the service. Traffic split, in yellow, then picks a version. Second row: an instance, in yellow, either warm or newly started, receives the request. The Flask app runs under gunicorn on the PORT variable. Finally the response, in black, returns the result page.](../images/gcp-app-engine/1796034526315-950043233.png)

*Google's front end and the traffic split decide where a request goes before your code ever sees it.*

- **Google Front End:** the same edge that serves Google's own products. It ends HTTPS, so you get a managed certificate on the `appspot.com` URL and on custom domains.
- **Traffic split:** decides which version of the service handles this request, by IP, cookie or random choice.
- **Instance:** if a warm instance has spare capacity, it takes the request. If not, App Engine starts a new one. The first request to a new instance is a *loading request* and is slower.
- **Your app:** a normal web server that listens on `$PORT`. App Engine never needs to know what framework you use.

The app gets a URL like `https://PROJECT_ID.REGION_ID.r.appspot.com`. For `asia-south1` (Mumbai) the region ID is `el`, so Yuvan's app lived at `https://results-kochi.el.r.appspot.com` until a custom domain was mapped.

---

## 4. The app.yaml File

Every service has an `app.yaml` next to its code. This is the whole infrastructure definition for Yuvan's results service.

```yaml
runtime: python312
instance_class: F2
entrypoint: gunicorn -b :$PORT -w 2 main:app

automatic_scaling:
  min_instances: 0
  max_instances: 40
  target_cpu_utilization: 0.65
  max_concurrent_requests: 30

env_variables:
  RESULTS_YEAR: "2026"

handlers:
  - url: /static
    static_dir: static
  - url: /.*
    script: auto
    secure: always
```

*Runtime, instance size, start command, scaling rules, environment variables and URL handlers in one file.*

- **runtime: python312:** the language runtime. App Engine installs packages from `requirements.txt` during the build.
- **instance_class: F2:** 768 MB of memory and a 1.2 GHz CPU limit. F classes are for automatic scaling.
- **entrypoint:** the command that starts the app. gunicorn must be listed in `requirements.txt`.
- **min_instances: 0:** lets the service scale to zero when nobody is visiting. Set it to 1 or more if cold starts hurt.
- **max_instances: 40:** a hard ceiling that protects both the bill and the database behind the app.
- **target_cpu_utilization and max_concurrent_requests:** when instances get busier than 65% CPU or 30 requests at once, App Engine adds more.
- **handlers:** static files are served straight from Google's infrastructure without touching an instance, and `secure: always` redirects HTTP to HTTPS.

#### The code and its dependencies

```python
import os

from flask import Flask, jsonify

app = Flask(__name__)


@app.get("/healthz")
def healthz():
    return "ok"


@app.get("/result/<roll_no>")
def result(roll_no):
    return jsonify({"roll_no": roll_no, "year": os.environ.get("RESULTS_YEAR")})


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=int(os.environ.get("PORT", "8080")), debug=True)
```

*A normal Flask app. The `__main__` block only runs on a laptop; App Engine uses the entrypoint.*

```plaintext
Flask==3.1.2
gunicorn==23.0.0
```

*requirements.txt*

| Instance class | Memory | CPU limit | Scaling type |
|---|---|---|---|
| F1 | 384 MB | 600 MHz | Automatic |
| F2 | 768 MB | 1.2 GHz | Automatic |
| F4 | 1536 MB | 2.4 GHz | Automatic |
| B2 | 768 MB | 1.2 GHz | Basic or manual |

> **Note**
> 
> Bigger classes cost more per hour. Start small, watch memory in Cloud Monitoring, and move up only when instances run out of memory or requests get slow.

---

## 5. Deploying, Versions and Traffic Splits

```bash
gcloud app create --region=asia-south1
gcloud app deploy app.yaml --version=v1
```

*`gcloud app create` runs once per project and fixes the region forever. `gcloud app deploy` uploads the code, builds it and sends traffic to the new version.*

In Cloud Shell the deploy output looks like this, trimmed; your project ID will differ.

```plaintext
Services to deploy:

descriptor:                  [/home/yuvan/results/app.yaml]
source:                      [/home/yuvan/results]
target project:              [results-kochi]
target service:              [default]
target version:              [v1]
target url:                  [https://results-kochi.el.r.appspot.com]

Do you want to continue (Y/n)?  Y

Beginning deployment of service [default]...
Updating service [default]...done.
Setting traffic split for service [default]...done.
Deployed service [default] to [https://results-kochi.el.r.appspot.com]
```

#### Safer releases with traffic splitting

Every deploy creates a new version, and old versions stay available. That gives you canary releases and instant rollback with no extra tooling.

![Release flow in two rows. First row: deploy v2 with the no promote flag, so it gets no traffic. Test the v2 URL directly, using the v2 dot project address. Then split traffic, in yellow, 90% to v1 and 10% to v2. Second row: watch errors, in yellow, in logs and latency. If healthy, promote v2 to 100% of traffic, shown in black. If not, roll back by sending 100% to v1.](../images/gcp-app-engine/1796034528215-502916168.png)

*New code gets a small share of real traffic first, and rollback is one command.*

```bash
gcloud app deploy app.yaml --version=v2 --no-promote
gcloud app services set-traffic default --splits=v1=0.9,v2=0.1 --split-by=random
gcloud app versions list
gcloud app logs tail -s default
```

*`--no-promote` deploys without moving traffic. The v2 URL `https://v2-dot-results-kochi.el.r.appspot.com` lets you test it first.*

```plaintext
SERVICE  VERSION.ID  TRAFFIC_SPLIT  LAST_DEPLOYED              SERVING_STATUS
default  v1          0.90           2026-11-28T10:15:12+05:30  SERVING
default  v2          0.10           2026-11-30T11:02:44+05:30  SERVING
```

```bash
gcloud app services set-traffic default --splits=v2=1
gcloud app versions stop v1
```

*Promote v2 to all traffic, then stop v1 so it cannot hold instances. To roll back instead, run `set-traffic` with `--splits=v1=1`.*

---

## 6. Yuvan's Results Day, Replayed

Three months later, Yuvan prepared for the next results day with a short checklist.

1. **Move the app** to App Engine standard in `asia-south1`, close to students in South India.
2. **Move results** from SQLite on the VM to Cloud SQL, since instances have no lasting local disk.
3. **Load test** a `--no-promote` version with 2,000 simulated users and tune `max_concurrent_requests`.
4. **Set min_instances to 3** for results morning only, so the first students never hit a cold start.
5. **Cap max_instances at 40** so the Cloud SQL instance is never flooded with connections.
6. **Set a budget alert** in Cloud Billing and lower `min_instances` back to 0 the next day.

At 10 AM, 74,000 students arrived. App Engine went from 3 to 36 instances in a few minutes, median response time stayed under 300 ms, and by 2 PM it was back to almost nothing. The day cost about ₹1,100 in instance hours. For the rest of the month the app mostly ran inside the free 28 instance hours a day.

> 💡 **What changed**
> 
> The Flask code barely changed. What changed was that capacity stopped being a fixed server Yuvan had to size in advance. It became a setting in app.yaml, and the platform followed the traffic up and back down.

---

## 7. Common Myths

**✅ Pros**

- Reality: App Engine is still a supported, running product, and many production apps use it every day.
- Reality: the standard environment runs normal Flask, Express, Spring Boot or Go apps on current runtimes.
- Reality: with min_instances set to 0 and the free quota, a low traffic app can cost close to nothing.
- Reality: versions and traffic splits give canary releases and rollback without any extra tooling.

**❌ Cons**

- Myth: App Engine is dead and nobody uses it any more.
- Myth: you must rewrite your app for special Google APIs.
- Myth: managed platforms are always more expensive than one small VM.
- Myth: rollbacks on App Engine need a full redeploy.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Creating the app in the wrong region | The region can never be changed for that project | Pick the region your users are closest to before gcloud app create |
| Writing files to local disk | Data disappears when instances stop | Use Cloud SQL, Firestore or Cloud Storage |
| No max_instances | A spike or bot attack runs up the bill and floods the database | Set a ceiling that matches your backend |
| Keeping every old version | Versions pile up toward the per app limit and some keep idle instances | Stop or delete versions you no longer need |
| Hardcoding port 8080 | The app may not answer where App Engine expects | Listen on the PORT environment variable |
| Choosing flexible for a simple app | No scale to zero and slow new instances | Start with standard or Cloud Run |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Standard vs flexible environment? | Sandboxed runtimes and scale to zero vs Docker on VMs, slower starts, always one instance |
| How do you do a canary release on App Engine? | Deploy with --no-promote, test the version URL, split traffic, promote or roll back |
| What is a cold start here? | A loading request on a new instance; reduce it with min_instances or warmup requests |
| App Engine or Cloud Run for a new service? | Cloud Run for most new containers; App Engine for existing apps or code only deploys |
| How do you control cost? | Instance class, min and max instances, free quota, budget alerts, stopping old versions |

#### A weak answer and a strong one

> App Engine is Google's PaaS. You deploy code and it scales automatically.

> App Engine is a managed PaaS where one app per project holds services and versions. I used the standard environment for a spiky results site: scale to zero most of the month, max_instances to protect Cloud SQL, and a temporary min_instances for results morning. Releases went out with --no-promote and a 10% traffic split, so rollback was one command. For a new service today I would also compare Cloud Run.

The second answer shows the model, real settings with reasons, a release process and awareness of where the platform stands now.

---

## 10. Try This Today

Deploy, split and roll back a tiny app in about 25 minutes. It stays inside the free daily quota if you delete it afterwards. Use a new project, because the App Engine region cannot be changed later.

- **Set up:** in Cloud Shell, create a folder with the `main.py`, `requirements.txt` and a shorter `app.yaml` (just `runtime: python312` and the entrypoint).
- **Create and deploy:** run `gcloud app create --region=asia-south1`, then `gcloud app deploy --version=v1` and `gcloud app browse`.
- **Canary:** change the JSON reply, deploy with `--version=v2 --no-promote`, and split 50/50 with `gcloud app services set-traffic`.
- **Roll back:** send 100% to v1 and refresh the page a few times to confirm.
- **Clean up:** delete the project, or stop both versions, so nothing keeps running.

---

## 11. Key Takeaways

- App Engine runs your web app from source code; one app per project, and its region is fixed forever.
- The standard environment scales to zero and starts instances fast; flexible runs Docker on VMs and never reaches zero.
- app.yaml holds the runtime, instance class, entrypoint, scaling limits and URL handlers.
- Every deploy is a version, so --no-promote, traffic splits and one command rollbacks come built in.
- For brand new container services, compare Cloud Run before choosing App Engine.
- Next up is **Cloud Storage**, which explains buckets, objects and storage classes, the place where files from apps like this one should live.
