# AGENTS.md

The driver half of `elm-motorsport-analysis`, extracted: a `Driver`, the `PersonName` it is
built from, and the three ways its name is written — and, since the duration work, a `Duration`
too. The analysis repository does not reference this one yet. `PersonName`, `PersonName.Format`,
`PersonName.Parse` and `NonEmpty` are byte-identical to it, so a change to one of those says
which copy moves; `Motorsport/Driver.elm` has already diverged — there is no `fromName` here,
and `fromString` is the only entry point — and a change to it is this repository's own.
`Motorsport/Duration.elm` has diverged too, deliberately: it is the settled part of the
analysis module only (see below), and its `Duration` is held behind an unexposed `Milliseconds`
type, where the analysis copy's `type Duration = Duration Int` lets a caller construct one
directly. One more divergence, taken while the package is still unpublished at `1.0.0`:
`fromString` range-checks its minutes and seconds, where the analysis copy sums them unchecked.
That is cheap now and would be a major after publish. The upstream asymmetry is deliberately
left as it is for the same reason in reverse: `maximum` and `greaterThanOrEqualTo` are not
provided until the analysis repository needs them, so the first release carries no function
nobody calls yet.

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
- `Motorsport.Driver` and `Motorsport.Duration` are the package's exposed modules, on purpose.
  A caller cannot hold a `PersonName`, so it cannot depend on the shape a name has — only on
  whether a string names a driver, and on the three ways that name is written. A `Duration` is
  held behind an unexposed `Milliseconds` type for the same reason: the count is not a public
  shape, only what `milliseconds` and `inMilliseconds` say about it. `PersonName`,
  `PersonName.Format`, `PersonName.Parse` and `NonEmpty` are implementation, and their own
  repository is a later move.
- The duration came in settled parts, not whole. What is here is the representation, the
  arithmetic and comparison, and the spelling (`toString`, `toStringToSeconds`, `toStringToTenths`,
  `fromString`) — none of it depends on a series, and all of it is pinned by doc examples and
  `DurationTest`. What is not: `scale`, `split` and `ratio`, the helpers that leave a duration
  for a `Float` or a division, whose edges (`split` by zero, `ratio` by zero, the rounding
  `scale` chooses) are still analysis-internal computation, not a published promise. Adding
  them later is a patch, not a major, so they wait until their edges are settled. `Motorsport.Status`
  waits for the same reason in reverse: the analysis repository is still reshaping its series
  support beyond the WEC, so the set of states a car can be in may still move.
- The case rule that reads a surname is therefore not a published promise; `fromString :
  String -> Maybe Driver` is. Every exception the rule grows (`PJ HYETT`, a word of digits alone)
  and every new rule — a particle dictionary, an accent fold — is behind that signature. That is
  why the public name says only that the input is a string: a name that described the rule
  (`fromUppercasedSurname`) would stop being true the first time the rule changed. The feed's
  convention lives in the doc comment.
- Everything the sport would call a different word is upstream: a class, a stint, a car, a lap.

## Facts about this stack already paid for; do not re-derive them

- The Elm package manager takes no first release but `1.0.0`, and `elm publish` needs a pushed
  tag, so `nix run .#docs` is the check that runs earlier: it compiles every exposed module and
  writes the docs `elm publish` insists on being complete. Elm 0.19.1's `elm publish` has no
  dry-run flag — `--report` is not a thing — so the docs gate is only really read at publish.
- The magnitude of a release is derived from the diff of the **public API**, not of behaviour, and
  a lower bump than the diff requires is refused. That is the whole reason `exposed-modules` stays
  small: which strings the spellings produce, and which names the case rule accepts, are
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
  which would now leave it two modules. So the config **lists the modules by name** — the internal
  ones with it — and names `./README.md` itself. Dropping that list back to `"exposed"` silently
  stops the internal modules' doc examples from running — every example in `PersonName`,
  `PersonName.Format`, `PersonName.Parse` and `NonEmpty`, which is where the name's rules are
  actually written down. Adding an exposed module means adding it to that list too, or its
  examples silently stop running.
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
  that both fall through to `atLastWord`. `Motorsport.Driver.fromString` is the public
  wrapper over it — the internal name describes the rule, the public one only the input.
- `String.words` splits on any Unicode whitespace and drops runs, so a BOM'd or tab-separated
  feed cell needs no extra trimming before the parse. `PersonName.fromParts` trims each word
  again and drops the ones left blank.
- The package depends on `elm/core` and `elm-community/list-extra` only. `elm/html` arriving in
  `dependencies` means something is being drawn here that should not be; `elm/json` arriving
  means a feed is being decoded here, which is the consumer's business (see `Instant.decoder`
  upstream, still unported for that reason).

## Commands

All commands run through the Nix flake; `nix flake show apps` lists everything.

| Command | Purpose |
| --- | --- |
| `nix run .#test` | `elm-verify-examples` then `elm-test` (140 tests, the README among them, all written fresh from the comments) |
| `nix run .#format` | `elm-format --yes` over `src/` and the hand-written tests |
| `nix run .#format-check` | `elm-format --validate` over `src/` and the hand-written tests, what CI gates |
| `nix run .#review` | `elm-review src` with the rules in `review/`, the same set as the analysis repository's `package/review` |
| `nix run .#docs` | compile every exposed module and write `elm-stuff/docs.json` |
| `nix run .#publish` | publish, after it asks |

CI (`test.yml`) runs `nix flake check`, `.#format-check`, `.#review`, `.#test`, then `.#docs`. There is no
doc-test diff to gate on: the generated tests are gitignored, so the comments are read as they
stand at the commit under test.

## The tests that carry weight

- `tests/DriverTest.elm` spells twelve real WEC entry names three ways each. They are the names
  the parse has the least to go on — compound surnames across several words, and `PJ HYETT`,
  where case says nothing. Its `identity` group is the only place the `==` promise is pinned.
- `tests/PersonNameFormatTest.elm` holds the two promises a caller reads the docs for: the
  surname is one word whatever words the name has for it, and a part the name does not have
  takes its separator with it.
- `tests/DurationTest.elm` holds the duration's round-trip (`toString` then `fromString`, fuzzed
  over ±99,999,999 ms) and the edges the doc examples do not: empty `sum`/`minimum`, a
  negative `subtract`, the pipe order of `lessThan`/`greaterThan`, and the
  spellings `fromString` refuses, including minutes and seconds past 59.
- The doc comments in `src/` are the specification, and `nix run .#test` runs them.
