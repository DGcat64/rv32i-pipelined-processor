`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 05/25/2026 08:15:00 am
// Design Name: RV32I Arithmetic Logic Unit Verification Environment
// Module Name: rv32i_alu_tb
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Exercises the arithmetic logic unit across the supported operations.
// Tests representative operand combinations, comparison behavior, shifts,
// logical operations, and arithmetic results.
//
// Dependencies:
// rv32i_alu.sv
//
// Revision:
// Revision 0.01 - Initial testbench created
//
// Additional Comments:
// Standalone ALU verification completed before integration with processor
// control and execute-stage logic.
//
//////////////////////////////////////////////////////////////////////////////////


module rv32i_alu_tb;

    logic [31:0] a;
    logic [31:0] b;
    logic [3:0]  alu_control;
    logic [31:0] result;
    logic        zero;

    // ALU control codes
    localparam ALU_ADD  = 4'b0000;
    localparam ALU_SUB  = 4'b0001;
    localparam ALU_AND  = 4'b0010;
    localparam ALU_OR   = 4'b0011;
    localparam ALU_XOR  = 4'b0100;
    localparam ALU_SLL  = 4'b0101;
    localparam ALU_SRL  = 4'b0110;
    localparam ALU_SRA  = 4'b0111;
    localparam ALU_SLT  = 4'b1000;
    localparam ALU_SLTU = 4'b1001;

    rv32i_alu dut (
        .a(a),
        .b(b),
        .alu_control(alu_control),
        .result(result),
        .zero(zero)
    );

    task automatic check_result(
        input [3:0] control,
        input [31:0] input_a,
        input [31:0] input_b,
        input [31:0] expected
    );
    begin
        alu_control = control;
        a = input_a;
        b = input_b;

        #10;

        if (result !== expected) begin
            $display("FAIL: control=%b a=%h b=%h result=%h expected=%h",
                     control, a, b, result, expected);
            $fatal;
        end
        else begin
            $display("PASS: control=%b a=%h b=%h result=%h",
                     control, a, b, result);
        end
    end
    endtask

    initial begin

        // ADD
        check_result(ALU_ADD, 32'd10, 32'd5, 32'd15);

        // SUB
        check_result(ALU_SUB, 32'd10, 32'd5, 32'd5);

        // AND
        check_result(
            ALU_AND,
            32'hF0F0_F0F0,
            32'h0F0F_F0F0,
            32'h0000_F0F0
        );

        // OR
        check_result(
            ALU_OR,
            32'hF000_0000,
            32'h0F00_0000,
            32'hFF00_0000
        );

        // XOR
        check_result(
            ALU_XOR,
            32'hAAAA_AAAA,
            32'hFFFF_0000,
            32'h5555_AAAA
        );

        // Shift left logical
        check_result(ALU_SLL, 32'd1, 32'd4, 32'd16);

        // Shift right logical
        check_result(ALU_SRL, 32'h8000_0000, 32'd1, 32'h4000_0000);

        // Shift right arithmetic
        check_result(ALU_SRA, 32'h8000_0000, 32'd1, 32'hC000_0000);

        // Signed less-than: -1 < 1
        check_result(ALU_SLT, 32'hFFFF_FFFF, 32'd1, 32'd1);

        // Unsigned less-than:
        // 0xFFFFFFFF is greater than 1 when interpreted unsigned
        check_result(ALU_SLTU, 32'hFFFF_FFFF, 32'd1, 32'd0);

        // Test zero flag
        alu_control = ALU_SUB;
        a = 32'd5;
        b = 32'd5;

        #10;

        if (result !== 32'd0 || zero !== 1'b1) begin
            $display("FAIL: zero flag test");
            $fatal;
        end

        $display("");
        $display("");
        $display(" ALL ALU TESTS PASSED");              //first test of ALU
        $display("");

        $finish;
    end

endmodule