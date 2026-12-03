# Staging

*CI/CD › Deployment*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-staging

Laksh was a platform engineer at a digital lending startup in Hyderabad. On a Thursday at 7 PM the team shipped a release that had passed staging cleanly. Part of it was a small migration that created an index on the `loan_applications` table. On staging the migration finished in 0.3 seconds. On production it ran for 14 minutes, and because it was a plain `CREATE INDEX`, it blocked every write to that table while it ran.

For those 14 minutes, nobody could submit a loan application. About 6,200 people saw an error screen during the evening peak, and the support team spent the next day calling them back. The post incident review found the real cause in ten minutes. Staging had 12,000 rows in that table. Production had 38 million. Staging also ran PostgreSQL 14 while production ran 16, and someone had last deployed staging by hand from a feature branch.

Staging had been green, but it was not telling the truth. Laksh's job for the next sprint was to make it honest.

![Map of this topic. In the centre is Staging. Around it are six parts: what it is, the dress rehearsal. Parity with prod, what must match. Same artifact, promote by digest. Realistic data, full size and anonymised. Smoke and drift checks, prove it is ready. And interview questions, what they really ask.](../images/ci-cd-staging/1796024668894-823729593.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Staging Is

> 💡 **In one line**
> 
> Staging is the last environment before production, built to match production as closely as practical, where the exact artifact you plan to release is deployed, migrated and tested so that production holds no surprises.

Think of staging as the dress rehearsal. The actors, costumes and stage are the real ones; only the audience is missing. Development answers "does my code work with everyone else's?" Staging answers a harder question: "will this exact release behave the same way in production?"

That question only has a useful answer if staging resembles production in the ways that matter: the same image, the same infrastructure code, the same database engine and version, realistic data volumes and the same kind of network path. Every difference between staging and production is a place where a bug can hide.

> A green staging run is only as trustworthy as staging is similar to production.

---

## 2. Staging Compared With Dev and Production

|  | Development | Staging | Production |
|---|---|---|---|
| Purpose | Fast feedback after merge | Final rehearsal of a release | Serve real users |
| How often it changes | Every merge | Every release candidate | Every approved release |
| Data | Small fake seed data | Full size anonymised data | Real customer data |
| Size | One replica, tiny nodes | Smaller, but same shape | Full capacity |
| Who deploys | Pipeline, automatically | Pipeline, with the dev tested digest | Pipeline, after approval |
| Breaking it | Expected and cheap | Blocks the release, worth investigating | An incident |

Notice the middle column. Staging is not a bigger dev. It is a smaller production. That shift in thinking changes how you build it.

---

## 3. Parity: What Must Match and What Can Differ

Full parity is expensive, so teams choose carefully. Laksh used one rule: anything that changes *behaviour* must match, anything that only changes *capacity* may be smaller.

| Must match production | May be smaller or different |
|---|---|
| Container image (same digest) | Number of replicas and nodes |
| Database engine and major version | Database instance size |
| Infrastructure code and modules | Autoscaling limits |
| Network path: load balancer, WAF, CDN, TLS | Third party integrations in sandbox mode |
| Config keys and feature flag defaults | Secret values (staging has its own) |
| Data shape and volume for big tables | Real personal data (never copied as is) |

The cleanest way to get behavioural parity is to build both environments from the same Terraform root module and change only a variables file. Here are the two files Laksh ended up with:

```hcl
environment       = "staging"
postgres_version  = "16.4"
db_instance_class = "db.t4g.large"
db_storage_gb     = 500
eks_node_count    = 2
eks_node_type     = "m7g.large"
waf_enabled       = true
cdn_enabled       = true
```

*envs/staging.tfvars*

```hcl
environment       = "production"
postgres_version  = "16.4"
db_instance_class = "db.r7g.2xlarge"
db_storage_gb     = 500
eks_node_count    = 8
eks_node_type     = "m7g.xlarge"
waf_enabled       = true
cdn_enabled       = true
```

*envs/production.tfvars*

The PostgreSQL version, storage size, WAF and CDN are identical. Only instance classes and node counts differ. A reviewer can see every difference by diffing two short files, and adding a variable to one environment without the other stands out immediately in a pull request.

---

## 4. Promote the Same Artifact, by Digest

Staging must run the exact image that was tested in dev and the exact image that will go to production. Not a rebuild, not the same tag pushed again. The safest identifier is the image **digest**, the `sha256:...` hash of the image content, which cannot be overwritten the way a tag can.

![Promotion flow in two rows. First row: image in dev, with a known sha256 digest. Staging deploy, started with that digest. Migration Job, run on full size data, highlighted in yellow. Second row: rollout of the same image to new pods. Smoke tests checking health, APIs and auth. Ready for prod, where the same digest moves on, shown as the final outcome.](../images/ci-cd-staging/1796024669760-870763519.png)

*One image travels through every environment. Only configuration changes.*

First, read the digest that is actually running in dev:

```bash
kubectl -n development get pod -l app=loans-api \
  -o jsonpath='{.items[0].status.containerStatuses[0].imageID}'
```

```plaintext
ghcr.io/example-org/loans-api@sha256:4f9c2a7e1b0d83c65e9a7f2d14b8c0e3a6d95f17c2b8e4a0d3f61c9b7a25e8d4
```

That digest is the input to the staging workflow. Migrations run first, as a Kubernetes Job against the full size staging database, then the same image rolls out, then smoke tests run.

```yaml
name: deploy-staging
on:
  workflow_dispatch:
    inputs:
      image_digest:
        description: Digest of the image already running in development
        required: true
        type: string
permissions:
  contents: read
concurrency:
  group: deploy-staging
  cancel-in-progress: false
jobs:
  deploy:
    runs-on: ubuntu-latest
    environment:
      name: staging
      url: https://staging.loans.example.com
    env:
      IMAGE: ghcr.io/example-org/loans-api@${{ inputs.image_digest }}
    steps:
      - uses: actions/checkout@v4
      - name: Write kubeconfig
        env:
          KUBECONFIG_DATA: ${{ secrets.STAGING_KUBECONFIG }}
        run: |
          mkdir -p ~/.kube
          printf '%s' "$KUBECONFIG_DATA" > ~/.kube/config
      - name: Run migrations on full size data
        run: |
          kubectl -n staging delete job loans-migrate --ignore-not-found
          sed "s|IMAGE_REF|$IMAGE|" k8s/staging/migrate-job.yaml | kubectl apply -f -
          kubectl -n staging wait --for=condition=complete job/loans-migrate --timeout=900s
      - name: Roll out the same image
        run: |
          kubectl -n staging set image deployment/loans-api loans-api="$IMAGE"
          kubectl -n staging rollout status deployment/loans-api --timeout=300s
      - name: Smoke tests
        run: ./scripts/smoke.sh https://staging.loans.example.com
```

*.github/workflows/deploy-staging.yml*

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: loans-migrate
  namespace: staging
spec:
  backoffLimit: 0
  activeDeadlineSeconds: 900
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: migrate
          image: IMAGE_REF
          command: ["npm", "run", "migrate"]
          envFrom:
            - secretRef:
                name: loans-db
```

*k8s/staging/migrate-job.yaml*

- **cancel-in-progress: false:** a staging deploy that is halfway through a migration must never be killed by a newer run. The newer one waits instead.
- **backoffLimit: 0:** a failed migration is not retried blindly. Someone looks at it.
- **kubectl wait with a timeout:** if the migration takes longer than expected, the pipeline goes red. This is the check that would have caught the 14 minute index build.

---

## 5. Realistic Data Without Real Customers

Staging needs data that looks like production in size and shape, but it must not contain real names, phone numbers, PAN numbers or bank details. Laksh built a weekly refresh that keeps volume and removes identity.

![Data refresh in two rows. First row: prod snapshot, taken weekly with RDS. Restored into a scrub account that is isolated. Anonymise PII, replacing names, PAN and bank details, highlighted in yellow. Second row: restore into the staging database. Realistic staging with 38 million fake rows, shown as the final outcome.](../images/ci-cd-staging/1796024670725-601060698.png)

*Real volume, fake identities. The raw copy never touches staging.*

The production snapshot is shared with a separate AWS account that only a scrub job can access. The script below runs there, anonymises the copy and loads it into staging.

```bash
#!/usr/bin/env bash
set -euo pipefail

SCRUB_DB="postgresql://scrubber@scrub-db.internal:5432/loans"
STAGING_DB="postgresql://deployer@staging-db.internal:5432/loans"
DUMP=$(mktemp /tmp/loans-staging.XXXXXX)
trap 'rm -f "$DUMP"' EXIT

psql "$SCRUB_DB" -v ON_ERROR_STOP=1 <<'SQL'
UPDATE customers SET
  full_name = 'Customer ' || id,
  phone = '+91 90000 ' || lpad((id % 100000)::text, 5, '0'),
  email = 'user' || id || '@example.test',
  pan_number = 'AAAPA' || lpad((id % 10000)::text, 4, '0') || 'A';
UPDATE bank_accounts SET
  account_number = lpad(id::text, 12, '0'),
  ifsc = 'TEST0000001';
SQL

pg_dump --format=custom --no-owner --file="$DUMP" "$SCRUB_DB"
pg_restore --clean --if-exists --no-owner --dbname="$STAGING_DB" "$DUMP"
psql "$STAGING_DB" -tAc "SELECT count(*) FROM loan_applications;"
```

*refresh-staging-data.sh: passwords come from ~/.pgpass, never from the script*

A run prints psql's row counts for the two updates, then the final count from staging. On Laksh's data it looks like this; your counts will differ:

```plaintext
UPDATE 2841193
UPDATE 2903517
38104226
```

> **Note**
> 
> Simple replacements like these keep row counts and table sizes intact, which is what matters for migration timing and query plans. If your tests depend on realistic distributions, such as city or loan amount, keep those columns and only replace fields that identify a person.

---

## 6. Smoke Tests and Drift Checks

#### Smoke tests after every staging deploy

A smoke test is a short, fast set of checks that the release is basically alive: health endpoint, a couple of real API calls, an expected 404 and an auth check. It is not a full test suite. It should finish in seconds.

```bash
#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${1:?usage: smoke.sh BASE_URL}"
fail=0

check() {
  local path="$1" expected="$2" code
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 10 "${BASE_URL}${path}")
  if [ "$code" = "$expected" ]; then
    echo "PASS ${path} ${code}"
  else
    echo "FAIL ${path} got ${code}, expected ${expected}"
    fail=1
  fi
}

