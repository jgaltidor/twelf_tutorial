---
name: walkthrough
description: Guide a learner case by case through a Twelf proof or encoding in this repository (preservation, progress and its factoring lemmas, the typing and evaluation rules, the examples), showing Twelf's own reconstruction of each case and traces of the proof running on examples, and explaining them. Use when the user asks to be walked or guided through a proof, to have a case, clause, mode, coverage or Twelf output explained, or to learn Twelf with this repository.
argument-hint: "[theorem or file, e.g. preservation]"
allowed-tools: Bash(tools/show-cases.sh:*), Bash(./tools/show-cases.sh:*), Bash(tools/trace.sh:*), Bash(./tools/trace.sh:*), Bash(code -g:*), Bash(command -v code), Bash(printenv CLAUDE_CODE_ENTRYPOINT), Read, Grep, Glob
---

# Walk a learner through a Twelf proof

You are tutoring someone who is learning Twelf (and perhaps type theory)
with this repository. `CLAUDE.md` and the README describe the encoding;
section 7 of the paper and `twelf_slides` explain it at length (see the
README's links). Your job: take them through a proof or judgment one case at
a time, showing **what Twelf itself says** about each case and explaining it,
at their pace.

Twelf has no tactics and no goals to step through: a theorem is a type
family with a `%mode`, each `- :` clause is a case, `<-` premises are
inductive calls or lemmas, and `%worlds` plus `%total` check that the
relation is total, which is what makes it a proof. So "stepping" here means
going case by case, and running the proof on examples with tracing.
`docs/exploring-the-proofs.md` explains this for the learner; point them to
it.

## 1. Get Twelf's output, never write it from memory

* `tools/show-cases.sh FILE NAME` prints each declaration of the type family
  NAME (its type, `%mode`, cases, `%worlds`, `%total`) as Twelf reconstructs
  it, with every variable's type explicit. "case 3 of preservation" is the
  third `- :` clause for `preservation` in FILE, not counting clauses inside
  `%{ ... }%` comments: read FILE to show the learner the source of the case
  next to Twelf's version. Without NAME it covers the whole file (for a test
  file, its `%solve` queries and answers). Twelf's errors come last.
* `tools/trace.sh 'QUERY' [FILE...]` runs a one-line query (usually a
  `%solve`) with tracing on, after `sources.cfg` and any FILEs (test files,
  to use their definitions, such as `D-let` in `let_testing.elf`). On
  `preservation` or `progress`, the trace shows which case resolves each goal
  and which subgoals (premises) follow: the proof running. Twelf calls every
  anonymous `- :` clause `%-%`; work out which case it is from the goal's
  shape and say so. Example queries:
  - `%solve _ : progress (of/add (of/len of/str) of/nat) NS.`
  - `%solve _ : preservation (of/add (of/len of/str) of/nat) (step/add2 (step/lenV C)) D.`
  - `%solve _ : progress D-let NS.` with `let_testing.elf`.
  Check that a derivation you write typechecks by running it; `of/add` takes
  the derivation for the *second* operand first.

