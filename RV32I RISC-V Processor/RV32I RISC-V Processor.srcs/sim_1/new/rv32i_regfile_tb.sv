`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 05/18/2026 08:20:02 PM
// Design Name: RV32I Register File Verification Environment
// Module Name: rv32i_regfile_tb
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Verifies register file read and write behavior across multiple registers.
// Checks normal register updates, simultaneous read access, and confirms that
// writes to architectural register x0 do not modify its constant zero value.
//
// Dependencies:
// rv32i_regfile.sv
//
// Revision:
// Revision 0.01 - Initial testbench created
//
// Additional Comments:
// Exercises representative register accesses before the register file is
// connected to the instruction decode and write-back stages.
//
//////////////////////////////////////////////////////////////////////////////////

`timescale 1ns / 1ps

module rv32i_regfile_tb;

    logic        clk;
    logic        write_enable;

    logic [4:0]  rs1_addr;
    logic [4:0]  rs2_addr;
    logic [4:0]  rd_addr;

    logic [31:0] rd_data;

    logic [31:0] rs1_data;
    logic [31:0] rs2_data;

    rv32i_regfile dut (
        .clk(clk),
        .write_enable(write_enable),
        .rs1_addr(rs1_addr),
        .rs2_addr(rs2_addr),
        .rd_addr(rd_addr),
        .rd_data(rd_data),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data)
    );

    // 10 ns clock period
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    task automatic write_reg(
        input [4:0]  addr,
        input [31:0] data
    );
    begin
        rd_addr = addr;
        rd_data = data;
        write_enable = 1'b1;

        @(posedge clk);
        #1;

        write_enable = 1'b0;
    end
    endtask

    task automatic check_read(
        input [4:0]  addr1,
        input [31:0] expected1,
        input [4:0]  addr2,
        input [31:0] expected2
    );
    begin
        rs1_addr = addr1;
        rs2_addr = addr2;

        #1;

        if (rs1_data !== expected1) begin
            $display(
                "FAIL: rs1 x%0d = %h, expected %h",
                addr1, rs1_data, expected1
            );
            $fatal;
        end

        if (rs2_data !== expected2) begin
            $display(
                "FAIL: rs2 x%0d = %h, expected %h",
                addr2, rs2_data, expected2
            );
            $fatal;
        end

        $display(
            "PASS: x%0d = %h, x%0d = %h",
            addr1, rs1_data,
            addr2, rs2_data
        );
    end
    endtask

    initial begin

        // Initial values
        write_enable = 1'b0;
        rs1_addr = 5'd0;
        rs2_addr = 5'd0;
        rd_addr  = 5'd0;
        rd_data  = 32'd0;

        #2;

        // x0 must always read as zero
        check_read(
            5'd0, 32'd0,
            5'd0, 32'd0
        );

        // Write x5 = 123
        write_reg(
            5'd5,
            32'd123
        );

        check_read(
            5'd5, 32'd123,
            5'd0, 32'd0
        );

        // Write x10 = 0xDEADBEEF
        write_reg(
            5'd10,
            32'hDEAD_BEEF
        );

        check_read(
            5'd5,  32'd123,
            5'd10, 32'hDEAD_BEEF
        );

        // Write another register
        write_reg(
            5'd31,
            32'h1234_5678
        );

        check_read(
            5'd31, 32'h1234_5678,
            5'd10, 32'hDEAD_BEEF
        );

        // Attempt to overwrite x0
        write_reg(
            5'd0,
            32'hFFFF_FFFF
        );

        check_read(
            5'd0, 32'd0,
            5'd5, 32'd123
        );

     // First give x7 a known value
write_reg(
    5'd7,
    32'h1111_1111
);

    // Attempt to overwrite x7 while write_enable = 0
rd_addr = 5'd7;
rd_data = 32'hCAFE_BABE;
write_enable = 1'b0;

@(posedge clk);
#1;

// x7 should contain its old value
check_read(
    5'd7, 32'h1111_1111,
    5'd10, 32'hDEAD_BEEF
);
        $display("");
        $display("");
        $display(" ALL REGISTER FILE TESTS PASSED");
        $display("");

        $finish;
    end

endmodule