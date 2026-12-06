{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        elmTools = with pkgs.elmPackages; [
          elm
          elm-format
          elm-json
          elm-review
          elm-test
          elm-verify-examples
        ];

        # The project is the repository root: `elm.json` sits here, and both `src/`
        # and `tests/` are read from it. `elm-test`, `elm-verify-examples` and
        # `elm-review` are Node programs, but nixpkgs builds each with its own Node
        # behind it, so no Node is put on the PATH here.
        mkElmApp = name: cmd:
          pkgs.writeShellApplication {
            inherit name;
            runtimeInputs = elmTools;
            text = cmd;
          };

        # `tests/VerifyExamples/` holds the tests generated from the doc comments, and
        # they are `elm-verify-examples`' own bytes: gitignored, regenerated on every
        # run, and not elm-format clean. So the formatter is pointed at `src/` and the
        # hand-written tests, and nothing else. The names come over a `-print0` pipe
        # rather than a substitution, which word-splits on a space.
        elmSources = "find src tests -name '*.elm' -not -path 'tests/VerifyExamples/*' -print0 | xargs -0 elm-format";

        app = name: cmd: description: {
          type = "app";
          program = "${mkElmApp name cmd}/bin/${name}";
          meta.description = description;
        };
      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = elmTools;
        };

        apps = {
          # The doc comments are the specification, and the README's example is a doc
          # comment too: `tests/elm-verify-examples.json` names every module, the internal
          # ones with it, and `./README.md`. It cannot say `exposed`: that reads
          # `exposed-modules`, which is one module, and would silently stop the internal
          # modules' examples from running. What it writes is gitignored, so a run
          # regenerates the examples from the comments as they stand now.
          test = app "test" "elm-verify-examples && elm-test" "Generate the doc-example tests, then run them with the suite";
          format = app "format" "${elmSources} --yes" "Format the sources and the hand-written tests (elm-format)";
          format-check = app "format-check" "${elmSources} --validate" "Fail when a file is not elm-format clean (what CI gates on)";

          # `review/` is the elm-review configuration, the same rule set as the analysis
          # repository's `package/review`. It reads `src/` only: the generated doc tests
          # are not this project's code, and the hand-written tests are not reviewed there.
          review = app "review" "elm-review src" "Run elm-review over src/";

          # `elm publish` is the only thing that reads every doc comment and refuses an
          # exposed value without one, and it will not run without a pushed tag and a
          # registered package name. This is the part of that check that runs earlier:
          # with no module named, `elm make` builds all of a package's exposed modules and
          # `--docs` writes theirs; name a module and it writes none.
          docs = app "docs" "mkdir -p elm-stuff && elm make --docs=elm-stuff/docs.json" "Compile every exposed module and write its docs (the publish check that does not need a tag)";
          publish = app "publish" "elm publish" "Publish to the Elm package manager; it asks first, and the first release must be 1.0.0";
        };
      });
}
