module PersonNameFormatTest exposing (suite)

{-| How a name is written out, and the two rules a caller has to be able to rely on:

the surname is written as one word whatever words the name has for it, and a part the
name does not have takes its separator with it.

-}

import Expect
import PersonName exposing (PersonName)
import PersonName.Format as Format exposing (Format)
import Test exposing (Test, describe, test)


name : List String -> List String -> Maybe PersonName
name given surname =
    PersonName.fromParts { given = given, surname = surname }


written : Format -> List String -> List String -> String
written style given surname =
    name given surname
        |> Maybe.map (Format.format style)
        |> Maybe.withDefault "<no name>"


full : Format
full =
    { given = Format.Full, separator = " " }


initials : Format
initials =
    { given = Format.Initials ".", separator = "" }


spacedInitials : Format
spacedInitials =
    { given = Format.Initials ".", separator = " " }


omitted : Format
omitted =
    { given = Format.Omitted, separator = " " }


suite : Test
suite =
    describe "PersonName.Format"
        [ describe "the surname"
            [ test "is uppercased word by word, so the case it arrives in is not kept" <|
                \_ ->
                    Expect.equal "Kelvin VAN DER LINDE" <|
                        written full [ "Kelvin" ] [ "van", "der", "linde" ]

            -- `separator` is what stands between the given name and the surname, and between the given
            -- names. It never falls inside a surname, which is why `K.VAN DER LINDE` keeps its spaces.
            , test "is one word whatever words the name has for it, so the separator never falls inside it" <|
                \_ ->
                    Expect.equal "K.VAN DER LINDE" <|
                        written initials [ "Kamui" ] [ "VAN", "DER", "LINDE" ]
            ]
        , describe "the separator"
            [ test "a part the name does not have takes its separator with it" <|
                \_ ->
                    Expect.equal "VAN DER LINDE" <|
                        written omitted [ "Kelvin" ] [ "VAN", "DER", "LINDE" ]
            , test "a name with no surname ends where its given name ends" <|
                \_ ->
                    Expect.equal "Kamui" <|
                        written full [ "Kamui" ] []
            , test "a name with no given name starts where its surname starts" <|
                \_ ->
                    Expect.equal "KOBAYASHI" <|
                        written initials [] [ "Kobayashi" ]
            ]
        , describe "how much of the given name is written"
            [ test "Full writes every given name, joined by the separator" <|
                \_ ->
                    Expect.equal "Jose Maria LOPEZ" <|
                        written full [ "Jose", "Maria" ] [ "LOPEZ" ]
            , test "Initials abbreviates each given name to its first character" <|
                \_ ->
                    Expect.equal "J.M.LOPEZ" <|
                        written initials [ "Jose", "Maria" ] [ "LOPEZ" ]
            , test "the initial's suffix and the separator are separate things" <|
                \_ ->
                    Expect.equal "K. VAN DER LINDE" <|
                        written spacedInitials [ "Kamui" ] [ "VAN", "DER", "LINDE" ]

            -- `String.left 1` cuts a UTF-16 code unit and not a grapheme, which is what the module doc
            -- of `PersonName.Format` warns about. A composed `é` keeps its accent; the decomposed pair
            -- of letters loses the mark, because the base letter is the whole of the first code unit.
            , test "an initial cuts a code unit, so a decomposed accented name loses its mark" <|
                \_ ->
                    Expect.equal "e.MASSY" <|
                        written initials [ "éric" ] [ "MASSY" ]
            ]
        ]
