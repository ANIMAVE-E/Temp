# Handle Application Secrets Safely

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Authentication, Permission Modification, File Ownership, Terminal File Editing, Security Logging, Remediation Validation, Permission Modes |
| Lab page | [https://labex.io/labs/cybersecurity-handle-application-secrets-safely-738011](https://labex.io/labs/cybersecurity-handle-application-secrets-safely-738011) |

> Revoke an exposed practice token, protect its replacement in a file, and preserve authenticated application behavior.

## Steps

1. Introduction
2. Observe a Working Client with an Exposed Token *(checked)*
3. Distinguish a Credential from Its File Path *(checked)*
4. Revoke the Exposed Credential *(checked)*
5. Create and Protect a Replacement File *(checked)*
6. Move the Client to File-Based Access *(checked)*
7. Test the New Header Without Copying the Value *(checked)*
8. Check Rejection and Useful Logs Together *(checked)*
9. Confirm the Complete Replacement *(checked)*
10. Summary

---

## 1. Introduction

Keeping a secret out of Git is only one part of handling it safely. If a credential has been exposed, moving its text to another file does not make the old value stop working. Its issuer must revoke it, and the application must use a protected replacement.

This lab provides a local training issuer, a ticket API, and a small client. All tokens are fictional and have no external effect. You will reuse file permissions from the earlier lab and learn the supplied revocation/issuance commands and HTTP authentication headers.

## 2. Observe a Working Client with an Exposed Token

In this step, you will locate the credential in a working client without confusing successful access with safe storage.

A **credential** is a value used to prove an identity. A **bearer token** grants access to whoever presents the value, so its audience matters. The supplied script currently embeds a lab-only token directly in its command.

Service files are prepared under `/srv`, as in the permissions lab:

```bash
cd /srv/desklite-credentials
```

```bash
cat sender.sh
```

The first line selects Bash. `exec` runs the supplied client in place of the script process. You already practiced `sudo -u`: here it selects the dedicated `deskclient` identity. `/usr/bin/python3` runs the prepared client. The `--token` argument supplies a literal credential; you do not need to edit Python code.

Run it:

```bash
bash sender.sh
```

Expect `HTTP 200` and the original ticket with title `Printer offline`. The client works, but anyone who receives this script also receives its credential. The token's fictional status makes it safe to demonstrate this problem; real credentials should not be copied into code or examples.

*This step is checked by the lab.*

## 3. Distinguish a Credential from Its File Path

In this step, you will connect three different objects: the issuer's decision, the stored credential, and the application consuming it.

The **issuer** decides which tokens are active. The **client** sends a token to the ticket service. A token **file path** tells the client where to read a value; the path is not itself a credential.

```text
Local training issuer -> active token value -> protected token file
Dedicated client      -> reads that file    -> sends authenticated request
Ticket service        -> checks active value -> accepts or rejects request
```

The client already supports `--token-file PATH`. That option reads the file during each run. Replacing `--token VALUE` with `--token-file PATH` removes the value from the script, but does not invalidate the old token. We need both issuer-side revocation and a protected replacement.

The course provides `course-token` as the issuer's management command. It is limited to this exercise's registry and output path. It uses your authorized administrator access behind the scenes; it is not a production secret-management service.

The prepared legacy token has ID `legacy`. The next step revokes that ID. Later, `course-token issue /srv/desklite-credentials/api.token` will create a replacement and write it to the named file without printing its value. Do not run issuance yet; first remove the exposed credential's authority.

*This step is checked by the lab.*

## 4. Revoke the Exposed Credential

In this step, you will make the original token stop authenticating and test rejection directly.

The issuer command uses the token's management ID, not the token value:

```bash
course-token revoke legacy
```

Expect `Revoked token id: legacy`. This local issuer applies changes immediately; the prepared API reads its current registry for each request.

A request **header** carries information alongside the URL. `curl -H` adds a header; quotes keep the whole header together. The `Authorization` header uses the `Bearer` scheme followed by the token value. This old value is fictional and already exposed in the supplied script:

```bash
curl -i -H "Authorization: Bearer labex_012345abcdefghijklmnopqrstuvwxyz" http://127.0.0.1:8080/tickets
```

Expect `401 Unauthorized` and `{"error": "unauthorized"}`. The HTTP response is the evidence: moving or deleting a token's text would not cause the issuer to reject it.

Try a request without the header:

```bash
curl -i http://127.0.0.1:8080/tickets
```

It should also return `401`. `curl` can complete successfully while reporting an HTTP denial; inspect the status line, rather than assuming that a completed terminal command means authentication succeeded. The client will be temporarily unable to retrieve tickets until you install its replacement credential.

*This step is checked by the lab.*

## 5. Create and Protect a Replacement File

In this step, you will issue one replacement and grant its file only the access the client needs.

The issuer writes a new random lab-only value to the named file. It prints the management ID and path, not the token:

```bash
course-token issue /srv/desklite-credentials/api.token
```

Expect `Issued token id: replacement; saved protected file: /srv/desklite-credentials/api.token`. If it says the replacement already exists, keep the existing file and continue; do not delete it and repeatedly issue tokens.

The file initially belongs to `labex` with mode `600`. Assign maintenance to the administrator and read access to the client group, using the same ownership pattern as the permissions lab:

```bash
sudo chown root:deskclient api.token
```

```bash
sudo chmod 640 api.token
```

```bash
stat -c '%U %G %a %n' api.token
```

Expect `root deskclient 640 api.token`. The client can read the value but cannot change it; unrelated users receive no access. The parent directory remains non-writable by the client.

An active replacement alone is not enough: the saved sender still contains the revoked literal. Next you will switch the consumer to the protected file, without embedding the replacement value in its source.

*This step is checked by the lab.*

## 6. Move the Client to File-Based Access

In this step, you will make the existing client read the protected replacement instead of a literal token.

```bash
nano sender.sh
```

Keep the interpreter line and replace the command's final `--token VALUE` portion with the supported `--token-file` option and the absolute file path. Save this script with **Ctrl+O**, **Enter**, **Ctrl+X**:

```text
#!/bin/bash
exec sudo -u deskclient /usr/bin/python3 /opt/labex-desklite-credentials/send.py --token-file /srv/desklite-credentials/api.token
```

The script contains a location, not a credential value. The prepared client reads the file under `deskclient` and adds the authentication header internally. `sudo -u` does not run the application as root.

Read the saved source, then exercise it:

```bash
cat sender.sh
```

```bash
bash sender.sh
```

Expect `HTTP 200` and the original ticket. If the client reports a file-read denial, check the group and mode from the previous step. If it reports `HTTP 401`, check that you used the replacement file rather than the revoked literal.

This client reads its token on each execution, so no separate client restart is needed. That is a property of the supplied client, not a rule for every production application.

*This step is checked by the lab.*

## 7. Test the New Header Without Copying the Value

In this step, you will compare direct authenticated HTTP access with the file-reading client.

For this training request, Bash's `$(COMMAND)` syntax inserts a command's output as part of another argument. `sudo cat` is an explicitly authorized administrator read of the protected exercise file. The quotes keep `Authorization: Bearer ...` together:

```bash
curl -i -H "Authorization: Bearer $(sudo cat api.token)" http://127.0.0.1:8080/tickets
```

Expect `200 OK` and the original ticket. You typed a file-reading expression instead of copying the replacement token into the lesson or a report.

This lab-only curl command expands the value into a process argument. Use the file-reading application client for routine operation; do not substitute production secrets into ad hoc command lines.

```bash
bash sender.sh
```

The client also returns `HTTP 200`. In its normal path the value is read inside the client, while the script contains only the file path. Successful new-token access and rejected old-token access establish two different properties: continuity for the intended client and removal of the exposed credential's authority.

*This step is checked by the lab.*

## 8. Check Rejection and Useful Logs Together

In this step, you will confirm that incorrect credentials are rejected while the service keeps useful events.

Send an intentionally incorrect bearer value:

```bash
curl -i -H "Authorization: Bearer incorrect-token" http://127.0.0.1:8080/tickets
```

Expect `401 Unauthorized`. A protected endpoint must reject both missing and wrong credentials; accepting any nonempty header would not be authentication.

The public readiness endpoint remains available:

```bash
curl -i http://127.0.0.1:8080/health
```

Expect `200 OK` and `{"status": "ok"}`. Health alone does not prove ticket access, which you exercised in the previous steps.

Read the prepared request log with the authorized administrator identity:

```bash
sudo cat /opt/labex-desklite-credentials/requests.log
```

Expect event lines such as `GET /tickets status=200`, `GET /tickets status=401`, and `GET /health status=200`. Counts depend on your requests. The log retains path and outcome, but does not include `Authorization` or token values.

Do not remove the logs to make a secret search empty. Useful events and absent credential values are simultaneous requirements. The course checks actual requests and log content, not a manually edited summary.

*This step is checked by the lab.*

## 9. Confirm the Complete Replacement

In this step, you will recheck the intended and rejected paths after saving the client change.

Run the saved file-reading client again:

```bash
bash sender.sh
```

It should still return `HTTP 200` with the original ticket. Repeat an old-token request and an unauthenticated request:

```bash
curl -i -H "Authorization: Bearer labex_012345abcdefghijklmnopqrstuvwxyz" http://127.0.0.1:8080/tickets
```

```bash
curl -i http://127.0.0.1:8080/tickets
```

Both should remain `401`. Finally, test the unrelated identity's file access:

```bash
sudo -u nobody cat api.token
```

Expect `Permission denied`. This intentional failure confirms that a protected file is not simply another public place to store the credential.

Your final state combines issuer-side revocation, an active replacement, protected storage, and a working consumer. No investigation file is required. In a real incident, copies in other systems and the scope of exposure also need attention; this isolated exercise covers the local credential lifecycle and its observable access boundary.

*This step is checked by the lab.*

## 10. Summary

You revoked an exposed credential at its issuer, created and protected a replacement, and moved a working client to file-based access. Actual authenticated and rejected requests established the final boundary while the business feature and useful credential-free logs remained available.

