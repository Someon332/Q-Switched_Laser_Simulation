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
$$
\begin{figure}[h]
    \centering
    \includegraphics[width=0.25\linewidth]{https://github.com/user-attachments/assets/b8e3ad4c-a2d6-414b-bb0a-aaac960108f9}
    \caption{Single-mesh pulse-forming network, where R is the flashlamp}
\end{figure}
$$
<img width="242" height="199" alt="image" src="https://github.com/user-attachments/assets/b8e3ad4c-a2d6-414b-bb0a-aaac960108f9" />

The reason this is difficult to do is because the flashlamp is not a traditional circuit element; it conducts electricity by generating a Xenon plasma. This means that the resistance of the flashlamp is dependent on the current flowing through it. However, the resistance of the flashlamp *also* determines the current flowing through it. 

This can be modelled using a set of coupled first-order ODEs. 
We start with a few given equations. The derivation of these will not be detailed here as it is beyond the scope of this project. Most important to note is the nonstandard equation relating current to the voltage across the flashlamp; for a flashlamp, it is not simply $V_R = IR$ but rather uses a different constant parameter $K_0$ and is proportional to $\sqrt{I(t)}$. This is simply the mathematical backing for why the resistance of the flashlamp is dependent on the current flowing through it. 

$$ Q_C = CV_C$$ $$ V_R = K_0 \sqrt {I(t)}$$ $$V_L = LI'(t)$$

Where $K_0$ is the lamp-impedance parameter given by:

$$K_0 =1.28\left(\frac{F}{G}\right)^{0.2}\left(\frac{S}{d}\right)$$

Where F is the gas-fill pressure in torr, G has the value 450 for xenon and 850 for krypton, S is the arc length in millimeters, and d is the inside bore diameter in millimeters.

Starting with Kirchhoff's Voltage Law, we can find the characteristic ODE for this system:

$$V_C = V_R + V_L$$ 

Substitute standard equations:

$$V_C = K_0\sqrt{I(t)} + LI'(t)$$ 

Differentiate w.r.t. $t$:

$$\frac{dV_C}{dt} = \frac{K_0}{2\sqrt{I(t)}}I'(t) + LI''(t)$$ 

Substitute $$\frac{dV_C}{dt} = -\frac{I(t)}{C}$$ found by differentiating $Q=CV$:

$$-\frac{I(t)}{C} = \frac{K_0}{2\sqrt{I(t)}}I'(t) + LI''(t)$$ 

Solve for $$I''(t)$$:

$$I''(t) = -\frac{I(t)}{LC} -\frac{K_0}{2L\sqrt{I(t)}}I'(t) $$

However, most ODE solvers cannot directly numerically model second order ODEs. To allow MATLAB to solve this, we define two new variables: 

$$T_1 = I(t)$$ $$T_2 = I'(t)$$

And substitute them into our second-order ODE to form a set of coupled first-order ODEs:

$$T'_2 = -\frac{T_1}{LC} - \frac{K_0}{2L\sqrt{T_1}}T_2$$$$T'_1 = T_2$$

We can then construct matrices with these to pass into our ODE solver of choice:

$$ 
A = 
\begin{bmatrix}
0 & 1 \\
-\frac{1}{LC} & -\frac{K_0}{2L\sqrt{T_1}} \\
\end{bmatrix}
$$
$$ 
x = 
\begin{bmatrix}
T_1 \\
T_2 \\
\end{bmatrix}
$$
$$
x' = Ax
$$

Where our initial conditions are:

$$ 
x(0) = 
\begin{bmatrix}
0 \\
\frac{V_0}{L} \\
\end{bmatrix}
$$

Where $T_1 = 0$ due to the assumption of current initially being zero, and $T_2 = \frac{V_0}{L}$ due to there being no resistance, and thus $\frac{dI}{dt} = L/V$.

For numerical solvers, we cannot actually set the initial condition of $I(0) = 0$. Instead, we can set it to some small initial value. From testing, the initial value of current, as long as it is not zero and is significantly below 1, does not affect the behavior of the circuit in simulation significantly. The reason these equations break down when extended to $t=0$ is because these equations are for a wall-stabilized regime of plasma, which cannot exist without current to maintain it. 

This simulation makes the assumption that we can treat the resistance of the flashlamp as if the plasma is *always* wall-stabilized, while in reality there exists some time during the pulse where the plasma is still expanding to fill the inner diameter of the flashlamp. The reason I did this is because the equations governing the resistance of the flashlamp are much more complex when the plasma is not wall stabilized, and I was not able to find a good source to understand them well enough to implement into this project (although much effort was expended... perhaps in a future version when I have more time).

One reason so much time and effort has been put into understanding flashlamp behavior is to be able to design critically-damped circuits around them. For laser pumping, we (generally) want the most amount of energy emitted in the shortest amount of time, whilst also avoiding ringing which could damage components. For this reason, a set of equations to determine the necessary $C, L,$ and $V_0$ for a critically-damped circuit have been developed through experimental data:

$$ C =\left(\frac{0.09E_0{t_p}^2}{{K_0}^4}\right)^{\frac{1}{3}}$$ $$L = \frac{{t_p}^2}{9C}$$ $$V = \left( \frac{2E_0}{C}\right)^{\frac{1}{2}}$$

Where $E_0$ is the desired pulse energy, $t_p$ is the desired pulse duration defined as the time between the leading and trailing edges of the peak at 10% of the maximum amplitude, and $K_0$ is the lamp-impedance parameter defined above.

Since these equations were derived through experiment, we can validate our model and assumptions by checking if, calculating these values of $C, L$, and $V$ with the above equations, we obtain a graph of $I(t)$ that is critically damped. Indeed, we obtain an approximately critically damped current pulse when running the simulations with $C, L$, and $V$ defined as above. There is some error, particularly with some negative current after the pulse, however the error is small in magnitude compared to the amplitude of the pulse. An example output graph is shown below.

<img width="669" height="439" alt="image" src="https://github.com/user-attachments/assets/48491d4f-67ca-412f-aca6-230b7db9d833" />

This software automatically calculates the necessary parameters for a critically-damped circuit given the necessary inputs to calculate $K_0$ and graphs the resulting pulse. Another function is included to insert arbitrary values to simulate a single-mesh PFN with non-ideal $C, L$, or $V$.

<img width="652" height="428" alt="image" src="https://github.com/user-attachments/assets/7f607f61-3270-4f0f-bf07-54a7c43c69b7" />

Using the arbitrary electrical values function we can construct a parameter sweep over some values of C. We can see that this simulation is capable of simulating 'true' critically damped circuits, however that they do not fully line up with the empirical equations. This further demonstrates that some error is introduced by the wall-stabilized plasma assumption we make, however it is also seen that the error is not too large and that this simulation is still useful. 

The two graphs shown here are included in main.mlx. Ignore the capacitance in the title for the parameter sweep; it displays the first capacitance value shown. This is a known bug and I will fix it when I get a chance, but have not yet since it is only an error when you are graphing multiple simulations on a single graph. If you show them on different graphs the title is correct.  
### Flashlamp Emission
TBA

### Gain Medium Absorption / Intra-Cavity Spectra
TBA

### Laser Output
TBA

### AI Statement
This project was **assisted** by AI. That means that AI was used to: 
- Search for relevant resources
- Help in debugging code
- Help with finding mistakes in derivations 
- Help with MATLAB syntax and finding relevant documentation 
- Generate code snippets used as **examples** to base my own code on 

AI was **not** used to do derivations in totality (or even in part) or generate code to be used without human input, or otherwise reduce the mental load of this project. Anything put into this project and/or published here has been created or fully understood by me (in the cases where an AI chatbot finds a mistake in my derivation and I subsequently fix it). 

This project is meant to expand my understanding of laser behavior and put it to practice. Any AI use was in accordance with the fact that my main goal is to *learn* rather than to simply create useful software or complete a project. Personally, I model my use of AI around what I would ask and/or receive from a Course Assistant: it is here to help in my understanding and can point me in the right direction or give an example of something, however having it do the work for me invalidates the point of this project. 
