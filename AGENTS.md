# AGENTS.md

> ## 🚨 REQUIRED — READ BEFORE ANY CHANGE (CODE OR TEXT)
>
> **Every AI-generated function or code block—including tests—MUST have a
> comment immediately above it that says exactly: `AI-generated code
> (unreviewed by a human)`.**
>
> **Every AI-generated or agent-edited block of text—including documentation
> and this file—MUST have a comment immediately above it that says exactly:
> `AI-generated documentation (not reviewed by a human)`.**
>
> **Add a review marker when you create or edit content. Never add a marker to
> existing content that lacks one; assume a human removed it after review.**
> Do not put markers only at file level. Use `# ...` in Bash/Python/config and
> `<!-- ... -->` in Markdown. In Python, place the code marker above the
> `def`/`class` and the documentation marker above its docstring when both are
> generated.

<!-- AI-generated documentation (not reviewed by a human) -->
> ## 🚨 REQUIRED — SPECS ARE THE CONTRACT
>
> Before writing or changing any script behavior, read the matching spec in
> `spec/`. Created or modified behavior MUST conform to that spec's invocation,
> arguments, environment, effects, exit codes, and policy. Never edit a spec to
> make non-conforming code acceptable: fix the code instead. Change a spec only
> when the user explicitly asks for a spec change. Verify conformance after
> each change and report any mismatch rather than silently adjusting the spec.
>
> A behavior-free skeleton — names, signatures, file layout, and TODO stubs —
> MAY be written before its spec. Write the spec before filling in behavior,
> then make the implementation conform.

<!-- AI-generated documentation (not reviewed by a human) -->
## Clean code standards

Follow the Clean Code standards in the global `AGENTS.md`.

## Documentation conventions

Document functions and non-obvious blocks with tagged `#` comment blocks
(docblocks). These conventions apply to every shell script in the repository,
including the files under `tests/`.

### File headers

Every script starts with its shebang followed by a tagged header comment that
describes the whole file. Use `@description` for its purpose and, when useful,
`@note` for terminology or context that applies throughout the file:

```sh
#!/usr/bin/env bash
# @description Config-resolution tests: environment, CLI, and
#              installed/legacy/repo fallback.
# @note  A "header" is ARCHIVE_HEADER: the prefix of the archive filename
#        before the timestamp and .tar.gz suffix.
```

Align wrapped lines under the text of their tag: continuations of
`@description` start under the description text, and continuations of `@note`
start under the note text.

`@file` must name the file it heads, and `@description` is required in every
file header. `@author`, `@created`, and `@modified` are optional metadata carried
by top-level scripts: keep them accurate, and update `@modified` to the current
date in `YYYY-MM-DD` form whenever you change that file. `@description` is the
only description tag; `@purpose` is legacy and should be renamed when found.

### Docblock format

Place the docblock immediately above the required
`AI-generated code (unreviewed by a human)` marker, so that marker stays on the
line directly above the function it covers.

```sh
# @description What the function does and why it exists.
# @param $1 What the first argument is.
# @return 0 on success; 1 on failure.
# AI-generated code (unreviewed by a human)
function_name() {
```

Use these tags:

1. `@description` — one or two sentences about intent, not a restatement of the
   function name. Say why the behavior matters when that is not obvious.
2. `@param $N` — one line per argument, including `$@` for forwarded arguments.
   Omit the tag when the function takes none.
3. `@return` — the exit status or printed value callers rely on. For a `test_*`
   function, note that the status comes from its final assertion.

Document every function with a docblock, including small logging helpers.
Describe printed values with `@return` rather than a separate `@output` tag, and
use `@description` in place of legacy `@purpose`.

### Explaining blocks of code

Use short `#` comments inside a function to explain *why* a non-obvious block
exists — for example, generated shim contents, environment overrides, scratch
isolation, or timestamp arithmetic. Prefer a docblock when the whole function
is the subject. Do not narrate each line, and do not add closing-brace comments.

### Test documentation

Give every `test_*` function a `@description` naming the behavior under test
and the observable assertion, plus a `@return` identifying the assertion as the
source of its status.

## Testing

Automated tests live in `tests/` and use a dependency-free Bash harness, so the
repository stays script-only and needs no installed test framework.

Run the whole suite, or a single test file:

```sh
bash tests/run.sh
bash tests/run.sh test_config.sh
```

<!-- AI-generated documentation (not reviewed by a human) -->
Enable the tracked pre-commit hook once per clone so the suite runs before every
commit:

```sh
git config core.hooksPath .githooks
```

Conventions:

1. Test files are `tests/test_*.sh`; each defines one or more `test_*` functions.
2. Make one observable assertion per test using the helpers in
   `tests/test-lib.sh`.
3. The harness gives every test a disposable scratch directory and local shims.
   Never point a test at the real `$HOME`, `/usr/local/bin`, a notification
   daemon, or an SSH server.
4. `tests/run.sh` exits non-zero when any assertion fails.
5. Keep the `AI-generated code (unreviewed by a human)` marker directly above
   every new function.

<!-- AI-generated documentation (not reviewed by a human) -->
## Workflow

The repository workflow is defined in [WORKFLOW.md](WORKFLOW.md).
