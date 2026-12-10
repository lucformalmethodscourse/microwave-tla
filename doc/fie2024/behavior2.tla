-------------------------- MODULE Microwave  --------------------------

Start ==
  /\ radiation = OFF
  /\ timeRemaining > 0
  /\ radiation' = ON
  /\ UNCHANGED << door,
                  timeRemaining >>

OpenDoor ==
  /\ door' = OPEN
  /\ UNCHANGED << timeRemaining,
                  radiation >>

====
