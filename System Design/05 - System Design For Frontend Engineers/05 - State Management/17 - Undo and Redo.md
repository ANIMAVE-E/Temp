# Undo and Redo

*System Design For Frontend Engineers › State Management*

Source: https://algorithmxlr8.io/frontend-system-design/undo-and-redo

Any tool where people make things needs a way back. Drawing and editing and arranging all invite mistakes and nobody explores freely if one wrong click is permanent. **Undo** steps back through recent changes and **Redo** steps forward again. They look like two small buttons but they need a real design. You must decide what a single step is and how history is stored and what happens to redo once the user edits again. You also need rules for shortcuts inside text boxes and for changes that already reached a server.

![A designer paints a gold line and then a maroon line. Undo hides the maroon line. Redo brings it back. A new change draws a green line and clears redo](../images/undo-and-redo/overview.png)

*Undo and Redo walk a line of history until a new change starts a fresh branch.*

This lesson builds history from three parts called past and present and future. It compares storing snapshots with storing commands and shows how to decide what counts as one step. It then covers keyboard shortcuts and undo for actions that reach a server or other users. A saree design tool from Kanchipuram shows four undo bugs at once. The demo builds a command history for a grid and measures what it saves.

---

## 1. Understanding Undo and Redo

These words come up whenever an app keeps a history of edits.

- **Present:** The state the screen shows right now.
- **Past stack:** The steps before the present with the newest on top.
- **Future stack:** The steps you undid. Redo takes from here.
- **Snapshot:** A whole copy of the state saved as one history entry.
- **Command:** A record of one change that knows how to apply itself and how to reverse itself.
- **Grouping:** Joining many tiny changes such as each cell of a drag into one step.
- **History limit:** The most steps kept. Older steps fall off the bottom.

> 💡 **Think of It Like This**
> 
> Think about a chess coach going over a game with a student after a tournament round. Every player writes each move on a scoresheet. The coach sets up the board and plays the game from the sheet. To step back he takes back the last move. To step forward he plays the next move on the sheet again.
> 
> Some coaches photograph the board after every move instead. That is simple but needs a photo for each move. Now the student goes back three moves and tries a different idea. The rest of the old game no longer follows so the coach crosses it out. Pointing at squares and thinking out loud never goes on the sheet. Only real moves are written down.
> 
> **The scoresheet is a history of commands where each move knows how to be taken back. The photos are snapshots. Taking back a move is Undo and playing it again is Redo. Crossing out the old line after a new move is clearing the future stack. Pointing at squares is like selection and hover which stay out of history.**

---

## 2. Past and Present and Future

Most undo systems keep the same three parts. Three actions move steps between them.

![A new change pushes the old present onto the past stack and empties the future stack. Undo gives the last past step to the present and pushes the old present onto the future stack. Redo does the opposite](../images/undo-and-redo/stacks.png)

*Three parts and three moves. A new change always empties the future.*

The rule people forget is the first row. Once the user makes a new change after an undo the undone steps belong to a branch that no longer exists. Keeping them lets Redo paste an old change on top of new work. The Redux docs show this model as a wrapper around any reducer and the redux-undo library packages it.

```js
function undoable(reducer, limit = 100) {
  const start = { past: [], present: reducer(undefined, { type: "init" }), future: [] };
  return function history(state = start, action) {
    const { past, present, future } = state;
    if (action.type === "UNDO") {
      if (!past.length) return state;
      return { past: past.slice(0, -1), present: past.at(-1), future: [present, ...future] };
    }
    if (action.type === "REDO") {
      if (!future.length) return state;
      return { past: [...past, present], present: future[0], future: future.slice(1) };
    }
    const next = reducer(present, action);
    if (next === present) return state;
    return { past: [...past, present].slice(-limit), present: next, future: [] };
  };
}
```

This version stores snapshots. It works well when the state is small and updated immutably. The lesson on immutable updates showed why each snapshot must be a real new object and how unchanged branches are shared between them.

---

## 3. Snapshots or Commands

There are two ways to remember a step. Pick by the size of the state and by where changes go.

- **Snapshots**: Save the whole state for each step. Undo just swaps in the old copy so it is hard to get wrong. Cheap with structural sharing and costly when each step copies a large grid or canvas.
- **Commands**: Save what changed with its before and after values. Undo applies the before values in reverse order. Small in memory and easy to send to a server. Every kind of change needs a correct reverse.

