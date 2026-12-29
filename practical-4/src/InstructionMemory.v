// =============================================================================
// EEE4120F Practical 4: StarCore-1, a single-cycle processor in Verilog
// Mokhele Malepe and Morena Mofokeng
//
// File        : InstructionMemory.v
// Description : Instruction memory (ROM), 16 words of 16 bits.
//               Loaded from test/test.prog when the simulation starts.
//               Purely combinational: the output changes as soon as the PC does.
// =============================================================================

`timescale 1ns / 1ps
`include "../src/Parameter.v"

module InstructionMemory (
    input  [15:0] pc,           // Program counter (byte address)
    output [15:0] instruction   // Fetched instruction
);

    reg [`COL-1:0] memory [`ROW_I-1:0];

    // Each instruction is 2 bytes, so the lowest bit of the PC is dropped:
    //   PC = 0 -> word 0, PC = 2 -> word 1, PC = 4 -> word 2, and so on
    wire [3:0] rom_addr = pc[4:1];

    // One 16-bit binary value per line. The program can use words 0 to 14.
    initial begin
        $readmemb(`PROG_FILE, memory, 0, 14);
    end

    assign instruction = memory[rom_addr];

endmodule
