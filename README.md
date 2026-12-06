# Q-Switched Laser Simulation
Tanzimul Emam, 2026



## Background
Q-Switched lasers are a class of lasers where the Q (quality factor) of the gain cavity is rapidly switched, leading to moderately high-peak-power lasers. This software is meant to simulate Q-switched lasers built with Xenon flashlamps using Nd:YAG as the gain medium and Cr4+:YAG as the passive Q-switch. 

This project was started as part of my QEA (Quantitative Engineering Analysis) 3 final project of simulating the Xenon flashlamp, however it will be continued past that in the hope to fully simulate this type of laser from electrical input to optical output. 

This software is a work in progress, and will not be fully complete for some time. However, the segments are all useful in some measure by themselves!

## Overview and Limitations
The simulation can be broken down into smaller parts that can be simulated and run separately (i.e. they only depend on their inputs and do not affect the inputs they depend on). The limitations are also explained section by section, as they can be directly tied to modelling decisions made during development. 

### Pulse Forming Network
The pulse forming network (PFN) is the circuit that generates the current to drive the flashlamp. For single-mesh networks, where there is only a capacitor, inductor, and flashlamp, it can be modelled as a RLC circuit. 

The reason this is difficult to do is because the flashlamp is not a traditional circuit element; it conducts electricity by generating a Xenon plasma. This means that the resistance of the flashlamp is dependent on the current flowing through it. However, the resistance of the flashlamp *also* determines the current flowing through it. 

This can be modelled using a set of coupled first-order ODEs. It can also be modelled as a second-order ODE, but it was simplified to a system of first-order ODEs so standard MATLAB solvers could be used. 

[insert math derivation]

Important to note is that we are treating the plasma in the flashlamp as wall-stabilized. Flashlamp operation in practice is usually done in two steps. First, a trigger pulse of ~>8kV is sent across the flashlamp to generate a plasma filament. Once the filament is generated, the main pulse from the PFN* can be sent through, which is what generates the light we need to pump the Nd:YAG. The resistance (and thus governing equations) while the plasma filament is still growing, called the wall-unstabilized regime, is more complex and depends on plasma density, cross section, among more factors. I was not able to find a good resource on this that I could parse, so this model assumes the plasma behaves as if it is wall-stabilized the entire time. The model described above produces results that line up fairly well with equations for L and C derived through experiment so I am leaving it here. 

*Technically the PFN is both parts. I am referring to just the RLC-network as the PFN here

### Flashlamp Emission
TBA

### Gain Medium Absorption / Intra-Cavity Spectra
TBA

### Laser Output
TBA