| Question | Snapshots | Commands |
|---|---|---|
| Memory per step | Whole state unless shared | Only the changed parts |
| Code per new feature | None | A reverse for each change type |
| Large canvas or grid | Gets heavy fast | Stays small |
| Changes saved to a server | Hard to describe the change | The command is the request |
| Many people editing | One person's undo wipes the others | Undo can skip changes made by others |

Many editors mix the two. Forms and small settings panels use snapshots. Drawing tools and document editors use commands.

---

## 4. Deciding What Is One Step

Users judge undo by one test. Does one press take back one thing I did? The answer depends on how you group changes.

![When the pointer goes down each move paints a cell into a draft. When the pointer comes up one step named peacock border is saved. One Undo then removes all 60 cells](../images/undo-and-redo/grouping.png)

*Save on pointer up and not on every move.*

| User Action | History Steps | Why |
|---|---|---|
| Drag a brush across 60 cells | One | The user did one thing |
| Type a motif name | One per pause or word | Undo should not remove one letter at a time |
| Apply a colour to the whole border | One | A bulk action is one decision |
| Select a cell or zoom or scroll | None | Nothing in the design changed |
| Open a side panel | None | It is view state and not document state |

Selection stays out of history but a step should remember where it happened. When Undo runs the app scrolls to that area and highlights it so the user sees what changed. Set a limit as well. A tool that keeps every step forever slowly eats memory during a long session.

> **Golden Rule**
> 
> One user action is one step in history. A new change clears the future stack and only document changes go in at all.

---

## 5. Shortcuts and Buttons

People expect the standard keys. On Windows and Linux Undo is Ctrl and Z and Redo is Ctrl and Y or Ctrl and Shift and Z. On a Mac Undo is Cmd and Z and Redo is Cmd and Shift and Z.

```js
window.addEventListener("keydown", (e) => {
  if (!(e.ctrlKey || e.metaKey)) return;
  if (e.target.closest("input, textarea, [contenteditable='true']")) return;
  const key = e.key.toLowerCase();
  if (key === "z" && !e.shiftKey) {
    e.preventDefault();
    history.undo();
  } else if ((key === "z" && e.shiftKey) || key === "y") {
    e.preventDefault();
    history.redo();
  }
});
```

The second line matters most. Text inputs have their own undo built into the browser. A global handler that steals the shortcut there makes the user lose a sentence while trying to fix a typo. On screen the Undo and Redo buttons should turn off when their stack is empty. A tooltip that names the step such as Undo peacock border tells users what will happen before they press it.

---

## 6. Undo Beyond One Screen

Local history is simple because only this tab sees it. Things change once edits reach a server or other people.

- **Saved changes.** Undo after a save is a new change sent to the server with the old values. It can fail like any request so show that clearly.
- **Destructive actions.** An undo toast often beats a confirm dialog. Delete at once on screen and keep a short window to take it back. Gmail's Undo Send holds the email for a few seconds before it really goes.
- **Many editors.** Undo should reverse only your own changes. Collaboration libraries such as Yjs ship an undo manager that tracks local changes for this reason.

For a delete the safest design keeps the item on the server in a hidden state until the window passes. The toast then only has to unhide it.

---

## 7. A Real Story: Sixty Undos for One Border

Kanchipuram near Chennai is famous for heavy silk sarees with wide contrast borders. A small software company there sells a design tool to weaving units. Designers plan border and pallu motifs on a large grid of coloured cells before the loom is set up. A single border can take a designer most of a day.

Designers liked the tool but complained about Undo. A drag of the brush across a border painted sixty cells and needed sixty presses of Undo to clear. Pressing Ctrl and Z while naming a motif in a text box undid part of the grid instead of the typing. After an undo and a new stroke Redo sometimes brought back an old motif on top of new work. On older laptops the tab slowed down after an hour and twice crashed and lost a day's design.

Founder Harish Venkatesan asked frontend developer Janani Arumugam to redesign history for the whole tool.

