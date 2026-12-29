// =============================================================================
// EEE4120F Practical 4: StarCore-1, a single-cycle processor in Verilog
// Mokhele Malepe and Morena Mofokeng
//
// File        : ALU_Control.v
// Description : ALU control unit.
//               Turns the 2-bit ALUOp signal and the 4-bit opcode into the 3-bit
//               signal that selects the ALU operation. Purely combinational.
// =============================================================================

`timescale 1ns / 1ps
`include "../src/Parameter.v"

module ALU_Control (
    input  [1:0] ALUOp,         // From ControlUnit:
                                //   2'b10 = memory access (always ADD, for the address)
                                //   2'b01 = branch        (always SUB, for the comparison)
                                //   2'b00 = R-type        (decoded from the opcode)
    input  [3:0] Opcode,        // Instruction opcode, bits [15:12]
    output reg [2:0] ALU_Cnt    // To the ALU's alu_control input
);

    wire [5:0] control_in;
    assign control_in = {ALUOp, Opcode};

    // The x bits in each pattern match any value
    always @(*) begin
        casex (control_in)
            6'b10xxxx: ALU_Cnt = 3'b000;    // LD and ST  -> ADD
            6'b01xxxx: ALU_Cnt = 3'b001;    // BEQ and BNE -> SUB
            6'b000010: ALU_Cnt = 3'b000;    // ADD
            6'b000011: ALU_Cnt = 3'b001;    // SUB
            6'b000100: ALU_Cnt = 3'b010;    // INV
            6'b000101: ALU_Cnt = 3'b011;    // SHL
            6'b000110: ALU_Cnt = 3'b100;    // SHR
            6'b000111: ALU_Cnt = 3'b101;    // AND
            6'b001000: ALU_Cnt = 3'b110;    // OR
            6'b001001: ALU_Cnt = 3'b111;    // SLT
            default:   ALU_Cnt = 3'b000;    // Reserved or undefined -> ADD (safe)
        endcase
    end

endmodule
