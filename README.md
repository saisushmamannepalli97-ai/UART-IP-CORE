# Universal Asynchronous Receiver Transmitter (UART) IP CORE
Verilog-based UART Transmitter and Receiver IP Core designed and verified using Xilinx Vivado 2016.2.

# UART IP Core – Verilog Implementation

## 1. Project Overview

This project implements a Universal Asynchronous Receiver Transmitter (UART) IP Core using Verilog HDL.

The design includes an independent UART Transmitter, UART Receiver, Baud Generator, and Top-Level Integration Module.

The project was developed and verified using **Xilinx Vivado 2016.2**.

## 2. Target Device and Tools

| Parameter       | Details              |
| --------------- | -------------------- |
| FPGA Family     | Artix-7              |
| Target Part     | `xc7a35tcpg236-1`    |
| HDL             | Verilog              |
| Design Tool     | Xilinx Vivado 2016.2 |
| Simulation Tool | Vivado XSim          |
| Clock Frequency | 100 MHz              |
| Baud Rate       | 9600 bps             |
| Data Width      | 8 bits               |

## 3. UART Architecture

The UART IP Core consists of four main modules:

- **Baud Generator:** Generates baud timing ticks for UART transmission.
- **UART Transmitter:** Converts parallel data into serial data.
- **UART Receiver:** Converts incoming serial data into parallel data.
- **UART Top Module:** Integrates the transmitter, receiver, and baud generator.

## 4. UART Frame Format

The design uses the standard 8N1 UART frame format.

- 1 Start Bit
- 8 Data Bits (LSB first)
- No Parity Bit
- 1 Stop Bit

## 5. Verification and Simulation

The following simulations were successfully completed:

- Baud Generator timing verification.
- UART Transmitter standalone verification.
- UART Receiver standalone verification.
- UART TX-to-RX loopback verification.

### Loopback Test Result

| Parameter           | Result  |
| ------------------- | ------- |
| Transmitted Data    | `8'hA5` |
| Received Data       | `8'hA5` |
| Verification Status | PASS    |

**Simulation Console Output:**

```text
UART LOOPBACK TEST PASSED
TX DATA = a5
RX DATA = a5
```

## 6. FPGA Resource Utilization

The following resources were reported after implementation:

| Resource        | Utilization |
| --------------- | ----------: |
| Slice LUTs      |         106 |
| Slice Registers |         106 |
| Slices          |          54 |
| Bonded IOB      |          25 |
| BUFGCTRL        |           1 |
| BRAM            |           0 |
| DSP             |           0 |

## 7. Synthesis and Implementation

- RTL synthesis completed successfully.
- FPGA implementation completed successfully.
- Resource utilization report generated and reviewed.

**Note:** Timing constraint analysis was not performed due to software-related issues in the development environment.

## 8. Project Files

| File               | Description             |
| ------------------ | ----------------------- |
| `baud_generator.v` | Baud tick generation    |
| `uart_tx.v`        | UART transmitter        |
| `uart_rx.v`        | UART receiver           |
| `uart_top.v`       | Top-level integration   |
| `tb_uart_top.v`    | UART loopback testbench |

## 9. Project Status

- [x] Baud Generator verification
- [x] UART TX verification
- [x] UART RX verification
- [x] UART Loopback verification
- [x] RTL synthesis
- [x] FPGA implementation
- [x] Resource utilization analysis
- [x] IP packaging

## 10. Future Improvements

- Configurable baud rate.
- Configurable data width.
- Parity generation and checking.
- FIFO-based data buffering.
- AXI4-Lite interface integration.

## Author

**Sai Sushma**