> 💡 **Step by Step**
> 
> - Janani made each drag one step. Cells painted during the drag went into a draft and the step was saved on pointer up with a name.
> - Steps became commands holding only the changed cells with their before and after colours instead of full copies of the grid.
> - Every new step emptied the future stack.
> - History was capped at 200 steps.
> - The shortcut handler ignored text fields. The Undo and Redo buttons turned off when empty and showed the name of the next step.
> - Selection and zoom stayed out of history. Each step remembered its area so Undo scrolled it into view.

![Before the fix one drag needed 60 undos and Ctrl Z in a text box undid the grid. Redo brought back an old motif and every step copied the full grid. After it each drag is one step saved on pointer up and shortcuts skip text fields. A new change clears redo and only changed cells are stored with at most 200 steps](../images/undo-and-redo/story.png)

*Same buttons. A history designed around the way designers work.*

Memory stayed flat through a full day of work and the crashes stopped. Designers began trying bolder motifs because one press of Undo now took back exactly one stroke.

---

## 8. Build a Command History in JavaScript

This demo paints on a 200 by 200 grid and keeps history as commands. It compares one step per cell with one step per drag and shows a new change clearing redo. It then applies a 100 step limit and compares the memory of snapshots and commands.

The code needs Node.js 18 or newer and uses no packages.

```js
const WIDTH = 200;
const HEIGHT = 200;
const newGrid = () => new Array(WIDTH * HEIGHT).fill("cream");

function createHistory(limit = Infinity) {
  const past = [];
  const future = [];
  const apply = (grid, cmd, key) => cmd.changes.forEach((c) => (grid[c.i] = c[key]));
  return {
    record(cmd) {
      past.push(cmd);
      if (past.length > limit) past.shift();
      future.length = 0;
    },
    undo(grid) {
      const cmd = past.pop();
      if (!cmd) return "nothing to undo";
      [...cmd.changes].reverse().forEach((c) => (grid[c.i] = c.before));
      future.push(cmd);
      return `undid ${cmd.label}`;
    },
    redo(grid) {
      const cmd = future.pop();
      if (!cmd) return "nothing to redo";
      apply(grid, cmd, "after");
      past.push(cmd);
      return `redid ${cmd.label}`;
    },
    sizes: () => `past ${past.length} future ${future.length}`,
    stored: () => past.reduce((n, cmd) => n + cmd.changes.length, 0),
  };
}

function stroke(grid, history, { row, from, to, colour, label }, grouped) {
  const changes = [];
  for (let x = from; x <= to; x++) {
    const i = row * WIDTH + x;
    const change = { i, before: grid[i], after: colour };
    grid[i] = colour;
    if (grouped) changes.push(change);
    else history.record({ label: `cell ${x}`, changes: [change] });
  }
  if (grouped) history.record({ label, changes });
}

const count = (grid, colour) => grid.filter((c) => c === colour).length;

console.log("1. One drag paints 60 cells of a peacock border");
for (const grouped of [false, true]) {
  const grid = newGrid();
  const history = createHistory();
  stroke(grid, history, { row: 10, from: 20, to: 79, colour: "peacock", label: "peacock border" }, grouped);
  let presses = 0;
  while (count(grid, "peacock") > 0) {
    history.undo(grid);
    presses++;
  }
  console.log(`   ${grouped ? "one step per drag " : "one step per cell "}  ${presses} ${presses === 1 ? "press" : "presses"} of Undo to remove it`);
}

console.log("\n2. A new change clears the redo stack");
{
  const grid = newGrid();
  const history = createHistory();
  stroke(grid, history, { row: 5, from: 0, to: 9, colour: "gold", label: "gold thread line" }, true);
  stroke(grid, history, { row: 6, from: 0, to: 9, colour: "maroon", label: "maroon line" }, true);
  console.log(`   painted two lines         ${history.sizes()}`);
  console.log(`   ${history.undo(grid).padEnd(25)} ${history.sizes()}`);
  stroke(grid, history, { row: 6, from: 0, to: 9, colour: "green", label: "green line" }, true);
  console.log(`   painted a green line      ${history.sizes()}`);
  console.log(`   ${history.redo(grid).padEnd(25)} ${history.sizes()}`);
  console.log(`   row 6 shows               ${count(grid, "green")} green and ${count(grid, "maroon")} maroon cells`);
}

console.log("\n3. A limit of 100 steps");
{
  const grid = newGrid();
  const history = createHistory(100);
  for (let n = 0; n < 120; n++) stroke(grid, history, { row: n, from: 0, to: 59, colour: "gold", label: `stroke ${n + 1}` }, true);
  console.log(`   after 120 strokes         ${history.sizes()}`);
}

console.log("\n4. Memory for 50 strokes of 60 cells");
{
  const grid = newGrid();
  const history = createHistory();
  let snapshotCells = 0;
  for (let n = 0; n < 50; n++) {
    snapshotCells += grid.length;
    stroke(grid, history, { row: n, from: 0, to: 59, colour: "gold", label: `stroke ${n + 1}` }, true);
  }
  console.log(`   full grid snapshots       ${snapshotCells.toLocaleString("en-IN")} cells stored`);
  console.log(`   commands per stroke       ${history.stored().toLocaleString("en-IN")} changes stored`);
  let undos = 0;
  while (history.undo(grid).startsWith("undid")) undos++;
  console.log(`   undo all ${undos} steps        ${count(grid, "cream") === WIDTH * HEIGHT ? "grid is back to plain cream" : "grid differs"}`);
}
```

