# AGENTS.md

The driver half of `elm-motorsport-analysis`, extracted: a `Driver`, the `PersonName` it is
built from, the three ways its name is written, and the six states a car's race is in. The
analysis repository does not reference this one yet. `PersonName`, `PersonName.Format`,
`PersonName.Parse` and `NonEmpty` are byte-identical to it, so a change to one of those says
which copy moves; `Motorsport/Driver.elm` has already diverged — `fromName` is unexposed here and
`fromUppercasedSurname` is the entry point — and a change to it is this repository's own,
alongside `Motorsport/Status.elm`, which gained `toString` here.

## Where the boundary is

- The library owns the driver's identity — which is `==` on the name, and exported as no
  function — and the spelling of a name (`fullName`, `initialsAndSurname`, `surnameOnly`). It
  owns no feed, no drawing, and no colour.
- The consumer owns what a name is drawn next to and how it is joined to anything: the
  `handover` spelling (`S.BUEMI → K.KOBAYASHI`) stayed in the analysis repository because the
  arrow and the choice of the short form are a layout's. So did `Decode.Driver.decoder`, whose
  reading of a feed string is one publisher's file shape.
- So did `changeBetween`, the pair of drivers a car changes hands between. It reads two moments
  of a race — the driver on the lap coming in, the driver on the lap going out — and a lap is
  not a name. `==` is the whole of what a `Driver` knows about being the same; whether two of
  them are a *handover* is the stint's business.
- `Motorsport.Driver` and `Motorsport.Status` are the package's exposed modules. A caller cannot
  hold a `PersonName`, so it cannot depend on the shape a name has — only on whether a string
  names a driver, and on the three ways that name is written. `PersonName`, `PersonName.Format`,
  `PersonName.Parse` and `NonEmpty` are implementation, and their own repository is a later move.
- A *status* is the set of six, the three groupings the sport has words for, and the word for each
  state. **Which** state a car is in is not here: that is read off the laps a car has run, and a
  lap is not a status — the same rule that kept `changeBetween` out. It joins `Driver` because a
  status, like a name, is a closed vocabulary the timing data speaks rather than a screen picks.
- `Status(..)` is exposed, so its constructors are public, so a seventh state breaks a caller's
  `case` and is a major. That is the one deliberately open place in the surface, taken because
  pattern matching on the six is how the sport's own code reads them; everything else the library
  publishes is opaque.
- The case rule that reads a surname is therefore not a published promise; `fromUppercasedSurname :
  String -> Maybe Driver` is. Every exception the rule grows (`PJ HYETT`, a word of digits alone)
  and every new rule — a particle dictionary, an accent fold — is behind that signature.
- Everything the sport would call a different word is upstream: a class, a stint, a car, a lap.

## Facts about this stack already paid for; do not re-derive them

- The Elm package manager takes no first release but `1.0.0`, and `elm publish` needs a pushed
  tag, so `nix run .#docs` is the check that runs earlier: it compiles every exposed module and
  writes the docs `elm publish` insists on being complete. It fails with `-- NO DOCS` on **any**
  exposed definition that has no `{-|` comment — `hasRetired` comes over undocumented, which is why
  it is documented here — so the docs gate is read before publish, not only at it. Exposed
  *constructors* need no docs of their own; `Status(..)` compiles with the six undocumented.
- `elm.json`'s `summary` must be **under 80 bytes**, or every elm command in the repository —
  `elm make`, `elm-test`, `elm-verify-examples` — refuses to parse `elm.json`. It is a package-only
  field, so nothing catches it until an elm command is run against a `type: package` file. Elm 0.19.1's `elm publish` has no
  dry-run flag — `--report` is not a thing — so the docs gate is only really read at publish.
- The magnitude of a release is derived from the diff of the **public API**, not of behaviour, and
  a lower bump than the diff requires is refused. That is the whole reason `exposed-modules` is
  one module: which strings the spellings produce, and which names the case rule accepts, are
  behaviour, and no signature moves when they change. What would move a signature is a public
  record — a `type alias Format = { given : …, separator : … }` grows a field and every caller's
  literal breaks — which is why `PersonName.Format` is not public.
- `elm-test` runs against a `type: package` `elm.json` directly. Any module under `tests/`
  exposing `suite : Test` is picked up; there is no `tests/Example.elm` requirement. Tests are
  also free to import the modules `exposed-modules` withholds — `PersonNameTest` and
  `PersonNameFormatTest` test the implementation directly.
