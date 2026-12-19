# TLA+ Microwave Model

[![Syntax-check models](https://github.com/lucformalmethodscourse/microwave-tla/actions/workflows/main.yml/badge.svg)](https://github.com/lucformalmethodscourse/microwave-tla/actions/workflows/main.yml)

This example models a very basic microwave oven with very simple state:

- door open or closed
- radiation on or off
- time remaining in seconds between zero and some maximum

The model has various actions:

- opening/closing the door
- starting/canceling the heater (magnetron)
- incrementing/counting down time

These typically correspond to buttons and other affordances in the appliance's user interface or internal events.

The [2024 IEEE FIE presentation slides](https://docs.google.com/presentation/d/1JiV463yvAvAq0gPybtmtVe4dumtHiEEf_r6eV1Mo4KE/edit?slide=id.g30ad3e90926_0_44#slide=id.g30ad3e90926_0_44) include a step-by-step illustration of this example.

## Typing

TLA+ does not support static typing, but we can define a (dynamic) invariant `TypeOK` that constrains which variable can take on which values.

## Safety

Checking the intial model succeeds, but...

*What does it actually mean for the microwave to be safe?*

Typically, we wouldn't want it to be heating when the door is open. 
So let's define a `DoorSafety` invariant accordingly.

Now the initial model fails, and we need to fix it so it satisfies the invariant!

- stage 1: turn off when opening door
- stage 2: don't allow turning on when door is open

## Liveness

Is this notion of safety enough? 

*How do we know it won't accidentally keep running, overheat, and catch on fire?*

We need some kind of `HeatLiveness` property.
This detects whether the model could go into stuttering, i.e., staying in the same state without getting closer to finishing.

We need to enable weak fairness (WF) to break this stutter-invariance! 
(See also [www.hillelwayne.com/post/fairness](https://www.hillelwayne.com/post/fairness).)

We can explore other temporal properties, e.g., `RunsUntilDoneOrInterrupted`.

## Checking the model in various configurations

We have created separate configuration files reflecting the various possible model configuration settings.

| Configuration | Result | Description |
| --- | --- | --- |
| Microwave.cfg | success | unsafe, unchecked |
| Microwave_1_Checked.cfg | safety failure | unsafe, checked |
| Microwave_2_PartiallySafe.cfg | safety failure | still unsafe, checked |
| Microwave_3_Safe.cfg | success | safe and checked |
| Microwave_4_Stuttering.cfg | liveness failure | stuttering |
| Microwave_5_Live.cfg | success | weak fairness |

To check the model in any configuration other than the default (`Microwave.cfg`), you need to specify the corresponding `.cfg` file as an option either interactively or on the command-line.

When using the TLA extension in Visual Studio Code, you can run the TLA+ model checker interactively:

- right-click on ``Microwave.tla``
- Check Model with TLC

At this point, a dialog appears where you can add an option to choose the desired configuration, e.g.,

```
-config Microwave_1_Checked.cfg
```

In the same environment, you can also run TLC on the command line as follows:

```
java -jar ~/.vscode/extensions/tlaplus.vscode-ide-*/tools/tla2tools.jar -config Microwave_2_PartiallySafe.cfg Microwave.tla
```

## Companion repositories and scenario correspondence

This TLA+ model is part of the three-repository microwave arc in the [LUC Formal Methods textbook](https://lucformalmethodscourse.github.io/):

| Repository | Role |
| --- | --- |
| [microwave-java](https://github.com/lucformalmethodscourse/microwave-java) | Executable Java 25 controller (`UNSAFE`, `PARTIALLY_SAFE`, `SAFE`), unit/exhaustive/jqwik tests, valid8j contracts (`MW1`–`MW11`), JSON Lines traces, and PyContract replay |
| [microwave-lean](https://github.com/lucformalmethodscourse/microwave-lean) | Timer-free Lean 4 inductive safety proof (`MW1`), useful-heating witness, and `PartiallySafe` refutation (`MW4`) |
| `microwave-tla` *(this repository)* | State-machine safety (`DoorSafety`), partial repairs, stuttering, and liveness (`HeatLiveness` / `MW12`) under weak fairness for `Tick` |

**Correspondence notes:**
- `Microwave_1_Checked.cfg` (`UNSAFE`) corresponds to `scenarios/unsafe-start.txt` and `scenarios/unsafe-opening.txt` in `microwave-java`.
- `Microwave_2_PartiallySafe.cfg` (`PARTIALLY_SAFE`) corresponds to `--partially-safe` in `microwave-java` and `PartiallySafe.lean` in `microwave-lean`.
- `Microwave_3_Safe.cfg` (`SAFE`) corresponds to `--safe` in `microwave-java` and `Microwave.lean` in `microwave-lean`.
- `Microwave_4_Stuttering.cfg` and `Microwave_5_Live.cfg` correspond to the timer-progress assumptions investigated with `scenarios/nonprogress.txt` and manual vs. `--auto` ticks in `microwave-java`.
- Deliberate representation differences: `microwave-java` fixes the initial door state to closed and raises the timer limit from 60 to 99 seconds, and makes rejected requests explicit (`MW9`), whereas TLA+ models them via disabled actions.

## Related publications

We have included this example in various formal methods education papers and presentations:

- [2025 TLA+ Community Event at ETAPS](https://conf.tlapl.us/2025-etaps/)
- [2024 IEEE Computer magazine](https://ieeexplore.ieee.org/document/10754605)
- [2024 IEEE Frontiers in Education conference (WIP)](https://ieeexplore.ieee.org/document/10893422)
- [2024 Colab Notebook](https://figshare.com/articles/software/TLA_Model_Checking_in_Colab_Microwave_Oven_WIP_/27122916)
