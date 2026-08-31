`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 06/13/2026 08:05:13 PM
// Design Name: EX/MEM Pipeline Register Verification Environment
// Module Name: ex_mem_reg_tb
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Verifies transfer of execute-stage results through the EX/MEM pipeline
// register. Checks ALU results, store data, destination register information,
// control signals, and reset behavior across clock cycles.
//
// Dependencies:
// ex_mem_reg.sv
//
// Revision:
// Revision 0.01 - Initial testbench created
//
// Additional Comments:
// Standalone verification of the execute-to-memory pipeline boundary before
// connecting the stage to the processor data memory.
//
//////////////////////////////////////////////////////////////////////////////////


module ex_mem_reg_tb;

    logic        clk;
    logic        reset;
    logic        flush;

    logic [31:0] alu_result_in;
    logic [31:0] rs2_data_in;
    logic [31:0] pc_plus4_in;

    logic [4:0]  rd_addr_in;
    logic [2:0]  funct3_in;

    logic        reg_write_in;
    logic        mem_read_in;
    logic        mem_write_in;
    logic [1:0]  result_src_in;

    logic [31:0] alu_result_out;
    logic [31:0] rs2_data_out;
    logic [31:0] pc_plus4_out;

    logic [4:0]  rd_addr_out;
    logic [2:0]  funct3_out;

    logic        reg_write_out;
    logic        mem_read_out;
    logic        mem_write_out;
    logic [1:0]  result_src_out;

    ex_mem_reg dut (
        .clk(clk),
        .reset(reset),
        .flush(flush),

        .alu_result_in(alu_result_in),
        .rs2_data_in(rs2_data_in),
        .pc_plus4_in(pc_plus4_in),

        .rd_addr_in(rd_addr_in),
        .funct3_in(funct3_in),

        .reg_write_in(reg_write_in),
        .mem_read_in(mem_read_in),
        .mem_write_in(mem_write_in),
        .result_src_in(result_src_in),

        .alu_result_out(alu_result_out),
        .rs2_data_out(rs2_data_out),
        .pc_plus4_out(pc_plus4_out),

        .rd_addr_out(rd_addr_out),
        .funct3_out(funct3_out),

        .reg_write_out(reg_write_out),
        .mem_read_out(mem_read_out),
        .mem_write_out(mem_write_out),
        .result_src_out(result_src_out)
    );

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
            rs2_data_out   !== 32'd0 ||
            pc_plus4_out   !== 32'd0 ||
            rd_addr_out    !== 5'd0  ||
            funct3_out     !== 3'd0  ||
            reg_write_out  !== 1'b0  ||
            mem_read_out   !== 1'b0  ||
            mem_write_out  !== 1'b0  ||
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
            rs2_data_out   !== rs2_data_in   ||
            pc_plus4_out   !== pc_plus4_in   ||
            rd_addr_out    !== rd_addr_in    ||
            funct3_out     !== funct3_in     ||
            reg_write_out  !== reg_write_in  ||
            mem_read_out   !== mem_read_in   ||
            mem_write_out  !== mem_write_in  ||
            result_src_out !== result_src_in
        ) begin
            $display("FAIL: %s", test_name);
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
        rs2_data_in   = 32'd0;
        pc_plus4_in   = 32'd0;

        rd_addr_in = 5'd0;
        funct3_in  = 3'd0;

        reg_write_in  = 1'b0;
        mem_read_in   = 1'b0;
        mem_write_in  = 1'b0;
        result_src_in = 2'b00;

        // Reset
        reset = 1'b1;

        @(posedge clk);
        check_bubble("reset");

        reset = 1'b0;

        // Normal ALU-type propagation
        alu_result_in = 32'h1234_5678;
        rs2_data_in   = 32'hAAAA_BBBB;
        pc_plus4_in   = 32'h0000_0104;

        rd_addr_in = 5'd5;
        funct3_in  = 3'b000;

        reg_write_in  = 1'b1;
        mem_read_in   = 1'b0;
        mem_write_in  = 1'b0;
        result_src_in = 2'b00;

        @(posedge clk);
        check_values("ALU propagation");

        // Load-type propagation
        alu_result_in = 32'h0000_2000;
        rs2_data_in   = 32'h0000_0000;
        pc_plus4_in   = 32'h0000_0204;

        rd_addr_in = 5'd10;
        funct3_in  = 3'b010;

        reg_write_in  = 1'b1;
        mem_read_in   = 1'b1;
        mem_write_in  = 1'b0;
        result_src_in = 2'b01;

        @(posedge clk);
        check_values("load propagation");

        // Store-type propagation
        alu_result_in = 32'h0000_3000;
        rs2_data_in   = 32'hDEAD_BEEF;
        pc_plus4_in   = 32'h0000_0304;

        rd_addr_in = 5'd0;
        funct3_in  = 3'b010;

        reg_write_in  = 1'b0;
        mem_read_in   = 1'b0;
        mem_write_in  = 1'b1;
        result_src_in = 2'b00;

        @(posedge clk);
        check_values("store propagation");

        // JAL/JALR writeback path
        alu_result_in = 32'h0000_4444;
        rs2_data_in   = 32'h1111_2222;
        pc_plus4_in   = 32'h0000_0404;

        rd_addr_in = 5'd1;
        funct3_in  = 3'b000;

        reg_write_in  = 1'b1;
        mem_read_in   = 1'b0;
        mem_write_in  = 1'b0;
        result_src_in = 2'b10;

        @(posedge clk);
        check_values("PC+4 propagation");

        // Flush
        flush = 1'b1;

        @(posedge clk);
        check_bubble("flush bubble");

        flush = 1'b0;

        // Resume after flush
        alu_result_in = 32'hCAFE_BABE;
        rs2_data_in   = 32'h8765_4321;
        pc_plus4_in   = 32'h0000_0504;

        rd_addr_in = 5'd31;
        funct3_in  = 3'b111;

        reg_write_in  = 1'b1;
        mem_read_in   = 1'b0;
        mem_write_in  = 1'b0;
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
        $display(" ALL EX/MEM REGISTER TESTS PASSED");
        $display("");

        $finish;
    end

endmodule
