# SKY130 based on chip clock multiplier PLL
Creation of a phase locked loop from RTL till GDSII

## WEEK1
**Phase locked loop**


A Phase-Locked Loop (PLL) is an electronic feedback control system that automatically synchronizes the phase and frequency of an output signal with a reference signal. It continuously compares the phase of a reference clock with that of a feedback signal and adjusts an oscillator until both signals are aligned, achieving a state known as lock. A typical PLL consists of key components such as a phase detector, charge pump, loop filter, voltage-controlled oscillator (VCO), and frequency divider, which work together to ensure accurate synchronization. PLLs are widely used in communication systems, clock generation, frequency synthesis, data recovery, and wireless applications due to their ability to generate stable and precise frequencies.

<img width="940" height="471" alt="image" src="https://github.com/user-attachments/assets/407efc49-eb12-43f7-bbfc-d9f448c7b4e6" />


 

**Component	Function**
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

<img width="760" height="876" alt="image" src="https://github.com/user-attachments/assets/3d68f66e-306f-4b33-ab28-a08291f281d0" />


 
	The repo consists of a readme file and a block diagram which covers the overall theory of the130nm clock multiplier PLL and how they go about implementing it using open source EDA tools.
	The lef files ( Library exchange format ) are used by physical design tools (placement and routing). It tells the tool:
	How big a standard cell is 
	Where its pins are located 
	Which metal layers can be used 
	Routing blockages 
	Cell boundaries
	The Pre Layout files consist of schematics and pre layout simulations and verifications
	The Post Layout files consist of  physical layout files for each of the various components of the PLL as well as the all in all integrated PLL circuit layout.

**SPICE or Simulation Program with Integrated Circuit Emphasis files**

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








**Simulation Methodology**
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


**Overall Inputs**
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








**Overall Outputs**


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













**Possible failure and its possible fixes**

<img width="512" height="602" alt="image" src="https://github.com/user-attachments/assets/d91fb587-ec4d-48e9-8bb0-d2e14f73fa78" />

## Week2

**PFD (Phase Frequency Detector)**


Compares reference clock and feedback clock and generates up or down signals
3 main cases are present
 
 
Important thing –
A PFD does not explicitly compare:
if(ref_clk > fb_clk)
or
if(ref_clk < fb_clk)
like a digital comparator.
Instead, it measures which clock edge arrives first in time.
 


<img width="940" height="681" alt="image" src="https://github.com/user-attachments/assets/be024f8a-350f-4bc9-bd52-677f2270c2a3" />





So where is the comparison?
The comparison is hidden in the timing.
A PFD is actually a:
Phase Comparator
not a mathematical comparator.
It determines:
Which edge arrived first?
and
How much earlier did it arrive?
by measuring pulse width
















Architecture of phase frequency detector

Commonly uses two ff and one reset gate
 <img width="494" height="690" alt="image" src="https://github.com/user-attachments/assets/9bba137a-e6af-4882-a876-744428b70c80" />

Since creating this at transistor level is going to be very time taking lets use behvorial coding and make a Verilog model of the phase feedback detector


<img width="940" height="244" alt="image" src="https://github.com/user-attachments/assets/f5516b3b-49e4-4964-a72e-decf88f76564" />
 
Running the Verilog file 
iverilog -o pfd_sim pfd.v tb_pfd.v
vvp pfd_sim

 <img width="940" height="341" alt="image" src="https://github.com/user-attachments/assets/764cb4e0-d744-4b16-a295-7151981cca4f" />

Inputs
	REF_CLK 
	FB_CLK 
Outputs
	UP 
	DOWN 
Observation
When the reference clock leads the feedback clock, the PFD generates wider UP pulses than DOWN pulses. The UP pulse width is proportional to the phase difference between the two clocks. These pulses are later converted by the charge pump into a control voltage for the VCO.



















**Charge pump** 

The charge pump takes the up or down signal given  by the phase frequency detector and produces vcntrl signal

UP = 1 → Charge capacitor → Vctrl increases
DOWN = 1 → Discharge capacitor → Vctrl decreases

This vcntrl is used to directly control the VCO
 <img width="700" height="198" alt="image" src="https://github.com/user-attachments/assets/055b1582-7705-4cf2-a2c7-22399327d050" />


When up=1 and down =0 ie slower than required
Then Current injected into capacitor
And hence vcntrl increases

When up=0 and down=1 ie faster than the required op
Then current is removed from the capacitor and hence vcntrl decreases

When up and down is both =0 ie both feedback and reference signals are same then 
No current flow and hence vcntrl remains constant





Making a simplified charge pump

<img width="564" height="315" alt="image" src="https://github.com/user-attachments/assets/5d5fc8f1-5811-449d-b46c-162d986ecbd8" />

 
UP   -> PMOS gate
DOWN -> NMOS gate

 
 

