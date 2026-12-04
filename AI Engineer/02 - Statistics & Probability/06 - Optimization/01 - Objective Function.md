# Objective Function

*AI Engineer › Statistics & Probability › Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/objective-function

An objective function is the single mathematical expression that an optimization process is trying to make as large or as small as possible. It takes in the things you are allowed to adjust called parameters or decision variables and it produces one number a score that tells you how good that particular choice of parameters is. Every optimization algorithm from a simple spreadsheet solver to a massive neural network training run is built around exactly one such function.

![Parameters feeding into an objective function that produces a score to maximize or minimize](../images/objective-function/1785439726280-577924053.png)

*The objective function turns a choice of parameters into one number to optimize*

---

## 1. What an Objective Function Actually Is

Formally an objective function is a mapping from a set of inputs the parameters you control to a single real number the score. Written as f of x where x can be one number or a whole vector of numbers the function condenses everything you care about into that one output. Optimization is then the search for the particular x that makes f of x as large or as small as possible.

This condensing step is doing real work. A business might care about revenue cost and customer satisfaction all at once but an optimization algorithm needs one number to compare candidate solutions against each other. Designing the objective function is therefore the step where you decide precisely and mathematically what good means for the problem at hand.

> **Objective function is a general term**
> 
> The phrase objective function applies far beyond machine learning it appears in operations research economics engineering design and control theory. Later in this module loss function will narrow this general idea down specifically for machine learning models.

Because the objective function is the single source of truth for what counts as a better or worse candidate two people can disagree about which solution is best purely because they wrote down different objective functions even while agreeing completely on the underlying facts of the problem.

Different fields use slightly different vocabulary for the exact same idea operations research often says objective function or cost function control theory often says performance index and reinforcement learning often says reward signal. Underneath the naming differences all of them describe one mapping from parameters to a single scalar score.

---

## 2. Maximizing Versus Minimizing: Two Framings of the Same Idea

Some objective functions are framed as things you want to push up. Reward in reinforcement learning accuracy of a classifier revenue in a business model and expected return in a portfolio are all quantities you want as high as possible. These problems are called maximization problems and the language used is maximize the objective.

Other objective functions are framed as things you want to push down. Cost in a manufacturing plan error rate of a model travel time in a routing problem and loss during training are all quantities you want as low as possible. These are minimization problems and the language used is minimize the objective.

Maximizing and minimizing are mathematically interchangeable maximizing f of x is exactly the same problem as minimizing negative f of x. This is why most optimization theory and most optimization software gradient descent included is written assuming minimization by convention since any maximization problem can be flipped into a minimization problem by negating the function.

```python
def accuracy(threshold):
    scores = [0.2, 0.4, 0.6, 0.8]
    labels = [0, 0, 1, 1]
    predictions = [1 if s >= threshold else 0 for s in scores]
    return sum(p == y for p, y in zip(predictions, labels)) / len(labels)

def objective_to_minimize(threshold):
    return -accuracy(threshold)   # a minimizer pushes this LOW which pushes accuracy HIGH

candidates = [0.1, 0.3, 0.5, 0.7, 0.9]
best = min(candidates, key=objective_to_minimize)
print(best, accuracy(best))   # 0.5 1.0

```

| Framing | Typical quantity | Direction |
|---|---|---|
| Maximization | Reward accuracy revenue return | Push the score up |
| Minimization | Cost error loss travel time | Push the score down |

---

## 3. Why Every Training Algorithm Needs One Explicit Objective

Without an explicit objective function an algorithm has no way to compare one candidate solution against another. Better is meaningless unless it is measured against some agreed number. The objective function is what turns a vague goal such as make good predictions into a concrete searchable target such as minimize the average squared error between predicted and actual values across the training set.

This is also why the choice of objective function is one of the most consequential design decisions in any optimization or learning system. An algorithm will optimize exactly what the objective function measures nothing more and nothing less so if the objective function is a poor proxy for what you actually want the optimizer will faithfully produce a solution that is good at the wrong thing.

