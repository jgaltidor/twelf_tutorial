# Exploring the proofs

In Rocq or Lean, you learn a proof by stepping through its tactics and
watching the goal change. Twelf has no tactics and no goals to step through:
a proof such as `preservation` is a relation, and each `- :` clause is one
case of the proof, which Twelf checks as a whole. Then `%mode`, `%worlds` and
`%total` check that the relation is a total function, which makes it a proof.

There are four ways to see what's going on instead:

1. [Read each case as Twelf reconstructs it](#1-read-each-case-as-twelf-reconstructs-it):
   Twelf states the type of every variable of the case, which is what each
   derivation variable proves: the closest thing to the hypotheses of a goal.
2. [Ask Twelf about a name](#2-ask-twelf-about-a-name), such as a rule or a
   lemma.
3. [Run the proof on an example, with tracing](#3-run-the-proof-on-an-example-with-tracing):
   a Twelf proof is a logic program, so you can watch its cases run, one
   step at a time.
4. [Break the proof](#4-break-the-proof) and read Twelf's error.

Each works [in VS Code, in the devcontainer](#in-vs-code-in-the-devcontainer),
[in Emacs](#in-emacs), or with two scripts in [`tools/`](../tools) that run
`twelf-server` (in the devcontainer, or in the Docker image from the
[Quick start](../README.md#quick-start)). To have Claude Code explain each
case as you go, type `/walkthrough` in `claude` (step 5 of the
[Quick start](../README.md#quick-start)); run in VS Code's terminal, it
moves your cursor to each case it explains.

## 1. Read each case as Twelf reconstructs it

Twelf fills in everything a clause leaves implicit and prints the result as
it loads the file. For the `step/letV` case of `preservation`
([`preservation.elf`](../preservation.elf), the last `- :` clause), which in
the source reads

```
- : preservation
      (of/let ([x] [dx] E2-T2 x dx) E1-T1)
      (step/letV (_: value E1))
      (E2-T2 E1 E1-T1).
```

Twelf prints (from `tools/show-cases.sh preservation.elf preservation`):

```
=== case 10 of preservation
- :
   {E1:exp} {E2:exp -> exp} {T1:typ} {T2:typ}
      {E2-T2:{e:exp} of e T2 -> of (E2 e) T1} {E1-T1:of E1 T2} {V1:value E1}
      preservation (of/let ([x:exp] [dx:of x T2] E2-T2 x dx) E1-T1)
         (step/letV V1) (E2-T2 E1 E1-T1).
```

Read the `{X:A}` binders as "for all `X` of type `A`": here `E1-T1` is a
derivation that `E1` has some type, `E2-T2` is the hypothetical derivation
that the body `E2 e` has a type whenever `e` has `E1`'s type, and `V1` says
`E1` is a value. The output, `E2-T2 E1 E1-T1`, applies `E2-T2` to `E1` and
`E1-T1`: substitution, done by Twelf itself. Two things to watch for:

* Twelf may **rename variables**. Here it swapped the source's `T1` and
  `T2`, and in other cases it prints the source's `E1'` as `E2`. Match
  variables by their role, not their name.
* A case with premises (`<-` in the source) prints them as
  `premise -> conclusion`: `preservation E1-num E1~>E1' E1'-num -> ...` is
  the inductive call.
* Read a clause **backward**, from its conclusion to its premises: the
  source's `C <- P1 <- P2` says that to get `C`, it suffices to get `P1` and
  `P2`. Twelf runs proofs this way too (see 3).

`tools/show-cases.sh FILE [NAME]` prints this for every declaration of
FILE, or only those of the theorem or judgment NAME, numbering the cases:
"case 3 of `preservation`" is the third `- :` clause for `preservation` in
the file. It loads the files FILE depends on first.

## 2. Ask Twelf about a name

To see the type of a rule or lemma, such as `of/let` or `progress-add`,
type `decl of/let` in `twelf-server` once the files are loaded. In VS Code,
hovering over a name does the same, but shows only the first line of the
answer, so for a long type, such as `progress-add`'s, which starts on the
next line, use `decl` in the terminal (see below).

## 3. Run the proof on an example, with tracing

A `%solve` asks Twelf to find a derivation. Because `preservation` and
`progress` are logic programs, a `%solve` on them runs the proof on an
example, and with tracing on Twelf shows each step: the goal, the clause
(case) that matches it, and the subgoals (premises) it leads to. This search
is **backward**, or goal-directed: Twelf starts from what is asked, finds a
clause whose conclusion matches it, and then works on that clause's
premises, until none are left. A derivation found this way is built from
its conclusion up to the axioms at its leaves, like a derivation tree in the
paper read from the bottom.
`tools/trace.sh` runs one query with tracing:

```sh
tools/trace.sh '%solve _ : preservation (of/add (of/len of/str) of/nat) (step/add2 (step/lenV C)) D.'
```

This asks: given a derivation that `add (enat N) (len (estr S))` has type
`num` (`of/add` takes the derivation for the second operand first), and the
step that evaluates its `len`, which typing derivation `D` does preservation
produce for the result?

```
% Goal 1:
preservation (of/add (of/len of/str) of/nat) (step/add2 (step/lenV C)) D. 
% Resolved with clause %-%
N2 = N2;
S1 = S1;
N1 = N1;
C = C;
D = of/add O1 of/nat.
% Solving subgoal (1) of clause %-%
% Goal 2:
preservation (of/len of/str) (step/lenV C) O1. 
% Resolved with clause %-%
S1 = S1;
N1 = N1;
C = C;
O1 = of/nat.
% Goal 2 succeeded
% Goal 1 succeeded
```

Goal 1 is resolved by the `step/add2` case of `preservation` (Twelf calls
every `- :` clause `%-%`), which builds `D` from `O1`, the result of its
inductive call: Goal 2, resolved by the `step/lenV` case, which gives
`of/nat`. Give `tools/trace.sh` a test file after the query to use what it
defines: `tools/trace.sh '%solve _ : progress D-let NS.' let_testing.elf`.

## 4. Break the proof

Step 3 of the [Quick start](../README.md#quick-start) deletes the
`step/letV` case of `preservation`; Twelf's coverage checker then lists the
missing cases. `tools/show-cases.sh` prints Twelf's errors after the cases,
so on a copy of the repository you can see both what's left and what's
missing.

## In VS Code, in the devcontainer

Load the files first, as in step 4 of the [Quick start](../README.md#quick-start):
open [`sources.cfg`](../sources.cfg) and choose **Load configuration** from
the **ELF ▾** button at the top right of the editor. Then:

* **Read the cases (1).** As it loads each file, Twelf prints every
  declaration, reconstructed, in the terminal panel: scroll up to the
  theorem you're reading. To reload one file and see only its output, open
  it and press the play button (**Twelf: Run current file**,
  <kbd>Ctrl</kbd>+<kbd>Enter</kbd>). Its title-bar neighbours are **Load
  configuration** and **Append configuration** (cube icons), and **Reset
  server** (a circular arrow), which empties the server, so you have to load
  the configuration again.
* **Ask about a name (2).** Hover over it in an `.elf` file (first line
  only), or type `decl NAME` in the **Twelf Server** terminal that the
  extension opened.
* **Trace a query (3).** Open the **Other Twelf options** menu (the chevron
  button at the right end of the editor's title-bar buttons) and choose
  **Twelf: Trace all**. Then put the cursor on a one-line `%solve`, such as
  line 5 of [`progress_testing.elf`](../progress_testing.elf), and run
  **Twelf: Read declaration** (<kbd>Ctrl</kbd>+<kbd>C</kbd>
  <kbd>Ctrl</kbd>+<kbd>D</kbd>), which sends that line to the server. The
  trace appears in the terminal. Choose **Twelf: Untrace** from the same menu
  to turn tracing off. (**Twelf: Run selected code**,
  <kbd>Alt</kbd>+<kbd>Enter</kbd>, sends a selection that spans several
  lines instead.)
* **Break the proof (4).** Delete a case and press the play button: the
  coverage error appears in the terminal and in the Problems tab. Undo the
  deletion and press it again.

In a terminal (<kbd>Ctrl</kbd>+<kbd>&#96;</kbd>), `tools/show-cases.sh` and
`tools/trace.sh` work too, with the container's `twelf-server`.

## In Emacs

Twelf's [Emacs mode](https://twelf.org/wiki/twelf-with-emacs/) works the
same way: <kbd>C-c C-c</kbd> loads `sources.cfg`, <kbd>C-c C-s</kbd> checks
the current file, and <kbd>C-c C-d</kbd> checks just the declaration at the
cursor, so you can go through a file one declaration at a time. Its server
buffer shows the same reconstructed output. You can type commands there too,
such as `decl of/let` or `Trace.traceAll` (and `Trace.untrace` to stop).
