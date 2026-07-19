# UART IP Core

A parameterized, full-duplex UART transceiver IP core written in Verilog, featuring independent TX/RX finite state machines and dedicated per-direction baud-rate generators.

## Overview

This project implements a UART as a reusable hardware IP core, designed to communicate with a PC, microcontroller, or another FPGA over standard TX/RX serial lines.

## Features

- Full-duplex operation with independent TX and RX finite state machines
- Configurable clock frequency and baud rate via Verilog parameters
- Standard 8N1 framing (1 start bit, 8 data bits, no parity, 1 stop bit)
- Dedicated baud-rate generator per direction
- Framing-error detection on the receive path
- Self-checking Verilog testbench with internal loopback verification

## Architecture


## Module Descriptions

| Module | Description |
|---|---|
| `baud_generator.v` | Generates a periodic `baud_tick` pulse at the configured baud rate. |
| `UART_TX.v` | Transmitter FSM. Shifts an 8-bit input byte out, LSB-first, framed with start/stop bits. |
| `UART_RX.v` | Receiver FSM. Detects the start bit, samples 8 data bits, checks the stop bit, and flags framing errors. |
| `top_module.v` | Instantiates and wires together the baud generators, TX, and RX into a complete IP core. |
| `UART_tb.v` | Self-checking testbench with internal TX-to-RX loopback across multiple test byte values. |

## Parameters

Configurable in `baud_generator.v`:

| Parameter | Default | Description |
|---|---|---|
| `clk_freq` | 50,000,000 | System clock frequency in Hz |
| `baudrate` | 9600 | Target baud rate |

## Simulation

Verified in Vivado using behavioral simulation with an internal loopback testbench, which transmits a sequence of test bytes, loops TX back into RX, and automatically compares the received byte against the transmitted byte.

To run:
1. Add all `.v` files under Design Sources in Vivado, with `UART_tb.v` as a Simulation Source
2. Set `UART_tb` as the simulation top
3. Run Behavioral Simulation
4. In the Tcl console, run: `run 6ms`


## Tools
- Verilog (RTL)
- Xilinx Vivado (simulation)
