module StatusTest exposing (suite)

{-| The three groupings over the six states, and the words they are written with.

A doc comment shows a state or two apiece. What it cannot show is the rest of the
table: that a grouping holds _only_ where it says it does, that no state is both
stopped and in the pit lane, and that the six states come out as six different
words.

-}

import Expect
import Motorsport.Status as Status exposing (Status(..))
import Set
import Test exposing (Test, describe, test)


states : List ( String, Status )
states =
    [ ( "PreRace", PreRace )
    , ( "Racing", Racing )
    , ( "InPit", InPit )
    , ( "OutLap", OutLap )
    , ( "Checkered", Checkered )
    , ( "Retired", Retired )
    ]


{-| The whole truth table of one predicate: every state, and whether it holds.
-}
truthTable : String -> (Status -> Bool) -> List Status -> Test
truthTable what predicate trueFor =
    test what <|
        \_ ->
            states
                |> List.map (\( name, status ) -> ( name, predicate status ))
                |> Expect.equal
                    (states
                        |> List.map (\( name, status ) -> ( name, List.member status trueFor ))
                    )


suite : Test
suite =
    describe "Motorsport.Status"
        [ truthTable "only a retired car has retired" Status.hasRetired [ Retired ]
        , truthTable "retired and flagged are the two ways of being stopped"
            Status.hasStopped
            [ Checkered, Retired ]
        , truthTable "the box and the lap out of it are the pit lane"
            Status.inPitLane
            [ InPit, OutLap ]
        , describe "the groupings do not overlap"
            [ test "a retired car is stopped" <|
                \_ ->
                    states
                        |> List.filter (Tuple.second >> Status.hasRetired)
                        |> List.all (Tuple.second >> Status.hasStopped)
                        |> Expect.equal True
            , test "nothing stopped is in the pit lane, and nothing there is stopped" <|
                \_ ->
                    states
                        |> List.map (\( _, status ) -> Status.hasStopped status && Status.inPitLane status)
                        |> List.any identity
                        |> Expect.equal False
            ]
        , describe "the words"
            [ test "six states, six different words" <|
                \_ ->
                    states
                        |> List.map (Tuple.second >> Status.toString)
                        |> Set.fromList
                        |> Set.size
                        |> Expect.equal 6
            , test "no state is written as nothing at all" <|
                \_ ->
                    states
                        |> List.map (Tuple.second >> Status.toString)
                        |> List.filter String.isEmpty
                        |> Expect.equal []
            , test "the flag is not the finish: `Checkered` is written as its result" <|
                \_ ->
                    Status.toString Checkered |> Expect.equal "Finished"
            ]
        ]
