# SKY130-based-on-chip-clock-multiplier-PLL
Creation of a phase locked loop from RTL till GDSII

WEEK1
Phase locked loop
A Phase-Locked Loop (PLL) is an electronic feedback control system that automatically synchronizes the phase and frequency of an output signal with a reference signal. It continuously compares the phase of a reference clock with that of a feedback signal and adjusts an oscillator until both signals are aligned, achieving a state known as lock. A typical PLL consists of key components such as a phase detector, charge pump, loop filter, voltage-controlled oscillator (VCO), and frequency divider, which work together to ensure accurate synchronization. PLLs are widely used in communication systems, clock generation, frequency synthesis, data recovery, and wireless applications due to their ability to generate stable and precise frequencies.

 

Component	Function
Phase Detector / PFD	Compares phases of reference and feedback
Charge Pump	Converts UP/DOWN signals into current
Loop Filter	Smooths error signal and sets dynamics
VCO	Generates adjustable output frequency
Divider (÷N)	Enables frequency multiplication
In a PLL, the output clock frequency is not chosen arbitrarily—it is determined by the feedback divider ratio and the reference clock.
For an integer-N PLL:
f_out=N×f_ref

where:
	f_ref= reference input clock 
	N= feedback divider ratio 
	f_out= output clock frequency 
In this repository, the divider is ÷8, so:
f_out=8×f_ref

Examples:
Reference Clock	Divider Ratio N	Output Clock
5 MHz	8	40 MHz
10 MHz	8	80 MHz
12.5 MHz	8	100 MHz
The PLL automatically adjusts the VCO until the divided output matches the reference:
f_out/8=f_ref

which implies:
f_out=8f_ref






Why choose 8×?
The multiplier is chosen based on the system requirements.
Suppose your chip needs an 80 MHz clock but only has a 10 MHz crystal:
Crystal: 10 MHz
Required system clock: 80 MHz
→ Need PLL multiplier = 8
Similarly:
	USB may need 48 MHz 
	CPU may need 1 GHz 
	ADC may need 200 MHz 
	SerDes may need several GHz 
You design the PLL so that:
N=f_desired/f_ref 















Structure of the given repository

 
	The repo consists of a readme file and a block diagram which covers the overall theory of the130nm clock multiplier PLL and how they go about implementing it using open source EDA tools.
	The lef files ( Library exchange format ) are used by physical design tools (placement and routing). It tells the tool:
	How big a standard cell is 
	Where its pins are located 
	Which metal layers can be used 
	Routing blockages 
	Cell boundaries
	The Pre Layout files consist of schematics and pre layout simulations and verifications
	The Post Layout files consist of  physical layout files for each of the various components of the PLL as well as the all in all integrated PLL circuit layout.

	SPICE or Simulation Program with Integrated Circuit Emphasis files

SPICE is effectively the "physics engine" of chip design: it numerically solves the transistor equations and predicts how the circuit will behave before silicon is manufactured.

A SPICE file is essentially a text description of a circuit.

What does SPICE do?
SPICE answers questions like:
	Will my circuit work? 
	What voltage appears at this node? 
	How much current flows? 
	What is the oscillation frequency? 
	What is the delay? 
	What is the power consumption?


The project uses entirely open-source EDA tools:
	xschem – schematic editor
	ngspice – circuit simulator based on SPICE
	Magic VLSI -layout editor
	SkyWater SKY130 PDK – process design kit ( all info required to fabricate the chip)








Simulation Methodology
	Simulation begins by loading the process models from the PDK. This tells ngspice the various parameters of different components like transistor vth , mobility , leakage etc.
	Each block of the PLL is first simulated independently.
	After each block is simulated and works fine we simulate the whole PLL and test for stability , lock time and jitter.
	Once simulations pass we draw the layout in Magic and perform DRC and LVS.
	We then extract parasitic RC values.
	Performing post layout simulations which show difference from the pre layout simulations which are based on the ideal conditions of the schematic.
	Performing Monte Carlo simulations which check if there are any errors.
	The final GDSII file is sent for fabrication

Jitter is the short-term variation in clock timing. 
	Stability asks: "Will the PLL settle correctly and stay locked?" 
	Jitter asks: "How much does the clock edge wiggle around its ideal position?" 

High jitter can cause:
	Setup/hold violations in digital circuits 
	ADC performance degradation 
	Communication errors in high-speed links
 
Monte Carlo simulations (optional but common)
For analog circuits, process mismatch matters.
Monte Carlo simulations vary transistor parameters randomly to estimate:
	Yield 
	Sensitivity to mismatch


Overall Inputs
	Reference Clock (f_ref) 
	Example: 10 MHz 
	This is the clock you want to multiply. 
	Power Supply (VDD) 
	Typically 1.8 V for SKY130. 
	Ground (GND) 
	Reference node for the circuit. 
	Initial conditions / control voltages 
	Used to help startup or test individual blocks.
	The divider ratio (N)  
 ideally it is an input value as it determines the output frequency . Hence in ideal scenarios it is a runtime input often programmed by registers.

However in the given case divider is hardwired to /8  ( 8× frequency multiplier PLL or N=8)

Hence its not an input in this case.








Overall Outputs


	Output Clock (f_out)
	Multiplied clock frequency. 
	Example: 
10" MHz"→80" MHz"

since the divider ratio is 8:
f_out=8×f_ref

	Lock Status (implicit)
	Not always an explicit signal. 
	Determined by checking whether: 
f_out/8=f_ref

	Performance Metrics (from simulation) 
	Lock time 
	Jitter 
	Power consumption 
	Stability













Possible failure and its possible fixes

Block	Possible Failure	Fix
Environment Setup	PDK not found, tool not installed	Set PDK_ROOT correctly, install xschem/ngspice/Magic
Schematic (xschem)	Floating nodes, wrong connections	Verify net connections, tie bulk terminals properly
PFD	Incorrect UP/DOWN pulses, dead zone	Check reset path and clock inputs
Charge Pump	Current mismatch, leakage	Match transistor sizes and improve layout symmetry
Loop Filter	Excessive ripple or slow locking	Adjust R and C values to tune bandwidth
VCO	No oscillation or wrong frequency range	Modify transistor W/L, bias current, or load capacitance
Divider (/8)	Incorrect division ratio	Verify flip-flop connections and timing
Full PLL	PLL does not lock or oscillates	Ensure VCO range covers target frequency and redesign loop filter
Layout (Magic)	DRC violations	Fix spacing, width, and enclosure errors
LVS	Layout does not match schematic	Correct net names, pin mapping, and device sizes
Parasitic Extraction	Excessive parasitics degrade performance	Shorten routes, widen wires, shield sensitive nets
Post-Layout Simulation	Frequency shift, increased lock time	Re-tune loop filter, resize devices, optimize layout