- `elm-verify-examples` 6 reads its config from `tests/elm-verify-examples.json`, not the
  repository root. `"tests": "all"` reads `source-directories`, which a package `elm.json` does
  not have, and throws; `"tests": "exposed"` reads `exposed-modules` and appends `./README.md`,
  which would now leave it one module. So the config **lists the modules by name** — the internal
  ones with it — and names `./README.md` itself. Dropping that list back to `"exposed"` silently
  stops 31 doc examples from running — every example in `PersonName`, `PersonName.Format`,
  `PersonName.Parse` and `NonEmpty`, which is where the name's rules are actually written down.
- The generated doc tests are gitignored — `VerifyExamples` in `.gitignore`, as in the
  analysis repository — so `nix run .#test` writes them from the comments on every run and a
  stale file cannot exist. The formatter is pointed at `src/` and the hand-written test files,
  never at that directory: those bytes are `elm-verify-examples`' own and are not elm-format
  clean.
- Identity is `==` on `Driver PersonName`, and no predicate is exported for it, so the name's
  case is part of identity. `fullName` uppercases the surname when it *writes* it, which is why
  `Kamui Kobayashi` and `Kamui KOBAYASHI` are two drivers that draw identically. That is the
  documented behaviour — the `Driver` type's own doc comment carries it, and `nix run .#test`
  runs the example — not a bug to fix in passing.
- `Format.Initials` abbreviates with `String.left 1`, which cuts a UTF-16 code unit and not a
  grapheme: a decomposed `é` loses its combining mark. `PersonNameFormatTest` pins it.
- `List.Extra.splitWhen` answers `Nothing` when the predicate never holds, which is why
  `PersonName.Parse.fromUppercasedSurname` has a `Just ([], _)` branch and a `Nothing` branch
  that both fall through to `atLastWord`. `Motorsport.Driver.fromUppercasedSurname` is the public
  wrapper over it — the two share a name, and only one of them is a promise.
- `String.words` splits on any Unicode whitespace and drops runs, so a BOM'd or tab-separated
  feed cell needs no extra trimming before the parse. `PersonName.fromParts` trims each word
  again and drops the ones left blank.
- The package depends on `elm/core` and `elm-community/list-extra` only. `elm/html` arriving in
  `dependencies` means something is being drawn here that should not be.
- `toString Checkered` is `"Finished"`. The constructor names the flag the car took and the word
  names the car's result; the analysis repository's badge writes `FINISHED` today, so the library
  agrees with the app rather than inventing a sixth word. `StatusTest` pins that, and that the six
  states come out as six *different* words — a spelling table is otherwise free to quietly
  duplicate a row.

## Commands

All commands run through the Nix flake; `nix flake show apps` lists everything.

| Command | Purpose |
| --- | --- |
| `nix run .#test` | `elm-verify-examples` then `elm-test` (121 tests: 51 written here and 70 doc examples, the README among them, all written fresh from the comments) |
| `nix run .#format` | `elm-format --yes` over `src/` and the hand-written tests |
| `nix run .#format-check` | `elm-format --validate` over `src/` and the hand-written tests, what CI gates |
| `nix run .#docs` | compile every exposed module and write `elm-stuff/docs.json` |
| `nix run .#publish` | publish, after it asks |

CI (`test.yml`) runs `nix flake check`, `.#format-check`, `.#test`, then `.#docs`. There is no
doc-test diff to gate on: the generated tests are gitignored, so the comments are read as they
stand at the commit under test.

## The tests that carry weight

- `tests/DriverTest.elm` spells twelve real WEC entry names three ways each. They are the names
  the parse has the least to go on — compound surnames across several words, and `PJ HYETT`,
  where case says nothing. Its `identity` group is the only place the `==` promise is pinned.
- `tests/PersonNameFormatTest.elm` holds the two promises a caller reads the docs for: the
  surname is one word whatever words the name has for it, and a part the name does not have
  takes its separator with it.
- `tests/StatusTest.elm` is the whole truth table of the three groupings over all six states. A
  doc comment can only show the states where a predicate is `True`; the table is the only place
  that says it is `False` everywhere else, that nothing is both stopped and in the pit lane, and
  that a retired car is stopped.
- The doc comments in `src/` are the specification, and `nix run .#test` runs them.
