# Layer Defenses Around a Local Secret Service

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Defense in Depth, Security Controls, Command Execution, Attack Surface, Permission Modification, Security Logging, File Viewing |
| Lab page | [https://labex.io/labs/cybersecurity-layer-defenses-around-a-local-secret-service-705594](https://labex.io/labs/cybersecurity-layer-defenses-around-a-local-secret-service-705594) |

> Practice defense in depth by adding token checks, local binding, file permissions, and rejection logging to a small local secret service.

## Steps

1. Introduction
2. Start from an Exposed Secret *(checked)*
3. Keep the Service Local *(checked)*
4. Restrict the Secret File *(checked)*
5. Log Rejected Requests *(checked)*
6. Verify the Layers Together *(checked)*
7. Summary

---

## 1. Introduction

Defense in depth means using several controls together so one mistake does not expose an important asset by itself. A token check, a local network binding, file permissions, and logging each protect a different part of the same service.

In this lab, you will harden a tiny Python service that reads a secret file. You will make one small change at a time, run the service, test it with `curl`, and verify that the layers work together.

## 2. Start from an Exposed Secret

In this step, you will inspect the service and observe the first control: a request without the expected token is rejected, while a request with the token succeeds. Defense in depth starts by checking what is already protected and what still needs another layer.

Move into the project directory:

```bash
cd /home/labex/project
```

List the prepared files:

```bash
ls -l
```

You should see `secret_service.py`, `secret.txt`, and `service-check.py`.

Start the service in the background. The `&` at the end tells the shell to keep the service running while you continue typing commands:

```bash
python3 secret_service.py > service.log 2>&1 &
```

Save the background process ID so you can stop it cleanly later:

```bash
echo $! > service.pid
```

Try to read the secret without a token:

```bash
curl -i http://127.0.0.1:8081/secret
```

The response should include `403 Forbidden`. Now send the required token header:

```bash
curl -s -H "X-Access-Token: lab-token-2026" http://127.0.0.1:8081/secret
```

You should see:

```plaintext
Project launch code: ORBIT-742
```

Stop the service before moving on:

```bash
kill "$(cat service.pid)"
```

Run the checker for the token layer:

```bash
python3 service-check.py token
```

The expected result is:

```plaintext
token: complete
```

*This step is checked by the lab.*

## 3. Keep the Service Local

In this step, you will confirm the network exposure layer. A service that only needs local access should bind to `127.0.0.1`, also called localhost. That address accepts connections from the same machine only.

Inspect the service default host setting:

```bash
grep 'default="127.0.0.1"' secret_service.py
```

You should see the argument definition for the `--host` option. This default means that running `python3 secret_service.py` starts the service on localhost.

Start the service again:

```bash
python3 secret_service.py > service.log 2>&1 &
```

Save the process ID:

```bash
echo $! > service.pid
```

Use `ss` to inspect listening TCP sockets. The `-ltn` options mean listening, TCP, and numeric addresses:

```bash
ss -ltn | grep ':8081'
```

The output should show `127.0.0.1:8081`, which is evidence that the service is local-only:

```plaintext
LISTEN ... 127.0.0.1:8081 ...
```

Stop the service:

```bash
kill "$(cat service.pid)"
```

Run the checker for the localhost layer:

```bash
python3 service-check.py localhost
```

The expected result is:

```plaintext
localhost: complete
```

*This step is checked by the lab.*

## 4. Restrict the Secret File

In this step, you will add a filesystem permission layer. Even if the service has a bug, the secret file should not be readable by every local account.

Check the current file permissions:

```bash
ls -l secret.txt
```

The file starts with broader permissions so you can improve it. Use `chmod 600` to make the file readable and writable only by its owner:

```bash
chmod 600 secret.txt
```

Check the permissions again:

```bash
ls -l secret.txt
```

The permission bits should now start with `-rw-------`:

```plaintext
-rw------- ... secret.txt
```

Run the checker for this layer:

```bash
python3 service-check.py permissions
```

The expected result is:

```plaintext
permissions: complete
```

*This step is checked by the lab.*

## 5. Log Rejected Requests

In this step, you will test the detection layer. Blocking an unauthorized request is useful, but recording that rejection gives operators evidence that someone tried to access the protected route.

Remove any old log file so this step starts cleanly:

```bash
rm -f access.log
```

Start the service:

```bash
python3 secret_service.py > service.log 2>&1 &
```

Save the process ID:

```bash
echo $! > service.pid
```

Send a request without the token:

```bash
curl -s http://127.0.0.1:8081/secret
```

The response body should be:

```plaintext
forbidden
```

View the access log:

```bash
cat access.log
```

The log should contain `rejected`, `/secret`, and `missing_or_bad_token`.

Stop the service:

```bash
kill "$(cat service.pid)"
```

Run the checker for the logging layer:

```bash
python3 service-check.py logging
```

The expected result is:

```plaintext
logging: complete
```

*This step is checked by the lab.*

## 6. Verify the Layers Together

In this step, you will verify the full defense-in-depth result. The service should require the token, stay local by default, protect the secret file with owner-only permissions, and log rejected requests.

Run the full checker:

```bash
python3 service-check.py all
```

Every layer should be complete:

```plaintext
token: complete
localhost: complete
permissions: complete
logging: complete
```

Start the service one final time:

```bash
python3 secret_service.py > service.log 2>&1 &
```

Save the process ID:

```bash
echo $! > service.pid
```

Confirm that the secret still works for an authorized request:

```bash
curl -s -H "X-Access-Token: lab-token-2026" http://127.0.0.1:8081/secret
```

You should still see:

```plaintext
Project launch code: ORBIT-742
```

Stop the service:

```bash
kill "$(cat service.pid)"
```

This final check matters because defense in depth should protect the service without breaking the intended authorized use.

*This step is checked by the lab.*

## 7. Summary

You practiced defense in depth by layering controls around one small service. You verified a token requirement, local-only binding, owner-only file permissions, and logging for rejected access.

The main lesson is that each layer protects a different failure point while the authorized service behavior still works.