<img width="853" height="763" alt="image" src="https://github.com/user-attachments/assets/fef82f19-40ff-4d9e-ac69-493f314bbc9e" />

<img width="940" height="567" alt="image" src="https://github.com/user-attachments/assets/07fd415f-755e-431a-8119-a9cf36a7e6ba" />

 
<img width="940" height="619" alt="image" src="https://github.com/user-attachments/assets/c72d3f25-cc1e-4eec-bb55-c4d9c4ec24ee" />

However this is not a pll charge pump yet
We not replace V1 and v2 with up and down which will be coming directly from the PFD

Adding an RC loop filter we get 
 
<img width="940" height="404" alt="image" src="https://github.com/user-attachments/assets/d77eb9f6-34fc-4185-9600-f67303661445" />

 <img width="940" height="469" alt="image" src="https://github.com/user-attachments/assets/dc775cc9-43ae-40f1-b634-0d85edddadc9" />


 <img width="765" height="675" alt="image" src="https://github.com/user-attachments/assets/4c40dbfa-8f80-41a0-ae92-beb131d7797c" />

 

<img width="940" height="580" alt="image" src="https://github.com/user-attachments/assets/d8a63638-4d9a-44b2-b833-b65d16ca4d47" />


**Voltage controlled oscillator**

A Voltage Controlled Oscillator (VCO) is a circuit that generates a periodic clock signal whose frequency depends on an input control voltage.
Mathematically:
f_out=f_0+K_VCO V_ctrl

where:
	f_out= output frequency 
	V_ctrl= control voltage from the charge pump + loop filter 
	K_VCO= VCO gain (Hz/V)

Higher control voltage(vcntrl)  → higher oscillation frequency.
 

<img width="458" height="925" alt="image" src="https://github.com/user-attachments/assets/ec7a8ae1-53a2-4f75-aab8-f6143b78afd3" />




 Types of VCOs
LC Oscillator
Uses:
Inductor + Capacitor
Advantages:
	Low phase noise 
	High performance 
Disadvantages:
	Large area 
	Harder to design 
Used in RF PLLs.

Ring Oscillator
Uses:
Odd number of inverters
Advantages:
	Very small area 
	Easy to design 
	Fully CMOS 
Disadvantages:
	Higher phase noise 
Used in many digital PLLs and educational projects.
For your SKY130 PLL project we use:




HOW does the ring oscillator work

Consists of an odd number of inverters
Each inverter toggles the signal as well as introduces a delay.

Hence this causes oscillation



Frequency of Ring Oscillator
For N stages:
f=1/(2Nt_p )

where:
	N = number of inverter stages 
	t_p= delay of each inverter 
Example:
N = 3
tp = 100 ps
f=1/(2×3×100ps)
f=1.67GHz





We control the frequency by

Normal inverter = pmos and nmos so fixed current
Vco inverter -<img width="575" height="516" alt="image" src="https://github.com/user-attachments/assets/0209eaa8-ece9-4ff9-a078-eadff181e9e2" />
   

Low Vctrl
Small current:
Charging slow
Discharging slow
Delay increases:
t_p↑

Frequency decreases.

High Vctrl
More current:
Charging fast
Discharging fast
Delay decreases:
t_p↓

Frequency increases.



Let us try to implement a 3 stage ring oscillator 
 
<img width="606" height="441" alt="image" src="https://github.com/user-attachments/assets/865f31b8-136b-4add-9670-560ac9c866c1" />


Current starved inverter
<img width="366" height="456" alt="image" src="https://github.com/user-attachments/assets/3913d9cd-9dfa-482d-b351-31e1198b0438" />

We add two extra transistors that act as current limiters.
 
Input still goes to:
PMOS_inv gate
NMOS_inv gate
 But vcntrl is controlling the current flowing through the inverter

Vctrl low
NMOS_control weak
↓
Less current available
↓
Output node charges/discharges slowly
↓
Propagation delay increases
↓
Oscillator frequency decreases


Vctrl high

NMOS_control stronger
↓
More current available
↓
Output switches faster
↓
Delay decreases
↓
Frequency increases


Making architecture
PFET:
L = 0.15
W = 1
NFET:
L = 0.15
W = 0.5









Creating a sky130 cmos inverter
 
<img width="940" height="561" alt="image" src="https://github.com/user-attachments/assets/f29ff129-cae8-453d-87f9-54006df8350f" />

Input (vin)
	0 → 1.8 V pulse 
	Period = 10 ns 
	Duty cycle ≈ 50% 
Output (vout)
	Inverted version of vin 
	High ≈ 1.8 V 
	Low ≈ 0 V 
	Small transition delay due to transistor and load capacitance

 
 


<img width="629" height="444" alt="image" src="https://github.com/user-attachments/assets/1612c768-ebc0-4c01-a90f-2e4c4d993f97" />

