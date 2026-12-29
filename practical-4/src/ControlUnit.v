// =============================================================================
// EEE4120F Practical 4: StarCore-1, a single-cycle processor in Verilog
// Mokhele Malepe and Morena Mofokeng
//
// File        : ControlUnit.v
// Description : Main control unit.
//               Turns the 4-bit opcode into the control signals for the datapath.
//               Purely combinational.
// =============================================================================

`timescale 1ns / 1ps
`include "../src/Parameter.v"

module ControlUnit (
    input  [3:0] opcode,        // Instruction opcode, bits [15:12]

    // ALU control
    output reg [1:0] alu_op,    // 10 = memory access, 01 = branch, 00 = R-type

    // PC control
    output reg       jump,      // Select the jump target
    output reg       beq,       // Enable branch-on-equal
    output reg       bne,       // Enable branch-on-not-equal

    // Memory control
    output reg       mem_read,  // Enable data memory read
    output reg       mem_write, // Enable data memory write

    // Datapath multiplexer selects
    output reg       alu_src,   // 0 = register RS2; 1 = sign-extended immediate
    output reg       reg_dst,   // 0 = instr[8:6] (I-type); 1 = instr[5:3] (R-type)
    output reg       mem_to_reg,// 0 = ALU result; 1 = data memory (for LD)
    output reg       reg_write  // Enable register file write
);

    // Opcode | Instr    | RegDst | ALUSrc | MemToReg | RegWrite | MemRd | MemWr | Branch | ALUOp | Jump
    // -------+----------+--------+--------+----------+----------+-------+-------+--------+-------+-----
    // 0000   | LD       |   0    |   1    |    1     |    1     |   1   |   0   |   0    |  10   |  0
    // 0001   | ST       |   0    |   1    |    0     |    0     |   0   |   1   |   0    |  10   |  0
    // 0010 to| R-type   |   1    |   0    |    0     |    1     |   0   |   0   |   0    |  00   |  0
    // 1001   | ADD-SLT  |        |        |          |          |       |       |        |       |
    // 1010   | Reserved |   0    |   0    |    0     |    0     |   0   |   0   |   0    |  00   |  0
    // 1011   | BEQ      |   0    |   0    |    0     |    0     |   0   |   0   |   1    |  01   |  0
    // 1100   | BNE      |   0    |   0    |    0     |    0     |   0   |   0   |   1    |  01   |  0
    // 1101   | JMP      |   0    |   0    |    0     |    0     |   0   |   0   |   0    |  00   |  1

    always @(*) begin
        // Safe defaults: no writes, no branches, no jumps
        reg_dst    = 1'b0;
        alu_src    = 1'b0;
        mem_to_reg = 1'b0;
        reg_write  = 1'b0;
        mem_read   = 1'b0;
        mem_write  = 1'b0;
        beq        = 1'b0;
        bne        = 1'b0;
        alu_op     = 2'b00;
        jump       = 1'b0;

        case (opcode)
            4'b0000: begin  // LD
                alu_src    = 1'b1;
                mem_to_reg = 1'b1;
                reg_write  = 1'b1;
                mem_read   = 1'b1;
                alu_op     = 2'b10;
            end

            4'b0001: begin  // ST
                alu_src    = 1'b1;
                mem_write  = 1'b1;
                alu_op     = 2'b10;
            end

            4'b0010, 4'b0011, 4'b0100, 4'b0101,
            4'b0110, 4'b0111, 4'b1000, 4'b1001: begin  // R-type
                reg_dst    = 1'b1;
                reg_write  = 1'b1;
                alu_op     = 2'b00;
            end

            4'b1010: begin  // Reserved: does nothing
            end

            4'b1011: begin  // BEQ
                beq        = 1'b1;
                alu_op     = 2'b01;
            end

            4'b1100: begin  // BNE
                bne        = 1'b1;
                alu_op     = 2'b01;
            end

            4'b1101: begin  // JMP
                jump       = 1'b1;
                alu_op     = 2'b00;
            end

            default: begin  // Undefined: does nothing
            end
        endcase
    end

endmodule
