# AWS CLI Automation

*Scripting › DevOps Scripting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-aws-cli-automation

Anika was a cloud engineer at a fintech company in Gurugram with an AWS bill of about ₹18 lakh a month. Every Friday the finance team sent a spreadsheet of costs, and every Friday Anika spent close to three hours in the AWS console: stopping dev servers that people forgot, hunting for old EBS snapshots, and looking for disks attached to nothing. There were 46 dev EC2 instances running all night and all weekend, more than 2,000 snapshots and 85 unattached volumes holding 6.2 TB.

A teammate tried to help with a quick shell script that stopped every instance tagged `team=reports`. It ran from a laptop where the default AWS profile pointed at the production account. Four production instances behind the merchant statement service stopped, and for 20 minutes merchants could not download their settlement reports. The script worked perfectly. It just ran in the wrong place, with no check and no dry run.

![Map of this topic. A black header node, AWS CLI Automation, points to six parts. Safe credentials using SSO, roles and an account check. Exact data out using filters, query and output. A night stop script with dry run and waiters. Cleanup scripts for snapshots and volumes. Running on a schedule with GitHub Actions and OIDC. And interview questions, what they really ask.](../images/scripting-aws-cli-automation/1796026340769-212101204.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What AWS CLI Automation Means

> 💡 **In one line**
> 
> AWS CLI automation is writing scripts around the `aws` command so routine cloud jobs, like stopping idle servers or deleting old snapshots, run on a schedule with the right account, the right filters and a dry run first.

The **AWS CLI v2** calls the same APIs as the console. Every click has an API action behind it, and most of them have a CLI command. Terraform is the right tool for infrastructure that should exist. The CLI is the right tool for the jobs around it: reports, cleanups, start and stop schedules, quick audits and one time fixes.

A good automation script answers four questions before it touches anything: which account am I in, which region, exactly which resources, and what would happen if I ran this for real.

---

## 2. Credentials and the Account Check

The production incident was a credentials problem, not a scripting problem. Long lived access keys in `~/.aws/credentials` and a default profile that points at prod are the usual cause.

- **People use SSO:** `aws configure sso` sets up a profile through IAM Identity Center, and `aws sso login --profile dev-admin` gets temporary credentials that expire on their own.
- **Pipelines use roles:** GitHub Actions or GitLab get a short lived session through OIDC. No keys are stored anywhere.
- **Servers use instance roles:** an EC2 instance profile or an ECS task role. The CLI finds these credentials automatically.

Then every script checks where it actually is before doing anything:

```bash
aws sts get-caller-identity --profile dev-admin
```

*This call needs no special permissions, so it works for any valid credentials.*

```plaintext
{
    "UserId": "AROAEXAMPLEID123456:anika",
    "Account": "111122223333",
    "Arn": "arn:aws:sts::111122223333:assumed-role/AWSReservedSSO_DevAdmin_0a1b2c3d4e5f6a7b/anika"
}
```

These environment variables change how the CLI behaves in scripts, and you will see them in most real ones:

| Variable | What it does | Why scripts set it |
|---|---|---|
| AWS_PROFILE | Picks a named profile | Never fall back to whatever default the machine has |
| AWS_REGION | Sets the region for every call | Resources in another region are invisible otherwise |
| AWS_PAGER="" | Turns off the pager | CLI v2 can open less and block the script |
| AWS_RETRY_MODE=standard | Retries throttled and failed calls | Large loops hit API rate limits |
| AWS_MAX_ATTEMPTS=5 | Caps how many tries each call gets | Retries without hanging forever |

---

## 3. Getting Exactly the Data You Need

Most AWS CLI scripts are really two steps: find the right resources, then act on them. Finding them well uses three options together.

![How data flows out of the AWS CLI, in two rows. First row: --filters, highlighted in yellow, where AWS filters on its side. Then paginated pages, which CLI v2 fetches all of. Then --query, also yellow, where JMESPath trims the result locally. Second row: --output text, plain tab separated values, then a bash array, ready for the next call, shown in black.](../images/scripting-aws-cli-automation/1796026341721-11038491.png)

*Filter on the AWS side first, then trim locally, then hand plain text to bash.*

| Option | Where it runs | Use it for |
|---|---|---|
| --filters | On the AWS side | Cutting results by tag, state or type before they are sent |
| --query | Locally, using JMESPath | Picking fields and conditions AWS cannot filter on |
| --output text | Locally | Tab separated values that bash can split |
| --output json | Locally | Piping to jq or saving a full record |
| --output table | Locally | Reports for people, never for parsing |
| --max-items | Locally, across pages | Limiting very large results |

#### A real report: unattached EBS volumes

```bash
aws ec2 describe-volumes --region ap-south-1 \
  --filters Name=status,Values=available \
  --query 'Volumes[].[VolumeId,Size,VolumeType,CreateTime]' \
  --output text | head -3

aws ec2 describe-volumes --region ap-south-1 \
  --filters Name=status,Values=available \
  --query 'sum(Volumes[].Size)'
```

*A volume with status available is attached to nothing but is still billed every month.*

This is what Anika saw on the dev account; your IDs and sizes will differ. The second command adds up the sizes in GiB.

```plaintext
vol-0a12b34c56d78e901	500	gp3	2025-11-03T06:41:12.512000+00:00
vol-0b98c76d54e32f109	200	gp2	2026-01-19T10:05:44.118000+00:00
vol-0c11d22e33f44a556	100	gp3	2026-03-27T12:22:09.904000+00:00
6350
```

> **Note**
> 
> CLI v2 follows pagination for you and returns every page. That is great for reports and dangerous for huge accounts. Filter with `--filters` first so fewer pages come back at all.

---

## 4. The Night Stop Script

Anika's first real script stops dev instances at night. It does not choose instances by team name. It only touches instances that their owners tagged `auto-stop=true`, which is an explicit opt in.

![Flow of the night stop script in two rows. First row: who am I, using sts get-caller-identity, highlighted in yellow. Then find instances with the tag auto-stop=true. Then a grey dry run check that prints the list and stops. When DRY_RUN=no, the flow continues to the second row: stop-instances with only the tagged IDs, then ec2 wait instance-stopped in yellow, then done with the count reported, shown in black.](../images/scripting-aws-cli-automation/1796026342686-51904705.png)

*The script proves its account first and does nothing real until asked.*

```bash
#!/usr/bin/env bash
set -euo pipefail

EXPECTED_ACCOUNT="111122223333"
export AWS_REGION="ap-south-1"
export AWS_PAGER=""
export AWS_RETRY_MODE="standard"
export AWS_MAX_ATTEMPTS=5
DRY_RUN="${DRY_RUN:-yes}"

account=$(aws sts get-caller-identity --query Account --output text)
if [[ "$account" != "$EXPECTED_ACCOUNT" ]]; then
  echo "Refusing to run: account is $account, expected $EXPECTED_ACCOUNT" >&2
  exit 1
fi

read -r -a ids <<< "$(aws ec2 describe-instances \
  --filters "Name=tag:auto-stop,Values=true" "Name=instance-state-name,Values=running" \
  --query 'Reservations[].Instances[].InstanceId' \
  --output text)"

if [[ ${#ids[@]} -eq 0 ]]; then
  echo "Nothing to stop in $AWS_REGION"
  exit 0
fi

echo "Found ${#ids[@]} instances: ${ids[*]}"
if [[ "$DRY_RUN" != "no" ]]; then
  echo "Dry run. Set DRY_RUN=no to stop them."
  exit 0
fi

aws ec2 stop-instances --instance-ids "${ids[@]}" \
  --query 'StoppingInstances[].[InstanceId,CurrentState.Name]' --output text
aws ec2 wait instance-stopped --instance-ids "${ids[@]}"
echo "Stopped ${#ids[@]} instances in $AWS_REGION"
```

*scripts/stop-dev.sh: checked with shellcheck.*

- **Account check:** if the credentials belong to any other account, the script exits before a single describe call.
- **Two filters:** AWS returns only running instances that carry the tag. Both filters are combined with AND.
- **Dry run by default:** forgetting a flag means nothing happens. Doing something real needs `DRY_RUN=no`, typed on purpose.
- **Waiter:** `aws ec2 wait instance-stopped` polls every 15 seconds and fails after 40 checks, so the script reports real success, not just a request sent.

A dry run on the dev account, then the real run, printed this:

```plaintext
Found 3 instances: i-0a1b2c3d4e5f60718 i-0b2c3d4e5f6071829 i-0c3d4e5f60718293a
Dry run. Set DRY_RUN=no to stop them.

Found 3 instances: i-0a1b2c3d4e5f60718 i-0b2c3d4e5f6071829 i-0c3d4e5f60718293a
i-0a1b2c3d4e5f60718	stopping
i-0b2c3d4e5f6071829	stopping
i-0c3d4e5f60718293a	stopping
Stopped 3 instances in ap-south-1
```

Many EC2 commands also accept `--dry-run`. It checks your permissions without doing anything, and a success shows up as an error named `DryRunOperation` with the message *Request would have succeeded, but DryRun flag is set*. It is handy for testing a new IAM role.

---

## 5. A Cleanup Script That Survives Failures

Deleting old snapshots looks like a one liner, but some snapshots cannot be deleted because an AMI still uses them. A good cleanup loop handles each item on its own, keeps going and reports what failed at the end.

```bash
#!/usr/bin/env bash
set -euo pipefail

export AWS_PAGER=""
DAYS="${DAYS:-30}"
DRY_RUN="${DRY_RUN:-yes}"
cutoff=$(date -u -d "$DAYS days ago" +%Y-%m-%d)
failed=0

while read -r snap_id started size; do
  if [[ "$DRY_RUN" != "no" ]]; then
    echo "would delete $snap_id from $started ($size GiB)"
    continue
  fi
  if aws ec2 delete-snapshot --snapshot-id "$snap_id"; then
    echo "deleted $snap_id"
  else
    echo "could not delete $snap_id" >&2
    failed=$((failed + 1))
  fi
done < <(aws ec2 describe-snapshots --owner-ids self \
  --filters "Name=tag:env,Values=dev" \
  --query "Snapshots[?StartTime<='${cutoff}'].[SnapshotId,StartTime,VolumeSize]" \
  --output text)

echo "Done. $failed snapshots could not be deleted."
[[ $failed -eq 0 ]]
```

*scripts/old-snapshots.sh: checked with shellcheck. date -d is GNU date, so run it on Linux, CloudShell or a CI runner, not on a Mac.*

- **--owner-ids self:** without it, describe-snapshots also lists public snapshots shared by others, which runs into the thousands.
- **StartTime<= cutoff:** the dates are ISO strings, so comparing them as text works for a day level cutoff.
- **if aws ... then:** one failed delete does not kill the loop under `set -e`.
- **Last line:** the script exits non zero if anything failed, so a scheduler marks the run as failed.

```plaintext
deleted snap-0f1e2d3c4b5a69788
An error occurred (InvalidSnapshot.InUse) when calling the DeleteSnapshot operation: The snapshot snap-0a9b8c7d6e5f40312 is currently in use by ami-0123456789abcdef0
could not delete snap-0a9b8c7d6e5f40312
deleted snap-0e4d3c2b1a0f98765
Done. 1 snapshots could not be deleted.
```

---

## 6. Running Scripts on a Schedule

A script on a laptop runs only when the laptop is open and someone remembers. Anika moved both scripts into GitHub Actions with OIDC, so the job gets a role in the dev account and nothing else.

```yaml
name: stop-dev-instances

on:
  schedule:
    - cron: "30 15 * * 1-5"
  workflow_dispatch:

permissions:
  id-token: write
  contents: read

jobs:
  stop:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::111122223333:role/dev-night-stopper
          aws-region: ap-south-1
      - name: Stop tagged dev instances
        run: ./scripts/stop-dev.sh
        env:
          DRY_RUN: "no"
```

*.github/workflows/stop-dev.yml: checked with actionlint and yamllint. GitHub cron runs in UTC, so 15:30 UTC is 9 PM IST.*

| Where to run it | Good for | Keep in mind |
|---|---|---|
| AWS CloudShell | One off runs and testing, free in the console | Not a scheduler; sessions time out |
| GitHub Actions schedule | Teams already on GitHub, easy reviews | Cron is UTC and runs can start a few minutes late |
| EventBridge Scheduler with Lambda | Fully inside AWS, no outside runner | Usually rewritten in Python with boto3 |
| Systems Manager Automation | Patching and instance tasks at scale | More setup, very AWS specific |
| Cron on an EC2 instance | Quick start | One more server to patch and watch |

The IAM role should allow only what the script does: `ec2:DescribeInstances` and `ec2:StopInstances`, ideally with a condition that the instance carries the `auto-stop` tag.

---

## 7. Anika's Fridays, Replayed Properly

1. **Tag:** owners add `auto-stop=true` to dev instances that can sleep at night.
2. **Test:** each script runs in CloudShell with the default dry run and the output is checked by a teammate.
3. **Schedule:** GitHub Actions stops tagged instances at 9 PM on weekdays and starts them at 9 AM.
4. **Clean:** a weekly job deletes dev snapshots older than 30 days and posts the failures.
5. **Report:** a Monday job posts unattached volumes and their total GiB for owners to review.

Within a month the Friday console session was gone, and the bill dropped by about ₹2.5 lakh a month, mostly from dev servers sleeping 13 hours a night and all weekend. The production account was never touched again, because no script would run there.

> 💡 **What changed**
> 
> The commands were the same ones the teammate had used. What changed was the order: prove the account, filter on tags people chose, print a dry run, act, then wait and report. The script refuses to guess.

---

## 8. Common Myths

**✅ Pros**

- Reality: a read only check like sts get-caller-identity costs nothing and prevents the worst mistakes.
- Reality: CLI v2 follows pagination automatically, but filters still decide how much data you pull.
- Reality: temporary credentials through SSO and OIDC work fine for scripts and pipelines.
- Reality: the CLI and Terraform do different jobs and most teams use both.

**❌ Cons**

- Myth: checking the account in every script is overkill.
- Myth: describe calls only return the first page, so big accounts need manual loops.
- Myth: scripts need long lived access keys because SSO is only for people.
- Myth: once you have Terraform you should never script the AWS CLI.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Relying on the default profile | The script runs in whatever account the machine points at | Set AWS_PROFILE and check the account ID |
| Selecting resources by name or team | Shared names catch resources you did not mean | Use an explicit opt in tag like auto-stop=true |
| Parsing --output table | Borders and wrapping break the script | Use --output text or json with jq |
| Filtering only with --query | Every page is downloaded first, slow and throttled | Use --filters, then --query for the rest |
| Forgetting the region | The script finds nothing and reports success | Set AWS_REGION or loop over regions on purpose |
| No dry run | The first test is a real delete | Default to dry run and require DRY_RUN=no |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you make an AWS CLI script safe? | Account check with sts get-caller-identity, explicit region and profile, tag filters, dry run, least privilege role |
| What is the difference between --filters and --query? | Filters run on the AWS side; query is JMESPath run locally on the result |
| How do you wait for a resource state in a script? | Use aws ... wait commands, which poll with a limit, never sleep loops |
| How does a pipeline get AWS credentials? | OIDC to an IAM role, short lived session, no stored keys |
| How do you handle throttling in loops? | AWS_RETRY_MODE standard or adaptive, AWS_MAX_ATTEMPTS, fewer calls through filters |

#### A weak answer and a strong one

> I write bash scripts with aws ec2 commands and run them from my laptop with my access keys.

> Every script first runs sts get-caller-identity and exits if the account ID is not the one it expects. It sets the region and turns off the pager, finds resources with --filters on an opt in tag, trims with --query and --output text, and defaults to a dry run. Real runs happen from GitHub Actions through OIDC with a role that can only describe and stop tagged instances, and an ec2 waiter confirms the final state.

The strong answer shows that the candidate has thought about where a script runs and what it is allowed to touch, which is exactly what went wrong in Anika's incident.

---

## 11. Try This Today

Open **AWS CloudShell** from the console of a free tier account. It has the AWS CLI v2 preinstalled and costs nothing. Everything below only reads data.

- **Who am I:** run `aws sts get-caller-identity --query Account --output text`.
- **Regions:** run `aws ec2 describe-regions --query 'Regions[].RegionName' --output text` and count them with `wc -w`.
- **Filters vs query:** list your instances with `--filters Name=instance-state-name,Values=running`, then get the same list with only `--query` and compare.
- **Unattached disks:** run the describe-volumes report from section 3 in each region you use.
- **Script it:** save `stop-dev.sh` with your own account ID, run it in dry run mode and run shellcheck on it.

---

## 12. Key Takeaways

- AWS CLI automation handles the jobs around your infrastructure: reports, cleanups, schedules and audits.
- Every script proves its account with sts get-caller-identity and sets its region and profile explicitly.
- Filter on the AWS side with --filters, trim with --query and hand --output text to bash.
- Default to a dry run, act only on opt in tags, and confirm results with aws wait commands.
- Run scheduled scripts from a pipeline with an OIDC role, never from a laptop with stored keys.
- Next up is **SSH Automation**, which shows how to run commands across many servers safely with keys, config files and loops.
