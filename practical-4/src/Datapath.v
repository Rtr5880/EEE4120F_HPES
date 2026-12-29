// =============================================================================
// EEE4120F Practical 4: StarCore-1, a single-cycle processor in Verilog
// Mokhele Malepe and Morena Mofokeng
//
// File        : Datapath.v
// Description : StarCore-1 datapath.
//               Connects the memories, registers and ALU, and works out the address
//               of the next instruction. The control signals come from ControlUnit.
// =============================================================================

`timescale 1ns / 1ps
`include "../src/Parameter.v"

module Datapath (
    input        clk,

    // Control signals from ControlUnit
    input        jump,          // Select the jump target
    input        beq,           // Enable branch-on-equal
    input        bne,           // Enable branch-on-not-equal
    input        mem_read,      // Enable data memory read
    input        mem_write,     // Enable data memory write
    input        alu_src,       // 0 = RS2; 1 = sign-extended immediate
    input        reg_dst,       // 0 = instr[8:6] (I-type); 1 = instr[5:3] (R-type)
    input        mem_to_reg,    // 0 = ALU result; 1 = memory read data
    input        reg_write,     // Enable register file write
    input  [1:0] alu_op,        // ALU operation class for ALU_Control

    // Output to ControlUnit
    output [3:0] opcode         // Instruction opcode, bits [15:12]
);

    // Program counter
    reg  [15:0] pc_current;             // Address of the current instruction
    wire [15:0] pc_next;                // Address of the next instruction
    wire [15:0] pc2;                    // PC + 2 (next address in sequence)

    // Instruction fetch
    wire [15:0] instr;

    // Register file
    wire [2:0]  reg_write_dest;
    wire [15:0] reg_write_data;
    wire [2:0]  reg_read_addr_1;
    wire [2:0]  reg_read_addr_2;
    wire [15:0] reg_read_data_1;
    wire [15:0] reg_read_data_2;

    // Immediate
    wire [15:0] ext_im;                 // 6-bit immediate, sign-extended to 16 bits

    // ALU
    wire [15:0] alu_operand_b;
    wire [2:0]  alu_control;
    wire [15:0] alu_result;
    wire        zero_flag;

    // Branches and jumps
    wire [15:0] pc_branch;              // Branch target
    wire        beq_taken;
    wire        bne_taken;
    wire [15:0] pc_after_branch;
    wire [12:0] jump_target;            // 12-bit offset with a 0 added
    wire [15:0] pc_jump;                // Full jump address

    // Data memory
    wire [15:0] mem_read_data;

    // 1. Program counter
    initial begin
        pc_current <= 16'd0;
    end

    always @(posedge clk) begin
        pc_current <= pc_next;
    end

    assign pc2 = pc_current + 16'd2;

    // 2. Instruction memory
    InstructionMemory im (
        .pc          (pc_current),
        .instruction (instr)
    );

    assign opcode = instr[15:12];

    // 3. Register file
    assign reg_write_dest  = reg_dst ? instr[5:3] : instr[8:6];
    assign reg_read_addr_1 = instr[11:9];  // RS1
    assign reg_read_addr_2 = instr[8:6];   // RS2

    GPR reg_file (
        .clk              (clk),
        .reg_write_en     (reg_write),
        .reg_write_dest   (reg_write_dest),
        .reg_write_data   (reg_write_data),
        .reg_read_addr_1  (reg_read_addr_1),
        .reg_read_data_1  (reg_read_data_1),
        .reg_read_addr_2  (reg_read_addr_2),
        .reg_read_data_2  (reg_read_data_2)
    );

    // 4. Immediate: copy the sign bit into the upper 10 bits
    assign ext_im = { {10{instr[5]}}, instr[5:0] };

    // 5. ALU
    assign alu_operand_b = alu_src ? ext_im : reg_read_data_2;

    ALU_Control alu_ctrl (
        .ALUOp   (alu_op),
        .Opcode  (instr[15:12]),
        .ALU_Cnt (alu_control)
    );

    ALU alu_unit (
        .a           (reg_read_data_1),
        .b           (alu_operand_b),
        .alu_control (alu_control),
        .result      (alu_result),
        .zero        (zero_flag)
    );

    // 6. Next instruction address
    assign pc_branch       = pc2 + {ext_im[14:0], 1'b0};    // Offset counts instructions, so double it
    assign beq_taken       = beq & zero_flag;
    assign bne_taken       = bne & ~zero_flag;
    assign pc_after_branch = (beq_taken | bne_taken) ? pc_branch : pc2;
    assign jump_target     = {instr[11:0], 1'b0};
    assign pc_jump         = {pc2[15:13], jump_target};     // Jumps stay in the same 8 KB region
    assign pc_next         = jump ? pc_jump : pc_after_branch;

    // 7. Data memory
    DataMemory dm (
        .clk             (clk),
        .mem_access_addr (alu_result),
        .mem_write_data  (reg_read_data_2),
        .mem_write_en    (mem_write),
        .mem_read        (mem_read),
        .mem_read_data   (mem_read_data)
    );

    // 8. Write-back
    assign reg_write_data = mem_to_reg ? mem_read_data : alu_result;

endmodule