check /healthz 200
check /api/v1/loan-products 200
check /api/v1/applications/does-not-exist 404
check /admin 401

exit "$fail"
```

*scripts/smoke.sh*

```plaintext
PASS /healthz 200
PASS /api/v1/loan-products 200
PASS /api/v1/applications/does-not-exist 404
PASS /admin 401
```

Checking that `/admin` returns 401 matters. A config mistake that leaves an admin route open is exactly the kind of thing staging should catch.

#### Drift checks every morning

Staging decays quietly. Someone hot fixes a config map, a manual deploy skips the pipeline, a database gets upgraded in one place only. A small script that prints both environments side by side makes drift visible.

```bash
#!/usr/bin/env bash
set -euo pipefail

for env in staging production; do
  image=$(kubectl --context "$env" -n "$env" get deployment loans-api \
    -o jsonpath='{.spec.template.spec.containers[0].image}')
  pg=$(kubectl --context "$env" -n "$env" get configmap loans-config \
    -o jsonpath='{.data.POSTGRES_VERSION}')
  printf '%-11s %s  postgres %s\n' "$env" "$image" "$pg"
done
```

*drift.sh*

```plaintext
staging     ghcr.io/example-org/loans-api@sha256:4f9c2a7e1b0d...  postgres 16.4
production  ghcr.io/example-org/loans-api@sha256:91be07d4c3a5...  postgres 16.4
```

Different digests are normal when a release is waiting in staging. Different database versions are not. For infrastructure, a nightly `terraform plan -detailed-exitcode` for each environment returns exit code 2 when the real resources no longer match the code, which is an easy signal to alert on.

> 💡 **The real job of staging**
> 
> Staging does not exist to make a pipeline green. It exists to make production boring. If a staging run would not have caught your last production incident, change staging until it would.

---

## 7. Laksh's Fix, Step by Step

1. **One module, two tfvars:** staging moved to the same Terraform root module as production and was upgraded to PostgreSQL 16.4.
2. **Promote by digest:** the staging workflow only accepts a digest already running in dev, and production later accepts only a digest that passed staging.
3. **Full size data:** the weekly scrub job loaded 38 million anonymised loan applications into staging.
4. **Migrations as a timed Job:** any migration slower than expected turns the pipeline red before production.
5. **Smoke tests and drift checks:** every deploy runs smoke tests, and the drift report posts to Slack at 9 AM.
6. **Accept the cost:** staging went from about ₹22,000 to about ₹48,000 a month, which the team compared with one evening of failed loan applications.

Five weeks later a developer added another index, this time on `repayments`. The staging migration Job ran for 11 minutes and the pipeline went red. Laksh changed it to `CREATE INDEX CONCURRENTLY`, which does not block writes, and the production release went out at 7 PM with no errors at all.

---

## 8. Common Myths

**✅ Pros**

- Reality: staging only helps if it matches production in the ways that change behaviour.
- Reality: the same image digest must move from staging to production, never a rebuild.
- Reality: full size anonymised data catches slow migrations and bad query plans.
- Reality: staging reduces risk, but production still needs gradual rollouts and monitoring.

**❌ Cons**

- Myth: any environment called staging gives you safety.
- Myth: rebuilding the image for production is fine because the code is the same.
- Myth: a small test database is enough for staging.
- Myth: if staging passes, production cannot fail.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying staging by hand from a branch | Staging runs code that will never ship | Deploy only the digest that passed dev, through the pipeline |
| Tiny staging database | Migrations and queries look fast until production | Load full size anonymised data on a schedule |
| Copying production data as is | Real personal data sits in a weaker environment | Anonymise in an isolated account first |
| Different engine versions | SQL and drivers behave differently | Pin versions in one shared module |
| Skipping the WAF or CDN in staging | Header, cache and TLS bugs appear only in production | Keep the same network path, just smaller |
| Letting staging stay broken for days | Releases queue up and people skip staging | Treat a broken staging as a blocked release |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why do we need staging? | Final rehearsal of the exact release in a production like setup |
| What must staging share with production? | Image digest, IaC modules, engine versions, network path, data volume |
| How do you get realistic data safely? | Snapshot, isolated scrub, anonymise identity fields, restore to staging |
| Staging passed but production failed. Why? | Drift, data volume, config, traffic patterns; how you would find which |
| Should you rebuild the image for production? | No, promote the same digest so what you tested is what you ship |

#### A weak answer and a strong one

> Staging is like production where QA tests the app before release.

> Staging is a smaller copy of production built from the same Terraform module, with the same PostgreSQL version and network path. We promote the exact image digest from dev, run migrations as a timed Job on full size anonymised data, then smoke tests. Once that caught an index build that ran for 11 minutes on a large table, and we switched it to CREATE INDEX CONCURRENTLY before production.

---

## 11. Try This Today

Practise digest promotion on your laptop in about 30 minutes, for free.

- **Create two namespaces:** with `kind create cluster`, then `kubectl create namespace dev` and `kubectl create namespace staging`.
- **Deploy to dev:** run `kubectl -n dev create deployment web --image=nginx:1.27`.
- **Read the digest:** use the `imageID` jsonpath from section 4 on the dev pod.
- **Promote it:** run `kubectl -n staging create deployment web --image=` followed by the full digest reference, and confirm both pods show the same `imageID`.
- **Write a smoke test:** port forward the staging pod and adapt `smoke.sh` to check that `/` returns 200 and `/missing` returns 404.

---

## 12. Key Takeaways

- Staging is a smaller production, not a bigger dev: anything that changes behaviour must match.
- Promote the exact image digest from dev to staging to production, never rebuild.
- Use full size anonymised data so migrations and queries behave like they will in production.
- Run timed migrations, smoke tests and daily drift checks so staging stays honest.
- Next up is **Production**, which covers how to release safely to real users and keep the live environment healthy.
