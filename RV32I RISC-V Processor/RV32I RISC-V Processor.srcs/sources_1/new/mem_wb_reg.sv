`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 06/15/2026 07:13:59 PM
// Design Name: MEM/WB Pipeline Register
// Module Name: mem_wb_reg
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Implements the final pipeline register between the memory and write-back
// stages. Stores ALU results, memory data, destination register information,
// and control signals needed to complete register write-back.
//
// Dependencies:
// None
//
// Revision:
// Revision 0.01 - Initial module created
//
// Additional Comments:
// Completes the set of pipeline registers required for the five-stage
// IF, ID, EX, MEM, and WB processor organization.
//
//////////////////////////////////////////////////////////////////////////////////


module mem_wb_reg (
    input  logic        clk,
    input  logic        reset,
    input  logic        flush,

    // Datapath inputs
    input  logic [31:0] alu_result_in,
    input  logic [31:0] mem_data_in,
    input  logic [31:0] pc_plus4_in,

    input  logic [4:0]  rd_addr_in,

    // Control inputs
    input  logic        reg_write_in,
    input  logic [1:0]  result_src_in,

    // Datapath outputs
    output logic [31:0] alu_result_out,
    output logic [31:0] mem_data_out,
    output logic [31:0] pc_plus4_out,

    output logic [4:0]  rd_addr_out,

    // Control outputs
    output logic        reg_write_out,
    output logic [1:0]  result_src_out
);

    always_ff @(posedge clk) begin

        if (reset || flush) begin
            alu_result_out <= 32'd0;
            mem_data_out   <= 32'd0;
            pc_plus4_out   <= 32'd0;

            rd_addr_out    <= 5'd0;

            reg_write_out  <= 1'b0;
            result_src_out <= 2'b00;
        end

        else begin
            alu_result_out <= alu_result_in;
            mem_data_out   <= mem_data_in;
            pc_plus4_out   <= pc_plus4_in;

            rd_addr_out    <= rd_addr_in;

            reg_write_out  <= reg_write_in;
            result_src_out <= result_src_in;
        end

    end

endmodule
