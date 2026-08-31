`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 05/14/2026 08:00:00 PM
// Design Name: RV32I Program Counter Verification Environment
// Module Name: rv32i_pc_tb
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Verifies program counter behavior under reset, sequential execution, and
// control-flow changes. Confirms that the PC updates correctly on each clock
// cycle and responds properly when an alternate next address is selected.
//
// Dependencies:
// rv32i_pc.sv
//
// Revision:
// Revision 0.01 - Initial testbench created
//
// Additional Comments:
// Standalone verification of program counter operation prior to integration
// with the complete instruction fetch stage.
//
//////////////////////////////////////////////////////////////////////////////////


module rv32i_pc_tb;

    logic        clk;
    logic        reset;
    logic        stall;
    logic        redirect;

    logic [31:0] redirect_pc;
    logic [31:0] pc;

    rv32i_pc dut (
        .clk(clk),
        .reset(reset),
        .stall(stall),
        .redirect(redirect),
        .redirect_pc(redirect_pc),
        .pc(pc)
    );

    // 10 ns clock
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    task automatic check_pc(
        input logic [31:0] expected_pc,
        input string       test_name
    );
    begin
        #1;

        if (pc !== expected_pc) begin
            $display("FAIL: %s", test_name);
            $display(
                " expected pc=%h actual=%h",
                expected_pc,
                pc
            );
            $fatal;
        end
        else begin
            $display(
                "PASS: %-25s pc=%h",
                test_name,
                pc
            );
        end
    end
    endtask

    initial begin

        reset       = 1'b0;
        stall       = 1'b0;
        redirect    = 1'b0;
        redirect_pc = 32'd0;

        // Reset

        reset = 1'b1;

        @(posedge clk);
        check_pc(
            32'h0000_0000,
            "reset"
        );

        reset = 1'b0;

        // Normal PC + 4
        @(posedge clk);
        check_pc(
            32'h0000_0004,
            "increment to 4"
        );

        @(posedge clk);
        check_pc(
            32'h0000_0008,
            "increment to 8"
        );

        @(posedge clk);
        check_pc(
            32'h0000_000C,
            "increment to 12"
        );

        // Stall
        stall = 1'b1;

        @(posedge clk);
        check_pc(
            32'h0000_000C,
            "stall"
        );

        @(posedge clk);
        check_pc(
            32'h0000_000C,
            "continued stall"
        );

        stall = 1'b0;

        // Resume after stall

        @(posedge clk);
        check_pc(
            32'h0000_0010,
            "resume"
        );

        // Redirect

        redirect    = 1'b1;
        redirect_pc = 32'h0000_0100;

        @(posedge clk);
        check_pc(
            32'h0000_0100,
            "redirect"
        );

        redirect = 1'b0;

        // Continue from redirected address

        @(posedge clk);
        check_pc(
            32'h0000_0104,
            "after redirect"
        );

        // Redirect must override stall

        stall       = 1'b1;
        redirect    = 1'b1;
        redirect_pc = 32'h0000_0200;

        @(posedge clk);
        check_pc(
            32'h0000_0200,
            "redirect over stall"
        );

        stall    = 1'b0;
        redirect = 1'b0;

        // Reset has highest prioritys

        stall       = 1'b1;
        redirect    = 1'b1;
        redirect_pc = 32'hDEAD_BEEF;
        reset       = 1'b1;

        @(posedge clk);
        check_pc(
            32'h0000_0000,
            "reset priority"
        );

        $display("");
        $display("");
        $display(" ALL PROGRAM COUNTER TESTS PASSED");
        $display("");

        $finish;
    end

endmodule
