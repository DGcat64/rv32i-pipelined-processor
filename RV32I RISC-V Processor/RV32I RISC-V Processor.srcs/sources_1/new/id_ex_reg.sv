`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 06/11/2026 07:23:49 PM
// Design Name: ID/EX Pipeline Register
// Module Name: id_ex_reg
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Implements the pipeline register between the instruction decode and
// execute stages. Carries decoded operands, immediate values, register
// identifiers, program counter information, and control signals forward.
//
// Dependencies:
// None
//
// Revision:
// Revision 0.01 - Initial module created
//
// Additional Comments:
// Forms the decode-to-execute boundary of the five-stage processor pipeline.
//
//////////////////////////////////////////////////////////////////////////////////


module id_ex_reg (
    input  logic        clk,
    input  logic        reset,
    input  logic        flush,

    // Datapath inputs
    input  logic [31:0] pc_in,
    input  logic [31:0] rs1_data_in,
    input  logic [31:0] rs2_data_in,
    input  logic [31:0] immediate_in,

    input  logic [4:0]  rs1_addr_in,
    input  logic [4:0]  rs2_addr_in,
    input  logic [4:0]  rd_addr_in,

    input  logic [2:0]  funct3_in,

    // Control inputs
    input  logic        reg_write_in,
    input  logic        mem_read_in,
    input  logic        mem_write_in,
    input  logic        alu_src_in,
    input  logic        branch_in,
    input  logic        jump_in,
    input  logic        jalr_in,

    input  logic        alu_a_pc_in,
    input  logic        alu_a_zero_in,

    input  logic [1:0]  result_src_in,
    input  logic [3:0]  alu_control_in,

    // Datapath outputs
    output logic [31:0] pc_out,
    output logic [31:0] rs1_data_out,
    output logic [31:0] rs2_data_out,
    output logic [31:0] immediate_out,

    output logic [4:0]  rs1_addr_out,
    output logic [4:0]  rs2_addr_out,
    output logic [4:0]  rd_addr_out,

    output logic [2:0]  funct3_out,

    // Control outputs
    output logic        reg_write_out,
    output logic        mem_read_out,
    output logic        mem_write_out,
    output logic        alu_src_out,
    output logic        branch_out,
    output logic        jump_out,
    output logic        jalr_out,

    output logic        alu_a_pc_out,
    output logic        alu_a_zero_out,

    output logic [1:0]  result_src_out,
    output logic [3:0]  alu_control_out
);

    always_ff @(posedge clk) begin

        if (reset || flush) begin

            // Datapath
            pc_out          <= 32'd0;
            rs1_data_out    <= 32'd0;
            rs2_data_out    <= 32'd0;
            immediate_out   <= 32'd0;

            rs1_addr_out    <= 5'd0;
            rs2_addr_out    <= 5'd0;
            rd_addr_out     <= 5'd0;

            funct3_out      <= 3'd0;

            // Control signals are cleared to create a bubble
            reg_write_out   <= 1'b0;
            mem_read_out    <= 1'b0;
            mem_write_out   <= 1'b0;
            alu_src_out     <= 1'b0;
            branch_out      <= 1'b0;
            jump_out        <= 1'b0;
            jalr_out        <= 1'b0;

            alu_a_pc_out    <= 1'b0;
            alu_a_zero_out  <= 1'b0;

            result_src_out  <= 2'b00;
            alu_control_out <= 4'b0000;

        end

        else begin

            // Datapath
            pc_out          <= pc_in;
            rs1_data_out    <= rs1_data_in;
            rs2_data_out    <= rs2_data_in;
            immediate_out   <= immediate_in;

            rs1_addr_out    <= rs1_addr_in;
            rs2_addr_out    <= rs2_addr_in;
            rd_addr_out     <= rd_addr_in;

            funct3_out      <= funct3_in;

            // Control signals
            reg_write_out   <= reg_write_in;
            mem_read_out    <= mem_read_in;
            mem_write_out   <= mem_write_in;
            alu_src_out     <= alu_src_in;
            branch_out      <= branch_in;
            jump_out        <= jump_in;
            jalr_out        <= jalr_in;

            alu_a_pc_out    <= alu_a_pc_in;
            alu_a_zero_out  <= alu_a_zero_in;

            result_src_out  <= result_src_in;
            alu_control_out <= alu_control_in;

        end
    end

endmodule