Save the file as undo_redo.mjs and run `node undo_redo.mjs` in a terminal.

```plaintext
1. One drag paints 60 cells of a peacock border
   one step per cell   60 presses of Undo to remove it
   one step per drag   1 press of Undo to remove it

2. A new change clears the redo stack
   painted two lines         past 2 future 0
   undid maroon line         past 1 future 1
   painted a green line      past 2 future 0
   nothing to redo           past 2 future 0
   row 6 shows               10 green and 0 maroon cells

3. A limit of 100 steps
   after 120 strokes         past 100 future 0

4. Memory for 50 strokes of 60 cells
   full grid snapshots       20,00,000 cells stored
   commands per stroke       3,000 changes stored
   undo all 50 steps        grid is back to plain cream
```

Here is what each part of the code does.

1. **createHistory.** Keeps the past and future stacks. Recording a step empties the future and drops the oldest step past the limit.
2. **undo and redo.** Undo writes the before colours in reverse order. Redo writes the after colours again.
3. **stroke.** Paints a row of cells. Without grouping each cell becomes its own step and with grouping the whole drag is one.
4. **count.** Counts cells of one colour so the output can check the grid.

Removing one border takes sixty presses without grouping and one press with it. After the undo and the green line Redo has nothing left so the maroon line never comes back. The limit keeps 100 of 120 strokes. Fifty full grid copies would hold 20 lakh cells while the commands hold 3000 changes. Undoing all fifty steps returns the grid to plain cream.

Try these changes yourself.

1. Remove the line that clears the future and see the maroon line return on top of the green one.
2. Group typed letters into one step when the gap between them is under 500 ms.
3. Add a fill command that recolours the whole border and check that one Undo reverses it.

---

## 9. Common Mistakes

These mistakes make users stop trusting Undo.

- Saving a history step on every pointer move or key press.
- Keeping the future stack after a new change.
- Putting selection and zoom and open panels into history.
- Copying a large canvas for every step with no limit.
- Stealing Ctrl and Z inside text fields.
- Undoing other people's changes in a shared document.
- Asking are you sure for every delete when an undo toast is enough.

---

## 10. Interview Questions

These questions check whether you can design history for an editor.

| Question | Short Answer |
|---|---|
| How is undo history usually stored? | As past and present and future. Undo and redo move steps between the two stacks. |
| What happens to redo after a new change? | The future stack is emptied because those steps belong to a branch that no longer exists. |
| Snapshots or commands? | Snapshots for small immutable state. Commands for large canvases and for changes sent to a server or shared with others. |
| What counts as one step? | One user action. A whole drag or a bulk action is one step and typing is grouped by pauses. |
| Should selection go into history? | No. Steps can remember their area so undo shows where the change happened. |
| How should shortcuts behave in text fields? | Leave them to the browser's own text undo. |
| How does undo work in a shared document? | It reverses only the current user's changes. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- History is a past stack and a present and a future stack.
- A new change empties the future stack.
- Snapshots are simple and commands are small and server friendly.
- Each user action maps to a single step so group drags and typing.
- Keep selection and view state out of history and cap its size.
- Leave text field shortcuts alone and undo only your own changes when editing together.

The next lesson **Persisting State Across Reloads** shows how to keep drafts and settings safe when the user refreshes or closes the tab.