- A spam filter optimized purely to minimize false positives could simply never flag anything as spam since that objective ignores missed spam entirely.
- A recommendation system optimized purely for click through rate can learn to promote sensational or misleading content since clicks were the only thing measured.
- A delivery routing system optimized purely for shortest distance can produce routes that ignore traffic time entirely.

> **Goodhart's law**
> 
> When a measure becomes the target it stops being a good measure. This is precisely why choosing the objective function carefully and periodically checking whether it still reflects the true goal matters as much as the optimization algorithm itself.

| Vague goal | Concrete objective function |
|---|---|
| Make good predictions | Minimize average squared error on the training set |
| Play the game well | Maximize expected cumulative reward |
| Group similar items together | Minimize within-cluster distance to each cluster center |

---

## 4. Anatomy of an Objective Function: Parameters In a Single Score Out

Every objective function has an input space and an output space. The input space is the set of all possible parameter choices sometimes called the search space or the domain. The output space is always the same regardless of how complicated the input is one real number. This is what makes different candidate solutions directly comparable no matter how many parameters they involve.

---

### 4.1 The Domain Can Have Any Number of Dimensions

A single parameter such as the price of a product gives a one dimensional domain. A pair of parameters such as price and advertising spend gives a two dimensional domain. A neural network with millions of weights gives a domain with millions of dimensions. The objective function still collapses all of that down to one scalar score that is exactly what makes optimization tractable even at enormous scale.

| Domain size | Example parameters | Objective function output |
|---|---|---|
| 1 parameter | Price of a product | Expected profit one number |
| 2 parameters | Price and ad spend | Expected profit one number |
| Millions of parameters | Neural network weights | Training loss one number |

---

### 4.2 The Score Must Be a Single Real Number

If a proposed objective genuinely returns two separate numbers with no rule for combining them it is not yet a valid objective function since there is no way to say whether candidate A or candidate B is better when A wins on one number and B wins on the other. Multiple goals must first be combined often through a weighted sum into one scalar before an optimizer can use them.

---

## 5. A Simple One Dimensional Worked Example

Consider a company selling a product choosing a single parameter the price p to maximize profit. Suppose market research shows that profit as a function of price is f of p equals negative 2 times p squared plus 40 times p minus 50. This is a single number output profit for every choice of the single input price.

```python
def profit(p):
    return -2 * p**2 + 40 * p - 50

for price in [5, 8, 10, 12, 15]:
    print(price, profit(price))
# 5  100
# 8  142
# 10 150
# 12 142
# 15 100

```

Scanning across prices shows profit rising peaking around price equals 10 then falling again. Because this objective function is a downward opening parabola the school algebra vertex formula gives the exact peak directly. For a p squared plus b p plus c the peak sits at p equals negative b divided by 2a which here is negative 40 divided by negative 4 so p equals 10 where profit equals 150. Later lessons in this module especially gradient descent describe an automated general purpose way of finding that peak or the corresponding valley for a minimization problem without testing every candidate price by hand.

---

## 6. A Two Dimensional Worked Example

Now suppose the company can also choose advertising spend a alongside price p. The objective function becomes a function of two inputs producing one output profit and it might look like f of p and a equals negative 2 times p squared minus a squared plus 40 times p plus 10 times a minus 50. This is no longer a curve you can scan by eye. It is a surface shaped like an upside down bowl or a dome sitting above the two dimensional plane of price and advertising spend.

```python
def profit_2d(p, a):
    return -2 * p**2 - a**2 + 40 * p + 10 * a - 50

candidates = [(10, 5), (10, 4), (9, 5), (11, 6)]
for p, a in candidates:
    print(p, a, profit_2d(p, a))
# 10 5 175
# 10 4 174
# 9 5 173
# 11 6 172

```

The best combination is exactly price equals 10 and advertising spend equals 5 where the dome reaches its highest point of 175. This two dimensional case previews why gradient based search matters. With only two parameters you could still plot the surface and eyeball the peak but with hundreds or millions of parameters as in a real neural network no human can visualize the surface and the single scalar output of the objective function is the only signal an algorithm has to navigate by.

---

## 7. Objective Functions Versus Constraints

Most real optimization problems are not free to pick any parameters at all they operate under constraints additional conditions that limit which parameter choices are even allowed. The objective function still measures how good a candidate is but constraints define the feasible region the subset of the domain where candidates are permitted to be considered in the first place.

