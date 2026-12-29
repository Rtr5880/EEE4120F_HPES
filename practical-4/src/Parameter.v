// =============================================================================
// EEE4120F Practical 4: StarCore-1, a single-cycle processor in Verilog
// Mokhele Malepe and Morena Mofokeng
//
// File        : Parameter.v
// Description : Settings shared by every module.
// =============================================================================

`ifndef PARAMETER_H_
`define PARAMETER_H_

// Memory dimensions
`define COL     16          // Data and instruction word width (bits)
`define ROW_I   16          // Instruction memory depth (words)
`define ROW_D    8          // Data memory depth (words)

// Files, relative to the test folder that the simulations run from
`define PROG_FILE  "../test/test.prog"
`define DATA_FILE  "../test/test.data"

// Length of the full processor simulation.
// The clock period is 10 ns, so 640 ns is 64 cycles.
`define SIM_TIME  #640

`endif  // PARAMETER_H_
