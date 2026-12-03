# Drawing Component Trees and Data Flow

*System Design For Frontend Engineers › Foundations*

Source: https://algorithmxlr8.io/frontend-system-design/drawing-component-trees-and-data-flow

Every frontend design round reaches a point where you stop talking and start drawing. The first thing you draw is a **component tree**. It shows how the screen splits into pieces and which piece sits inside which. You also need arrows that show how data moves between those pieces. Where does each value live? How does a tap deep inside the screen reach the place that owns the data? A clear tree with clear arrows answers all of that in one glance.

![A parent component owns the state and passes props down to two children. One child shows the data. The other child reports a tap back up to the parent as an event](../images/drawing-component-trees-and-data-flow/overview.png)

*Data goes down as props. Events come back up to the owner.*

This lesson shows how to draw a tree on a whiteboard and how to add data flow arrows to it. You will learn a simple rule for deciding which component owns a value. Then you will follow a wholesale ordering app whose totals did not match and see how one drawing fixed it. A short JavaScript demo at the end finds those owners for you.

---

## 1. Understanding Component Trees and Data Flow

These words come up every time you sketch a frontend design.

- **Component tree:** The screen drawn as boxes inside boxes. The page sits at the top and smaller pieces hang below it.
- **Parent and child:** A parent renders a child. The child sits one level lower in the tree.
- **Props:** Values a parent hands to a child. The child reads them and does not change them.
- **State:** Data that can change while the app runs. A typed search word or a chosen filter is state.
- **Owner:** The one component that holds a piece of state and is allowed to change it. People also call it the single source of truth.
- **Event:** A message a child sends up when something happens such as a tap. In React it is usually a callback prop like onChange.
- **Derived value:** A value you can compute from state such as a total from quantities. You compute it each time and never keep a second copy.

> 💡 **Think of It Like This**
> 
> Think about how a school shares the date of the half yearly exam. The principal's office decides the date and pins it on the main notice board. Each class teacher reads it from there and tells the students in her section.
> 
> Requests travel the other way. A parent who wants a different date for a sick child writes to the class teacher. The teacher sends the letter up to the office. Only the office can change the date. When it does every section hears the new date from the same board.
> 
> Now imagine each class teacher kept her own copy of the date in her diary. One hears about a change and another does not. Two sections turn up on different days.
> 
> **The office is the owner of the state. Its notice board passes props down. A parent's letter is an event going up. A private diary is a duplicate copy and that is where the bugs begin.**

---

## 2. Drawing the Tree Step by Step

A component tree is not a list of every button. It is a map at the level of detail the interviewer needs.

1. **Sketch the screen first.** Draw a rough wireframe with the big regions such as a header and a filter bar and a list.
2. **Turn each region into a box.** The page becomes the root and each region becomes a child of the page.
3. **Split a box when it has two jobs.** A list that also sorts and paginates usually needs a child for each item and a separate pagination box.
4. **Draw repeated children once.** Write one JobCard and label it one per job instead of drawing twenty cards.
5. **Stop at the level that matters.** A plain button with no state of its own rarely needs a box.
6. **Name boxes by what they show.** JobCard and FilterPanel tell a story. Box1 and Wrapper tell nothing.

Here is the tree for a job listings page with a search bar and filters and a list of jobs.

![JobsPage owns the query and filters. It renders SearchBar and FilterPanel and JobList and Pagination. JobList renders one JobCard per job](../images/drawing-component-trees-and-data-flow/jobs-tree.png)

*Four regions under one page. The card is drawn once and repeated.*

Four children under one page is easy to read. Eight boxes on one level usually means a middle layer is missing. Group related boxes under a parent such as a Sidebar.

---

## 3. Adding Data Flow Arrows

A tree with no arrows only shows layout. Arrows turn it into a design. Use a few arrow types and say what each one means.

| Arrow | What It Carries | How to Draw It | Example |
|---|---|---|---|
| Props down | Data a parent hands to a child | Solid arrow from parent to child | JobsPage passes the job list to JobList |
| Events up | A message that something happened | Dashed arrow from child to parent | FilterPanel reports a new salary range |
| Server data in | Data loaded from the API | Arrow from a data hook into the owner | A useJobs hook gives JobsPage the results |
| Context across | Values that many distant boxes need | Dotted line from a provider | The logged in user and the theme |

Here is the same jobs page with its arrows drawn in.

![A useJobs hook brings server data into JobsPage. JobsPage passes filters to FilterPanel and jobs to JobList. FilterPanel sends onChange back up to JobsPage. JobList passes one job to each JobCard](../images/drawing-component-trees-and-data-flow/jobs-flow.png)

*Each arrow says what moves and in which direction.*

Read the picture as a loop. The user picks a filter and FilterPanel sends an event up. JobsPage changes its filters and the hook loads fresh jobs. New props flow down and the list redraws. Data moves in one direction around the loop and never sideways between siblings.

