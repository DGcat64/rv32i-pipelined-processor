`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 06/15/2026 08:03:33 PM
// Design Name: MEM/WB Pipeline Register Verification Environment
// Module Name: mem_wb_reg_tb
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Verifies the final pipeline register used by the write-back stage. Confirms
// that memory results, ALU results, destination register identifiers, and
// write-back controls are correctly captured on each clock edge.
//
// Dependencies:
// mem_wb_reg.sv
//
// Revision:
// Revision 0.01 - Initial testbench created
//
// Additional Comments:
// Verifies the memory-to-write-back boundary prior to complete pipeline
// integration.
//
//////////////////////////////////////////////////////////////////////////////////


module mem_wb_reg_tb;

    logic        clk;
    logic        reset;
    logic        flush;

    // Datapath inputs
    logic [31:0] alu_result_in;
    logic [31:0] mem_data_in;
    logic [31:0] pc_plus4_in;
    logic [4:0]  rd_addr_in;

    // Control inputs
    logic        reg_write_in;
    logic [1:0]  result_src_in;

    // Datapath outputs
    logic [31:0] alu_result_out;
    logic [31:0] mem_data_out;
    logic [31:0] pc_plus4_out;
    logic [4:0]  rd_addr_out;

    // Control outputs
    logic        reg_write_out;
    logic [1:0]  result_src_out;

    mem_wb_reg dut (
        .clk(clk),
        .reset(reset),
        .flush(flush),

        .alu_result_in(alu_result_in),
        .mem_data_in(mem_data_in),
        .pc_plus4_in(pc_plus4_in),
        .rd_addr_in(rd_addr_in),

        .reg_write_in(reg_write_in),
        .result_src_in(result_src_in),

        .alu_result_out(alu_result_out),
        .mem_data_out(mem_data_out),
        .pc_plus4_out(pc_plus4_out),
        .rd_addr_out(rd_addr_out),

        .reg_write_out(reg_write_out),
        .result_src_out(result_src_out)
    );

    // 10 ns clock period
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    task automatic check_bubble(
        input string test_name
    );
    begin
        #1;

        if (
            alu_result_out !== 32'd0 ||
            mem_data_out   !== 32'd0 ||
            pc_plus4_out   !== 32'd0 ||
            rd_addr_out    !== 5'd0  ||
            reg_write_out  !== 1'b0  ||
            result_src_out !== 2'b00
        ) begin
            $display("FAIL: %s", test_name);
            $fatal;
        end
        else begin
            $display("PASS: %s", test_name);
        end
    end
    endtask

    task automatic check_values(
        input string test_name
    );
    begin
        #1;

        if (
            alu_result_out !== alu_result_in ||
            mem_data_out   !== mem_data_in   ||
            pc_plus4_out   !== pc_plus4_in   ||
            rd_addr_out    !== rd_addr_in    ||
            reg_write_out  !== reg_write_in  ||
            result_src_out !== result_src_in
        ) begin
            $display("FAIL: %s", test_name);

            $display(
                "alu_result expected=%h actual=%h",
                alu_result_in,
                alu_result_out
            );

            $display(
                "mem_data expected=%h actual=%h",
                mem_data_in,
                mem_data_out
            );

            $display(
                "pc_plus4 expected=%h actual=%h",
                pc_plus4_in,
                pc_plus4_out
            );

            $display(
                "rd expected=%0d actual=%0d",
                rd_addr_in,
                rd_addr_out
            );

            $fatal;
        end
        else begin
            $display("PASS: %s", test_name);
        end
    end
    endtask

    initial begin

        reset = 1'b0;
        flush = 1'b0;

        alu_result_in = 32'd0;
        mem_data_in   = 32'd0;
        pc_plus4_in   = 32'd0;
        rd_addr_in    = 5'd0;

        reg_write_in  = 1'b0;
        result_src_in = 2'b00;

        // Reset
        reset = 1'b1;

        @(posedge clk);
        check_bubble("reset");

        reset = 1'b0;
        
        
        // ALU result writeback
        alu_result_in = 32'h1234_5678;
        mem_data_in   = 32'hAAAA_BBBB;
        pc_plus4_in   = 32'h0000_0104;
        rd_addr_in    = 5'd5;

        reg_write_in  = 1'b1;
        result_src_in = 2'b00;

        @(posedge clk);
        check_values("ALU writeback");

        // Memory result writeback
        
        alu_result_in = 32'h0000_2000;
        mem_data_in   = 32'hDEAD_BEEF;
        pc_plus4_in   = 32'h0000_0204;
        rd_addr_in    = 5'd10;

        reg_write_in  = 1'b1;
        result_src_in = 2'b01;

        @(posedge clk);
        check_values("memory writeback");

        // PC + 4 writeback
        alu_result_in = 32'hCAFE_BABE;
        mem_data_in   = 32'h1111_2222;
        pc_plus4_in   = 32'h0000_0304;
        rd_addr_in    = 5'd1;

        reg_write_in  = 1'b1;
        result_src_in = 2'b10;

        @(posedge clk);
        check_values("PC+4 writeback");

        // No register write
        alu_result_in = 32'h8765_4321;
        mem_data_in   = 32'h3333_4444;
        pc_plus4_in   = 32'h0000_0404;
        rd_addr_in    = 5'd0;

        reg_write_in  = 1'b0;
        result_src_in = 2'b00;

        @(posedge clk);
        check_values("no register write");

        // Flush
        flush = 1'b1;

        @(posedge clk);
        check_bubble("flush bubble");

        flush = 1'b0;

        // Resume
        alu_result_in = 32'hABCD_EF01;
        mem_data_in   = 32'h5678_1234;
        pc_plus4_in   = 32'h0000_0504;
        rd_addr_in    = 5'd31;

        reg_write_in  = 1'b1;
        result_src_in = 2'b00;

        @(posedge clk);
        check_values("resume after flush");

        
        // Reset priority
        

        reset = 1'b1;
        flush = 1'b1;

        @(posedge clk);
        check_bubble("reset priority");

        $display("");
        $display("");
        $display(" ALL MEM/WB REGISTER TESTS PASSED");
        $display("");

        $finish;
    end

endmodule