For the pricing example a constraint might require price to stay between 0 and 20 since negative prices are meaningless and prices above 20 might violate a market regulation. The optimizer then searches only within that allowed range for the parameter value that gives the best objective function score ignoring anything outside it no matter how good the unconstrained score might look.

- Objective function what you are trying to maximize or minimize a single scalar score.
- Constraint a rule that some candidate parameter choices must satisfy to even be considered.
- Feasible region the subset of the domain where every constraint is satisfied.

---

## 8. Objective Functions in Everyday Optimization Problems

Objective functions show up far outside machine learning. A delivery company minimizes total distance traveled across all routes. An airline maximizes seat occupancy revenue while respecting crew scheduling rules. A factory minimizes production cost while meeting a required output quantity. In every case the mental model is identical define the parameters you control define one scalar score that captures what good means then search for parameters that make that score as good as possible.

| Domain | Parameters | Objective function | Maximize or minimize |
|---|---|---|---|
| Logistics | Route choices for each vehicle | Total distance traveled | Minimize |
| Airlines | Seat prices and schedules | Total revenue | Maximize |
| Manufacturing | Production quantities per line | Total production cost | Minimize |
| Portfolio management | Asset allocation weights | Expected risk adjusted return | Maximize |

Notice that every row still reduces to the same shape of problem parameters go in one scalar score comes out and the search direction up or down is fixed in advance by how the score is defined.

---

## 9. Objective Functions in Machine Learning

In machine learning the parameters being optimized are the internal numbers of a model the weights of a neural network or the coefficients of a linear regression and the objective function measures how well the model with a particular choice of those weights performs some task. Training a model is nothing more than searching for the weight values that make the objective function as good as possible.

Depending on the task the objective function might be framed as something to maximize such as classification accuracy or expected reward in reinforcement learning or as something to minimize such as prediction error. The vast majority of standard training procedures however are written as minimization problems because the specific objective function used in supervised learning called the loss function is almost universally defined as something to push down toward zero.

> **Preview of the next lesson**
> 
> The next lesson in this module introduces the loss function that is the specific kind of objective function used to measure prediction error in machine learning. Every loss function is an objective function but not every objective function is a loss function since objective functions also cover maximization goals like reward or accuracy.

---

## 10. Preview: The Loss Function Is a Specialized Objective Function

Loss function is the name given to an objective function specifically when it measures how wrong a model prediction is compared to the true answer and it is defined so that lower always means better. Rather than a generic score to optimize a loss function has a very specific job quantify prediction error on labeled data so that minimizing it drives predictions closer to the truth.

The reason this distinction matters is precision of language. Not every objective function in a broader optimization problem is trying to reduce error against a ground truth label some maximize reward with no labeled correct answer at all as in reinforcement learning. Calling something a loss function signals a particular narrower kind of objective minimization of a measured mistake.

---

## 11. Preview: Gradient Descent Is How the Objective Function Gets Optimized

Knowing what an objective function is only answers half the problem the other half is actually finding the parameters that make it good. For simple cases like the one dimensional pricing example earlier calculus can locate the exact peak directly. But for objective functions with millions of parameters such as a modern neural network loss function no direct formula exists and the search has to proceed step by step.

Gradient descent covered in full later in this module is exactly that step by step search. At every point it uses the gradient of the objective function which is the direction in which the score rises fastest and takes a small step the opposite way to reduce the objective. You only need that intuition for now since the Calculus (Basic) module that comes after this one shows how gradients are computed. The other ideas in this module such as learning rate local minima and global minima all describe details of this same process of repeatedly nudging parameters to improve the objective function score.

---

## 12. How to Choose a Good Objective Function

A good objective function should be measurable from data or simulation you actually have access to since an optimizer can only act on numbers it can compute. It should also be a faithful proxy for the real world goal since as discussed earlier the optimizer will relentlessly pursue exactly what the function measures.

Practical objective function design often involves tradeoffs. A perfectly faithful measure of the true goal might be too expensive or too noisy to compute at every optimization step so practitioners frequently use a smoother cheaper proxy such as a differentiable loss function standing in for a non differentiable business metric like exact classification accuracy.

