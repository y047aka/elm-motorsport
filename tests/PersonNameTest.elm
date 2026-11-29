module PersonNameTest exposing (suite)

{-| The shape a name has, which is all `PersonName` knows.

The cases are the ones the shape turns on: a word that trims away to nothing, a name left with one part, and a name left with none.

-}

import Expect
import NonEmpty exposing (NonEmpty)
import PersonName exposing (PersonName)
import Test exposing (Test, describe, test)


words : Maybe (NonEmpty String) -> List String
words =
    Maybe.map NonEmpty.toList >> Maybe.withDefault []


givenWords : PersonName -> List String
givenWords =
    PersonName.given >> words


surnameWords : PersonName -> List String
surnameWords =
    PersonName.surname >> words


{-| The name the parts make, read back as the parts it says it has: given name first.

The name itself is opaque here, so a test reads it through its parts, and `Nothing` is
itself a case worth asserting — a name no part of which survives is no name at all.

-}
partsFrom : List String -> List String -> Maybe ( List String, List String )
partsFrom given surname =
    PersonName.fromParts { given = given, surname = surname }
        |> Maybe.map (\name -> ( givenWords name, surnameWords name ))


suite : Test
suite =
    describe "PersonName"
        [ describe "fromParts"
            [ test "both parts make a full name" <|
                \_ ->
                    Expect.equal (Just ( [ "Kamui" ], [ "KOBAYASHI" ] )) <|
                        partsFrom [ "Kamui" ] [ "KOBAYASHI" ]
            , test "an outer space is trimmed off a word" <|
                \_ ->
                    Expect.equal (Just ( [ "Kamui" ], [ "van" ] )) <|
                        partsFrom [ "Kamui " ] [ " van " ]

            -- A feed cell padded with a space reads as a name of one word, not of two.
            , test "a word blank after trimming is dropped" <|
                \_ ->
                    Expect.equal (Just ( [ "Kamui" ], [ "Kobayashi" ] )) <|
                        partsFrom [ "Kamui", "  " ] [ "Kobayashi" ]
            , test "a given name left alone is a name of that part" <|
                \_ ->
                    Expect.equal (Just ( [ "Kamui" ], [] )) <|
                        partsFrom [ "Kamui" ] [ "" ]
            , test "a surname left alone is a name of that part" <|
                \_ ->
                    Expect.equal (Just ( [], [ "KOBAYASHI" ] )) <|
                        partsFrom [] [ "KOBAYASHI" ]
            , test "nothing surviving is no name" <|
                \_ ->
                    Expect.equal Nothing <|
                        partsFrom [ "   " ] []
            , test "no parts at all is no name" <|
                \_ ->
                    Expect.equal Nothing <|
                        partsFrom [] []
            ]
        , describe "the parts a name has"
            [ test "a name given several given names keeps them all, in order" <|
                \_ ->
                    Expect.equal (Just ( [ "Jose", "Maria" ], [ "LOPEZ" ] )) <|
                        partsFrom [ "Jose", "Maria" ] [ "LOPEZ" ]

            -- A compound surname is several words, and stays several.
            , test "a compound surname is several words" <|
                \_ ->
                    Expect.equal (Just ( [ "Kelvin" ], [ "VAN", "DER", "LINDE" ] )) <|
                        partsFrom [ "Kelvin" ] [ "VAN", "DER", "LINDE" ]
            ]
        ]
