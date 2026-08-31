`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 06/20/2026 08:27:23 PM
// Design Name: RV32I Forwarding Unit Verification Environment
// Module Name: rv32i_forwarding_unit_tb
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Verifies forwarding decisions for dependencies involving both execute-stage
// source operands. Tests values available from later pipeline stages, cases
// with no dependency, and exclusion of register x0 from forwarding.
//
// Dependencies:
// rv32i_forwarding_unit.sv
//
// Revision:
// Revision 0.01 - Initial testbench created
//
// Additional Comments:
// Exercises both forwarding paths independently before the unit is integrated
// into the processor execute-stage operand selection logic.
//
//////////////////////////////////////////////////////////////////////////////////


module rv32i_forwarding_unit_tb;

    logic [4:0] id_ex_rs1;
    logic [4:0] id_ex_rs2;

    logic [4:0] ex_mem_rd;
    logic       ex_mem_reg_write;

    logic [4:0] mem_wb_rd;
    logic       mem_wb_reg_write;

    logic [1:0] forward_a;
    logic [1:0] forward_b;

    rv32i_forwarding_unit dut (
        .id_ex_rs1(id_ex_rs1),
        .id_ex_rs2(id_ex_rs2),

        .ex_mem_rd(ex_mem_rd),
        .ex_mem_reg_write(ex_mem_reg_write),

        .mem_wb_rd(mem_wb_rd),
        .mem_wb_reg_write(mem_wb_reg_write),

        .forward_a(forward_a),
        .forward_b(forward_b)
    );

    task automatic check_forwarding(
        input logic [4:0] rs1,
        input logic [4:0] rs2,

        input logic [4:0] ex_rd,
        input logic       ex_we,

        input logic [4:0] wb_rd,
        input logic       wb_we,

        input logic [1:0] expected_a,
        input logic [1:0] expected_b,

        input string test_name
    );
    begin

        id_ex_rs1       = rs1;
        id_ex_rs2       = rs2;

        ex_mem_rd       = ex_rd;
        ex_mem_reg_write = ex_we;

        mem_wb_rd       = wb_rd;
        mem_wb_reg_write = wb_we;

        #10;

        if (
            forward_a !== expected_a ||
            forward_b !== expected_b
        ) begin

            $display("FAIL: %s", test_name);

            $display(
                " forward_a expected=%b actual=%b",
                expected_a,
                forward_a
            );

            $display(
                " forward_b expected=%b actual=%b",
                expected_b,
                forward_b
            );

            $fatal;

        end
        else begin

            $display(
                "PASS: %-25s A=%b B=%b",
                test_name,
                forward_a,
                forward_b
            );

        end
    end
    endtask

    initial begin

        
        // No hazard
        

        check_forwarding(
            5'd1, 5'd2,
            5'd3, 1'b1,
            5'd4, 1'b1,
            2'b00, 2'b00,
            "no hazard"
        );

        
        // Forward operand A from EX/MEM
        

        check_forwarding(
            5'd5, 5'd2,
            5'd5, 1'b1,
            5'd8, 1'b1,
            2'b10, 2'b00,
            "EX/MEM to operand A"
        );

        
        // Forward operand B from EX/MEM
        

        check_forwarding(
            5'd1, 5'd6,
            5'd6, 1'b1,
            5'd8, 1'b1,
            2'b00, 2'b10,
            "EX/MEM to operand B"
        );

        
        // Forward operand A from MEM/WB
        

        check_forwarding(
            5'd7, 5'd2,
            5'd9, 1'b1,
            5'd7, 1'b1,
            2'b01, 2'b00,
            "MEM/WB to operand A"
        );

        
        // Forward operand B from MEM/WB
        

        check_forwarding(
            5'd1, 5'd10,
            5'd9, 1'b1,
            5'd10, 1'b1,
            2'b00, 2'b01,
            "MEM/WB to operand B"
        );

        
        // Forward both operands simultaneously
        

        check_forwarding(
            5'd11, 5'd12,
            5'd11, 1'b1,
            5'd12, 1'b1,
            2'b10, 2'b01,
            "forward both operands"
        );

        
        // EX/MEM must have priority over MEM/WB
        // Both claim to write the same register.
        

        check_forwarding(
            5'd13, 5'd2,
            5'd13, 1'b1,
            5'd13, 1'b1,
            2'b10, 2'b00,
            "EX/MEM priority"
        );

        
        // reg_write disabled means no forwarding
        

        check_forwarding(
            5'd14, 5'd15,
            5'd14, 1'b0,
            5'd15, 1'b0,
            2'b00, 2'b00,
            "write disabled"
        );

        
        // x0 must never be forwarded
        

        check_forwarding(
            5'd0, 5'd0,
            5'd0, 1'b1,
            5'd0, 1'b1,
            2'b00, 2'b00,
            "ignore x0"
        );

        
        // EX/MEM disabled, fall back to MEM/WB
        

        check_forwarding(
            5'd20, 5'd2,
            5'd20, 1'b0,
            5'd20, 1'b1,
            2'b01, 2'b00,
            "fallback to MEM/WB"
        );

        $display("");
        $display("");
        $display(" ALL FORWARDING UNIT TESTS PASSED");
        $display("");

        $finish;
    end

endmodule