- **One Way Flow**: State lives in one owner. Children get props and send events. When a value looks wrong you check one place and you can trace every change back to an event.
- **Siblings Syncing Each Other**: Each sibling keeps its own copy and messages the others when it changes. One missed message and two parts of the screen disagree. Nobody can say which copy is right.

---

## 4. Finding the Owner of Each Piece of State

The most useful question about any value on the screen is who owns it. One simple rule answers it almost every time.

List every component that reads or writes the value. Walk up the tree from each of them. The first box they all share is the owner. Computer science calls that box the lowest common ancestor. Put the state there and pass it down as props.

| State | Used By | Owner | Why |
|---|---|---|---|
| Search text | SearchBar and the jobs hook | JobsPage | The list needs it to load results |
| Selected filters | FilterPanel and JobList | JobsPage | Two siblings need the same value |
| Current page number | Pagination and JobList | JobsPage | A filter change must send it back to page one |
| Saved job ids | JobCard and a header badge | App root or a store | Boxes far apart on the screen both need it |
| Card is expanded | JobCard only | JobCard | Nobody else cares about it |

Look at the last row. Not everything belongs at the top. State that only one box uses should stay inside that box. Pushing it higher means every change redraws a much larger part of the tree.

Filters and the page number also fit well in the URL so a shared link opens the same results. A later module on state management covers URL state in detail.

> **Golden Rule**
> 
> Every piece of state gets exactly one owner. Anything else that needs it receives props or computes it from the owner's value.

---

## 5. A Real Story: The Order Total That Did Not Add Up

Surat is one of the biggest textile markets in India. Thousands of shop owners from small towns order sarees and dress material from its wholesalers every week.

A Surat startup built an app that lets those shop owners order in bulk from their phones. Every order must cross a wholesale minimum of ₹10,000. Frontend developer Dhruv Desai built the order screen. Each design had a row with a plus and minus stepper. A cart badge in the header showed the number of pieces. A summary bar at the bottom showed the total and turned on the Place Order button once the minimum was crossed.

All three parts kept their own copy of the quantities. The stepper fired an event when it changed and the badge listened to it. The summary bar listened to a different event that fired only on the Add button.

One shop owner picked 20 pieces of a design at ₹620 each. The summary showed ₹12,400. Then she tapped minus six times. The row and the badge dropped to 14 pieces. The summary still said ₹12,400 and the button stayed on. She placed the order and the server rejected it because the real total was ₹8,680. She had already asked her transporter to collect the parcel.

![DesignRow and CartBadge both show 14 pieces. SummaryBar still holds its own copy with 20 pieces and ₹12400 because it only hears the Add event](../images/drawing-component-trees-and-data-flow/story-bug.png)

*Three copies of the same quantities. One of them missed a message.*

Support logged more than forty such complaints in the first week. Product manager Kinjal Mehta asked Dhruv to fix it before the wedding season. Dhruv did not open the code first. He walked to the whiteboard.

> 💡 **Step by Step**
> 
> - He drew the order screen as a tree with OrderPage at the top and Header and DesignList and SummaryBar below it.
> - He circled every box that read or wrote the quantities. That was the stepper and the badge and the summary.
> - He walked up the tree from all three. The first shared parent was OrderPage.
> - He moved the quantities into OrderPage as one map from design id to pieces.
> - Each row now received its own quantity and an onChange callback as props.
> - The badge got the piece count and the summary got the total. OrderPage computed both from the map on every render.
> - He deleted the custom events. Nothing on the screen kept a private copy any more.

Here is the tree after the fix. Only one box holds the quantities and every arrow points to or from it.

![OrderPage owns the quantities. It passes the quantity and onChange to each DesignRow and the piece count to CartBadge and the total to SummaryBar. DesignRow sends onChange back up](../images/drawing-component-trees-and-data-flow/story-fix.png)

*One owner. Everything else is props or computed from it.*

The fix removed about ninety lines of code. The summary could no longer disagree with the rows because it had nothing of its own to get wrong. Complaints about wrong totals stopped in the week the change shipped.

---

## 6. Find the Owner in JavaScript

This demo turns the owner rule into code. It describes Dhruv's order screen as a tree and lists which components use each value. Then it finds the owner and prints the path each value travels down as props.

The code needs Node.js 18 or newer and uses no packages.

