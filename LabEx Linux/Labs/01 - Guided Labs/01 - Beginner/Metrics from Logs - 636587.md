# Metrics from Logs

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Command Execution, Output Redirection, Environment Variables, Text Pattern Searching |
| Lab page | [https://labex.io/labs/metrics-from-logs-636587](https://labex.io/labs/metrics-from-logs-636587) |

> In this lab, you will learn how to extract metrics from logs using LogQL, calculate error rates, and prepare queries for Grafana visualization.

## Steps

1. Introduction
2. Count Logs *(checked)* *(locked)*
3. Calculate Error Rate *(checked)* *(locked)*
4. Group by Category *(checked)* *(locked)*
5. Extract Values (Unwrap) *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

Logs are usually text, but operators often want trends, counts, and rates that can be graphed.

That means turning words into numbers by extracting counts or values from log streams. This is one bridge between logging and metrics.

This bridge is powerful because some operational signals appear first in logs rather than in native metrics. Log-derived metrics let you graph and alert on those patterns without losing the original text context.

For example, we can:

- **Count**: Ask "How many error lines appear per minute?" (This gives us a number).
- **Unwrap**: Ask "What is the value inside the log?" (e.g., extracting "Latency=500ms" gives us the number 500).

In this lab, you will use **LogCLI** to turn log streams into useful statistics. This is important because metrics and logs are not separate worlds; they often complement each other.

## 2. Count Logs

*Locked on the site. Needs LabEx Pro.*

## 3. Calculate Error Rate

*Locked on the site. Needs LabEx Pro.*

## 4. Group by Category

*Locked on the site. Needs LabEx Pro.*

## 5. Extract Values (Unwrap)

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

