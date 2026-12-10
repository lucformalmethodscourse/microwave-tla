-------------------------- MODULE Microwave  --------------------------

vars == << door, radiation, timeRemaining >>

Init ==
  /\ door \in { CLOSED, OPEN }
  /\ radiation = OFF
  /\ timeRemaining = 0

====
