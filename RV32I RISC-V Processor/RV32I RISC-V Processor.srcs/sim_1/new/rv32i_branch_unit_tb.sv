`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 05/31/2026 08:36:19 PM
// Design Name: RV32I Branch Unit Verification Environment
// Module Name: rv32i_branch_unit_tb
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Verifies conditional branch decisions for BEQ, BNE, BLT, BGE, BLTU,
// and BGEU. Includes equality cases along with signed and unsigned comparison
// conditions used by RV32I branch instructions.
//
// Dependencies:
// rv32i_branch_unit.sv
//
// Revision:
// Revision 0.01 - Initial testbench created
//
// Additional Comments:
// Includes comparison cases selected to distinguish signed and unsigned
// branch behavior before integration with processor control flow.
//
//////////////////////////////////////////////////////////////////////////////////


module rv32i_branch_unit_tb;

    logic [31:0] a;
    logic [31:0] b;
    logic [2:0]  funct3;

    logic        branch_taken;

    rv32i_branch_unit dut (
        .a(a),
        .b(b),
        .funct3(funct3),
        .branch_taken(branch_taken)
    );

    task automatic check_branch(
        input logic [31:0] test_a,
        input logic [31:0] test_b,
        input logic [2:0]  test_funct3,
        input logic        expected,
        input string       test_name
    );
    begin

        a      = test_a;
        b      = test_b;
        funct3 = test_funct3;

        #10;

        if (branch_taken !== expected) begin
            $display("FAIL: %s", test_name);
            $display(" a=%h", a);
            $display(" b=%h", b);
            $display(" funct3=%b", funct3);
            $display(
                " expected branch_taken=%b actual=%b",
                expected,
                branch_taken
            );
            $fatal;
        end

        else begin
            $display(
                "PASS: %-30s taken=%b",
                test_name,
                branch_taken
            );
        end

    end
    endtask

    initial begin

       
        // BEQ
       

        check_branch(
            32'd10,
            32'd10,
            3'b000,
            1'b1,
            "BEQ equal"
        );

        check_branch(
            32'd10,
            32'd20,
            3'b000,
            1'b0,
            "BEQ not equal"
        );

       
        // BNE
       

        check_branch(
            32'd10,
            32'd20,
            3'b001,
            1'b1,
            "BNE not equal"
        );

        check_branch(
            32'd10,
            32'd10,
            3'b001,
            1'b0,
            "BNE equal"
        );

       
        // BLT - signed
       

        check_branch(
            32'hFFFF_FFFF, // -1
            32'd1,
            3'b100,
            1'b1,
            "BLT -1 < 1"
        );

        check_branch(
            32'd5,
            32'd2,
            3'b100,
            1'b0,
            "BLT 5 < 2"
        );

       
        // BGE - signed
       

        check_branch(
            32'd5,
            32'd2,
            3'b101,
            1'b1,
            "BGE 5 >= 2"
        );

        check_branch(
            32'hFFFF_FFFF, // -1
            32'd1,
            3'b101,
            1'b0,
            "BGE -1 >= 1"
        );

        check_branch(
            32'd7,
            32'd7,
            3'b101,
            1'b1,
            "BGE equality"
        );

       
        // BLTU - unsigned
       

        check_branch(
            32'd1,
            32'hFFFF_FFFF,
            3'b110,
            1'b1,
            "BLTU 1 < FFFFFFFF"
        );

        check_branch(
            32'hFFFF_FFFF,
            32'd1,
            3'b110,
            1'b0,
            "BLTU FFFFFFFF < 1"
        );

       
        // BGEU - unsigned
       

        check_branch(
            32'hFFFF_FFFF,
            32'd1,
            3'b111,
            1'b1,
            "BGEU FFFFFFFF >= 1"
        );

        check_branch(
            32'd1,
            32'hFFFF_FFFF,
            3'b111,
            1'b0,
            "BGEU 1 >= FFFFFFFF"
        );

        check_branch(
            32'd100,
            32'd100,
            3'b111,
            1'b1,
            "BGEU equality"
        );

       
        // Unsupported funct3
       

        check_branch(
            32'd1,
            32'd1,
            3'b010,
            1'b0,
            "invalid funct3 010"
        );

        check_branch(
            32'd1,
            32'd1,
            3'b011,
            1'b0,
            "invalid funct3 011"
        );

        $display("");
        $display("");
        $display(" ALL BRANCH UNIT TESTS PASSED");
        $display("");

        $finish;
    end

endmodule