// =============================================================================
// EEE4120F Practical 4: StarCore-1, a single-cycle processor in Verilog
// Mokhele Malepe and Morena Mofokeng
//
// File        : ALU.v
// Description : 16-bit Arithmetic and Logic Unit (ALU).
//               Purely combinational, with no clock and no internal state.
// =============================================================================

`timescale 1ns / 1ps
`include "../src/Parameter.v"

module ALU (
    input  [15:0] a,            // Operand A, from GPR read port 1
    input  [15:0] b,            // Operand B, from the ALUSrc multiplexer
    input  [ 2:0] alu_control,  // Operation select, from ALU_Control
    output reg [15:0] result,   // Computed result
    output         zero         // 1 when the result is 0
);

    assign zero = (result == 16'd0);

    always @(*) begin
        case (alu_control)
            3'b000:  result = a + b;                      // ADD
            3'b001:  result = a - b;                      // SUB
            3'b010:  result = ~a;                         // INV (b is ignored)
            3'b011:  result = a << b[3:0];                // SHL
            3'b100:  result = a >> b[3:0];                // SHR
            3'b101:  result = a & b;                      // AND
            3'b110:  result = a | b;                      // OR
            3'b111:  result = (a < b) ? 16'd1 : 16'd0;    // SLT (unsigned)
            default: result = a + b;                      // Safe fallback
        endcase
    end

endmodule