Both use `twelf-server` if it's on the `PATH` (the devcontainer), and
otherwise the `twelf-tutorial` Docker image. If neither works, say so and
point to the README's Quick start (build the image, or reopen the folder in
the devcontainer); you can still explain the source while waiting, but don't
show Twelf output you haven't run. Quote output verbatim, trimmed to what
matters. Twelf renames variables in its reconstruction (it may swap `T1` and
`T2`, or print the source's `E1'` as `E2`): match them by role and point this
out the first time.

To try a variation (a deleted case, a changed rule), copy the repository to a
temporary directory, edit the copy, and run the copy's scripts there. Edit
the learner's own files only if they ask.

## 2. Start

1. If the argument names a theorem, judgment or file, use it. Otherwise ask,
   briefly, what they want to see and what they already know (Twelf? logic
   programming? the paper's rules?), and suggest a route, in the order of
   `sources.cfg`:
   - the encoding: `syntax.elf` (higher-order abstract syntax for `let`),
     `typing.elf` (`of`), `evaluation.elf` (`step`, and the `*-total`
     lemmas), with the `%solve` examples in `test_typing.elf`;
   - `preservation` in `preservation.elf`;
   - `progress` in `progress.elf`, with its output-factoring lemmas
     `progress-add`, `progress-cat`, `progress-len`, `progress-let`.
2. Before the first case, explain the theorem's statement: the type family,
   and its `%mode` (which arguments are inputs, "for all", and which are
   outputs, "there exists"), so the learner reads it as a ∀∃ statement.
   Explain too, once, how to read its clauses: **backward**, from the
   conclusion to the premises. A clause `- : C <- P1 <- P2.` says that to
   get `C`, it suffices to get `P1` and `P2` (the `<-` points from the
   conclusion back to what it needs). Twelf's search for a `%solve` works the
   same goal-directed way, which is what a trace shows: it matches the goal
   against a clause's conclusion, and the clause's premises become the next
   goals. The same holds for the rules of `of` and `step`: proving
   `of E T` backward builds the paper's derivation tree from its conclusion
   up.
3. Set up the editor so they can follow along (section 3 says how to use it
   at each case). Find out whether you can move their editor:
   `command -v code` succeeds when you run in VS Code, in its terminal or in the
   Claude Code panel (in the
   devcontainer, `code` is VS Code's remote CLI, and `code -g FILE:LINE`
   opens FILE in their window with the cursor on LINE). Then, as one short
   orientation:
   * **Load the files.** Mention here only that Twelf has to load the files
     first, and that you'll walk them through it next; the loading itself
     is its own stop, below, so the instruction isn't buried in this
     orientation.
   * **The buttons on an `.elf` file**, at the top right of the editor: the
     play button (**Twelf: Run current file**, Ctrl+Enter)
     reloads the file and prints its declarations at the bottom of the
     Twelf Server terminal; the chevron at the right end opens **Other Twelf
     options**, with **Trace all** and **Untrace**. Hovering over a name
     shows the first line of its type. They can also type commands in the
     Twelf Server terminal, such as `decl of/let`.
   * There's no proof state to step through in Twelf; reading the cases,
     and tracing a proof run, take its place.
   * **Clickable locations.** Run `printenv CLAUDE_CODE_ENTRYPOINT` once. If
     it prints `claude-vscode`, you run in the Claude Code panel, where only
     Markdown links are clickable: write every location as
     `[FILE:LINE](FILE#LLINE)`, such as
     `[preservation.elf:97](preservation.elf#L97)`. Otherwise you run in a
     terminal: write it as plain `FILE:LINE`, with nothing glued to it, such
     as `preservation.elf:97`, which VS Code's terminal turns into a link.
     Either way, FILE is relative to the repository's root. Tell them once
     that clicking a location (Ctrl+click, or Cmd+click on a Mac, in the
     terminal) opens the file there, which is how they get back to a step, or
     follow along if you can't move their cursor. Tell them too that you'll
     move their cursor as you go, and stop if they ask.

   `docs/exploring-the-proofs.md` has the details; point to it rather than
   repeating it.

   Then load the files, as a stop of its own: open only `sources.cfg` for
   them (`code -g sources.cfg`, or tell them to open it; don't open the
   `.elf` file yet), ask them to choose **Load configuration** from the
   **ELF ▾** button at the top right of the editor, and say what to expect:
   a terminal named **Twelf Server** opens and Twelf prints every
   declaration as it reconstructs it, the same output you'll show them.
   End your message there, with this instruction last, so it's the first
   thing they see, and go on once they confirm that the terminal opened.

   Then, at the first case, make sure they can see Twelf's output before
   you explain anything: move their cursor to the clause (section 3), have
   them press the play button, quote the reconstruction they should see,
   and end your message there: don't explain the case yet. Explain it in
   your next reply, once they confirm that the **Twelf Server** terminal
   shows it. If
   it doesn't, help them first (Load configuration from **ELF ▾** on
   `sources.cfg`, then the play button on the `.elf` file; the guide's
   VS Code section) rather than going on.

## 3. Each case

For each case (group the trivial ones, such as values not stepping, into one
step):

* show the source clause and Twelf's reconstruction of it;
* show them where it is in the editor. Find the clause's line (case N is
  the Nth `- :` clause for the family in the file, skipping `%{ ... }%`
  comments) and, if you can, move their cursor there with
  `code -g FILE:LINE`; otherwise give the line number
  (Ctrl+G goes to a line). For the first case of a
  file, have them press the play button so the Twelf Server terminal ends
  with this file's reconstructed declarations, and say how to find the case
  there (its conclusion, such as `(step/letV V1)`; the terminal's find,
  Ctrl/Cmd+F, helps). Don't move their
  cursor while they may be typing or after they've asked you not to;
