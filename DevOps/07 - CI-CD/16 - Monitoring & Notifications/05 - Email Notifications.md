# Email Notifications

*CI/CD › Monitoring & Notifications*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-email-notifications

Advik was a DevOps engineer at an IT services company in Noida, working on a loan origination platform for a private bank. The bank's change management policy was strict: after every production release, the bank's release approvers and its compliance mailbox had to receive an email with the version, the approved change ticket and the list of changes. Until then, the team lead wrote that email by hand in Outlook after each release.

Over one quarter the team shipped 26 releases. Two of those emails were never sent, one because the release finished at 11:40 PM and the other because the team lead was on leave. The bank's internal audit flagged both, and the client raised a formal escalation. At the same time, Jenkins was emailing all 70 people on the project after every build, about 300 emails a day, so nobody trusted email from the pipeline anyway.

Advik's task was clear: the release email had to go out automatically, every time, to the right people, and it had to land in the inbox, not in spam. This lesson follows how Advik built it.

![Map of this topic. A black header node reads Email Notifications and points to six parts. When email wins, for an audience outside chat. Built in emails in GitHub, GitLab and Jenkins. How mail travels, from SMTP to the inbox. Release emails built with Python, Amazon SES and GitHub Actions. Reaching the inbox with SPF, DKIM and DMARC. And interview questions, what they really ask.](../images/ci-cd-email-notifications/1796025669289-1146388.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Email Notifications Are

> 💡 **In one line**
> 
> An email notification is a message a CI/CD system sends to one or more mailboxes when a pipeline event happens, used mainly for people outside the team's chat and for events that need a lasting, searchable record.

Email is slower than chat. Nobody refreshes their inbox every ten seconds, so email is a poor choice for "production is broken right now". But it reaches anyone with an address, including managers, auditors and client teams who will never join your Slack workspace, and every message stays in an inbox that can be searched months later.

For Advik's bank client, that permanent record was the whole point. The email was not just information. It was evidence that a controlled change had happened.

---

## 2. When Email Beats Chat

|  | Email | Team chat like Slack |
|---|---|---|
| Who it reaches | Anyone with an address, inside or outside the company | Only members of your workspace |
| Speed of reading | Minutes to hours | Seconds to minutes |
| Record | Stays in every inbox, easy to forward to audit | Can be lost in busy channels or retention rules |
| Best for | Release notes, approvals, scheduled job reports, client updates | Live build and deploy status, team discussion |
| Main risk | Spam filters and inbox rules hide it | Noise buries it |
| Setup | SMTP server or email API, plus DNS records | Webhook or bot token |

A healthy setup uses both. Live deploy status goes to chat. Release summaries, approval requests and failures of nightly jobs owned by one person go to email.

---

## 3. Built In Emails in GitHub, GitLab and Jenkins

Every major CI tool can send email without any code, and these are the right choice for personal alerts.

- **GitHub Actions:** sends web or email alerts to the person who triggered a run. In Settings, Notifications, the Actions section has an option to only notify for failed workflows.
- **GitLab CI/CD:** has personal notification levels with Failed pipeline and Fixed pipeline events, and a Pipeline status emails integration under the project's Settings, Integrations, with a recipient list, a Notify only broken pipelines option and a branch filter.
- **Jenkins:** uses the Mailer plugin's `mail` step or the Email Extension plugin's `emailext` step, after the SMTP server is set in Manage Jenkins, System.

Advik fixed the 300 emails a day first. The old Jenkinsfile emailed a 70 person list on every build. The new one emails only the people whose commits are in a broken build, plus whoever started it:

```groovy
pipeline {
  agent any
  stages {
    stage('Build and test') {
      steps {
        sh './gradlew clean test'
      }
    }
  }
  post {
    failure {
      emailext(
        recipientProviders: [culprits(), requestor()],
        subject: "FAILED: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
        body: "The build failed. Console log: ${env.BUILD_URL}console",
        attachLog: true,
        compressLog: true
      )
    }
    fixed {
      emailext(
        recipientProviders: [culprits(), requestor()],
        subject: "FIXED: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
        body: "The build is green again: ${env.BUILD_URL}"
      )
    }
  }
}
```

*`culprits()` picks the authors of commits since the last successful build, and `requestor()` adds the user who started the build. `compressLog` zips the attached log.*

That one change cut the daily email count from about 300 to around 12, and each one now went to someone who could act on it.

---

## 4. How a Pipeline Email Travels

![Path of a pipeline email from top to bottom. A pipeline step using smtplib or aws sesv2 sends to Amazon SES, an authenticated sender. The message reaches the receiving mail server, which checks SPF, DKIM and DMARC, highlighted in yellow. If the checks pass, it lands in the inbox where approvers read it, shown in black. If the checks fail, it goes to spam or is rejected, shown in grey, and nobody sees it.](../images/ci-cd-email-notifications/1796025670111-148272155.png)

*Sending is the easy part. Whether the receiving server trusts your domain decides if anyone reads it.*

A pipeline should not run its own mail server. It hands the message to a proper email service over **SMTP** on port 587 with STARTTLS, or through that service's HTTPS API. Common choices are Amazon SES, Azure Communication Services Email, SendGrid, or the company's Microsoft 365 or Google Workspace relay. Port 25 is often blocked or throttled on cloud machines, so use 587.

Advik's company already ran on AWS in the Mumbai region, so Advik used **Amazon SES** in `ap-south-1`. SES gives separate SMTP credentials, generated from the SES console, which are not the same as normal AWS access keys. A quick test from a laptop with the AWS CLI configured looks like this:

```bash
aws sesv2 send-email \
  --region ap-south-1 \
  --from-email-address releases@lending.example.in \
  --destination 'ToAddresses=advik@lending.example.in' \
  --content '{"Simple":{"Subject":{"Data":"SES test from the release pipeline"},"Body":{"Text":{"Data":"If you can read this, SES works."}}}}'
```

*The sender address or its domain must be a verified identity in SES before this works.*

```plaintext
{
    "MessageId": "010901938c4a7f2e-5d1c86b4-2f3a-4e8b-9c71-a04d2be6f1c3-000000"
}
```

*SES returns a message ID when it accepts the email. Accepted does not yet mean delivered; that depends on the receiving server.*

> **Note**
> 
> New SES accounts start in the sandbox. There you can send only to verified addresses, up to 200 messages in 24 hours and one per second. Request production access in the SES console before sending to a client's mailing list.

---

## 5. Sending a Release Email From the Pipeline

Advik wrote a small Python script with only the standard library. It reads everything from environment variables, lists the commits between the previous tag and this one, and sends one email with a plain text part and an HTML part.

```python
import os
import smtplib
import ssl
import subprocess
from email.message import EmailMessage
from html import escape


def commit_lines(prev_tag, tag):
    out = subprocess.run(
        ["git", "log", "--no-merges", "--pretty=format:%h %s (%an)", f"{prev_tag}..{tag}"],
        check=True,
        capture_output=True,
        text=True,
    )
    return [line for line in out.stdout.splitlines() if line.strip()]


def main():
    service = os.environ["SERVICE"]
    tag = os.environ["RELEASE_TAG"]
    prev_tag = os.environ["PREVIOUS_TAG"]
    ticket = os.environ["CHANGE_TICKET"]
    run_url = os.environ["RUN_URL"]
    recipients = [r.strip() for r in os.environ["RELEASE_RECIPIENTS"].split(",") if r.strip()]

    commits = commit_lines(prev_tag, tag)
    subject = f"[Released] {service} {tag} to production ({ticket})"

    text = "\n".join(
        [
            f"{service} {tag} is live in production.",
            f"Change ticket: {ticket}",
            f"Changes since {prev_tag}:",
            *[f"  * {c}" for c in commits],
            f"Pipeline run: {run_url}",
        ]
    )
    items = "".join(f"<li>{escape(c)}</li>" for c in commits)
    html = (
        f"<p><strong>{escape(service)} {escape(tag)}</strong> is live in production.</p>"
        f"<p>Change ticket: {escape(ticket)}</p>"
        f"<p>Changes since {escape(prev_tag)}:</p><ul>{items}</ul>"
        f'<p><a href="{escape(run_url)}">Open the pipeline run</a></p>'
    )

    msg = EmailMessage()
    msg["Subject"] = subject
    msg["From"] = os.environ["MAIL_FROM"]
    msg["To"] = ", ".join(recipients)
    msg.set_content(text)
    msg.add_alternative(html, subtype="html")

    with smtplib.SMTP(os.environ["SMTP_HOST"], 587, timeout=30) as smtp:
        smtp.starttls(context=ssl.create_default_context())
        smtp.login(os.environ["SMTP_USERNAME"], os.environ["SMTP_PASSWORD"])
        smtp.send_message(msg)
    print(f"sent '{subject}' to {len(recipients)} recipients")


if __name__ == "__main__":
    main()
```

*scripts/send_release_email.py. `escape` stops a commit message containing < or & from breaking the HTML part.*

- **set_content plus add_alternative:** creates a multipart message. Mail clients show the HTML version, and the plain text one is the fallback that some corporate gateways prefer.
- **starttls with a default context:** upgrades the connection to TLS and verifies the server's certificate before the password is sent.
- **timeout=30:** stops a network problem from hanging the job for hours.

![Release email flow in two rows. Top row: the deploy job passes and production is live, then the release-email job runs because it needs deploy, highlighted in yellow, then it finds the previous tag with git describe. Bottom row: it builds the message with commits, ticket and link, sends it through SES on port 587 with STARTTLS, highlighted in yellow, and the black outcome is that approvers and compliance get a record in every inbox.](../images/ci-cd-email-notifications/1796025670780-34039637.png)

*The email is its own job, so it runs only after a successful deploy and its result is visible on its own.*

```yaml
name: release

on:
  workflow_dispatch:
    inputs:
      tag:
        description: Release tag to deploy, for example v3.14.0
        required: true
      change_ticket:
        description: Approved change ticket number
        required: true

jobs:
  deploy:
    runs-on: ubuntu-24.04
    environment: production
    steps:
      - uses: actions/checkout@v5
        with:
          ref: ${{ inputs.tag }}
      - name: Deploy
        run: ./scripts/deploy.sh production

  release-email:
    needs: deploy
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
        with:
          ref: ${{ inputs.tag }}
          fetch-depth: 0

      - name: Find previous tag
        id: prev
        env:
          TAG: ${{ inputs.tag }}
        run: echo "tag=$(git describe --tags --abbrev=0 "${TAG}^")" >> "$GITHUB_OUTPUT"

      - name: Send release email
        env:
          SERVICE: loan-origination-api
          RELEASE_TAG: ${{ inputs.tag }}
          PREVIOUS_TAG: ${{ steps.prev.outputs.tag }}
          CHANGE_TICKET: ${{ inputs.change_ticket }}
          RUN_URL: ${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}
          RELEASE_RECIPIENTS: ${{ vars.RELEASE_RECIPIENTS }}
          MAIL_FROM: Lending Releases <releases@lending.example.in>
          SMTP_HOST: email-smtp.ap-south-1.amazonaws.com
          SMTP_USERNAME: ${{ secrets.SES_SMTP_USERNAME }}
          SMTP_PASSWORD: ${{ secrets.SES_SMTP_PASSWORD }}
        run: python3 scripts/send_release_email.py
```

*.github/workflows/release.yml. `fetch-depth: 0` fetches full history and tags, which `git describe` and `git log` need.*

Putting the email in a separate job is deliberate. The deploy can never be blocked by a mail problem, but if the email fails, the run shows a red `release-email` job that someone must look at, which matters when the email is a compliance requirement. The job log ends with one line:

```plaintext
sent '[Released] loan-origination-api v3.14.0 to production (CHG0041872)' to 3 recipients
```

*From the Send release email step. Your service, tag and ticket will differ.*

---

## 6. Landing in the Inbox: SPF, DKIM and DMARC

Advik's first test email went straight to the bank's quarantine folder. Banks run strict mail gateways, and an email that cannot prove where it came from is treated as phishing. Three DNS based checks fix that.

| Check | What it proves | How you set it up with SES |
|---|---|---|
| SPF | This server is allowed to send for the envelope sender domain | A custom MAIL FROM subdomain with a TXT record including `amazonses.com` |
| DKIM | The message was signed by your domain and not changed on the way | Easy DKIM: three CNAME records that SES gives you |
| DMARC | What receivers should do when SPF or DKIM do not align with the From domain | A TXT record at `_dmarc`, starting with `p=none` to monitor |

```plaintext
abc1xyz._domainkey.lending.example.in.  CNAME  abc1xyz.dkim.amazonses.com.
mail.lending.example.in.                MX     10 feedback-smtp.ap-south-1.amazonses.com.
mail.lending.example.in.                TXT    "v=spf1 include:amazonses.com ~all"
_dmarc.lending.example.in.              TXT    "v=DMARC1; p=quarantine; rua=mailto:dmarc@lending.example.in"
```

*Example records. SES shows the exact DKIM tokens for your domain; there are three CNAMEs, one is shown here.*

> 💡 **Why this matters more every year**
> 
> Gmail and Yahoo tightened sender rules in 2024, and many corporate gateways follow the same idea: mail without proper authentication is filtered or rejected. A pipeline email that never reaches the inbox is worse than none, because everyone assumes it was sent.

After the DNS changes, Advik asked the bank's mail team to allow list the sending domain. Every test after that landed in the inbox.

---

## 7. Advik's Release Emails, Rebuilt Properly

1. **Cut the noise:** replaced the 70 person build email with `culprits()` and `requestor()` in Jenkins.
2. **Set up SES:** verified `lending.example.in`, added Easy DKIM, a custom MAIL FROM and DMARC, and requested production access.
3. **Stored credentials safely:** SES SMTP username and password as repository secrets, the recipient list as a variable.
4. **Wrote the script and job:** a `release-email` job that needs `deploy` and sends plain text plus HTML.
5. **Tested with the bank:** sent three test releases to a verified mailbox the bank's team watched.
6. **Documented it:** added the email to the release runbook as a required, automated control.

The next quarter had 29 releases, including four after 11 PM. All 29 emails arrived within a minute of the deploy, each with the ticket number and commit list. The following audit closed the earlier finding, and the team lead never wrote a release email by hand again.

---

## 8. Common Myths

**✅ Pros**

- Reality: email is the right channel for records, approvals and people outside your chat tool.
- Reality: an accepted message can still land in spam if the domain is not authenticated.
- Reality: emailing only the people who can act makes email trusted again.
- Reality: a managed service like SES or the company relay is safer than running a mail server.

**❌ Cons**

- Myth: email notifications are outdated now that every team uses chat.
- Myth: if the SMTP call succeeds, the email has been delivered.
- Myth: sending to a big mailing list makes sure nobody misses anything.
- Myth: a pipeline should run its own Postfix server to send mail.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Emailing everyone on every build | Inbox rules hide all pipeline mail, including the important one | Use culprits, requestor or a small recipient list |
| Using a personal Gmail with an app password | Breaks when that person leaves and looks unprofessional | Use SES or the company relay with a team domain |
| Skipping SPF, DKIM and DMARC | Mail goes to spam or quarantine | Set up all three before going live |
| SMTP password in the workflow file | Anyone with read access can send as your domain | Store it as a secret and rotate it |
| Using port 25 from cloud runners | Connections are blocked or throttled | Use 587 with STARTTLS or the provider's API |
| HTML only, no plain text part | Some gateways flag it or show it badly | Send multipart with both versions |

---

## 10. Interview Questions on This Topic

These questions often come up in roles with regulated clients such as banks and insurers.

| Question | What a strong answer includes |
|---|---|
| When would you use email over Slack for notifications? | Outside audiences, approvals, audit records, scheduled job owners |
| How do you send email from a pipeline? | Managed service like SES over SMTP 587 or API, credentials in secrets |
| Why might pipeline emails land in spam? | Missing SPF, DKIM or DMARC alignment, sandbox limits, poor content |
| How do you stop build emails becoming noise? | Failures and fixes only, culprits and requestor, no big lists |
| How do you make sure a required email is never silently skipped? | Separate job after deploy that fails visibly, tested regularly |

#### A weak answer and a strong one

> I would add a mail step in Jenkins that sends the build status to the team's email list.

> For build failures I use emailext with culprits and requestor, so only the people who broke it hear about it. For release notes to a bank client, a separate job after deploy runs a Python script that sends a multipart email through Amazon SES on port 587, with the change ticket and commit list, credentials in secrets. The domain has Easy DKIM, a custom MAIL FROM for SPF and a DMARC record, so it lands in the inbox. That replaced hand written release emails and closed an audit finding.

The strong answer separates personal alerts from formal release emails, covers deliverability and security, and ends with a real business result.

---

## 11. Try This Today

You can test a real pipeline email for free in about 30 minutes.

- **Use the SES free tier or sandbox:** verify your own email address as an identity in Amazon SES, which lets you send to yourself.
- **Create SMTP credentials:** in the SES console and save them as repository secrets named `SES_SMTP_USERNAME` and `SES_SMTP_PASSWORD`.
- **Add the files:** copy the script and workflow from section 5, create two tags such as `v0.1.0` and `v0.2.0`, and run the workflow for the second.
- **Read the headers:** open the email, view the original message, and look for `dkim=pass` and `spf=pass` in the Authentication-Results header.

---

## 12. Key Takeaways

- Use email for audiences outside chat and for events that need a lasting record, like releases and approvals.
- Built in GitHub, GitLab and Jenkins emails are fine for personal alerts; send them only to people who can act.
- Send pipeline mail through a managed service over SMTP 587 or an API, with credentials in secrets.
- SPF, DKIM and DMARC decide whether your email reaches the inbox or disappears into spam.
- Put required emails in their own job after deploy, so a mail failure is visible but never blocks a release.
- Next up is **Failure Alerts**, which covers how to make sure a broken pipeline reaches the right person fast, with the right urgency, on any channel.
