# Understand Map, Shuffle, and Reduce

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | MapReduce Record Flow, File Comparison, Redirection |
| Lab page | [https://labex.io/labs/linux-understand-map-shuffle-and-reduce-729411](https://labex.io/labs/linux-understand-map-shuffle-and-reduce-729411) |

> Predict product counts, inspect Map/Shuffle/Reduce with a small teaching tool, and run the same WordCount algorithm using Hadoop's prepared example JAR in local mode.

## Steps

1. Introduction
2. Turn Product Labels into Key/Value Pairs *(checked)* *(locked)*
3. Group and Reduce the Contributions *(checked)* *(locked)*
4. Run the Real Hadoop WordCount Program *(checked)* *(locked)*
5. Predict and Test One Input Change *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

The retailer's product files are organized and accessible. Now you can answer the question from the first lab: which product labels appear most often? You could count a few lines by hand, but a growing collection needs a repeatable calculation.

**MapReduce** is a way to organize a batch calculation. Map turns input records into key/value pairs; Shuffle brings values with the same key together; Reduce combines each key's values into a result. For WordCount, the key is a product label and each appearance contributes the value 1. Counting words is a small example used to make the data flow visible, rather than a complete sales analytics system.

You will inspect these stages with a prepared teaching tool, then run a real, precompiled Hadoop WordCount program over the same input. The teaching tool prints algorithm stages in one process; it is not a distributed execution trace. The Hadoop run uses local mode so you can focus on the calculation before moving the same algorithm to YARN in the next lab. No Java or Python programming is required.

## 2. Turn Product Labels into Key/Value Pairs

*Locked on the site. Needs LabEx Pro.*

## 3. Group and Reduce the Contributions

*Locked on the site. Needs LabEx Pro.*

## 4. Run the Real Hadoop WordCount Program

*Locked on the site. Needs LabEx Pro.*

## 5. Predict and Test One Input Change

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