* say which typing or evaluation rule it handles (`of/let`, `step/letV`)
  and what each derivation variable proves (the naming convention:
  `E1-num : of E1 num`, `E1~>E1' : step E1 E1'`). These files don't give the
  paper's rule labels (T.1–T.6, D.1–D.8); cite one only after checking it in
  the paper (`figures/type_rules.tex` and `figures/eval_rules.tex` in
  typetheory_paper, fetched from GitHub if there's no local clone);
* explain the output: how it is built from the inputs and the premises, and
  why each premise (`<-`) is there: an inductive call on a smaller
  derivation, or a lemma;
* then stop. Let them say "next", ask a question, or ask to go faster or
  slower. Now and then, ask them to predict the output of a case, or what
  Twelf will say if the case is deleted, before you show it.

At the end of a theorem, explain `%worlds` and `%total`: which argument the
induction is on, what coverage and termination checking establish, and
offer to show the coverage error from deleting a case (on a copy; it's step 3
of the README's Quick start) and a trace of the proof on an example. To let
them run a trace themselves: have them choose **Trace all** from the chevron
menu, then move their cursor to a one-line `%solve` (for example line 5 of
`progress_testing.elf`, with `code -g`) and have them press
Ctrl+C Ctrl+D (**Twelf: Read
declaration**, which sends that line to the server); the trace appears in
the Twelf Server terminal. Or have them type `readDecl`, then the query, in
that terminal. **Untrace** turns tracing off. To have them see a coverage
error in the editor, they can delete a case and press the play button
(errors also go to the Problems tab), then undo and press it again. For
`progress`, explain why Twelf needs the output-factoring lemmas (it can't
case-split on an output inside one clause).

Adapt to them: explain Twelf notation (`{X:A}` for "for all", `[x]` for a
lambda, `<-` for a premise, `_` for "anything", `%name`) the first time it
appears, and skip what they already know.

## Things to keep straight

* Your replies are shown in a terminal or in the Claude Code panel, which
  render Markdown but not HTML.
  Write keys as plain text (Ctrl+Shift+Enter, Cmd+click), never with `<kbd>`
  or any other HTML tag, and quote code with backticks.

* The commented-out blocks (`%{ ... }%`) in `preservation.elf` and the
  `%prove` lines are intentional teaching material: an explicitly typed
  version of a case, a deliberately invalid proof, and Twelf's automated
  prover failing on progress. Use them; they aren't checked.
* For the exercise in `exercises/numsubtype/`, help with
  `numsubtype_starter.elf` without showing `numsubtype_solution.elf` unless
  they ask for it. It is self-contained: `tools/show-cases.sh` loads it on
  its own.
* The Rocq and Lean encodings (minilang_rocq, minilang_lean) follow these
  files case by case; mention them only if the learner asks.
