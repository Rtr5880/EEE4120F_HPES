// =============================================================================
// EEE4120F Practical 4: StarCore-1, a single-cycle processor in Verilog
// Mokhele Malepe and Morena Mofokeng
//
// File        : GPR.v
// Description : General purpose register file.
//               8 registers (R0 to R7), each 16 bits wide, with two asynchronous
//               read ports and one write port on the rising clock edge.
// =============================================================================

`timescale 1ns / 1ps
`include "../src/Parameter.v"

module GPR (
    input        clk,

    // Write port (synchronous)
    input        reg_write_en,          // Write enable
    input  [2:0] reg_write_dest,        // Destination register
    input  [15:0] reg_write_data,       // Data to write

    // Read port 1 (asynchronous)
    input  [2:0] reg_read_addr_1,       // Source register 1 (RS1)
    output [15:0] reg_read_data_1,

    // Read port 2 (asynchronous)
    input  [2:0] reg_read_addr_2,       // Source register 2 (RS2)
    output [15:0] reg_read_data_2
);

    reg [15:0] reg_array [7:0];

    // All registers start at zero
    integer i;
    initial begin
        for (i = 0; i < 8; i = i + 1)
            reg_array[i] <= 16'd0;
    end

    always @(posedge clk) begin
        if (reg_write_en)
            reg_array[reg_write_dest] <= reg_write_data;
    end

    // Reading a register while it is being written gives the old value until the clock edge
    assign reg_read_data_1 = reg_array[reg_read_addr_1];
    assign reg_read_data_2 = reg_array[reg_read_addr_2];

endmodule
