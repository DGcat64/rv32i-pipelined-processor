`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 06/04/2026 08:35:02 PM
// Design Name: RV32I Data Memory Verification Environment
// Module Name: rv32i_dmem_tb
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Verifies data memory load and store behavior at byte, halfword, and word
// widths. Exercises SW/LW, SH/LH/LHU, and SB/LB/LBU operations along with
// signed and unsigned load extension.
//
// Dependencies:
// rv32i_dmem.sv
//
// Revision:
// Revision 0.01 - Initial testbench created
//
// Additional Comments:
// Also verifies that partial-width stores modify only the intended bytes
// while preserving the remaining contents of the memory word.
//
//////////////////////////////////////////////////////////////////////////////////


module rv32i_dmem_tb;

    logic        clk;
    logic        mem_read;
    logic        mem_write;
    logic [2:0]  funct3;

    logic [31:0] address;
    logic [31:0] write_data;

    logic [31:0] read_data;

    rv32i_dmem dut (
        .clk(clk),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .funct3(funct3),
        .address(address),
        .write_data(write_data),
        .read_data(read_data)
    );

    // 10 ns clock
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    task automatic do_store(
        input logic [31:0] test_address,
        input logic [31:0] test_data,
        input logic [2:0]  test_funct3,
        input string       test_name
    );
    begin
        address    = test_address;
        write_data = test_data;
        funct3     = test_funct3;

        mem_read  = 1'b0;
        mem_write = 1'b1;

        @(posedge clk);
        #1;

        mem_write = 1'b0;

        $display(
            "PASS: %-25s address=%h data=%h",
            test_name,
            test_address,
            test_data
        );
    end
    endtask

    task automatic check_load(
        input logic [31:0] test_address,
        input logic [2:0]  test_funct3,
        input logic [31:0] expected,
        input string       test_name
    );
    begin
        address   = test_address;
        funct3    = test_funct3;

        mem_write = 1'b0;
        mem_read  = 1'b1;

        #1;

        if (read_data !== expected) begin
            $display("FAIL: %s", test_name);
            $display(" address=%h", test_address);
            $display(
                " expected=%h actual=%h",
                expected,
                read_data
            );
            $fatal;
        end
        else begin
            $display(
                "PASS: %-25s read=%h",
                test_name,
                read_data
            );
        end

        mem_read = 1'b0;
    end
    endtask

    initial begin

        mem_read   = 1'b0;
        mem_write  = 1'b0;
        funct3     = 3'b000;
        address    = 32'd0;
        write_data = 32'd0;

        #2;

       
        // SW / LW
       

        do_store(
            32'h0000_0010,
            32'hDEAD_BEEF,
            3'b010,
            "SW"
        );

        check_load(
            32'h0000_0010,
            3'b010,
            32'hDEAD_BEEF,
            "LW after SW"
        );

        
        // Verify little-endian byte ordering
        //
        // DEADBEEF should be:
        // address 10 = EF
        // address 11 = BE
        // address 12 = AD
        // address 13 = DE
        

        check_load(
            32'h0000_0010,
            3'b100,
            32'h0000_00EF,
            "little endian byte 0"
        );

        check_load(
            32'h0000_0011,
            3'b100,
            32'h0000_00BE,
            "little endian byte 1"
        );

        check_load(
            32'h0000_0012,
            3'b100,
            32'h0000_00AD,
            "little endian byte 2"
        );

        check_load(
            32'h0000_0013,
            3'b100,
            32'h0000_00DE,
            "little endian byte 3"
        );

       
        // SB / LB / LBU
       

        do_store(
            32'h0000_0020,
            32'h0000_0080,
            3'b000,
            "SB 0x80"
        );

        // LB sign extends 0x80 to 0xFFFFFF80
        check_load(
            32'h0000_0020,
            3'b000,
            32'hFFFF_FF80,
            "LB sign extension"
        );

        // LBU zero extends
        check_load(
            32'h0000_0020,
            3'b100,
            32'h0000_0080,
            "LBU zero extension"
        );

        // Positive byte
        do_store(
            32'h0000_0021,
            32'h0000_007F,
            3'b000,
            "SB 0x7F"
        );

        check_load(
            32'h0000_0021,
            3'b000,
            32'h0000_007F,
            "LB positive"
        );

       
        // SH / LH / LHU
       

        do_store(
            32'h0000_0030,
            32'h0000_8001,
            3'b001,
            "SH 0x8001"
        );

        // Signed halfword
        check_load(
            32'h0000_0030,
            3'b001,
            32'hFFFF_8001,
            "LH sign extension"
        );

        // Unsigned halfword
        check_load(
            32'h0000_0030,
            3'b101,
            32'h0000_8001,
            "LHU zero extension"
        );

       
        // SB only changes one byte
       

        do_store(
            32'h0000_0040,
            32'h1122_3344,
            3'b010,
            "initial SW"
        );

        do_store(
            32'h0000_0041,
            32'h0000_00AA,
            3'b000,
            "overwrite one byte"
        );

        check_load(
            32'h0000_0040,
            3'b010,
            32'h1122_AA44,
            "SB preserves other bytes"
        );

       
        // SH only changes two bytes
       

        do_store(
            32'h0000_0050,
            32'hAABB_CCDD,
            3'b010,
            "initial word for SH"
        );

        do_store(
            32'h0000_0050,
            32'h0000_1234,
            3'b001,
            "overwrite halfword"
        );

        check_load(
            32'h0000_0050,
            3'b010,
            32'hAABB_1234,
            "SH preserves upper half"
        );

       
        // mem_write = 0 must prevent changes
       

        do_store(
            32'h0000_0060,
            32'h1234_5678,
            3'b010,
            "known word"
        );

        address    = 32'h0000_0060;
        write_data = 32'hCAFE_BABE;
        funct3     = 3'b010;
        mem_write  = 1'b0;

        @(posedge clk);
        #1;

        check_load(
            32'h0000_0060,
            3'b010,
            32'h1234_5678,
            "write disabled"
        );

       
        // mem_read = 0 should output zero
       

        address  = 32'h0000_0010;
        funct3   = 3'b010;
        mem_read = 1'b0;

        #1;

        if (read_data !== 32'd0) begin
            $display("FAIL: read disabled");
            $fatal;
        end
        else begin
            $display(
                "PASS: %-25s read=%h",
                "read disabled",
                read_data
            );
        end

       
        // Misaligned LH should return zero
       

        check_load(
            32'h0000_0031,
            3'b001,
            32'd0,
            "misaligned LH"
        );

       
        // Misaligned LW should return zero
       

        check_load(
            32'h0000_0012,
            3'b010,
            32'd0,
            "misaligned LW"
        );

       
        // Misaligned SH should not modify memory
       

        do_store(
            32'h0000_0070,
            32'h1122_3344,
            3'b010,
            "word before bad SH"
        );

        do_store(
            32'h0000_0071,
            32'h0000_ABCD,
            3'b001,
            "misaligned SH"
        );

        check_load(
            32'h0000_0070,
            3'b010,
            32'h1122_3344,
            "bad SH ignored"
        );

       
        // Misaligned SW should not modify memory
       

        do_store(
            32'h0000_0080,
            32'h5566_7788,
            3'b010,
            "word before bad SW"
        );

        do_store(
            32'h0000_0082,
            32'hDEAD_BEEF,
            3'b010,
            "misaligned SW"
        );

        check_load(
            32'h0000_0080,
            3'b010,
            32'h5566_7788,
            "bad SW ignored"
        );

       
        // Out-of-range load
       

        check_load(
            32'h0000_0400,
            3'b010,
            32'd0,
            "out of range load"
        );

        $display("");
        $display("");
        $display(" ALL DATA MEMORY TESTS PASSED");
        $display("");

        $finish;
    end

endmodule
