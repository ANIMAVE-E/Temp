# Idempotent Deployments

*CI/CD › CI/CD Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-idempotent-deployments

Anvi was an SRE at a food delivery company in Bengaluru. The notification service ran on six virtual machines, and a Bash script copied over each release, set up a cron job for the morning offer SMS and ran a small database change. It had worked for months. Then, during a Tuesday night release, the SSH connection to server 4 dropped and the pipeline step timed out.

Anvi did what most people do: clicked *Re-run job*. The script ran again from the top on all six servers. On servers 1 to 3 it appended the cron line to `/etc/crontab` a second time. The database change failed with `column "offer_code" of relation "customers" already exists`, but the script had no error handling, so it kept going. The next morning at 9 AM, about 2.1 lakh customers received the same offer SMS twice. The extra SMS bill was around ₹31,000, and the support team spent the day answering "why are you spamming me?" The script was not wrong once. It was wrong the second time.

![Map of this topic. In the centre is Idempotent Deployments. Around it are six parts: the idea, run twice and get the same result. Why deploys repeat, because of retries, timeouts and re-runs. Fixing shell scripts, check and then change. Declarative tools such as kubectl apply and Ansible. Migrations and pipelines, with Flyway and safe retries. And interview questions, what they really ask.](../images/ci-cd-idempotent-deployments/1796023487876-248576866.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Idempotent Means

> 💡 **In one line**
> 
> A deployment is idempotent when running it once or running it many times against the same target leaves the system in exactly the same final state, so a retry after a failure or a timeout is always safe.

The word comes from maths. Pressing a lift button is idempotent: pressing it five times still calls one lift. Adding ₹100 to a wallet is not idempotent: doing it five times adds ₹500.

For a deployment, the question is simple. If this step runs again right now, from wherever the last run stopped, will the result be the same as running it once? If the answer is "it depends how far the last run got", the step is not idempotent, and one day a retry will hurt you.

---

## 2. Why Deployments Run More Than Once

You might think a deploy runs exactly once per release. In practice, repeats are normal.

| Cause | What happens | Example |
|---|---|---|
| Timeouts | The step is killed midway, state unknown | SSH drop at server 4 of 6 |
| Manual re-runs | Someone clicks Re-run job | Anvi's Tuesday night |
| Automatic retries | The CI system or an operator retries failed steps | A retry setting on a flaky network step |
| Double triggers | Two events start the same deploy | A tag push and a manual dispatch together |
| Disaster recovery | You rebuild a server from scratch | Replacing a failed VM with the same script |

Each of these starts the deploy from a different place: nothing done, half done or fully done. An idempotent deploy handles all three the same way.

---

## 3. Imperative Steps and Declarative State

An **imperative** step says what to do: create this user, append this line. A **declarative** step says what should be true: this user exists, this line is present once. Declarative steps are naturally idempotent, because they look at the current state first and change only the difference.

![How an idempotent step works, top to bottom. Any starting state, fresh, partial or done. Read the current state, what already exists. Compare with the desired state, version 2.3.0 and one cron job, highlighted in yellow. Change only the gap, skipping what already matches. The final outcome is the same end state no matter how many runs. A dashed arrow labelled run again goes from the end state back to reading the current state.](../images/ci-cd-idempotent-deployments/1796023488564-722650081.png)

*Read, compare, change only the gap. Running it again finds no gap and changes nothing.*

| Not idempotent | Idempotent version |
|---|---|
| kubectl create -f app.yaml | kubectl apply -f app.yaml |
| helm install notifier ./chart | helm upgrade --install notifier ./chart |
| mkdir /opt/notifier | mkdir -p /opt/notifier |
| ln -s new /opt/notifier/current | ln -sfn new /opt/notifier/current |
| echo line >> /etc/crontab | Write a whole file in /etc/cron.d, or use Ansible's cron module |
| ALTER TABLE ... ADD COLUMN by hand | Versioned migrations with Flyway or Liquibase |
| useradd notifier | id -u notifier \|\| useradd notifier |

---

## 4. Fixing a Shell Deploy Script

#### The script that broke

```bash
#!/usr/bin/env bash
useradd --system notifier
mkdir /opt/notifier
tar -xzf /tmp/notifier.tar.gz -C /opt/notifier
echo "0 9 * * * notifier /opt/notifier/bin/send-offers" >> /etc/crontab
psql "$DB_URL" -f /opt/notifier/sql/add_offer_column.sql
systemctl restart notifier
```

*Every line assumes it is the first run. Without set -e, failures are printed and ignored.*

On the second run, on a server that was already done, the errors scroll past while the cron line is quietly appended again.

```plaintext
useradd: user 'notifier' already exists
mkdir: cannot create directory '/opt/notifier': File exists
psql:/opt/notifier/sql/add_offer_column.sql:1: ERROR:  column "offer_code" of relation "customers" already exists
```

#### The idempotent version

```bash
#!/usr/bin/env bash
set -euo pipefail

RELEASE="${1:?usage: deploy.sh <version>}"
DIR="/opt/notifier/releases/${RELEASE}"

id -u notifier >/dev/null 2>&1 || useradd --system --no-create-home notifier
mkdir -p "${DIR}"
tar -xzf "/tmp/notifier-${RELEASE}.tar.gz" -C "${DIR}"
printf '%s\n' "0 9 * * * notifier /opt/notifier/current/bin/send-offers" > /etc/cron.d/notifier-offers
ln -sfn "${DIR}" /opt/notifier/current
systemctl restart notifier
echo "notifier ${RELEASE} is live"
```

*deploy.sh, run as `sudo ./deploy.sh 2.3.0`*

- **Check before create:** `id -u notifier || useradd` creates the user only if it is missing.
- **Safe flags:** `mkdir -p` succeeds if the folder exists, and `ln -sfn` replaces the symlink instead of failing.
- **Write whole files, never append:** `>` into `/etc/cron.d/notifier-offers` always leaves exactly one cron entry.
- **Versioned folders:** each release unpacks into its own folder, so a re-run overwrites the same files and the old release stays for rollback.
- **Migration moved out:** the database change now goes through a migration tool, covered below.

Run it twice in a row and the second run prints the same single line. `systemctl restart` does restart the service again, but the end state is identical: one user, one cron entry, `current` pointing to 2.3.0.

```plaintext
notifier 2.3.0 is live
```

---

## 5. Let Declarative Tools Do the Work

#### Kubernetes: apply, not create

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: notifier
  namespace: prod
spec:
  replicas: 3
  selector:
    matchLabels:
      app: notifier
  template:
    metadata:
      labels:
        app: notifier
    spec:
      containers:
        - name: notifier
          image: registry.example.in/notifier:2.3.0
          ports:
            - containerPort: 8080
```

*notifier.yaml, with a pinned image version*

```bash
kubectl create -f notifier.yaml
kubectl apply -f notifier.yaml
kubectl apply -f notifier.yaml
```

Against a cluster where the Deployment already exists, the three commands print this.

```plaintext
Error from server (AlreadyExists): error when creating "notifier.yaml": deployments.apps "notifier" already exists
deployment.apps/notifier unchanged
deployment.apps/notifier unchanged
```

`create` fails because the object exists. `apply` compares the file with the live object and reports *unchanged*, *configured* or *created*. Note that a pinned tag like `2.3.0` matters here. With `latest`, the manifest looks the same while the code underneath changes.

#### Ansible: modules describe state

```yaml
- name: Deploy notifier
  hosts: notifier
  become: true
  vars:
    release: "2.3.0"
  tasks:
    - name: Service user exists
      ansible.builtin.user:
        name: notifier
        system: true
        create_home: false

    - name: Release folder exists
      ansible.builtin.file:
        path: "/opt/notifier/releases/{{ release }}"
        state: directory
        mode: "0755"

    - name: Release is unpacked
      ansible.builtin.unarchive:
        src: "files/notifier-{{ release }}.tar.gz"
        dest: "/opt/notifier/releases/{{ release }}"
        creates: "/opt/notifier/releases/{{ release }}/bin/notifier"

    - name: Current points to this release
      ansible.builtin.file:
        src: "/opt/notifier/releases/{{ release }}"
        dest: /opt/notifier/current
        state: link
      notify: Restart notifier

    - name: Offer job is scheduled once
      ansible.builtin.cron:
        name: send offers
        user: notifier
        minute: "0"
        hour: "9"
        job: /opt/notifier/current/bin/send-offers

  handlers:
    - name: Restart notifier
      ansible.builtin.systemd_service:
        name: notifier
        state: restarted
```

*deploy.yml. The cron module finds the entry by its name, so it never adds a duplicate.*

The second run on an up to date server ends with a recap like this. `changed=0` is the proof of idempotency, and the restart handler does not fire because nothing changed.

```plaintext
PLAY RECAP *********************************************************************
app-01                     : ok=6    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

---

## 6. Database Migrations and One Time Jobs

Schema changes are the hardest part, because SQL like `ALTER TABLE` is imperative. The fix is a migration tool that remembers what already ran. **Flyway** keeps a `flyway_schema_history` table, and **Liquibase** keeps `DATABASECHANGELOG`. Each migration file runs once per database, and later runs skip it.

```bash
flyway -url="$DB_URL" -locations=filesystem:sql migrate
```

*Run this from the pipeline before the new code goes live.*

When every migration has already been applied, Flyway prints a message like this and exits successfully.

```plaintext
Current version of schema "public": 7
Schema "public" is up to date. No migration necessary.
```

- **Write migrations defensively:** PostgreSQL supports `ADD COLUMN IF NOT EXISTS` and `CREATE TABLE IF NOT EXISTS`, which help if a migration is ever applied by hand.
- **One time jobs:** sending a welcome email or backfilling data needs a record of what is done, such as a processed flag or an idempotency key, so a rerun skips finished work.

> 💡 **Idempotent does not mean nothing happens**
> 
> An idempotent step can still do real work on the first run. The promise is only about the end state: after one run or ten runs, the system looks the same. A restart may happen every time, but there is still one cron job and one column.

---

## 7. Making the Pipeline Safe to Retry

Idempotent steps make retries safe. The pipeline around them should help too.

```yaml
name: deploy

on:
  push:
    tags:
      - "v*.*.*"

permissions:
  contents: read
  id-token: write

concurrency:
  group: deploy-production
  cancel-in-progress: false

jobs:
  deploy:
    runs-on: ubuntu-latest
    environment: production
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/github-deploy
          aws-region: ap-south-1
      - uses: azure/setup-helm@v4
      - run: aws eks update-kubeconfig --name prod-cluster --region ap-south-1
      - name: Deploy with Helm
        run: |
          helm upgrade --install notifier ./charts/notifier \
            --namespace prod --create-namespace \
            --set image.tag="${GITHUB_REF_NAME#v}" \
            --wait --timeout 5m
```

*.github/workflows/deploy.yml*

- **helm upgrade --install:** installs the release the first time and upgrades it after that. The same command works from any starting point.
- **Pinned version from the tag:** `${GITHUB_REF_NAME#v}` turns `v2.3.0` into `2.3.0`, so a re-run deploys exactly the same image.
- **One deploy at a time:** the concurrency group queues a second deploy instead of running two in parallel, and `cancel-in-progress: false` never kills a deploy halfway.

![Safe retry of a deployment in two rows. First row: the deploy starts on six servers in order, then times out at server 4 when the SSH connection drops, then the pipeline re-runs the same job with the same version, highlighted in yellow. Second row: servers 1 to 3 report no changes, then servers 4 to 6 are updated, and all six are on 2.3.0.](../images/ci-cd-idempotent-deployments/1796023489338-828592935.png)

*With idempotent steps, a re-run finishes the job instead of doing it twice.*

---

## 8. Anvi's Deploy, Done Properly

1. **Clean up:** Anvi removed the duplicate lines from `/etc/crontab` on servers 1 to 3 the same morning.
2. **Move to state:** the Bash script became the Ansible playbook above, with the cron entry managed by name.
3. **Version the schema:** `add_offer_column.sql` became Flyway migration `V7__add_offer_code.sql`.
4. **Pin the release:** every run deployed an exact version taken from the Git tag.
5. **Serialise deploys:** a concurrency group made sure two deploys could never overlap.
6. **Prove it:** the pipeline ran the playbook twice on staging and failed the build if the second run reported anything other than `changed=0`.

Three weeks later the same SSH drop happened during a release. Anvi clicked Re-run, servers 1 to 3 reported no changes, servers 4 to 6 were updated, and customers got exactly one offer SMS the next morning.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: retries are normal, so every deploy step must be safe to run again.
- Reality: shell scripts can be idempotent if each line checks state or uses safe flags.
- Reality: database changes need a migration tool that records what already ran.
- Reality: changed=0 on a second run is the easiest proof you can automate.

**❌ Cons**

- Myth: a deploy only ever runs once, so idempotency is extra work.
- Myth: only tools like Terraform and Kubernetes can be idempotent.
- Myth: IF NOT EXISTS in a few places is enough for all schema changes.
- Myth: if the first run works, the script is correct.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Appending with >> to config files | Duplicate lines on every re-run | Write whole files or use a module like lineinfile or cron |
| kubectl create in pipelines | Second run fails with AlreadyExists | Use kubectl apply or Helm upgrade --install |
| Deploying latest | A re-run can deploy different code | Pin the exact version or digest |
| Raw SQL in deploy scripts | Migrations run twice or not at all | Use Flyway or Liquibase |
| Two deploys at once | Steps from both runs interleave | Use a concurrency group or deploy lock |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an idempotent deployment? | Same end state after one run or many, so retries are safe |
| kubectl create versus apply? | create fails if the object exists, apply converges to the file |
| How do you make a Bash deploy idempotent? | set -euo pipefail, check before create, mkdir -p, ln -sfn, write files instead of appending |
| How do you handle schema changes? | Versioned migrations with a history table, such as Flyway or Liquibase |
| How do you prove a playbook is idempotent? | Run it twice and require changed=0 on the second run |

#### A weak answer and a strong one

> Idempotent means the deployment works every time we run it.

> Idempotent means a deploy can run again from any point and end in the same state, which matters because timeouts and re-runs are normal. I use declarative tools like kubectl apply, Helm upgrade --install and Ansible modules, Flyway for schema changes, pinned image versions and a concurrency group so deploys never overlap. In CI we run the Ansible playbook twice on staging and fail if the second run changes anything.

The strong answer explains why it matters, names the tools and shows how it is tested.

---

## 11. Try This Today

Use a free local cluster from kind or minikube, or a Multipass VM, for about 30 minutes.

- **Kubernetes:** run `kubectl create -f notifier.yaml` twice and read the error, then `kubectl apply -f` twice and see *unchanged*.
- **Bash:** write a three line script with `echo ... >> file`, run it three times and count the lines, then fix it to write the whole file.
- **Ansible:** run a small playbook against localhost twice and check that the second recap shows `changed=0`.

---

## 12. Key Takeaways

- An idempotent deploy reaches the same end state after one run or many.
- Timeouts, re-runs and retries are normal, so every step must survive running twice.
- Prefer declarative tools: kubectl apply, Helm upgrade --install, Ansible modules, Terraform.
- In scripts, check before creating, use safe flags and never append to config files.
- Use a migration tool for schema changes and pin the exact version you deploy.
- Next up is **Rollback Ready**, which makes sure you can always return to the last good version quickly when a release goes wrong.
