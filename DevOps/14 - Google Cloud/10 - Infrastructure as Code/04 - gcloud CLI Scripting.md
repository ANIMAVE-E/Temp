# gcloud CLI Scripting

*Google Cloud › Infrastructure as Code*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-gcloud-cli-scripting

Inaya was the only DevOps engineer at an HR software startup in Hyderabad. The company ran three Google Cloud projects: `hrms-dev`, `hrms-staging` and `hrms-prod`. In October the bill came to about ₹3.8 lakh, and the CFO circled one line. Forty six dev and staging VMs ran all night and all weekend while nobody used them, which cost roughly ₹1.4 lakh a month for nothing.

Inaya wrote a quick script on a Friday evening. It listed every running VM whose name started with `app-` and stopped it. The script did not pass a project, so gcloud used the active configuration on the laptop, and that configuration still pointed at `hrms-prod` from an earlier debugging session. Six production VMs stopped at 8:05 PM, and customers could not log in for 25 minutes. The idea was right. The script was not. This topic is about writing gcloud scripts that are safe enough to run unattended.

![Map of this topic. At the top is gcloud CLI Scripting in a black box. Below it are six parts: why script gcloud, for repeatable and reviewable tasks. Configurations, which project am I on. Format and filter flags, output a script can read. The safe script pattern, dry run and explicit project. Scripts at work, Inaya's night time bill. And interview questions, what they really ask.](../images/gcp-gcloud-cli-scripting/1796027206576-832005993.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What gcloud Scripting Actually Is

> 💡 **In one line**
> 
> gcloud CLI scripting means wrapping gcloud commands in shell scripts with explicit projects, machine readable output, filters, no interactive prompts and clear error handling, so a task you did by hand can run the same way every time, even with nobody watching.

The **gcloud CLI** is part of the Google Cloud SDK and talks to the same APIs the Cloud Console uses. Every click in the console has a gcloud equivalent. When you put those commands in a script, you get something you can review in a pull request, run from CI on a schedule and run again next month with the same result.

Scripting is not a replacement for Terraform or Config Connector. Those tools describe what should exist. Scripts are better for *actions*: stop these VMs tonight, rotate this secret, export this report, clean up old images. Many teams use both.

---

## 2. Configurations: Know Which Project You Are Hitting

gcloud stores settings like the account, project and default zone in named **configurations**. Switching between them is fast, which is exactly why they are dangerous in scripts.

```bash
gcloud config configurations create dev
gcloud config set project hrms-dev
gcloud config set compute/region asia-south1
gcloud config set compute/zone asia-south1-a

gcloud config configurations list
gcloud config configurations activate dev
```

*Create a named configuration, set its defaults, then list and switch.*

On Inaya's laptop the list looked like this before the incident. Notice which one is active.

```plaintext
NAME     IS_ACTIVE  ACCOUNT                   PROJECT       COMPUTE_DEFAULT_ZONE  COMPUTE_DEFAULT_REGION
default  False      inaya@hrcloud.example     hrms-dev      asia-south1-a         asia-south1
prod     True       inaya@hrcloud.example     hrms-prod     asia-south1-a         asia-south1
```

When a command does not say which project to use, gcloud works it out in a fixed order. A script that relies on the last step is relying on whatever someone typed last.

![How gcloud picks a project, from top to bottom. A yellow decision asks whether the --project flag was given. If yes, use the flag, the safest choice in scripts, in a black box. If no, a second yellow decision asks whether an environment variable is set. If yes, use CLOUDSDK_CORE_PROJECT, which is common in CI jobs. If no, fall back to the active configuration, whatever you set last, in grey.](../images/gcp-gcloud-cli-scripting/1796027208546-497833051.png)

*Flags beat environment variables, and environment variables beat the active configuration.*

> **Note**
> 
> Any config property can be set as an environment variable named CLOUDSDK_SECTION_PROPERTY, for example CLOUDSDK_COMPUTE_ZONE. In scripts, still prefer passing --project on every command so the target is visible in the code itself.

---

## 3. Output a Script Can Read: --format and --filter

The default table output is written for humans. Scripts need predictable output, and gcloud gives you two flags for that.

#### Filtering

```bash
gcloud compute instances list \
  --project=hrms-dev \
  --filter="status=RUNNING AND labels.auto-stop=true" \
  --format="table(name,zone.basename(),machineType.basename(),status)"
```

*--filter keeps only matching resources. basename() trims a full URL down to its last part.*

Against Inaya's dev project the output looks like this; your VM names will differ.

```plaintext
NAME          ZONE           MACHINE_TYPE   STATUS
dev-api-1     asia-south1-a  e2-standard-2  RUNNING
dev-api-2     asia-south1-b  e2-standard-2  RUNNING
dev-worker-1  asia-south1-a  e2-medium      RUNNING
```

#### Formats for scripts

| Format | Example | Use it when |
|---|---|---|
| value() | --format="value(name,zone.basename())" | Looping in bash; fields come out tab separated, no header |
| json | --format=json | Piping into jq or Python for complex logic |
| csv | --format="csv(name,status)" | Reports someone will open in a spreadsheet |
| table() | --format="table(name,status)" | Output meant for humans in a terminal |
| yaml | --format=yaml | Reading one resource in full while debugging |

```bash
gcloud compute instances list --project=hrms-dev --format=json \
  | jq -r '.[] | select(.status == "RUNNING") | .name'
```

*JSON plus jq is the safest choice when you need logic gcloud filters cannot express.*

Run `gcloud topic filters` and `gcloud topic formats` for the full syntax. Both are built into the CLI and work offline.

---

## 4. Flags Every Script Should Know

| Flag or setting | What it does | Why scripts need it |
|---|---|---|
| --project | Sets the target project for one command | Removes the guesswork that caused Inaya's outage |
| --quiet or -q | Disables prompts and accepts defaults | A prompt in CI hangs the job forever |
| --async | Returns without waiting for the operation | Stopping 40 VMs takes seconds instead of minutes |
| --impersonate-service-account | Runs the command as a service account | Test with the same permissions the job will have |
| --verbosity=error | Hides warnings and info messages | Keeps logs short and readable |
| --configuration | Uses a named configuration for one command | Pins a command to a known set of defaults |

gcloud exits with a non zero code when a command fails, so `set -e` in bash stops the script at the first failure. Prompts are the other trap. Commands like `delete` ask "Do you want to continue (Y/n)?" and wait. Use `--quiet` or set `CLOUDSDK_CORE_DISABLE_PROMPTS=1` in CI.

---

## 5. The Safe Script Pattern

Here is the script Inaya wrote after the incident. Every line is there for a reason.

![The safe script pattern in two rows. Top row from left to right: list with --filter so only labelled VMs come back, then --format value() for name and zone, then a bash loop that handles one VM per line. Bottom row from left to right: a dry run check, true or false, highlighted in yellow, then act with --quiet using an explicit project, then a log line recording what changed, in a black box.](../images/gcp-gcloud-cli-scripting/1796027207646-975037334.png)

*List narrowly, print plain values, check dry run, act explicitly, log everything.*

```bash
#!/usr/bin/env bash
set -euo pipefail

PROJECTS=("hrms-dev" "hrms-staging")
DRY_RUN="${DRY_RUN:-true}"

log() {
  printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*"
}

for project in "${PROJECTS[@]}"; do
  log "checking ${project}"
  vms="$(gcloud compute instances list \
    --project="${project}" \
    --filter="status=RUNNING AND labels.auto-stop=true" \
    --format="value(name,zone.basename())")"

  while IFS=$'\t' read -r name zone; do
    [[ -z "${name}" ]] && continue
    if [[ "${DRY_RUN}" == "true" ]]; then
      log "would stop ${name} in ${zone}"
    else
      log "stopping ${name} in ${zone}"
      gcloud compute instances stop "${name}" \
        --project="${project}" --zone="${zone}" --async --quiet
    fi
  done <<< "${vms}"
done
```

*stop-dev-vms.sh: only two named projects, only VMs labelled auto-stop=true, and a dry run by default.*

- **set -euo pipefail:** stop on any error, on unset variables and on failures inside pipes.
- **PROJECTS:** the script can never touch hrms-prod, because that project is not in the list.
- **labels.auto-stop=true:** teams opt VMs in with a label instead of relying on name patterns.
- **DRY_RUN defaults to true:** running it by accident only prints what it would do.
- **vms="$(...)":** capturing output first means a failed list command stops the script under set -e.

```bash
./stop-dev-vms.sh
DRY_RUN=false ./stop-dev-vms.sh
```

A dry run on Inaya's projects prints lines like these; names and times will differ.

```plaintext
2026-11-30T14:30:01Z checking hrms-dev
2026-11-30T14:30:03Z would stop dev-api-1 in asia-south1-a
2026-11-30T14:30:03Z would stop dev-api-2 in asia-south1-b
2026-11-30T14:30:03Z would stop dev-worker-1 in asia-south1-a
2026-11-30T14:30:03Z checking hrms-staging
2026-11-30T14:30:05Z would stop stg-api-1 in asia-south1-a
```

#### Make create steps idempotent

Scripts that create things should be safe to run twice. Check first, then create only if missing.

```bash
#!/usr/bin/env bash
set -euo pipefail

PROJECT="hrms-dev"
BUCKET="hrms-dev-exports"

if gcloud storage buckets describe "gs://${BUCKET}" --project="${PROJECT}" >/dev/null 2>&1; then
  echo "gs://${BUCKET} already exists"
else
  gcloud storage buckets create "gs://${BUCKET}" \
    --project="${PROJECT}" \
    --location=asia-south1 \
    --uniform-bucket-level-access
fi
```

*describe fails when the bucket is missing, so the if statement decides whether to create it.*

---

## 6. Running It on a Schedule Without Keys

A script on a laptop is still a manual task. Inaya moved it to GitHub Actions with a cron trigger. Authentication uses Workload Identity Federation, so no service account key file is stored anywhere.

```yaml
name: stop-dev-vms
on:
  schedule:
    - cron: "30 14 * * 1-5"
  workflow_dispatch:
permissions:
  contents: read
  id-token: write
jobs:
  stop:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: google-github-actions/auth@v2
        with:
          workload_identity_provider: projects/123456789012/locations/global/workloadIdentityPools/github/providers/hrms-repo
          service_account: vm-scheduler@hrms-ops.iam.gserviceaccount.com
      - uses: google-github-actions/setup-gcloud@v2
      - run: ./scripts/stop-dev-vms.sh
        env:
          DRY_RUN: "false"
```

*14:30 UTC is 8 PM IST. id-token: write lets the job get a short lived Google token.*

The `vm-scheduler` service account has the Compute Instance Admin role only on `hrms-dev` and `hrms-staging`. Even if someone edits the script to add `hrms-prod`, the API call is denied. Before merging, Inaya tested locally with `--impersonate-service-account=vm-scheduler@hrms-ops.iam.gserviceaccount.com` to see exactly what the job could and could not do.

> 💡 **Two layers of safety**
> 
> The script limits what it tries to do. IAM limits what it is able to do. Inaya's first script had neither layer, so one wrong active configuration was enough to stop production.

---

## 7. Inaya's Fix, Step by Step

1. **Label first:** each team added `auto-stop=true` to dev and staging VMs that can sleep at night.
2. **Write the script** with a fixed project list, a label filter, value() output and a dry run default.
3. **Dry run for a week:** the job ran with DRY_RUN true and posted its log, and two teams removed the label from VMs they actually needed.
4. **Lock permissions:** a dedicated service account with Compute Instance Admin on the two non production projects only.
5. **Schedule it** in GitHub Actions at 8 PM on weekdays, with a matching start job at 8:30 AM.
6. **Review the bill** after a month and compare with the October number.

November's bill came to about ₹2.7 lakh, roughly ₹1.1 lakh lower, and no production VM has been touched since. The CFO asked for the same approach on unused disks next.

---

## 8. Common Myths

**✅ Pros**

- Reality: Terraform describes what should exist; scripts are the right tool for scheduled actions and reports.
- Reality: with explicit projects, dry runs and narrow IAM, a script can be as safe as any pipeline.
- Reality: --format=json and jq handle any complex parsing; grep and awk on table output break easily.
- Reality: Workload Identity Federation lets CI run gcloud with no stored keys at all.

**❌ Cons**

- Myth: once you use Terraform, gcloud scripts are never needed.
- Myth: shell scripts against the cloud are always risky and unprofessional.
- Myth: parsing the default table output with grep is good enough.
- Myth: running gcloud in CI requires a downloaded JSON key.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No --project in the script | Commands hit whatever project is active | Pass --project on every command |
| Selecting resources by name pattern | Production resources with similar names get caught | Use labels and narrow --filter expressions |
| Parsing table output | A new column or long name breaks the script | Use value() or json output |
| Forgetting --quiet in CI | The job hangs on a Y/n prompt until it times out | Add --quiet or set CLOUDSDK_CORE_DISABLE_PROMPTS=1 |
| Using an Owner key in CI | A leaked key can change the whole project | Workload Identity Federation and a narrow role |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does gcloud decide which project to use? | Flag, then CLOUDSDK_CORE_PROJECT, then the active configuration |
| How do you get script friendly output? | --format value() or json, plus --filter to narrow results |
| How do you stop prompts in automation? | --quiet or CLOUDSDK_CORE_DISABLE_PROMPTS=1 |
| How do you run gcloud in CI securely? | Workload Identity Federation, short lived tokens, least privilege service account |
| When would you script instead of using Terraform? | Scheduled actions, cleanups and reports rather than desired state |

#### A weak answer and a strong one

> I write bash scripts with gcloud commands and run them with cron on a VM.

> I pass --project on every command, select resources by label with --filter, read output with value() or json, default to dry run and use set -euo pipefail. The job runs in GitHub Actions through Workload Identity Federation as a service account that only has rights on non production projects. That stopped about ₹1.1 lakh a month of idle VM spend without touching prod.

The strong answer shows safety at both the script level and the IAM level, and ends with a measurable result.

---

## 11. Try This Today

Open Cloud Shell, which is free and already has gcloud installed, and spend about 30 minutes on this.

- **Configurations:** create two configurations for the same project with different default zones and switch between them with `gcloud config configurations activate`.
- **Formats:** run `gcloud projects list` with table, json, csv and value(projectId) formats and compare.
- **Script:** create one e2-micro VM in us-central1 with the label `auto-stop=true`, then run the stop script from section 5 in dry run, then for real.
- **Clean up:** delete the VM with `gcloud compute instances delete NAME --zone=ZONE --quiet`.

---

## 12. Key Takeaways

- gcloud scripts are best for actions such as stopping, cleaning and reporting, while IaC tools describe desired state.
- Always pass --project; the active configuration is whatever someone set last.
- Use --filter with labels and --format value() or json for output a script can trust.
- Default to dry run, use set -euo pipefail, --quiet in automation and make create steps idempotent.
- Run scheduled scripts in CI with Workload Identity Federation and a narrowly scoped service account.
- Next up is **Infrastructure Drift Detection**, which shows how to find out when real cloud resources no longer match your code.
