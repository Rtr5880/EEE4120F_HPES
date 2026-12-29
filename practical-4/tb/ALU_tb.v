// =============================================================================
// EEE4120F Practical 4: StarCore-1 processor
// File        : ALU_tb.v
// Description : Testbench for the ALU module.
//               Applies all 8 operations with multiple input pairs and checks
//               both the result output and the zero flag.
//               Produces automated PASS/FAIL output and a waveform dump.
//
// Run: make alu
// =============================================================================

`timescale 1ns / 1ps
`include "../src/Parameter.v"

module ALU_tb;

    // -------------------------------------------------------------------------
    // DUT port connections
    // Inputs to the DUT are declared as reg (so the testbench can drive them).
    // Outputs from the DUT are declared as wire (driven by the DUT).
    // -------------------------------------------------------------------------
    reg  [15:0] a;
    reg  [15:0] b;
    reg  [ 2:0] alu_control;
    wire [15:0] result;
    wire        zero;

    // -------------------------------------------------------------------------
    // DUT instantiation — named port connections
    // -------------------------------------------------------------------------
    ALU uut (
        .a           (a),
        .b           (b),
        .alu_control (alu_control),
        .result      (result),
        .zero        (zero)
    );

    // -------------------------------------------------------------------------
    // Waveform dump — always include this block
    // -------------------------------------------------------------------------
    initial begin
        $dumpfile("../waves/alu_tb.vcd");
        $dumpvars(0, ALU_tb);
    end

    // -------------------------------------------------------------------------
    // Failure counter
    // -------------------------------------------------------------------------
    integer fail_count;
    integer test_id;

    initial begin
        fail_count = 0;
        test_id    = 1;
    end

    // -------------------------------------------------------------------------
    // Reusable check task
    // Compares 'got' against 'expected' and prints PASS or FAIL.
    // Increments fail_count on mismatch.
    // -------------------------------------------------------------------------
    task check_result;
        input [15:0] got;
        input [15:0] expected;
        input [63:0] id;        // test number for display
        begin
            if (got !== expected) begin
                $display("FAIL [T%0d]: result = %0d (0x%h), expected = %0d (0x%h)",
                         id, got, got, expected, expected);
                fail_count = fail_count + 1;
            end else begin
                $display("PASS [T%0d]: result = %0d (0x%h)", id, got, got);
            end
        end
    endtask

    task check_zero;
        input got;
        input expected;
        input [63:0] id;
        begin
            if (got !== expected) begin
                $display("FAIL [T%0d] zero flag: got = %b, expected = %b", id, got, expected);
                fail_count = fail_count + 1;
            end else begin
                $display("PASS [T%0d] zero flag = %b", id, got);
            end
        end
    endtask

    // =========================================================================
    // STIMULUS AND CHECKING
    // =========================================================================
    initial begin
        $display("=== ALU Testbench ===");
        $display("--- ADD (alu_control = 3'b000) ---");

        // Test 1: 10 + 5 = 15
        a = 16'd10; b = 16'd5; alu_control = 3'b000; #10;
        check_result(result, 16'd15, test_id); test_id = test_id + 1;

        // Test 2: 0xFFFF + 1 = 0 (overflow wrap)
        a = 16'hFFFF; b = 16'd1; alu_control = 3'b000; #10;
        check_result(result, 16'd0, test_id); test_id = test_id + 1;

        // Test 3: 0 + 0 = 0 (zero flag)
        a = 16'd0; b = 16'd0; alu_control = 3'b000; #10;
        check_result(result, 16'd0, test_id); test_id = test_id + 1;

        $display("--- SUB (alu_control = 3'b001) ---");

        // Test 4: 20 - 7 = 13
        a = 16'd20; b = 16'd7; alu_control = 3'b001; #10;
        check_result(result, 16'd13, test_id); test_id = test_id + 1;

        // Test 5: 7 - 7 = 0 (zero flag)
        a = 16'd7; b = 16'd7; alu_control = 3'b001; #10;
        check_result(result, 16'd0, test_id); test_id = test_id + 1;

        // Test 6: 5 - 10 = -5 (unsigned wrap to 65531)
        a = 16'd5; b = 16'd10; alu_control = 3'b001; #10;
        check_result(result, 16'd65531, test_id); test_id = test_id + 1;

        $display("--- INV / NOT (alu_control = 3'b010) ---");

        // Test 7: ~0x0000 = 0xFFFF
        a = 16'h0000; b = 16'd0; alu_control = 3'b010; #10;
        check_result(result, 16'hFFFF, test_id); test_id = test_id + 1;

        // Test 8: ~0xFFFF = 0x0000 (zero flag)
        a = 16'hFFFF; b = 16'd0; alu_control = 3'b010; #10;
        check_result(result, 16'h0000, test_id); test_id = test_id + 1;

        // Test 9: ~0xA5A5 = 0x5A5A
        a = 16'hA5A5; b = 16'd0; alu_control = 3'b010; #10;
        check_result(result, 16'h5A5A, test_id); test_id = test_id + 1;

        $display("--- SHL (alu_control = 3'b011) ---");

        // Test 10: 1 << 4 = 16
        a = 16'd1; b = 16'd4; alu_control = 3'b011; #10;
        check_result(result, 16'd16, test_id); test_id = test_id + 1;

        // Test 11: 3 << 2 = 12
        a = 16'd3; b = 16'd2; alu_control = 3'b011; #10;
        check_result(result, 16'd12, test_id); test_id = test_id + 1;

        // Test 12: 0xFFFF << 8 = 0xFF00 (bits shift out)
        a = 16'hFFFF; b = 16'd8; alu_control = 3'b011; #10;
        check_result(result, 16'hFF00, test_id); test_id = test_id + 1;

        $display("--- SHR (alu_control = 3'b100) ---");

        // Test 13: 0x0080 >> 4 = 0x0008
        a = 16'h0080; b = 16'd4; alu_control = 3'b100; #10;
        check_result(result, 16'h0008, test_id); test_id = test_id + 1;

        // Test 14: 0xFFFF >> 8 = 0x00FF
        a = 16'hFFFF; b = 16'd8; alu_control = 3'b100; #10;
        check_result(result, 16'h00FF, test_id); test_id = test_id + 1;

        // Test 15: 1 >> 1 = 0 (zero flag)
        a = 16'd1; b = 16'd1; alu_control = 3'b100; #10;
        check_result(result, 16'd0, test_id); test_id = test_id + 1;

        $display("--- AND (alu_control = 3'b101) ---");

        // Test 16: 0xFFFF & 0x0F0F = 0x0F0F
        a = 16'hFFFF; b = 16'h0F0F; alu_control = 3'b101; #10;
        check_result(result, 16'h0F0F, test_id); test_id = test_id + 1;

        // Test 17: 0xAAAA & 0x5555 = 0x0000 (zero flag)
        a = 16'hAAAA; b = 16'h5555; alu_control = 3'b101; #10;
        check_result(result, 16'd0, test_id); test_id = test_id + 1;

        // Test 18: 0 & 0x1234 = 0
        a = 16'd0; b = 16'h1234; alu_control = 3'b101; #10;
        check_result(result, 16'd0, test_id); test_id = test_id + 1;

        $display("--- OR (alu_control = 3'b110) ---");

        // Test 19: 0x0F0F | 0xF0F0 = 0xFFFF
        a = 16'h0F0F; b = 16'hF0F0; alu_control = 3'b110; #10;
        check_result(result, 16'hFFFF, test_id); test_id = test_id + 1;

        // Test 20: 0xAAAA | 0x5555 = 0xFFFF
        a = 16'hAAAA; b = 16'h5555; alu_control = 3'b110; #10;
        check_result(result, 16'hFFFF, test_id); test_id = test_id + 1;

        // Test 21: 0 | 0xBEEF = 0xBEEF
        a = 16'd0; b = 16'hBEEF; alu_control = 3'b110; #10;
        check_result(result, 16'hBEEF, test_id); test_id = test_id + 1;

        $display("--- SLT (alu_control = 3'b111) ---");

        // Test 22: 5 < 10 → 1
        a = 16'd5; b = 16'd10; alu_control = 3'b111; #10;
        check_result(result, 16'd1, test_id); test_id = test_id + 1;

        // Test 23: 10 < 5 → 0
        a = 16'd10; b = 16'd5; alu_control = 3'b111; #10;
        check_result(result, 16'd0, test_id); test_id = test_id + 1;

        // Test 24: 10 == 10 → 0
        a = 16'd10; b = 16'd10; alu_control = 3'b111; #10;
        check_result(result, 16'd0, test_id); test_id = test_id + 1;

        $display("--- Zero flag edge cases ---");

        // Test 25: SUB with a == b (already tested in SUB test 5, but we also check zero flag explicitly)
        a = 16'd7; b = 16'd7; alu_control = 3'b001; #10;
        check_zero(zero, 1'b1, 25); test_id = test_id + 1;

        // Test 26: INV of 0xFFFF gives 0 → zero flag should be 1
        a = 16'hFFFF; b = 16'd0; alu_control = 3'b010; #10;
        check_zero(zero, 1'b1, 26); test_id = test_id + 1;

        // Test 27: Non-zero result → zero flag 0
        a = 16'd10; b = 16'd5; alu_control = 3'b000; #10;
        check_zero(zero, 1'b0, 27); test_id = test_id + 1;

        // -----------------------------------------------------------------------
        // Summary
        // -----------------------------------------------------------------------
        $display("");
        if (fail_count == 0)
            $display("=== ALL %0d TESTS PASSED ===", test_id - 1);
        else
            $display("=== %0d / %0d TESTS FAILED ===", fail_count, test_id - 1);

        $finish;
    end

endmodule
