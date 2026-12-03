# Top 3 Endpoints

**Topic:** Log Analysis · **Level 2** (Medium) · **Problem #194** · Full Access

Source: https://algorithmxlr8.io/solve-devops/top-three-endpoints

## Task

`~/logs/access.log` is an Nginx access log. Every line looks like this:

```
203.0.113.9 - - [07/Oct/2026:10:00:17 +0000] "POST /api/cart HTTP/1.1" 201 237 0.325
```

The fields are: client IP, two dashes, the timestamp, the request (method, path, protocol), the status code, the response size in bytes and the response time in seconds.

Write the 3 most requested paths to `~/top-paths.txt` as `<path> <count>`, most requested first. When counts tie, the path that sorts first comes first.

## Checks

Your answer passes when all of these are true:

- [ ] `top-paths.txt` has the 3 busiest paths

## Hints

<details><summary>Hint 1</summary>

Same counting pattern as for IPs, but on the 7th field.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/access.log` · mode `644` · 17211 bytes

## Try it

```bash
./lab.sh start top-three-endpoints
```
