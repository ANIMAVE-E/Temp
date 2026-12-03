# Notifications

*CI/CD › Monitoring & Notifications*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-notifications

Shaurya was a platform engineer at an insurance tech company in Pune. Forty engineers looked after 22 services, and every pipeline sent an email to the `dev-all` mailing list when it finished. Pass or fail, pull request or production, it did not matter. That came to about 600 emails a day, so within a month every single engineer had an Outlook rule that moved them into a folder nobody opened.

On a Tuesday at 4:15 PM, the production deploy of the claims service failed halfway. A database migration had already run, but the new code never went live, so the old code started failing on 18% of claim submissions. The pipeline did its job and sent a failure email. It landed in the folder, next to 140 success emails from that afternoon.

Customer support raised the alarm at 6:55 PM, two hours and forty minutes later, after more than 900 claims had failed. In the review, Shaurya's manager asked a simple question: "We had a notification. Why did nobody see it?" The answer was that the team had notifications, but no notification design. This lesson is about building one.

![Map of this topic. A black header node reads Notifications and points to six parts. What it is, covering event, rule, channel and audience. Events worth sending, such as failed, fixed and deployed. Built in options in GitHub, GitLab and Jenkins. From the pipeline, using a webhook script and post blocks. The notification matrix, deciding who hears what. And interview questions, what they really ask.](../images/ci-cd-notifications/1796025211192-325641956.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a CI/CD Notification Is

> 💡 **In one line**
> 
> A CI/CD notification is an automatic message, sent when a pipeline event happens, that tells a specific audience what happened, where, and what they should look at next.

Every notification has four parts, and a problem in any one of them breaks the whole thing.

- **Event:** the thing that happened, such as a failed build on `main`, a finished deploy or a job waiting for approval.
- **Rule:** the condition that decides whether this event deserves a message at all, usually based on branch, stage and result.
- **Channel:** how the message travels: a chat tool like Slack or Microsoft Teams, email, a built in GitHub or GitLab alert, or a generic webhook.
- **Audience:** the people or system that should act: the commit author, the team, the on call engineer or business stakeholders.

Shaurya's setup had a channel and an audience, but no real rule. Every event went to everyone, so in practice the notification reached nobody.

---

## 2. Which Events Deserve a Notification

The first design question is not "Slack or email?". It is "which events would make someone do something different?" Here is a starting point most teams can use.

| Event | Who needs it | Typical channel | Urgency |
|---|---|---|---|
| Pull request checks failed | The author of that PR | Built in GitHub or GitLab alert | Low, fix before merge |
| Build or tests failed on `main` | The whole team | Team chat channel | Medium, fix today |
| `main` is green again after a failure | The whole team | Same channel, as a reply | Information |
| Production deploy started and finished | Team and support | Deploys chat channel | Information |
| Production deploy failed | On call engineer | Paging tool plus chat | High, act now |
| Deploy waiting for manual approval | The approvers | Chat mention or email | Medium |
| Nightly scheduled job failed | Owner of that job | Chat or email | Medium |
| Every successful PR run | Nobody | None, it shows in the UI | None |

Notice the last row. Success on a pull request is the normal case, and the PR page already shows a green tick. Sending it anywhere else is pure noise. The *fixed* event is the opposite. It is cheap to send and very valuable, because it tells everyone the fire is out.

---

## 3. How a Notification Flows

![Flow of a notification from top to bottom. A pipeline event, such as deploy failed on main. A rule matches it on branch, stage and result, highlighted in yellow. A message is built with what happened, where, who and a link. A channel delivers it through chat, email or a webhook. At the bottom, in black, the right people act within minutes.](../images/ci-cd-notifications/1796025212250-863758651.png)

*A notification only works when every step in this chain is designed, not just the channel.*

Most broken setups fail at the rule step or the message step. A rule that matches everything creates noise. A message like "Build finished" with no branch, commit or link forces the reader to go hunting, and most people simply will not.

A useful message answers five things in one glance: what happened, to which service and environment, from which commit and author, how bad it is, and a direct link to the run. Everything else is optional.

---

## 4. Built In Notifications You Already Have

Before writing any scripts, use what the CI tool already gives you. These settings are free and need no secrets.

| Tool | Where to set it | What it does |
|---|---|---|
| GitHub Actions | Your account Settings, Notifications, Actions section | Web or email alerts for runs you triggered, with an option to only notify for failed workflows |
| GitLab CI/CD | Your notification level set to Custom | Choose Failed pipeline, Fixed pipeline and Successful pipeline per project or group |
| GitLab CI/CD | Project Settings, Integrations, Pipeline status emails | Emails a recipient list, can notify only broken pipelines, filtered by branch |
| Jenkins | `post` section of the Jenkinsfile | Runs steps on conditions such as failure, fixed or regression |
| Azure Pipelines | Project settings, Notifications | Subscriptions such as "a build fails" sent to people or teams |

On GitHub, notifications for a run go to the person who triggered it. For scheduled workflows they go to the user who last changed the cron schedule in the workflow file, which surprises many teams when that person leaves the company. For PR authors, this built in alert is usually all they need.

> **Note**
> 
> Built in alerts are personal. They tell one person about their own run. Team wide events, like a broken `main` or a production deploy, need a message to a shared place, which means sending it from the pipeline.

---

## 5. Sending Notifications From the Pipeline

Shaurya wanted one small script that every pipeline could reuse. Slack and Mattermost incoming webhooks both accept a JSON body with a `text` field, so one script covers both.

```bash
#!/usr/bin/env bash
set -euo pipefail

usage="usage: notify.sh <started|success|failure|cancelled> <message> <link>"
status="${1:?$usage}"
message="${2:?$usage}"
link="${3:?$usage}"
: "${CHAT_WEBHOOK_URL:?CHAT_WEBHOOK_URL is not set}"

case "$status" in
  started) icon=":rocket:" ;;
  success) icon=":white_check_mark:" ;;
  failure) icon=":red_circle:" ;;
  cancelled) icon=":white_circle:" ;;
  *) echo "unknown status: $status" >&2; exit 2 ;;
esac

text="${icon} ${message}"$'\n'"${link}"

jq -n --arg text "$text" '{text: $text}' |
  curl -sS -f --retry 3 --max-time 10 -X POST \
    -H 'Content-Type: application/json' --data @- "$CHAT_WEBHOOK_URL"
```

*scripts/notify.sh. `jq` builds valid JSON even when a commit message has quotes. `--retry 3` handles short network blips and `--max-time 10` stops a slow endpoint from hanging the job.*

Now the deploy workflow announces the start and the result of every production deploy:

```yaml
name: deploy-claims

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-24.04
    environment: production
    env:
      CHAT_WEBHOOK_URL: ${{ secrets.DEPLOYS_WEBHOOK_URL }}
      RUN_URL: ${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}
    steps:
      - uses: actions/checkout@v5

      - name: Announce start
        continue-on-error: true
        run: ./scripts/notify.sh started "claims-api to production by $GITHUB_ACTOR (${GITHUB_SHA::7})" "$RUN_URL"

      - name: Deploy
        run: ./scripts/deploy.sh production

      - name: Announce result
        if: always()
        continue-on-error: true
        env:
          JOB_STATUS: ${{ job.status }}
        run: ./scripts/notify.sh "$JOB_STATUS" "claims-api to production is $JOB_STATUS (${GITHUB_SHA::7})" "$RUN_URL"
```

*.github/workflows/deploy.yml. The webhook URL comes from a secret, never from the file.*

Three details carry the weight here. `if: always()` makes the last step run even when Deploy fails, and `job.status` is then `success`, `failure` or `cancelled`. `continue-on-error: true` means a broken webhook can never block a deploy. And `job.status` is passed through `env` instead of being pasted into the script, which is the safe habit for any expression. When the deploy fails, the deploys channel shows this:

```plaintext
:rocket: claims-api to production by shaurya-d (9e1b4c2)
https://github.com/pune-insure/claims-api/actions/runs/13820045117
:red_circle: claims-api to production is failure (9e1b4c2)
https://github.com/pune-insure/claims-api/actions/runs/13820045117
```

*Two messages in Slack, with the emoji codes shown as icons. Your repository, user and run ID will differ.*

#### The same idea in Jenkins

Jenkins declarative pipelines have a `post` section with conditions. The ones that matter most for notifications are `failure`, `fixed` (this run passed, the previous one failed or was unstable) and `regression` (this run failed, unstable or aborted after a success).

```groovy
pipeline {
  agent any
  stages {
    stage('Deploy') {
      steps {
        sh './scripts/deploy.sh production'
      }
    }
  }
  post {
    regression {
      withCredentials([string(credentialsId: 'deploys-webhook', variable: 'CHAT_WEBHOOK_URL')]) {
        sh './scripts/notify.sh failure "claims-api deploy broke" "$BUILD_URL"'
      }
    }
    fixed {
      withCredentials([string(credentialsId: 'deploys-webhook', variable: 'CHAT_WEBHOOK_URL')]) {
        sh './scripts/notify.sh success "claims-api deploy is green again" "$BUILD_URL"'
      }
    }
  }
}
```

*The single quotes around each `sh` command let the shell, not Groovy, expand the variables, so the secret never lands in the build log through string interpolation.*

Using `regression` and `fixed` instead of plain `failure` and `success` means the team hears about a change of state, not every repeat. Ten failures in a row produce one message, and the recovery produces one more.

---

## 6. Designing the Notification Matrix

A notification matrix is a small table, agreed by the team, that maps each event to an audience and a channel. Shaurya drew it on a whiteboard first:

![Notification routing from top to bottom. A black node, pipeline event, any run finishes, leads to a yellow question node: who must act on it, decided by branch, stage and result. If a PR check failed, it goes to the PR author through a built in GitHub alert. If main broke or was fixed, it goes to the team channel as one chat message. If a production deploy failed, the on call engineer is paged right away, highlighted in yellow. From the team channel, when a deploy finished, a grey node shows stakeholders receiving a release email.](../images/ci-cd-notifications/1796025213297-966977056.png)

*Each event goes to the smallest audience that can act on it.*

> 💡 **The rule Shaurya used**
> 
> For every notification, write down who receives it and what they will do next. If nobody can name the action, the notification is noise and should be deleted, however useful it feels.

- **One channel per purpose:** `#deploys` for deploy start and finish, `#ci-main` for `main` breaking and recovering. Never mix these with general chat.
- **Change of state, not every run:** notify when something breaks and when it recovers, not on every repeat failure.
- **Thread follow ups:** replies about the same run go under the first message, so the channel stays readable.
- **Personal beats broadcast:** a PR failure goes to its author, not to 40 people.
- **Notifications must not break deploys:** every notify step is allowed to fail without failing the pipeline.

---

## 7. Shaurya's Notifications, Rebuilt Properly

Shaurya rolled out the new design over two weeks.

1. **Turned off the mailing list:** removed `dev-all` from every pipeline, which cut about 600 emails a day to zero.
2. **Asked engineers to set personal alerts:** GitHub notifications for Actions set to failed workflows only.
3. **Created two channels:** `#deploys` for production deploys, `#ci-main` for `main` breaking and recovering.
4. **Shipped notify.sh:** one shared script, called from every deploy workflow with start and result messages.
5. **Connected paging:** a failed production deploy now also pages the on call engineer, which the Failure Alerts topic covers in depth.
6. **Tested it:** ran a staging deploy with a deliberate `exit 1` to see every message and link arrive.

Six weeks later, another migration failure hit the claims service at 3:40 PM. The red message appeared in `#deploys` within 20 seconds, the on call engineer was paged, and the rollback was live by 3:52 PM. Only 31 claims failed in those twelve minutes, and support had the details before the first customer called.

---

## 8. Common Myths

**✅ Pros**

- Reality: fewer, targeted notifications get read; floods get filtered into folders.
- Reality: the event and the audience matter more than the tool that carries the message.
- Reality: built in GitHub and GitLab alerts handle personal PR failures well for free.
- Reality: a recovery message is one of the most useful notifications a team can send.

**❌ Cons**

- Myth: notifying everyone about everything means nothing gets missed.
- Myth: picking between Slack and email is the main design decision.
- Myth: you need custom scripts for every kind of notification.
- Myth: only failures are worth a message.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Notifying on every run | People filter the messages away, like Shaurya's team did | Notify on failures, recoveries and deploys only |
| Message says only "Build finished" | Readers cannot tell which service, branch or commit | Include service, environment, commit, author and run link |
| Webhook URL written in the YAML | Anyone with read access can post to the channel | Keep it in a CI secret |
| Notify step can fail the pipeline | A Slack outage blocks production deploys | Use `continue-on-error` or tolerate errors |
| Pasting `${{ }}` expressions into scripts | Untrusted values like branch names can inject shell code | Pass expressions through `env` |
| Never testing notifications | A rotated secret breaks them silently | Trigger a test failure after every change |

---

## 10. Interview Questions on This Topic

Interviewers ask this to see if you think about the people on the receiving end, not just the YAML.

| Question | What a strong answer includes |
|---|---|
| Which pipeline events should notify someone? | Failures on main, recoveries, deploys, approvals; not routine PR success |
| How do you decide who receives a notification? | Smallest audience that can act: author, team, on call or stakeholders |
| How do you avoid notification fatigue? | Change of state only, separate channels, threads, delete unused alerts |
| What should a notification message contain? | Service, environment, result, commit, author and a direct run link |
| How do you keep notifications from breaking pipelines? | Notify steps allowed to fail, secrets for URLs, retries with timeouts |

#### A weak answer and a strong one

> I configure the pipeline to send an email to the team whenever it runs, so everyone stays updated.

> I start with a matrix: PR failures go to the author through built in GitHub alerts, main breaking and recovering goes to one team channel, production deploys post start and result to a deploys channel, and a failed production deploy pages on call. Messages carry service, environment, commit, author and a run link. Notify steps cannot fail the deploy, and webhook URLs live in secrets. At my last team this replaced 600 daily emails with about 15 useful messages.

The strong answer shows design, message content, safety and a measurable result, which is exactly what an interviewer wants to hear.

---

## 11. Try This Today

Build a small notification setup for free in about 30 minutes.

- **Set your personal alerts:** in GitHub, open Settings, Notifications, and set Actions to only notify for failed workflows.
- **Create a free Slack workspace:** add a `#deploys` channel and an incoming webhook for it, then save the URL as a repository secret named `DEPLOYS_WEBHOOK_URL`.
- **Add the files:** copy `notify.sh` and the workflow from section 5 into a public repository, with a `deploy.sh` that prints a line.
- **Watch both results:** push once with a passing deploy, then once with `exit 1` in `deploy.sh`, and compare the messages.
- **Write your matrix:** list five events for a project you know and decide the audience and channel for each.

---

## 12. Key Takeaways

- A notification has four parts: event, rule, channel and audience, and the rule is where most setups fail.
- Send failures, recoveries, deploys and approvals; leave routine PR success in the CI interface.
- Use built in GitHub, GitLab or Jenkins alerts for personal events, and pipeline messages for team events.
- Every message needs service, environment, result, commit, author and a direct run link.
- Notify steps must never block a deploy, and webhook URLs always live in secrets.
- Next up is **Slack Notifications**, which shows how to send rich, threaded and updatable messages to the chat tool most teams already live in.
