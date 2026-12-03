# Slack Notifications

*CI/CD › Monitoring & Notifications*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-slack-notifications

Navya was a site reliability engineer at a food delivery startup in Hyderabad. Nine services shipped to production about 35 times a day, and every deploy pipeline ran a one line `curl` that posted to the `#deployments` Slack channel. Each deploy sent three messages: started, halfway, finished. The text was always the same: `Deployment: success`. No service name, no version, no link.

On the evening of an IPL final, orders peaked at about 4,000 a minute. At 8:42 PM, checkout errors jumped. Two deploys had gone out within a minute of each other, and the channel showed six identical green messages. Nobody could tell which service had changed or which version was live. The team spent 25 minutes reading pipeline logs one by one before rolling back the order service, and about 1,800 orders were delayed or cancelled.

Slack was not the problem. The messages were. Navya was asked to fix the channel before the next match weekend, and this lesson follows that fix.

![Map of this topic. A black header node reads Slack Notifications and points to six parts. Two ways in, a webhook or a bot token. Your first webhook, how to create it and test it with curl. Block Kit messages with a header, fields and links. From GitHub Actions using slack-github-action v2. One message per deploy, using update and threads. Errors and interviews, covering limits and real questions.](../images/ci-cd-slack-notifications/1796025470638-523676509.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Slack Notifications Are

> 💡 **In one line**
> 
> A Slack notification is a message that a pipeline posts into a Slack channel through Slack's APIs, either with an incoming webhook URL or with a bot token, so the team sees build and deploy events where they already talk.

Slack works well for CI/CD events because the conversation happens next to the event. When a deploy fails, people can reply in a thread under the message, tag the owner and share the fix in the same place. That only works if every message clearly says what happened, to which service, and links to the run.

There are exactly two ways for a pipeline to post. Picking the right one decides what your messages can do later.

---

## 2. Incoming Webhook or Bot Token

![Two ways a pipeline posts to Slack. A black node, the pipeline step using curl or the Slack action, splits in two. On the left, an incoming webhook, where the URL itself is the secret, and Slack replies with the plain text ok, a fixed channel and no ts. On the right, highlighted in yellow, a bot token starting with xoxb calling the chat.postMessage API, where Slack replies with JSON that includes the channel and ts. Both lead to a black node: the message in the channel, where the team sees it.](../images/ci-cd-slack-notifications/1796025472122-617549253.png)

*The bot token path returns a message timestamp, ts, which is what makes updates and threads possible.*

|  | Incoming webhook | Bot token with chat.postMessage |
|---|---|---|
| Secret | The webhook URL itself | A bot token starting with `xoxb-` |
| Channel | Fixed when the webhook is created | Any channel the bot is a member of |
| Setup | Two minutes, no scopes to choose | Add the `chat:write` scope and invite the bot |
| Response | Plain text `ok` | JSON with `ok`, `channel` and `ts` |
| Update or thread later | Not practical, no message ID comes back | Yes, with `chat.update` and `thread_ts` |
| Best for | Simple one off alerts | Deploy messages that change state |

Many teams start with a webhook and move to a bot token once they want a single message per deploy. Both are created from a Slack app at `api.slack.com/apps`, and both are secrets: anyone who has the URL or the token can post as your app.

---

## 3. Your First Incoming Webhook

These steps work on a free Slack workspace. You need permission to install apps in that workspace.

1. **Create the app:** open `api.slack.com/apps`, choose Create New App, then From scratch, name it `ci-bot` and pick your workspace.
2. **Turn on webhooks:** open Incoming Webhooks in the app settings and switch Activate Incoming Webhooks on.
3. **Pick a channel:** click Add New Webhook, choose `#deployments` and allow it.
4. **Copy the URL:** it looks like `https://hooks.slack.com/services/T.../B.../...`. Treat it like a password.
5. **Save it as a secret:** in GitHub, add it under Settings, Secrets and variables, Actions as `SLACK_WEBHOOK_URL`.

Test it from a terminal before touching any pipeline. Export the URL in your shell first; never paste it into a file you commit.

```bash
curl -sS -X POST -H 'Content-Type: application/json' \
  --data '{"text":"Test from the CI setup :wave:"}' \
  "$SLACK_WEBHOOK_URL"
```

*A JSON body with a `text` field is the smallest valid webhook message.*

```plaintext
ok
```

*Slack answers with HTTP 200 and the plain text ok. The message appears in the channel you picked.*

---

## 4. Building Messages With Block Kit

Plain text works, but Block Kit gives structure: a header, labelled fields and links. Navya designed one message that answers every question the team had during the IPL incident.

```json
{
  "text": "order-service v412 deployed to production",
  "blocks": [
    {
      "type": "header",
      "text": { "type": "plain_text", "text": "order-service deployed to production" }
    },
    {
      "type": "section",
      "fields": [
        { "type": "mrkdwn", "text": "*Version*\nv412 (`3c7e91a`)" },
        { "type": "mrkdwn", "text": "*Deployed by*\nnavya-r" },
        { "type": "mrkdwn", "text": "*Duration*\n4m 12s" },
        { "type": "mrkdwn", "text": "*Result*\n:white_check_mark: success" }
      ]
    },
    {
      "type": "section",
      "text": { "type": "mrkdwn", "text": "<https://github.com/zaika-eats/order-service/actions/runs/13931188420|Open the run>" }
    },
    {
      "type": "context",
      "elements": [{ "type": "mrkdwn", "text": "GitHub Actions, workflow deploy-prod" }]
    }
  ]
}
```

*payload.json. You can paste this into Slack's Block Kit Builder to preview it before sending.*

- **text:** the top level fallback. Slack uses it in push notifications and screen readers, so always set it even when you send blocks.
- **header:** large bold title, plain text only.
- **section with fields:** a two column grid of short label and value pairs, written in Slack's `mrkdwn` format.
- **Links:** use `<url|label>`, Slack's own link syntax, not Markdown's square brackets.
- **context:** small grey text for secondary details.

> **Note**
> 
> Slack's mrkdwn is not normal Markdown. Bold is `*single stars*`, not double, and links use angle brackets. Messages written in GitHub style Markdown show up with stray symbols.

---

## 5. Sending From GitHub Actions

The official `slackapi/slack-github-action` handles both webhooks and API methods. In version 2, the payload can be written as YAML right inside the workflow.

```yaml
name: deploy-prod

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-24.04
    environment: production
    steps:
      - uses: actions/checkout@v5

      - name: Deploy
        run: ./scripts/deploy.sh production

      - name: Post result to Slack
        if: always()
        continue-on-error: true
        uses: slackapi/slack-github-action@v2
        with:
          webhook: ${{ secrets.SLACK_WEBHOOK_URL }}
          webhook-type: incoming-webhook
          payload: |
            text: "order-service deploy to production: ${{ job.status }}"
            blocks:
              - type: section
                text:
                  type: mrkdwn
                  text: "*order-service* to production: *${{ job.status }}*\n<${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}|Open the run>"
```

*`webhook-type: incoming-webhook` tells the action which kind of URL it has. `if: always()` posts even when Deploy fails.*

`continue-on-error: true` matters more than it looks. If Slack has an outage or someone revokes the webhook, the deploy still finishes. A notification should never be the reason a release fails.

#### Other CI tools

| Tool | Usual way to post to Slack |
|---|---|
| GitLab CI/CD | The GitLab for Slack app, set up from the project's Integrations page, with pipeline events chosen per project |
| Jenkins | Slack Notification plugin and the `slackSend` step in a `post` block |
| Azure Pipelines | The Azure Pipelines app for Slack, using `/azpipelines subscribe` in a channel |
| Any tool | A `curl` call to a webhook or to `chat.postMessage` |

---

## 6. One Message per Deploy: Update and Thread

Navya's biggest change was this: one deploy, one message. The message starts as "Deploying", then changes in place to "Deployed" or "Deploy failed". Details go into a thread under it. This needs a bot token, because only the API returns the message timestamp, `ts`, that identifies the message.

Create the token in the same Slack app: under OAuth and Permissions add the `chat:write` bot scope, reinstall the app, copy the `xoxb-` token into a secret named `SLACK_BOT_TOKEN`, and run `/invite @ci-bot` in the channel. Check it with one call:

```bash
curl -sS -X POST https://slack.com/api/chat.postMessage \
  -H "Authorization: Bearer $SLACK_BOT_TOKEN" \
  -H 'Content-Type: application/json; charset=utf-8' \
  --data '{"channel":"C07Q2KD8ZMX","text":"Token test from CI"}' \
  | jq '{ok, channel, ts, error}'
```

*Use the channel ID, which you can copy from the channel details in Slack, rather than the channel name.*

```plaintext
{
  "ok": true,
  "channel": "C07Q2KD8ZMX",
  "ts": "1764489612.123459",
  "error": null
}
```

*A successful call. The ts value is the ID of this message, and yours will differ.*

![One message per deploy in two rows. Top row: deploy starts and posts with the bot token, Slack returns ts, the message timestamp ID, highlighted in yellow, then the deploy runs while a step output keeps ts. Bottom row: chat.update changes the same message to the new status, highlighted in yellow, on failure a thread reply adds the logs, and the black outcome is one message per deploy.](../images/ci-cd-slack-notifications/1796025473169-170859599.png)

*Saving ts from the first call is what lets every later step point at the same message.*

```yaml
name: deploy-prod

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-24.04
    environment: production
    steps:
      - uses: actions/checkout@v5

      - name: Short SHA
        id: meta
        run: echo "sha=${GITHUB_SHA::7}" >> "$GITHUB_OUTPUT"

      - name: Post deploy start
        id: slack
        continue-on-error: true
        uses: slackapi/slack-github-action@v2
        with:
          method: chat.postMessage
          token: ${{ secrets.SLACK_BOT_TOKEN }}
          payload: |
            channel: ${{ vars.SLACK_DEPLOYS_CHANNEL_ID }}
            text: ":hourglass_flowing_sand: Deploying order-service ${{ steps.meta.outputs.sha }} to production"

      - name: Deploy
        run: ./scripts/deploy.sh production

      - name: Update the same message
        if: always() && steps.slack.outputs.ts != ''
        continue-on-error: true
        uses: slackapi/slack-github-action@v2
        with:
          method: chat.update
          token: ${{ secrets.SLACK_BOT_TOKEN }}
          payload: |
            channel: ${{ steps.slack.outputs.channel_id }}
            ts: "${{ steps.slack.outputs.ts }}"
            text: "${{ job.status == 'success' && ':white_check_mark: Deployed' || ':red_circle: Deploy failed for' }} order-service ${{ steps.meta.outputs.sha }} to production"

      - name: Reply in thread on failure
        if: failure() && steps.slack.outputs.ts != ''
        continue-on-error: true
        uses: slackapi/slack-github-action@v2
        with:
          method: chat.postMessage
          token: ${{ secrets.SLACK_BOT_TOKEN }}
          payload: |
            channel: ${{ steps.slack.outputs.channel_id }}
            thread_ts: "${{ steps.slack.outputs.ts }}"
            text: "Deploy step failed. Logs: ${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}"
```

*The first Slack step has `id: slack`, so later steps read its `ts` and `channel_id` outputs. The channel ID sits in a repository variable, not a secret, because it is not sensitive.*

`chat.update` needs the channel ID, not a name, which is why the later steps use the `channel_id` output. The `ts` value is quoted in YAML so it stays a string. The `steps.slack.outputs.ts != ''` checks skip the follow ups cleanly if the first post failed.

The next match weekend tested it. At 9:05 PM a payment service deploy failed its health check. The channel showed one red line, *Deploy failed for payment-service 81d0e4f*, with the logs in a thread underneath. The on call engineer rolled back in four minutes, and the order dashboard never moved.

---

## 7. When Slack Says No: Errors and Limits

Webhooks and the Web API report errors differently, and this catches people out.

| Error | Where you see it | What it means |
|---|---|---|
| `invalid_payload` | Webhook, HTTP 400 | The JSON is malformed or the blocks are invalid |
| `no_service` | Webhook, HTTP 404 | The webhook was removed or the app was uninstalled |
| `channel_is_archived` | Webhook, HTTP 410 | The target channel was archived |
| `not_in_channel` | Web API, HTTP 200 with `ok: false` | The bot was never invited to that channel |
| `invalid_auth` | Web API, HTTP 200 with `ok: false` | The token is wrong, revoked or rotated |
| `ratelimited` | HTTP 429 with a `Retry-After` header | Too many messages; wait that many seconds |

> 💡 **The trap with the Web API**
> 
> Slack's Web API returns HTTP 200 even when the call fails, with `"ok": false` in the body. So `curl -f` alone will happily report success. Always check the `ok` field, which the official action does for you.

For volume, plan on about one message per second per channel; Slack allows short bursts but will start returning 429 if a pipeline fans out dozens of posts at once. That is one more reason to send one updated message per deploy instead of many.

---

## 8. Common Myths

**✅ Pros**

- Reality: one message that updates in place is easier to read than three separate posts.
- Reality: a webhook URL is a credential, and anyone with it can post to your channel.
- Reality: a Web API call can fail while still returning HTTP 200.
- Reality: Block Kit is just JSON, and the free Block Kit Builder previews it instantly.

**❌ Cons**

- Myth: more Slack messages per deploy give the team more visibility.
- Myth: a webhook URL is harmless because it can only post messages.
- Myth: if curl does not error, the message was delivered.
- Myth: rich Slack messages need a full Slack app with a server behind it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Webhook URL committed to the repo | Anyone can post to the channel, and the URL may get revoked | Store it as a CI secret and rotate it if leaked |
| Sending blocks without `text` | Push notifications show nothing useful | Always set a fallback `text` |
| Using Markdown `**bold**` and `[link](url)` | Stray symbols in the message | Use mrkdwn `*bold*` and `<url\|label>` |
| Forgetting to invite the bot | Every call fails with `not_in_channel` | Run `/invite @ci-bot` in the channel |
| Channel name in `chat.update` | The update fails with `channel_not_found` | Use the channel ID returned by the first post |
| Slack step can fail the job | A Slack outage blocks a production release | Add `continue-on-error: true` |

---

## 10. Interview Questions on This Topic

Slack integration questions are common for DevOps and SRE roles, often as part of a "design our deploy pipeline" discussion.

| Question | What a strong answer includes |
|---|---|
| Webhook or bot token, which would you use? | Webhook for simple alerts; bot token when you need ts, updates and threads |
| How do you keep Slack credentials safe? | CI secrets, least scope like `chat:write`, rotation, never in code |
| How do you stop a deploy channel getting noisy? | One message per deploy updated in place, details in threads |
| Your Slack step says success but no message appeared. Why? | Web API returns 200 with `ok: false`; check the error such as `not_in_channel` |
| What if Slack is down during a release? | Notify steps use `continue-on-error`, so the deploy still completes |

#### A weak answer and a strong one

> I add a curl to the Slack webhook at the end of the pipeline that says the deployment succeeded or failed.

> For deploys I use a bot token with only chat:write. The first step posts "Deploying" with chat.postMessage and saves the ts, the last step uses chat.update on that ts to show the result, and failures add the log link as a thread reply. Messages carry service, version, author and a run link, written in Block Kit. Slack steps use continue-on-error, and I check the ok field because the Web API returns 200 on errors. On my last team this cut the deploy channel from about 100 messages a day to 35.

The strong answer picks the right method for a reason, shows awareness of real failure modes and ends with a measurable result.

---

## 11. Try This Today

Everything here works on Slack's free plan and a public GitHub repository, in about 40 minutes.

- **Create a free workspace:** with a `#deployments` channel and a Slack app called `ci-bot`.
- **Test a webhook:** create one, send the `curl` from section 3 and see `ok`.
- **Preview a message:** paste the JSON from section 4 into Block Kit Builder and change the fields.
- **Build the update flow:** add the `chat:write` scope, invite the bot, add the secrets and copy the workflow from section 6.
- **Break it on purpose:** make `deploy.sh` end with `exit 1` and confirm the message turns red with a thread reply.

---

## 12. Key Takeaways

- Pipelines post to Slack with an incoming webhook or a bot token, and both are secrets.
- Webhooks are quick but return only `ok`; the Web API returns `ts`, which enables updates and threads.
- Block Kit messages should carry service, version, author, result and a run link, plus a fallback `text`.
- One message per deploy, updated with `chat.update`, keeps a busy channel readable.
- The Web API returns HTTP 200 on errors, and Slack steps must never block a deploy.
- Next up is **Email Notifications**, which covers reaching people outside chat, such as managers, auditors and clients, with emails that actually land in the inbox.
