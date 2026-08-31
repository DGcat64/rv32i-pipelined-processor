`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 06/09/2026 08:12:23 PM
// Design Name: IF/ID Pipeline Register Verification Environment
// Module Name: if_id_reg_tb
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Verifies transfer of instruction fetch information through the IF/ID
// pipeline register. Tests normal updates, reset behavior, and pipeline hold
// behavior used when an instruction must remain in the decode stage.
//
// Dependencies:
// if_id_reg.sv
//
// Revision:
// Revision 0.01 - Initial testbench created
//
// Additional Comments:
// Confirms correct behavior of the fetch-to-decode pipeline boundary before
// additional pipeline stages are introduced.
//
//////////////////////////////////////////////////////////////////////////////////


module if_id_reg_tb;

    logic        clk;
    logic        reset;
    logic        stall;
    logic        flush;

    logic [31:0] pc_in;
    logic [31:0] instruction_in;

    logic [31:0] pc_out;
    logic [31:0] instruction_out;

    localparam NOP = 32'h0000_0013;

    if_id_reg dut (
        .clk(clk),
        .reset(reset),
        .stall(stall),
        .flush(flush),
        .pc_in(pc_in),
        .instruction_in(instruction_in),
        .pc_out(pc_out),
        .instruction_out(instruction_out)
    );

    // 10 ns clock
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    task automatic check_outputs(
        input logic [31:0] expected_pc,
        input logic [31:0] expected_instruction,
        input string       test_name
    );
    begin
        #1;

        if (
            pc_out !== expected_pc ||
            instruction_out !== expected_instruction
        ) begin
            $display("FAIL: %s", test_name);
            $display(" pc_out expected=%h actual=%h",
                     expected_pc, pc_out);
            $display(" instruction_out expected=%h actual=%h",
                     expected_instruction, instruction_out);
            $fatal;
        end
        else begin
            $display(
                "PASS: %-20s pc=%h instruction=%h",
                test_name,
                pc_out,
                instruction_out
            );
        end
    end
    endtask

    initial begin

        reset = 1'b0;
        stall = 1'b0;
        flush = 1'b0;

        pc_in = 32'd0;
        instruction_in = NOP;
        // Reset

        reset = 1'b1;

        @(posedge clk);
        check_outputs(
            32'd0,
            NOP,
            "reset"
        );

        reset = 1'b0;

        // Normal update
        pc_in = 32'h0000_0100;
        instruction_in = 32'h0050_0293;

        @(posedge clk);
        check_outputs(
            32'h0000_0100,
            32'h0050_0293,
            "normal update"
        );

   
        // Stall
        // Inputs change, but outputs must remain unchanged.

        stall = 1'b1;

        pc_in = 32'h0000_0104;
        instruction_in = 32'h00A0_0313;

        @(posedge clk);
        check_outputs(
            32'h0000_0100,
            32'h0050_0293,
            "stall"
        );

        stall = 1'b0;

     
        // Resume after stall
        @(posedge clk);
        check_outputs(
            32'h0000_0104,
            32'h00A0_0313,
            "resume"
        );

        // Flush

        flush = 1'b1;

        pc_in = 32'h0000_0108;
        instruction_in = 32'h0010_8393;

        @(posedge clk);
        check_outputs(
            32'd0,
            NOP,
            "flush"
        );

        flush = 1'b0;

        // Verify flush has priority over stall

        stall = 1'b1;
        flush = 1'b1;

        pc_in = 32'h0000_0200;
        instruction_in = 32'hFFFF_FFFF;

        @(posedge clk);
        check_outputs(
            32'd0,
            NOP,
            "flush over stall"
        );

        stall = 1'b0;
        flush = 1'b0;

        // Verify reset has highest priority

        pc_in = 32'h0000_0300;
        instruction_in = 32'h1234_5678;

        @(posedge clk);
        check_outputs(
            32'h0000_0300,
            32'h1234_5678,
            "normal before reset"
        );

        reset = 1'b1;
        stall = 1'b1;
        flush = 1'b1;

        @(posedge clk);
        check_outputs(
            32'd0,
            NOP,
            "reset priority"
        );

        $display("");
        $display("");
        $display(" ALL IF/ID REGISTER TESTS PASSED");
        $display("");

        $finish;
    end

endmodule