```js
const TREE = {
  OrderPage: ["Header", "DesignList", "SummaryBar"],
  Header: ["Logo", "CartBadge"],
  DesignList: ["FilterChips", "DesignRow"],
  DesignRow: ["Stepper"],
  SummaryBar: ["PlaceOrderButton"],
};

const STATE = [
  { name: "quantities", readers: ["Stepper", "CartBadge", "SummaryBar"], writers: ["Stepper"] },
  { name: "activeFilter", readers: ["FilterChips", "DesignList"], writers: ["FilterChips"] },
  { name: "isPlacing", readers: ["PlaceOrderButton"], writers: ["PlaceOrderButton"] },
];

const parentOf = new Map();
for (const [parent, children] of Object.entries(TREE)) {
  for (const child of children) parentOf.set(child, parent);
}

function pathToRoot(name) {
  const path = [name];
  while (parentOf.has(path.at(-1))) path.push(parentOf.get(path.at(-1)));
  return path;
}

function lowestCommonParent(names) {
  const paths = names.map(pathToRoot);
  return paths[0].find((node) => paths.every((path) => path.includes(node)));
}

function route(owner, target) {
  const path = pathToRoot(target);
  return path.slice(0, path.indexOf(owner) + 1).reverse();
}

for (const piece of STATE) {
  const users = [...new Set([...piece.readers, ...piece.writers])];
  const owner = lowestCommonParent(users);
  console.log(piece.name);
  console.log(`  used by  ${users.join(", ")}`);
  console.log(`  owner    ${owner}`);
  for (const user of users) {
    if (user === owner) continue;
    const hops = route(owner, user);
    const flag = hops.length - 1 >= 3 ? "   <- 3 levels deep" : "";
    console.log(`  passes   ${hops.join(" > ")}${flag}`);
  }
  console.log("");
}

const owned = STATE.map((piece) => lowestCommonParent([...piece.readers, ...piece.writers]));
console.log(`${STATE.length} pieces of state and ${new Set(owned).size} owners, one copy each`);
```

Save the file as find_owner.mjs and run `node find_owner.mjs` in a terminal.

```plaintext
quantities
  used by  Stepper, CartBadge, SummaryBar
  owner    OrderPage
  passes   OrderPage > DesignList > DesignRow > Stepper   <- 3 levels deep
  passes   OrderPage > Header > CartBadge
  passes   OrderPage > SummaryBar

activeFilter
  used by  FilterChips, DesignList
  owner    DesignList
  passes   DesignList > FilterChips

isPlacing
  used by  PlaceOrderButton
  owner    PlaceOrderButton

3 pieces of state and 3 owners, one copy each
```

Here is what each part of the code does.

1. **TREE.** Each parent with the list of children it renders.
2. **STATE.** Each value with the components that read it and the ones that write it.
3. **pathToRoot.** Walks from a component up to the page and returns every box on the way.
4. **lowestCommonParent.** Finds the first box that appears on the path of every user. That box is the owner.
5. **route.** Lists the boxes a value passes through from the owner down to one user.

The output matches what Dhruv drew. Quantities live in OrderPage. The active filter stays inside DesignList because nothing outside it cares and the placing flag stays inside the button. Quantities reach the stepper three levels down so the demo flags that path. Passing a value through boxes that never use it is called prop drilling and a later module shows ways to avoid it.

Try these changes yourself to see the rule at work.

1. Add SummaryBar as a reader of activeFilter and watch the owner move up to OrderPage.
2. Move CartBadge out of Header and straight under OrderPage. See how its path gets shorter.
3. Add a couponCode piece of state that SummaryBar and Header both read.

---

## 7. Common Mistakes

These mistakes make a tree look neat while the data inside it stays confused.

- Drawing boxes with no arrows and calling it the architecture.
- Keeping the same value in two components and syncing them with events.
- Putting all state at the very top just to be safe.
- Storing a total or a count that can be computed from other state.
- Drawing every icon and label until the main structure is lost.
- Letting siblings talk to each other directly instead of through their parent.

> **Golden Rule**
> 
> If two parts of the screen show the same fact they must read it from the same owner. Two copies will disagree sooner or later.

---

## 8. Interview Questions

These questions check whether the drawing habits from this lesson have stuck.

| Question | Short Answer |
|---|---|
| What does a component tree show? | How the screen splits into components and which component renders which. |
| How does a child tell its parent that something changed? | It sends an event up. In React that is usually a callback prop. |
| How do you decide where a piece of state lives? | Find every component that uses it and put it in their lowest shared parent. |
| Should a cart total be stored as state? | No. Compute it from the quantities so it can never disagree with them. |
| Why not put all state at the top? | Every change would redraw a large part of the tree and the code gets harder to follow. |
| Two siblings need the same value. What do you do? | Lift it to their parent and pass it down to both. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- A component tree is the screen drawn as boxes inside boxes.
- Props flow down and events flow up.
- Every piece of state has exactly one owner.
- The owner is the lowest parent shared by every component that uses the state.
- Totals and counts are computed and never stored twice.
- State used by one box stays inside that box.

The next lesson **Client vs Server Responsibilities** looks at which work belongs in the browser and which belongs on the server.
