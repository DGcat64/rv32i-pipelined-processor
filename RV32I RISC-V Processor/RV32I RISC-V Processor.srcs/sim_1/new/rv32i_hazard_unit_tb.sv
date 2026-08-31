`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 06/24/2026 08:30:20 PM
// Design Name: RV32I Hazard Detection Unit Verification Environment
// Module Name: rv32i_hazard_unit_tb
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Verifies pipeline hazard detection for dependencies involving rs1 and rs2.
// Confirms that required stalls are generated while unrelated instructions,
// dependencies involving x0, and no-dependency cases proceed normally.
//
// Dependencies:
// rv32i_hazard_unit.sv
//
// Revision:
// Revision 0.01 - Initial testbench created
//
// Additional Comments:
// Includes individual rs1 and rs2 hazard cases, register x0 handling, and
// normal execution cases before full processor integration.
//
//////////////////////////////////////////////////////////////////////////////////


`timescale 1ns / 1ps

module rv32i_hazard_unit_tb;

    logic [4:0] if_id_rs1;
    logic [4:0] if_id_rs2;

    logic       uses_rs1;
    logic       uses_rs2;

    logic [4:0] id_ex_rd;
    logic       id_ex_mem_read;

    logic       pc_stall;
    logic       if_id_stall;
    logic       id_ex_flush;

    rv32i_hazard_unit dut (
        .if_id_rs1(if_id_rs1),
        .if_id_rs2(if_id_rs2),

        .uses_rs1(uses_rs1),
        .uses_rs2(uses_rs2),

        .id_ex_rd(id_ex_rd),
        .id_ex_mem_read(id_ex_mem_read),

        .pc_stall(pc_stall),
        .if_id_stall(if_id_stall),
        .id_ex_flush(id_ex_flush)
    );

    task automatic check_hazard(
        input logic [4:0] rs1,
        input logic [4:0] rs2,

        input logic       test_uses_rs1,
        input logic       test_uses_rs2,

        input logic [4:0] load_rd,
        input logic       mem_read,

        input logic       expected_stall,

        input string      test_name
    );
    begin

        if_id_rs1     = rs1;
        if_id_rs2     = rs2;

        uses_rs1      = test_uses_rs1;
        uses_rs2      = test_uses_rs2;

        id_ex_rd      = load_rd;
        id_ex_mem_read = mem_read;

        #10;

        if (
            pc_stall    !== expected_stall ||
            if_id_stall !== expected_stall ||
            id_ex_flush !== expected_stall
        ) begin

            $display("FAIL: %s", test_name);

            $display(
                " pc_stall expected=%b actual=%b",
                expected_stall,
                pc_stall
            );

            $display(
                " if_id_stall expected=%b actual=%b",
                expected_stall,
                if_id_stall
            );

            $display(
                " id_ex_flush expected=%b actual=%b",
                expected_stall,
                id_ex_flush
            );

            $fatal;
        end

        else begin

            $display(
                "PASS: %-30s stall=%b",
                test_name,
                expected_stall
            );

        end

    end
    endtask

    initial begin

        
        // No load in EX stage
        

        check_hazard(
            5'd5, 5'd6,
            1'b1, 1'b1,
            5'd5, 1'b0,
            1'b0,
            "no load in EX"
        );

        
        // Load-use hazard on rs1
        //
        // lw  x5, 0(x1)
        // add x6, x5, x2
        

        check_hazard(
            5'd5, 5'd2,
            1'b1, 1'b1,
            5'd5, 1'b1,
            1'b1,
            "load hazard on rs1"
        );

        
        // Load-use hazard on rs2
        

        check_hazard(
            5'd1, 5'd7,
            1'b1, 1'b1,
            5'd7, 1'b1,
            1'b1,
            "load hazard on rs2"
        );

        
        // Both source registers match
        

        check_hazard(
            5'd10, 5'd10,
            1'b1, 1'b1,
            5'd10, 1'b1,
            1'b1,
            "both sources match"
        );

        
        // No register dependency
        

        check_hazard(
            5'd1, 5'd2,
            1'b1, 1'b1,
            5'd9, 1'b1,
            1'b0,
            "no dependency"
        );

        
        // Instruction uses rs1 only
        // Matching rs2 must NOT cause a stall
        //
        // Example: ADDI
        

        check_hazard(
            5'd3, 5'd8,
            1'b1, 1'b0,
            5'd8, 1'b1,
            1'b0,
            "unused rs2 match"
        );

        
        // Instruction uses rs2 only
        // Matching rs1 must NOT cause a stall
        

        check_hazard(
            5'd12, 5'd4,
            1'b0, 1'b1,
            5'd12, 1'b1,
            1'b0,
            "unused rs1 match"
        );

        
        // rs1 used and matches
        

        check_hazard(
            5'd15, 5'd2,
            1'b1, 1'b0,
            5'd15, 1'b1,
            1'b1,
            "rs1-only hazard"
        );

        
        // rs2 used and matches
        

        check_hazard(
            5'd1, 5'd18,
            1'b0, 1'b1,
            5'd18, 1'b1,
            1'b1,
            "rs2-only hazard"
        );

        
        // Destination x0 must never create a hazard
        

        check_hazard(
            5'd0, 5'd0,
            1'b1, 1'b1,
            5'd0, 1'b1,
            1'b0,
            "ignore x0"
        );

        
        // Instruction uses neither source
        // Example: LUI/JAL
        

        check_hazard(
            5'd20, 5'd21,
            1'b0, 1'b0,
            5'd20, 1'b1,
            1'b0,
            "uses no sources"
        );

        $display("");
        $display("");
        $display(" ALL HAZARD UNIT TESTS PASSED");
        $display("");

        $finish;
    end

endmodule