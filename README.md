# OTDR-TDC-RTL
This project presents the design and implementation of a high-resolution FPGA-based Timeto-
Digital Converter (TDC) system integrated with an Infinite backscatter Photon-Counting
Optical Time Domain Reflectometry (IB-PC-OTDR) setup. The primary motivation behind
this work stems from the growing need for accurate fault localization and characterization in
long-haul optical fibers using non-invasive techniques. IB-PC-OTDR leverages the sensitivity
of single-photon detectors and time-resolved measurements to extract spatial information from
backscattered photons, providing significant advantages in resolution and dynamic range over
conventional OTDR methods.
The core contribution of this project lies in developing a custom TDC architecture on a Xilinx
ZCU102 FPGA platform, which timestamps photon arrival signals with both coarse (clock
cycle count) and fine (sub-cycle interpolation using carry chains) time resolution. The system
is capable of detecting photon pulses, generating 32-bit timestamps, and streaming them over
an AXI-Stream interface into the processor memory. The captured timestamps are further
processed in a Vitis-based bare-metal application, which calculates the distance of scattering
points within the fiber based on the round-trip time of light and prints them via UART for
analysis.
