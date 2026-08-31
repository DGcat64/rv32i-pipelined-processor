`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 05/20/2026 08:10:00 PM
// Design Name: RV32I Immediate Generator Verification Environment
// Module Name: rv32i_imm_gen_tb
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Verifies immediate extraction and sign extension for supported RV32I
// instruction formats. Tests positive and negative immediate values to
// confirm correct bit placement and extension to 32 bits.
//
// Dependencies:
// rv32i_imm_gen.sv
//
// Revision:
// Revision 0.01 - Initial testbench created
//
// Additional Comments:
// Tests representative immediate values before integrating the generator
// with instruction decoding and execute-stage operand selection.
//
//////////////////////////////////////////////////////////////////////////////////


`timescale 1ns / 1ps

module rv32i_imm_gen_tb;

    logic [31:0] instruction;
    logic [31:0] immediate;

    rv32i_imm_gen dut (
        .instruction(instruction),
        .immediate(immediate)
    );

   
    // Instruction encoding helper functions
   

    function automatic [31:0] encode_i(
        input logic signed [31:0] imm,
        input logic        [6:0] opcode
    );
        encode_i = {
            imm[11:0],
            5'd0,       // rs1
            3'b000,     // funct3
            5'd0,       // rd
            opcode
        };
    endfunction

    function automatic [31:0] encode_s(
        input logic signed [31:0] imm,
        input logic        [6:0] opcode
    );
        encode_s = {
            imm[11:5],
            5'd0,       // rs2
            5'd0,       // rs1
            3'b010,     // funct3
            imm[4:0],
            opcode
        };
    endfunction

    function automatic [31:0] encode_b(
        input logic signed [31:0] imm,
        input logic        [6:0] opcode
    );
        encode_b = {
            imm[12],
            imm[10:5],
            5'd0,       // rs2
            5'd0,       // rs1
            3'b000,     // funct3
            imm[4:1],
            imm[11],
            opcode
        };
    endfunction

    function automatic [31:0] encode_u(
        input logic [31:0] imm,
        input logic  [6:0] opcode
    );
        encode_u = {
            imm[31:12],
            5'd0,       // rd
            opcode
        };
    endfunction

    function automatic [31:0] encode_j(
        input logic signed [31:0] imm,
        input logic        [6:0] opcode
    );
        encode_j = {
            imm[20],
            imm[10:1],
            imm[11],
            imm[19:12],
            5'd0,       // rd
            opcode
        };
    endfunction

   
    // Self-checking task
   

    task automatic check_immediate(
        input logic [31:0] instr,
        input logic [31:0] expected,
        input string       test_name
    );
    begin
        instruction = instr;

        #10;

        if (immediate !== expected) begin
            $display(
                "FAIL: %s instruction=%h immediate=%h expected=%h",
                test_name,
                instruction,
                immediate,
                expected
            );
            $fatal;
        end
        else begin
            $display(
                "PASS: %-15s immediate=%h",
                test_name,
                immediate
            );
        end
    end
    endtask

   
    // Tests
   

    initial begin

        // I-type: +100
        check_immediate(
            encode_i(32'sd100, 7'b0010011),
            32'd100,
            "I-type +100"
        );

        // I-type: -20
        check_immediate(
            encode_i(-32'sd20, 7'b0010011),
            -32'sd20,
            "I-type -20"
        );

        // S-type: +64
        check_immediate(
            encode_s(32'sd64, 7'b0100011),
            32'd64,
            "S-type +64"
        );

        // S-type: -32
        check_immediate(
            encode_s(-32'sd32, 7'b0100011),
            -32'sd32,
            "S-type -32"
        );

        // B-type: +16
        check_immediate(
            encode_b(32'sd16, 7'b1100011),
            32'd16,
            "B-type +16"
        );

        // B-type: -16
        check_immediate(
            encode_b(-32'sd16, 7'b1100011),
            -32'sd16,
            "B-type -16"
        );

        // U-type
        check_immediate(
            encode_u(32'h1234_5000, 7'b0110111),
            32'h1234_5000,
            "U-type"
        );

        // J-type: +256
        check_immediate(
            encode_j(32'sd256, 7'b1101111),
            32'd256,
            "J-type +256"
        );

        // J-type: -256
        check_immediate(
            encode_j(-32'sd256, 7'b1101111),
            -32'sd256,
            "J-type -256"
        );

        // Unsupported opcode should generate zero
        check_immediate(
            32'h0000_0033,
            32'd0,
            "R-type"
        );

        $display("");
        $display("");
        $display(" ALL IMMEDIATE GENERATOR TESTS PASSED");
        $display("");

        $finish;
    end

endmodule
