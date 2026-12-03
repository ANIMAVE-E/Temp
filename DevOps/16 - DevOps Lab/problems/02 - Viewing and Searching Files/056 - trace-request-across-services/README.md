# Trace One Request Across Services

**Topic:** Viewing and Searching Files · **Level 3** (Hard) · **Problem #56** · Full Access

Source: https://algorithmxlr8.io/solve-devops/trace-request-across-services

## Task

A customer reported a failed checkout with request id `req-7f3a`. Each service in `~/logs` writes ISO timestamps at the start of every line. Collect every line for `req-7f3a` from all three logs into `~/trace.txt`, sorted by time, without the file names.

## Checks

Your answer passes when all of these are true:

- [ ] `trace.txt` has the 5 lines for the request, oldest first

## Hints

<details><summary>Hint 1</summary>

`grep -h` hides the file name prefix when searching several files.

</details>

<details><summary>Hint 2</summary>

ISO timestamps sort correctly as plain text.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/orders.log` · mode `644` · 195 bytes
📄 `logs/payments.log` · mode `644` · 211 bytes
📄 `logs/gateway.log` · mode `644` · 178 bytes

## Try it

```bash
./lab.sh start trace-request-across-services
```
