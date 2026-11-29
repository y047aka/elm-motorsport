module Motorsport.Status exposing (Status(..), hasRetired, hasStopped, inPitLane, toString)

{-| Where a car stands in the race: away, in the pits, out of it, done.

A stop is three of these rather than one. The car is `Racing` until it crosses
the line in the pit lane, `InPit` until it drives away, and on an `OutLap` until
it crosses the line again.

Which of these a car is in is not said here. That is read off the laps a car has
run, and a lap is not a status — a car's own status is the race's, and only a
race knows where its laps end. What this module owns is the set of states, the
three groupings the sport already has words for, and the way each state is
written.

@docs Status, hasRetired, hasStopped, inPitLane, toString

-}


{-| Six states, in the order a car goes through them on a clean run: before the
start, running, in the pit lane, on the lap out of it, and then one of the two
ways a race ends for a car.

`Checkered` is the flag, not the finish: a car that took the flag and a car that
retired both have no lap under way, which is what [`hasStopped`](#hasStopped)
says.

-}
type Status
    = PreRace
    | Racing
    | InPit
    | OutLap
    | Checkered
    | Retired


{-| Whether the car's race ended short of the flag.

    hasRetired Retired
    --> True

    hasRetired Checkered
    --> False

-}
hasRetired : Status -> Bool
hasRetired =
    (==) Retired


{-| Whether the car is done for the day, one way or the other.

A car that has retired or taken the flag has no lap under way, so a reading of
"the lap the car is on" is a reading of a lap that has already been shown as the
last.

    hasStopped Checkered
    --> True

    hasStopped Retired
    --> True

    hasStopped InPit
    --> False

-}
hasStopped : Status -> Bool
hasStopped status =
    case status of
        Retired ->
            True

        Checkered ->
            True

        _ ->
            False


{-| Whether the car is anywhere in the pit lane: standing in its box, or back on
the road and still timed through the lane.

    inPitLane InPit
    --> True

    inPitLane OutLap
    --> True

    inPitLane Racing
    --> False

-}
inPitLane : Status -> Bool
inPitLane status =
    case status of
        InPit ->
            True

        OutLap ->
            True

        _ ->
            False


{-| The word for it, as a classification writes it.

`Checkered` names the flag the car took; the word for the car is its result.

    toString PreRace
    --> "Pre-race"

    toString Racing
    --> "Racing"

    toString InPit
    --> "In pit"

    toString OutLap
    --> "Out lap"

    toString Checkered
    --> "Finished"

    toString Retired
    --> "Retired"

A caller renders the word as it likes — a badge that shouts `IN PIT` uppercases
this rather than choosing a second word for the same state.

-}
toString : Status -> String
toString status =
    case status of
        PreRace ->
            "Pre-race"

        Racing ->
            "Racing"

        InPit ->
            "In pit"

        OutLap ->
            "Out lap"

        Checkered ->
            "Finished"

        Retired ->
            "Retired"