- Is the objective function computable from data you actually have?
- Does optimizing it faithfully serve the real underlying goal or can it be gamed?
- Is it smooth enough for gradient based search or will it require a different optimization strategy entirely?
- Does it correctly encode whether higher or lower values are better?

> **Sanity check before optimizing anything**
> 
> Before running any optimizer write down in plain language what a higher score and a lower score would each mean for the problem at hand. If that sentence sounds wrong or surprising the objective function almost certainly needs to be redesigned before any algorithm is applied to it.

---

## 13. Worked Example: Designing an Objective Function From Scratch

A ride sharing company wants to set a fixed fare per ride call it r to maximize total daily revenue. Suppose data analysis shows that the number of rides taken per day as a function of fare follows rides equals 1000 minus 20 times r since higher fares reduce demand. Daily revenue is then fare times rides giving the objective function f of r equals r times open parenthesis 1000 minus 20 times r close parenthesis that expands to f of r equals 1000 times r minus 20 times r squared.

```python
def daily_revenue(fare):
    rides = 1000 - 20 * fare
    return fare * rides

for fare in [15, 20, 22, 25, 30]:
    print(fare, daily_revenue(fare))
# 15  10500
# 20  12000
# 22  12320
# 25  12500
# 30  12000

```

Scanning across fares shows revenue climbing to a peak at 25 and then falling again as higher fares drive away too many riders. Because f of r is a downward opening parabola the vertex formula places the exact peak at r equals 1000 divided by 40 which is 25 matching the scan above. This is the same pattern as the earlier pricing example with new numbers which shows that the same objective function machinery applies regardless of the specific business problem.

---

## 14. Common Mistakes

- Confusing whether the problem is a maximization or minimization and accidentally optimizing in the wrong direction.
- Choosing an objective function that is easy to compute but only weakly related to the actual goal then being surprised the optimized solution behaves badly in the real world.
- Forgetting to encode important constraints so the optimizer proposes candidate solutions that are technically high scoring but practically infeasible.
- Assuming a single scalar objective can fully capture several competing goals at once without any explicit tradeoff being defined between them.
- Treating the objective function as fixed forever rather than revisiting it periodically as the real goal or the available data changes.

A subtler mistake worth naming on its own silently changing the objective function partway through a project for instance swapping which error measure counts as the loss without re-evaluating earlier results against the new definition that can make two rounds of experiments impossible to compare honestly.

---

## 15. Practice: Define and Evaluate an Objective Function

A small warehouse wants to decide how many staff members s to schedule per shift. Each staff member costs 150 in wages per shift. Having more staff reduces late deliveries and analysis shows the cost of late deliveries per shift follows late_delivery_cost equals 4000 divided by s. The total cost per shift is therefore the objective function to minimize total_cost of s equals 150 times s plus 4000 divided by s.

```python
def total_cost(s):
    wage_cost = 150 * s
    late_cost = 4000 / s
    return wage_cost + late_cost

# TODO: evaluate total_cost for staff counts 3, 4, 5, 6, 7
# and identify which value of s gives the lowest total cost,
# confirming whether this objective function should be
# maximized or minimized given the business goal
```

Since the goal is to spend as little as possible on staffing plus late delivery penalties combined this is a minimization problem. Check your scan against the answer: the totals are about 1783 for 3 staff 1600 for 4 staff 1550 for 5 staff 1567 for 6 staff and 1621 for 7 staff. So 5 staff is the lowest point and beyond it each extra person costs more in wages than they save in late deliveries.

---

## Key Takeaway

An objective function is the single scalar valued expression that every optimization process is built around whether it is being pushed up as with reward or accuracy or pushed down as with cost or loss. Its job is to convert a vague notion of good into a precise computable number that candidate solutions can be compared against that is what makes systematic search rather than guesswork possible at all.

Everything else in this module builds directly on this idea. The loss function narrows the objective function down to the specific error measuring case used in supervised machine learning and gradient descent is the general purpose algorithm that searches for parameters improving whatever objective function has been defined by following the gradient which the Calculus (Basic) module later explains in full.

