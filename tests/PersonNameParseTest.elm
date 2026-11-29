module PersonNameParseTest exposing (suite)

{-| Reading a name out of the string a timing feed writes it in.

The rule is case, not word position, and these are the cases where that rule has to hold: a compound surname carried across several words at once, a multi-word given name, and the two places where case says nothing at all.

-}

import Expect
import NonEmpty exposing (NonEmpty)
import PersonName exposing (PersonName)
import PersonName.Parse exposing (fromUppercasedSurname)
import Test exposing (Test, describe, test)


words : Maybe (NonEmpty String) -> List String
words =
    Maybe.map NonEmpty.toList >> Maybe.withDefault []


givenWords : String -> List String
givenWords =
    fromUppercasedSurname >> Maybe.andThen PersonName.given >> words


surnameWords : String -> List String
surnameWords =
    fromUppercasedSurname >> Maybe.andThen PersonName.surname >> words


suite : Test
suite =
    describe "PersonName.Parse"
        [ describe "where case marks the surname"
            [ test "one uppercase word after a given name" <|
                \_ ->
                    Expect.equal [ "KOBAYASHI" ] (surnameWords "Kamui KOBAYASHI")

            -- The reason the rule is case and not position: a compound surname and a multi-word given
            -- name both have to come out right out of the same feed column.
            , test "a compound surname, carried across three words at once" <|
                \_ ->
                    Expect.equal [ "VAN", "DER", "LINDE" ] (surnameWords "Kelvin VAN DER LINDE")
            , test "a given name of two words splits after the second" <|
                \_ ->
                    Expect.equal [ "Jose", "Maria" ] (givenWords "Jose Maria LOPEZ")
            , test "a given name of two words leaves the surname alone" <|
                \_ ->
                    Expect.equal [ "LOPEZ" ] (surnameWords "Jose Maria LOPEZ")
            ]
        , describe "where case says nothing, the last word is the surname"
            [ test "no uppercase word at all" <|
                \_ ->
                    Expect.equal ( [ "Kamui" ], [ "Kobayashi" ] ) <|
                        Tuple.pair (givenWords "Kamui Kobayashi") (surnameWords "Kamui Kobayashi")

            -- `PJ` is uppercase, so a rule reading from the front would take it for the surname.
            , test "the first word uppercase" <|
                \_ ->
                    Expect.equal ( [ "PJ" ], [ "HYETT" ] ) <|
                        Tuple.pair (givenWords "PJ HYETT") (surnameWords "PJ HYETT")

            -- A word of digits or punctuation alone never marks where the surname begins, so a name of
            -- one such word still lands on the last-word rule and keeps it as the surname.
            , test "a word the case rule cannot read still becomes the surname" <|
                \_ ->
                    Expect.equal [ "9" ] (surnameWords "9")
            ]
        , describe "a name with one part"
            [ test "a single word is a surname and no given name" <|
                \_ ->
                    Expect.equal ( [], [ "Kobayashi" ] ) <|
                        Tuple.pair (givenWords "Kobayashi") (surnameWords "Kobayashi")
            , test "an empty cell is no name" <|
                \_ ->
                    Expect.equal Nothing (fromUppercasedSurname "")
            , test "a cell of spaces is no name" <|
                \_ ->
                    Expect.equal Nothing (fromUppercasedSurname "   ")
            ]
        ]
