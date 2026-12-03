# Find New Client IPs Today

**Topic:** Log Analysis · **Level 3** (Hard) · **Problem #209** · Full Access

Source: https://algorithmxlr8.io/solve-devops/new-ips-today

## Task

`~/logs/access.log` is an Nginx access log. Every line looks like this:

```
203.0.113.9 - - [07/Oct/2026:10:00:17 +0000] "POST /api/cart HTTP/1.1" 201 237 0.325
```

The fields are: client IP, two dashes, the timestamp, the request (method, path, protocol), the status code, the response size in bytes and the response time in seconds.

`~/logs/access-yesterday.log` has the same format for yesterday. List the client IPs that appear in today's `access.log` but never appeared yesterday, sorted, to `~/new-ips.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `new-ips.txt` lists the new IPs, sorted

## Hints

<details><summary>Hint 1</summary>

Build a sorted unique list of IPs for each day and compare them with `comm`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/access-yesterday.log` · mode `644` · 376 bytes
📄 `logs/access.log` · mode `644` · 17211 bytes

## Try it

```bash
./lab.sh start new-ips-today
```
