`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 06/13/2026 07:15:35 PM
// Design Name: EX/MEM Pipeline Register
// Module Name: ex_mem_reg
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Implements the pipeline register between the execute and memory stages.
// Stores the ALU result, store data, destination register information, and
// memory/write-back control signals produced during execution.
//
// Dependencies:
// None
//
// Revision:
// Revision 0.01 - Initial module created
//
// Additional Comments:
// Forms the execute-to-memory boundary and preserves datapath and control
// information required by memory operations and later write-back.
//
//////////////////////////////////////////////////////////////////////////////////


module ex_mem_reg (
    input  logic        clk,
    input  logic        reset,
    input  logic        flush,

    // Datapath inputs
    input  logic [31:0] alu_result_in,
    input  logic [31:0] rs2_data_in,
    input  logic [31:0] pc_plus4_in,

    input  logic [4:0]  rd_addr_in,
    input  logic [2:0]  funct3_in,

    // Control inputs
    input  logic        reg_write_in,
    input  logic        mem_read_in,
    input  logic        mem_write_in,
    input  logic [1:0]  result_src_in,

    // Datapath outputs
    output logic [31:0] alu_result_out,
    output logic [31:0] rs2_data_out,
    output logic [31:0] pc_plus4_out,

    output logic [4:0]  rd_addr_out,
    output logic [2:0]  funct3_out,

    // Control outputs
    output logic        reg_write_out,
    output logic        mem_read_out,
    output logic        mem_write_out,
    output logic [1:0]  result_src_out
);

    always_ff @(posedge clk) begin

        if (reset || flush) begin
            alu_result_out <= 32'd0;
            rs2_data_out   <= 32'd0;
            pc_plus4_out   <= 32'd0;

            rd_addr_out    <= 5'd0;
            funct3_out     <= 3'd0;

            reg_write_out  <= 1'b0;
            mem_read_out   <= 1'b0;
            mem_write_out  <= 1'b0;
            result_src_out <= 2'b00;
        end

        else begin
            alu_result_out <= alu_result_in;
            rs2_data_out   <= rs2_data_in;
            pc_plus4_out   <= pc_plus4_in;

            rd_addr_out    <= rd_addr_in;
            funct3_out     <= funct3_in;

            reg_write_out  <= reg_write_in;
            mem_read_out   <= mem_read_in;
            mem_write_out  <= mem_write_in;
            result_src_out <= result_src_in;
        end

    end

endmodule