`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 06/11/2026 08:10:00 PM
// Design Name: ID/EX Pipeline Register Verification Environment
// Module Name: id_ex_reg_tb
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Verifies propagation of decoded datapath and control information through
// the ID/EX pipeline register. Confirms correct clocked updates and reset
// behavior before values enter the execute stage.
//
// Dependencies:
// id_ex_reg.sv
//
// Revision:
// Revision 0.01 - Initial testbench created
//
// Additional Comments:
// Tests the second pipeline boundary independently before execute-stage
// integration and hazard handling are introduced.
//
//////////////////////////////////////////////////////////////////////////////////



module id_ex_reg_tb;

    logic        clk;
    logic        reset;
    logic        flush;

    // Datapath inputs
    logic [31:0] pc_in;
    logic [31:0] rs1_data_in;
    logic [31:0] rs2_data_in;
    logic [31:0] immediate_in;

    logic [4:0]  rs1_addr_in;
    logic [4:0]  rs2_addr_in;
    logic [4:0]  rd_addr_in;

    logic [2:0]  funct3_in;

    // Control inputs
    logic        reg_write_in;
    logic        mem_read_in;
    logic        mem_write_in;
    logic        alu_src_in;
    logic        branch_in;
    logic        jump_in;
    logic        jalr_in;

    logic        alu_a_pc_in;
    logic        alu_a_zero_in;

    logic [1:0]  result_src_in;
    logic [3:0]  alu_control_in;

    // Datapath outputs
    logic [31:0] pc_out;
    logic [31:0] rs1_data_out;
    logic [31:0] rs2_data_out;
    logic [31:0] immediate_out;

    logic [4:0]  rs1_addr_out;
    logic [4:0]  rs2_addr_out;
    logic [4:0]  rd_addr_out;

    logic [2:0]  funct3_out;

    // Control outputs
    logic        reg_write_out;
    logic        mem_read_out;
    logic        mem_write_out;
    logic        alu_src_out;
    logic        branch_out;
    logic        jump_out;
    logic        jalr_out;

    logic        alu_a_pc_out;
    logic        alu_a_zero_out;

    logic [1:0]  result_src_out;
    logic [3:0]  alu_control_out;

    // DUT

    id_ex_reg dut (
        .clk(clk),
        .reset(reset),
        .flush(flush),

        .pc_in(pc_in),
        .rs1_data_in(rs1_data_in),
        .rs2_data_in(rs2_data_in),
        .immediate_in(immediate_in),

        .rs1_addr_in(rs1_addr_in),
        .rs2_addr_in(rs2_addr_in),
        .rd_addr_in(rd_addr_in),

        .funct3_in(funct3_in),

        .reg_write_in(reg_write_in),
        .mem_read_in(mem_read_in),
        .mem_write_in(mem_write_in),
        .alu_src_in(alu_src_in),
        .branch_in(branch_in),
        .jump_in(jump_in),
        .jalr_in(jalr_in),

        .alu_a_pc_in(alu_a_pc_in),
        .alu_a_zero_in(alu_a_zero_in),

        .result_src_in(result_src_in),
        .alu_control_in(alu_control_in),

        .pc_out(pc_out),
        .rs1_data_out(rs1_data_out),
        .rs2_data_out(rs2_data_out),
        .immediate_out(immediate_out),

        .rs1_addr_out(rs1_addr_out),
        .rs2_addr_out(rs2_addr_out),
        .rd_addr_out(rd_addr_out),

        .funct3_out(funct3_out),

        .reg_write_out(reg_write_out),
        .mem_read_out(mem_read_out),
        .mem_write_out(mem_write_out),
        .alu_src_out(alu_src_out),
        .branch_out(branch_out),
        .jump_out(jump_out),
        .jalr_out(jalr_out),

        .alu_a_pc_out(alu_a_pc_out),
        .alu_a_zero_out(alu_a_zero_out),

        .result_src_out(result_src_out),
        .alu_control_out(alu_control_out)
    );

    // 10 ns clock
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // Check for cleared/bubble state

    task automatic check_bubble(
        input string test_name
    );
    begin
        #1;

        if (
            pc_out          !== 32'd0 ||
            rs1_data_out    !== 32'd0 ||
            rs2_data_out    !== 32'd0 ||
            immediate_out   !== 32'd0 ||
            rs1_addr_out    !== 5'd0  ||
            rs2_addr_out    !== 5'd0  ||
            rd_addr_out     !== 5'd0  ||
            funct3_out      !== 3'd0  ||

            reg_write_out   !== 1'b0  ||
            mem_read_out    !== 1'b0  ||
            mem_write_out   !== 1'b0  ||
            alu_src_out     !== 1'b0  ||
            branch_out      !== 1'b0  ||
            jump_out        !== 1'b0  ||
            jalr_out        !== 1'b0  ||
            alu_a_pc_out    !== 1'b0  ||
            alu_a_zero_out  !== 1'b0  ||
            result_src_out  !== 2'b00 ||
            alu_control_out !== 4'b0000
        ) begin
            $display("FAIL: %s", test_name);
            $fatal;
        end
        else begin
            $display("PASS: %s", test_name);
        end
    end
    endtask

    // Check normal propagation

    task automatic check_values(
        input string test_name
    );
    begin
        #1;

        if (
            pc_out          !== pc_in          ||
            rs1_data_out    !== rs1_data_in    ||
            rs2_data_out    !== rs2_data_in    ||
            immediate_out   !== immediate_in   ||
            rs1_addr_out    !== rs1_addr_in    ||
            rs2_addr_out    !== rs2_addr_in    ||
            rd_addr_out     !== rd_addr_in     ||
            funct3_out      !== funct3_in      ||

            reg_write_out   !== reg_write_in   ||
            mem_read_out    !== mem_read_in    ||
            mem_write_out   !== mem_write_in   ||
            alu_src_out     !== alu_src_in     ||
            branch_out      !== branch_in      ||
            jump_out        !== jump_in        ||
            jalr_out        !== jalr_in        ||
            alu_a_pc_out    !== alu_a_pc_in    ||
            alu_a_zero_out  !== alu_a_zero_in  ||
            result_src_out  !== result_src_in  ||
            alu_control_out !== alu_control_in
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

    // Initial input defaults

        reset = 1'b0;
        flush = 1'b0;

        pc_in        = 32'd0;
        rs1_data_in  = 32'd0;
        rs2_data_in  = 32'd0;
        immediate_in = 32'd0;

        rs1_addr_in  = 5'd0;
        rs2_addr_in  = 5'd0;
        rd_addr_in   = 5'd0;

        funct3_in    = 3'd0;

        reg_write_in  = 1'b0;
        mem_read_in   = 1'b0;
        mem_write_in  = 1'b0;
        alu_src_in    = 1'b0;
        branch_in     = 1'b0;
        jump_in       = 1'b0;
        jalr_in       = 1'b0;

        alu_a_pc_in   = 1'b0;
        alu_a_zero_in = 1'b0;

        result_src_in  = 2'b00;
        alu_control_in = 4'b0000;

        // Reset test
 

        reset = 1'b1;

        @(posedge clk);
        check_bubble("reset");

        reset = 1'b0;

        // Normal propagation

        pc_in        = 32'h0000_0100;
        rs1_data_in  = 32'h1111_1111;
        rs2_data_in  = 32'h2222_2222;
        immediate_in = 32'hFFFF_FFF0;

        rs1_addr_in  = 5'd5;
        rs2_addr_in  = 5'd6;
        rd_addr_in   = 5'd7;

        funct3_in    = 3'b010;

        reg_write_in  = 1'b1;
        mem_read_in   = 1'b1;
        mem_write_in  = 1'b0;
        alu_src_in    = 1'b1;
        branch_in     = 1'b0;
        jump_in       = 1'b0;
        jalr_in       = 1'b0;

        alu_a_pc_in   = 1'b0;
        alu_a_zero_in = 1'b0;

        result_src_in  = 2'b01;
        alu_control_in = 4'b0000;

        @(posedge clk);
        check_values("normal propagation");

        // Different values

        pc_in        = 32'h0000_0200;
        rs1_data_in  = 32'hAAAA_AAAA;
        rs2_data_in  = 32'hBBBB_BBBB;
        immediate_in = 32'h0000_0040;

        rs1_addr_in  = 5'd10;
        rs2_addr_in  = 5'd11;
        rd_addr_in   = 5'd12;

        funct3_in    = 3'b001;

        reg_write_in  = 1'b1;
        mem_read_in   = 1'b0;
        mem_write_in  = 1'b0;
        alu_src_in    = 1'b0;
        branch_in     = 1'b1;
        jump_in       = 1'b0;
        jalr_in       = 1'b0;

        alu_a_pc_in   = 1'b1;
        alu_a_zero_in = 1'b0;

        result_src_in  = 2'b10;
        alu_control_in = 4'b0001;

        @(posedge clk);
        check_values("second propagation");

        // Flush creates bubble

        flush = 1'b1;

        @(posedge clk);
        check_bubble("flush bubble");

        flush = 1'b0;

        // Resume after flush

        pc_in        = 32'h0000_0300;
        rs1_data_in  = 32'h1234_5678;
        rs2_data_in  = 32'h8765_4321;
        immediate_in = 32'h0000_1000;

        rs1_addr_in  = 5'd1;
        rs2_addr_in  = 5'd2;
        rd_addr_in   = 5'd3;

        funct3_in    = 3'b111;

        reg_write_in  = 1'b1;
        mem_read_in   = 1'b0;
        mem_write_in  = 1'b0;
        alu_src_in    = 1'b1;
        branch_in     = 1'b0;
        jump_in       = 1'b1;
        jalr_in       = 1'b1;

        alu_a_pc_in   = 1'b0;
        alu_a_zero_in = 1'b1;

        result_src_in  = 2'b10;
        alu_control_in = 4'b0010;

        @(posedge clk);
        check_values("resume after flush");

        // Reset priority over everything

        reset = 1'b1;
        flush = 1'b1;

        @(posedge clk);
        check_bubble("reset priority");

        $display("");
        $display("");
        $display(" ALL ID/EX REGISTER TESTS PASSED");
        $display("");

        $finish;
    end

endmodule