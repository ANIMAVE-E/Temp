# Your First DevSecOps Lab

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 35 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | API Security, Service Control, Connectivity Testing, Terminal File Editing, Remediation Validation |
| Lab page | [https://labex.io/labs/cybersecurity-your-first-devsecops-lab-737982](https://labex.io/labs/cybersecurity-your-first-devsecops-lab-737982) |

> Read a running service response, repair a debug configuration, and verify that internal details disappear while normal features still work.

## Steps

1. Introduction
2. Send Your First Service Request *(checked)*
3. Read the Response and Find the Risk *(checked)*
4. Change and Apply the Configuration *(checked)*
5. Verify Security and Business Together *(checked)*
6. Summary

---

## 1. Introduction

An application can work correctly for its users while revealing information they do not need. In this lab, DeskLite is already running, but its status response includes internal development details. You will investigate that response, change one configuration switch, and confirm that the service remains useful.

You only need basic terminal navigation and file reading. Requests, HTTP responses, configuration switches, and the provided restart command are introduced as you use them. This is your first DevSecOps loop: observe a risk, repair its cause, and verify security and normal behavior together.

## 2. Send Your First Service Request

In this step, you will send a request to DeskLite and recognize the response returned by the running service.

DeskLite is a small help-desk application. In this lab, it is already running and ready to answer your requests.

A **service** is a program that stays running and answers requests. An **HTTP request** asks a web service for something; its **response** contains a status code and a body. You will use the terminal program `curl` to send requests, so no browser or programming knowledge is needed.

This lab already has a running service. Work only in its prepared directory:

```bash
cd /home/labex/project/desklite
```

A URL tells `curl` where to send a request. In `http://127.0.0.1:8080/status`, `http` is the request protocol, `127.0.0.1` means this lab machine, `8080` selects the service, and `/status` selects an **endpoint**, a particular response the service provides. You do not need to configure networking here.

```bash
curl http://127.0.0.1:8080/status
```

You should see several named values inside braces. For now, notice that the service answered your request. Keep this response in view; the next step explains what it means and which information belongs there.

*This step is checked by the lab.*

## 3. Read the Response and Find the Risk

In this step, you will distinguish useful service information from internal development details, then read the HTTP status and headers.

DeskLite is a small help-desk application. Staff need ticket information and a simple indication that the service is running. They do not need internal file locations or development diagnostics. These internal details are the information we want to protect; the people who can read a response are its audience.

The body is JSON: named fields and their values inside braces. You only need to read it, not write a program.

```json
{
  "service": "DeskLite",
  "status": "running",
  "internal_path": "/opt/labex-desklite/private/settings.ini",
  "debug_details": "development diagnostics enabled"
}
```

`service` and `status` help the intended audience. `internal_path` reveals an internal file location, and `debug_details` reveals development information. Knowing a path does not automatically grant file access, but unnecessary details can help someone plan further investigation. This is **information disclosure**.

Add the `-i` option to include HTTP headers above the body:

```bash
curl -i http://127.0.0.1:8080/status
```

The first line contains `200 OK`: the request succeeded. Headers such as `Content-Type: application/json` describe the body; a blank line separates them from it. Dates can vary. A successful HTTP status does not mean the response is safe—the successful response here leaks information.

Debug information helps developers investigate problems. A setting useful during development may be inappropriate for an audience that only needs a public status. DevSecOps means making security part of development and operations together: define what should be visible, change the configuration, and test the running result.

Before continuing, identify the two fields that status readers do not need. You have located the symptom; next you will find the setting responsible for it.

*This step is checked by the lab.*

## 4. Change and Apply the Configuration

In this step, you will disable development diagnostics in the saved configuration, restart DeskLite, and check its updated response.

Read the service configuration, a file of settings used by the application:

```bash
cat service.conf
```

`[service]` groups settings. A line beginning with `#` is an explanatory comment. `debug = true` is a **Boolean** switch: `true` enables development diagnostics; `false` disables them. The comment connects this setting to the exposed status fields.

Open the configuration with `nano`, a terminal text editor. Use the arrow keys to move to the setting. When using a Ctrl shortcut below, hold Ctrl while pressing the letter:

```bash
nano service.conf
```

Change only `debug = true` to `debug = false`. Keep the `[service]` heading and comment. Save with **Ctrl+O**, **Enter**, then exit with **Ctrl+X**. Confirm the saved file:

```bash
cat service.conf
```

The setting should now read:

```ini
[service]
## Include development diagnostics in status responses.
debug = false
```

A file on disk and a running program are different things. This service reads its settings when it starts, so saving alone does not update its response. The course provides `restart.sh` to apply the configuration without requiring you to manage processes. `bash` runs that prepared script; you do not need to edit it.

```bash
bash restart.sh
```

Expected output:

```text
DeskLite restarted.
```

Now request the same endpoint, including headers:

```bash
curl -i http://127.0.0.1:8080/status
```

Expect `200 OK` and this body:

```json
{
  "service": "DeskLite",
  "status": "running"
}
```

Both internal fields have disappeared, while the useful status remains. If they are still present, check that you saved `service.conf` and ran the restart command. If the script reports a configuration error, restore the heading and Boolean spelling shown above, then retry. Do not replace the application or stop it to hide the response.

*This step is checked by the lab.*

## 5. Verify Security and Business Together

In this step, you will check that the fix survives another restart and that DeskLite still serves its intended users.

Removing a response by breaking the service would remove useful functionality too. We therefore need two kinds of evidence: the sensitive fields are absent, and the legitimate service still works. A **health check** reports basic service readiness; a business request tests the feature users actually need.

Restart once more to confirm the saved configuration continues to apply:

```bash
bash restart.sh
```

Check the status again:

```bash
curl -i http://127.0.0.1:8080/status
```

Expect `200 OK`, `service` and `status`, with neither `internal_path` nor `debug_details`. Now request the health endpoint:

```bash
curl -i http://127.0.0.1:8080/health
```

Expect `200 OK` and:

```json
{
  "status": "ok"
}
```

Finally, request the business endpoint:

```bash
curl -i http://127.0.0.1:8080/tickets
```

Expect `200 OK` and the original ticket:

```json
{
  "tickets": [
    {
      "id": 1,
      "title": "Printer offline"
    }
  ]
}
```

A healthy process alone would not prove ticket access still works. Together, these requests show that the disclosure was removed while the intended feature remained available. `curl` may also display a transfer meter; judge the HTTP status and body, not that meter.

Before finishing, explain to yourself why `200 OK` alone does not establish safety, and why a health check alone does not prove that business features still work. This reflection is for your understanding; no written submission is required.

*This step is checked by the lab.*

## 6. Summary

You used `curl` and `curl -i` to read an HTTP response, distinguished a successful request from a safe response, and connected exposed fields to a Boolean configuration switch. You saved the setting, restarted DeskLite, and confirmed that status, health, and ticket access still worked without internal diagnostics.

You verified the actual configuration and running service, including another restart. This small workflow connects development settings, operational behavior, and security verification. The next challenge applies the same skills to another prepared service.