<img width="940" height="353" alt="image" src="https://github.com/user-attachments/assets/cc2bf25d-1e26-4724-841f-4ed28bb2c258" />




**Drive link for the video for week 4 subission** - https://drive.google.com/file/d/1SsTllgoThCGIDpvPNd34KcbX4ueREr7E/view?usp=sharing




Now creating a current starved inverter
 
 
<img width="434" height="434" alt="image" src="https://github.com/user-attachments/assets/4618506f-b995-4435-9643-f7421f19b3aa" />

<img width="940" height="489" alt="image" src="https://github.com/user-attachments/assets/21cdea60-cd7d-4b1d-9139-c61df4d2337f" />

The current starved inverter
 <img width="940" height="591" alt="image" src="https://github.com/user-attachments/assets/75a464bd-9465-4735-a7c4-696c9d28a117" />

 <img width="940" height="486" alt="image" src="https://github.com/user-attachments/assets/782b7abf-1e11-4597-9c2c-96f0a310650a" />
	

Changing the vcntl values with pmos vcntrl=0v and nmos vcntrl=1.8v
We get
 <img width="940" height="570" alt="image" src="https://github.com/user-attachments/assets/ef3f81e5-bd99-46cc-8bef-cbfc692db110" />
	
	
	
Input (vin):
	Clean 0 → 1.8 V square wave. 
Output (vout):
	Clean inverted waveform. 
	Swings from ~0 V to ~1.8 V. 
	Slightly slower rise/fall because of the current-starving devices and load capacitor. 
Hence the current-starved inverter cell is working correctly now.
	
	


3 stage ring oscillator
 
 
<img width="940" height="541" alt="image" src="https://github.com/user-attachments/assets/22e88402-77a6-45b6-96dd-36802905f107" />


 
From the plots:
	v(n1), v(n2), v(n3) are all oscillating continuously.
<img width="859" height="758" alt="image" src="https://github.com/user-attachments/assets/a4cb59e9-ccd2-4096-86bb-aa72eb912be6" />

	<img width="940" height="535" alt="image" src="https://github.com/user-attachments/assets/7231b552-6c11-4a93-a326-5ca4ad1220d0" />

Plotting all three together we get
<img width="498" height="129" alt="image" src="https://github.com/user-attachments/assets/10d85e23-f18e-4472-a339-879eac147e4e" />

 
**Frequency Divider (/N)**

circuit used to reduce the frequency of an input clock by a fixed integer value, N. In the Phase-Locked Loop (PLL), the divider is placed in the feedback path to divide the high-frequency output of the Voltage-Controlled Oscillator (VCO) before it is compared with the reference clock by the Phase Frequency Detector (PFD). This allows the PLL to generate output frequencies that are integer multiples of the reference frequency while maintaining phase lock.
fVCO=N×fREF

In our PLL project that we're implementing an integer-N PLL, and N = 8 is the divider value.

So the feedback path will be  <img width="498" height="129" alt="image" src="https://github.com/user-attachments/assets/463667b7-080d-4259-98ec-1840c0929903" />

 

What does N = 8 mean?
If your reference clock is f_ref, then when the PLL locks:
f_VCO=N×f_ref

Since N = 8,
f_VCO=8×f_ref

For example:
	Reference = 10 MHz 
	Divider = 8 
	VCO locks at 80 MHz

Divider Architecture
A divide-by-8 frequency divider is implemented by cascading three divide-by-2 stages, since:
2^3=8
Each stage consists of a D flip-flop configured as a toggle flip-flop, where the inverted output is fed back to the D input. Every clock pulse causes the output to toggle, effectively reducing the input frequency by half. Cascading three such stages produces output frequencies of f/2, f/4, and finally f/8, with the f/8signal fed back to the PFD.

<img width="213" height="278" alt="image" src="https://github.com/user-attachments/assets/ec4fc5db-e8f9-4b30-81fe-90137c314702" />
 
Why is it needed?
Without the divider, the PFD would compare the low-frequency reference clock directly with the much higher-frequency VCO output, making it impossible for the PLL to lock. The divider scales the VCO frequency down so that, at lock, the divided feedback clock matches the reference clock in both frequency and phase. This feedback mechanism enables stable frequency synthesis and accurate clock generation.










Since RESET_B is active low:
	Tie it to logic 1 (1.8 V) if you don't want to reset the divider.


Create labels for power net names for the flip flop
 
<img width="646" height="253" alt="image" src="https://github.com/user-attachments/assets/a8ffd56f-cc64-4420-9019-10327085dd8a" />

 <img width="366" height="234" alt="image" src="https://github.com/user-attachments/assets/8bb5fa2d-83e7-445e-97fb-47e0ff0e6b5e" />

These biasing are required for the internal circuitry of the flipflop transistors
<img width="940" height="595" alt="image" src="https://github.com/user-attachments/assets/17e4af4d-fdbf-42bb-8f93-76b7e35c8e0f" />

