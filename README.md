Twelf Tutorial: Source Code
===========================

This repository contains the **Twelf source code** of the Twelf tutorial:
a [Twelf][twelf] encoding of *MiniLang*, a small language of numbers and
strings, and machine-checked proofs of its type safety
(preservation and progress).

The tutorial comes in three forms, each in its own repository:

| To…                       | Go to                                         | Source repository                        |
|---------------------------|-----------------------------------------------|------------------------------------------|
| Read it as prose          | Section 7 ("Twelf") of [the paper][paper_pdf] | [typetheory_paper][paper_repo]           |
| Follow it as slides       | [`twelf_slides.pdf`][twelf_slides_pdf]        | [twelf_slides][twelf_slides_repo]        |
| Run and change the proofs | **this repository** ([Quick start](#quick-start)) | twelf_tutorial                       |

New to type theory? The Twelf tutorial builds on a type theory tutorial
that defines *MiniLang* and proves its type safety on paper:
sections 1–6 of [the paper][paper_pdf], or the slides
[`typetheory_slides.pdf`][tt_slides_pdf]
(source in [typetheory_slides][tt_slides_repo]).

To check the proofs right away, jump to [Quick start](#quick-start).

> [!TIP]
> **Learn with Claude: `/walkthrough`.** If you use [Claude
> Code](https://claude.com/claude-code), Claude can take you through the
> proofs here one case at a time: Twelf's own reconstruction of each case,
> what each derivation variable proves, why each premise is there, and traces
> of the proof running on examples. In the devcontainer, it also moves your
> editor to each case. To start:
>
> 1. Clone this repository, open it in VS Code, and choose **Reopen in
>    Container** (you need Docker and the
>    [Dev Containers](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)
>    extension).
> 2. Open Claude: click the Claude button in VS Code (the Claude Code panel),
>    or run `claude` in VS Code's terminal.
> 3. Type `/walkthrough preservation`, or just `/walkthrough` to choose.
>
> Details are in [step 5 of the Quick start](#walkthrough).

Contents
---------
[Twelf][twelf] is a proof assistant tool for checking and deriving proofs of
mathematical properties.
The Twelf system provides useful software features,
such as [higher-order abstract syntax][hoas], for reasoning
about formal languages and deductive logics.
The files below encode *MiniLang*, which is rigorously defined in
the paper [`typetheory_paper.pdf`][paper_pdf], and prove its type safety.
Line numbers that the paper cites in the Twelf files
refer to tag [`v1.0`][v1.0] of this repository.

### Documentation
**Twelf tutorial** (uses the files in this repository):
 * Section 7 of [`typetheory_paper.pdf`][paper_pdf] (latest release):
    Explains the Twelf encoding of *MiniLang* and its proofs.
 * [`twelf_slides.pdf`][twelf_slides_pdf] (latest release):
    More detailed slide presentation of Twelf and the Twelf
    encoding of *MiniLang*.
    Its LaTeX source is in the [twelf_slides][twelf_slides_repo] repository.

**Type theory background** (no Twelf):
 * Sections 1–6 of [`typetheory_paper.pdf`][paper_pdf]:
    A type theory tutorial using *MiniLang* as an
    example language for presenting concepts.
    The paper's LaTeX source is in the [typetheory_paper][paper_repo] repository.
 * [`typetheory_slides.pdf`][tt_slides_pdf] (latest release):
    Slide presentation of that material.
    Its LaTeX source is in the [typetheory_slides][tt_slides_repo] repository.

The slides were first written in 2013 (`typetheory_slides.pdf`) and
2014–2016 (`twelf_slides.pdf`), and corrected in October 2026 to match
the paper and the Twelf files. Where the slides and the paper differ,
the paper is authoritative.

### Twelf Files
 * [`sources.cfg`](sources.cfg):
    Tells Twelf the files to read and the order in which to process them.
 * [`syntax.elf`](syntax.elf):
    Twelf encoding of *MiniLang*'s syntax.
 * [`typing.elf`](typing.elf):
    Twelf encoding of *MiniLang*'s typing rules or static semantics.
 * [`evaluation.elf`](evaluation.elf):
    Twelf encoding of *MiniLang*'s evaluation rules or dynamic semantics.
 * [`preservation.elf`](preservation.elf):
    Contains the preservation theorem and its proof.
 * [`progress.elf`](progress.elf):
    Contains the progress theorem and its proof.
 * [`test_typing.elf`](test_typing.elf):
    Provides example judgments that can be automatically derived by Twelf.
 * [`progress_testing.elf`](progress_testing.elf):
    Provides example queries that evaluate an expression and
    apply the progress proof.

 * [`let_testing.elf`](let_testing.elf):
    Example queries on a `let` expression: its typing derivation,
    its evaluation step, and the progress proof applied to it.

The three test files are not listed in `sources.cfg`;
load them after the files in `sources.cfg` have been loaded.

### Exercises
 * [`exercises/numsubtype/`](exercises/numsubtype):
    The subtyping exercise from the "More Exercises" slide of
    [`twelf_slides.pdf`][twelf_slides_pdf]: define reflexive and
    transitive subtyping rules and a subsumption rule for a small
    language of numbers, then prove that `0` has type `num`.
    Start from [`numsubtype_starter.elf`](exercises/numsubtype/numsubtype_starter.elf);
    a solution is in [`numsubtype_solution.elf`](exercises/numsubtype/numsubtype_solution.elf).
    The exercise is self-contained: it does not use the *MiniLang* files,
    so load it in a fresh Twelf session (or after `reset`).


Quick start
-----------
All you need is [Docker](https://docs.docker.com/get-docker/).
(To work in VS Code instead, see step 4; to have Claude guide you through a
proof, step 5.)

**1. Check every proof.**

```sh
git clone https://github.com/jgaltidor/twelf_tutorial.git
cd twelf_tutorial
docker build --platform linux/amd64 -t twelf-tutorial .   # compiles Twelf; takes a few minutes
docker run --rm --platform linux/amd64 -v "$PWD":/workdir twelf-tutorial
```

The last line printed should be `twelf-check: all files OK`.
Twelf typechecks every file, and accepting a `%worlds`/`%total`
declaration means Twelf has verified that the relation is a total
function. That is what makes `preservation` and `progress` valid proofs
of type safety. If Twelf rejects anything, it prints `%% ABORT %%` next to the
error, and the script prints `twelf-check: FAILED` and exits with status 1.
You only need to rebuild the image if `Dockerfile` changes; after editing a
`.elf` file, rerun just the `docker run` line.

**2. Explore interactively.** Start Twelf's server in the container:

```sh
docker run --rm -it --platform linux/amd64 -v "$PWD":/workdir twelf-tutorial twelf-server
```

Then type these commands one at a time. Each prints `%% OK %%` when it succeeds:

```
set chatter 1              (quiet: don't echo every declaration)
make sources.cfg           (load and check the core files, in order)
set chatter 3
loadFile let_testing.elf   (run the example queries on a let expression)
```

(Don't type the parenthesized comments.) To run your own query, type
`readDecl`, then a Twelf declaration on the next line:

```
readDecl
%solve _ : of (len (estr (a , b , eps))) T.
```

Twelf answers with the derivation it found, here showing the expression has type `num`:

```
_ : of (len (estr (a , b , eps))) num = of/len of/str.
```

Type `quit` to leave the server.

**3. See Twelf reject a broken proof.** In [`preservation.elf`](preservation.elf),
delete the last case (the clause for `step/letV`, just before `%worlds`)
and rerun the `docker run` command from step 1. Twelf reports the case
you removed:

```
preservation.elf:99.8-99.11 Error:
Coverage error --- missing cases:
...
twelf-check: FAILED
```

Run `git checkout preservation.elf` to restore it.

**4. Use VS Code (optional).** With the
[Dev Containers](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)
extension, open the folder and choose **Reopen in Container**.
The first time, this builds the image, which takes a few minutes.
No file is open when the container starts, so:

1. To check every proof at once, press
   <kbd>Cmd</kbd>/<kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>B</kbd>.
   Errors appear in the Problems tab.
2. To work with Twelf interactively, open [`sources.cfg`](sources.cfg) from the
   Explorer. The Twelf buttons appear in the editor's title bar only while a
   `.cfg` or `.elf` file is the active editor. Click the **ELF ▾** button and choose
   **Load configuration**. This loads and checks the core files in order;
   Twelf's output appears in the terminal panel and errors in the Problems tab.
3. Now open any `.elf` file, for example [`let_testing.elf`](let_testing.elf),
   and click the play button (**Twelf: Run current file**,
   <kbd>Ctrl</kbd>+<kbd>Enter</kbd>) to load it into the same session.

See [Running Twelf](#running-twelf) for why step 2 must come before step 3.
Twelf proofs have no tactics to step through;
[Exploring the proofs](docs/exploring-the-proofs.md) shows what to do
instead: read each case as Twelf reconstructs it, and trace a proof running
on an example.

<a id="walkthrough"></a>**5. Let Claude walk you through a proof (optional).** The repository
includes a [Claude Code](https://claude.com/claude-code) skill,
[`/walkthrough`](.claude/skills/walkthrough/SKILL.md), in which Claude guides
you through a proof or judgment one case at a time: the clause, Twelf's
reconstruction of it, what each derivation variable proves, and why each
premise is there, with traces of the proof running on examples. It's easiest
in the devcontainer (step 4), which installs Claude Code and Twelf:

1. Open Claude in the container: click the Claude button in VS Code, which
   opens the Claude Code panel, or run `claude` in VS Code's terminal
   (<kbd>Ctrl</kbd>+<kbd>&#96;</kbd>). The first time, it asks you to log in;
   the login is kept in a Docker volume, so you won't be asked again when the
   container is rebuilt.
2. Type `/walkthrough` and Claude asks what you'd like to see and what you
   already know, or name a proof: `/walkthrough preservation`,
   `/walkthrough progress`. You can also just ask, say, "walk me through the
   typing rules".
3. Say "next" to go on, or ask about anything along the way. At each case,
   Claude moves your editor's cursor to the clause it's explaining (when it
   runs in VS Code) and tells you where to find Twelf's version of it in the
   **Twelf Server** terminal, and which buttons to use to trace a proof
   yourself.

**What's clickable.** Locations that Claude writes, such as
`preservation.elf:97`, are links: click one in the Claude Code panel, or
<kbd>Ctrl</kbd>+click it (<kbd>Cmd</kbd>+click on a Mac) in the terminal, to
open the file at that line, for example to go back to an earlier step. Claude
moves your cursor without asking; tell it if you'd rather it didn't. Buttons
it names, such as the play button or **ELF ▾**, are at the top right of the
editor, not in Claude's output.

Outside the devcontainer, you need Claude Code and the `twelf-tutorial`
image from step 1 (or Twelf itself); run `claude` in the repository's folder.

Claude gets what it shows you from Twelf, with two scripts you can also run
yourself: `tools/show-cases.sh preservation.elf preservation` prints each case
of `preservation` as Twelf reconstructs it, and `tools/trace.sh` runs a query
with tracing (see
[Exploring the proofs](docs/exploring-the-proofs.md)). They use
`twelf-server` if it's installed and the `twelf-tutorial` image if not.

**Next steps:** read the Twelf files in the order listed in
[`sources.cfg`](sources.cfg), alongside the paper
[`typetheory_paper.pdf`][paper_pdf] (see [Contents](#contents) above), then try the
[exercise](#exercises).

Running Twelf
-------------
The Twelf Live Server that previously let you run Twelf
in a web browser is no longer available.
The easiest way to check the proofs is with the pinned
toolchain in [`Dockerfile`](Dockerfile), which builds Twelf
from source with MLton:

```sh
docker build --platform linux/amd64 -t twelf-tutorial .
docker run --rm --platform linux/amd64 -v "$PWD":/workdir twelf-tutorial
```

This runs [`check.sh`](check.sh), which loads `sources.cfg`, the
three test files, and the exercise files, and prints
`twelf-check: all files OK` if Twelf accepts everything.
GitHub Actions runs the same check on every push and pull request
([`.github/workflows/check.yml`](.github/workflows/check.yml)), and checks
that the scripts in [`tools/`](tools) still work.
MLton has no Linux arm64 build, so the image is always `linux/amd64`;
on Apple Silicon, Docker Desktop runs it under emulation.
The [`.devcontainer/`](.devcontainer) folder opens the same image in
VS Code, with `twelf-server` on the `PATH`.
It also installs Claude Code (the VS Code extension and the `claude` CLI),
whose login and settings persist in a Docker volume, the
[Twelf Extension Pack](https://marketplace.visualstudio.com/items?itemName=ivan-m.twelf-extension-pack)
(syntax highlighting for `.elf` files, plus commands to run `twelf-server`
on the current file or `sources.cfg`, with errors shown in the Problems tab),
and the GitHub Actions extension for editing the CI workflow.

The simplest way to check every proof from VS Code is the build task
**Twelf: check all proofs** (<kbd>Cmd</kbd>/<kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>B</kbd>),
defined in [`.vscode/tasks.json`](.vscode/tasks.json). It runs `check.sh`
in a fresh `twelf-server` and lists any Twelf errors in the Problems tab,
linked to their location in the source.

The extension's commands talk to a single `twelf-server` that keeps its state
between commands; it is separate from the one the build task starts, so running
the build task loads nothing into it.
Twelf files have no import mechanism: a file can only use what is already
loaded in the server. So, as in Twelf's own
[Emacs mode](https://twelf.org/wiki/twelf-with-emacs/)
("load your entire project … when you start working"), use the extension like this:

1. When you start working, open `sources.cfg` and choose **Load configuration**
   from the **ELF ▾** button in the editor's title bar. This loads and checks
   all the core files in order. (From an `.elf` file, the Load configuration
   button next to the play button asks you to pick the `.cfg` file instead.)
   The Twelf buttons appear only while a `.cfg` or `.elf` file is the active editor.
2. Then use **Twelf: Run current file** (the play button) to reload the file you
   are editing, including the three test files.

Pressing the play button without step 1 fails with "Undeclared identifier"
errors for any file that depends on earlier ones, such as `preservation.elf`.

To install Twelf directly instead, follow the
instructions on the [Twelf download page][twelf_download].

The same proofs in Rocq and Lean
--------------------------------
Once you have worked through the Twelf files, you may want to see the same
proofs in other proof assistants. Two companion repositories encode
*MiniLang* and prove its type safety in [Rocq](https://rocq-prover.org/)
and in [Lean 4](https://lean-lang.org/), following the Twelf files case by
case, with comments explaining where and why each encoding differs from
the Twelf one (for example, explicit variables in place of higher-order
abstract syntax):

 * [minilang_rocq](https://github.com/jgaltidor/minilang_rocq)
 * [minilang_lean](https://github.com/jgaltidor/minilang_lean)


[twelf]: https://twelf.org/
[hoas]: https://twelf.org/wiki/higher-order-abstract-syntax/
[twelf_download]: https://twelf.org/download/
[paper_repo]: https://github.com/jgaltidor/typetheory_paper
[paper_pdf]: https://jgaltidor.github.io/typetheory_paper/typetheory_paper.pdf
[v1.0]: https://github.com/jgaltidor/twelf_tutorial/tree/v1.0
[tt_slides_repo]: https://github.com/jgaltidor/typetheory_slides
[twelf_slides_repo]: https://github.com/jgaltidor/twelf_slides
[tt_slides_pdf]: https://jgaltidor.github.io/typetheory_slides/typetheory_slides.pdf
[twelf_slides_pdf]: https://jgaltidor.github.io/twelf_slides/twelf_slides.pdf
