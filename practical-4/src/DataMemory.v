// =============================================================================
// EEE4120F Practical 4: StarCore-1, a single-cycle processor in Verilog
// Mokhele Malepe and Morena Mofokeng
//
// File        : DataMemory.v
// Description : Data memory (RAM), 8 words of 16 bits.
//               Loaded from test/test.data when the simulation starts.
//               Writes happen on the rising clock edge. Reads are combinational.
// =============================================================================

`timescale 1ns / 1ps
`include "../src/Parameter.v"

module DataMemory (
    input        clk,

    // Address, used for both reads and writes
    input  [15:0] mem_access_addr,  // Word address; only the lowest 3 bits are used

    // Write port
    input  [15:0] mem_write_data,   // Data to store
    input        mem_write_en,      // 1 = write on the next rising clock edge

    // Read port
    input        mem_read,          // 1 = read
    output [15:0] mem_read_data     // 0 when mem_read is 0
);

    reg [`COL-1:0] memory [`ROW_D-1:0];

    wire [2:0] ram_addr = mem_access_addr[2:0];

    // One 16-bit binary value per line, 8 lines in total
    initial begin
        $readmemb(`DATA_FILE, memory, 0, 7);
    end

    always @(posedge clk) begin
        if (mem_write_en)
            memory[ram_addr] <= mem_write_data;
    end

    assign mem_read_data = mem_read ? memory[ram_addr] : 16'd0;

endmodule
