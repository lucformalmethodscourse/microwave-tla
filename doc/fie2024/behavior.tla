-------------------------- MODULE Microwave  --------------------------

Spec == Init /\ [][Next]_vars 

Next ==
    \/ IncTime
    \/ Start
    \/ Cancel
    \/ OpenDoor
    \/ CloseDoor
    \/ Tick

====