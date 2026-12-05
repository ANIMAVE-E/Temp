# Deliver the Stop Signal

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Container Processes, Process Signals, Here Documents |
| Lab page | [https://labex.io/labs/docker-deliver-the-stop-signal-738174](https://labex.io/labs/docker-deliver-the-stop-signal-738174) |

> Deliver a real stop request, finish the current PDF programme in the original worker, and preserve earlier files and later jobs.

## Steps

1. Introduction
2. Deliver the Stop Request to the Worker *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Paper & Pine turns queued event programmes into real PDFs. Before pausing production, it must finish the current three-page handout, leave the next job pending and preserve the completed morning PDF. The supplied Python worker already knows how to finish its current job after a stop request, but its entry shell currently prevents that request from reaching it.

You should know terminal paths, basic Docker and container logs. The small Compose file and the shell behavior used here are explained before use. Python programming and a physical printer are unnecessary: the product is a downloadable, decodable PDF.

Use **Workstation** and **Print Desk**. Independent practice and delivery queues let you inspect one controlled failure without losing delivery progress. Training mode pauses after the first rendered page until a stop request arrives, then adds a disclosed 0.5-second pause between remaining pages. These pauses make the decision visible, not a production speed benchmark. Allow about 45 minutes including reading and ordinary mistakes; this is an author estimate.

## 2. Deliver the Stop Request to the Worker

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

