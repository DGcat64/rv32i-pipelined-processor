`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 06/09/2026 07:26:53 PM
// Design Name: IF/ID Pipeline Register
// Module Name: if_id_reg
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Implements the pipeline register separating the instruction fetch and
// instruction decode stages. Stores the fetched instruction and associated
// program counter information for processing during the following cycle.
//
// Dependencies:
// None
//
// Revision:
// Revision 0.01 - Initial module created
//
// Additional Comments:
// First pipeline boundary added while converting the processor datapath into
// a five-stage pipelined architecture.
//
//////////////////////////////////////////////////////////////////////////////////


module if_id_reg (
    input  logic        clk,
    input  logic        reset,
    input  logic        stall,
    input  logic        flush,

    input  logic [31:0] pc_in,
    input  logic [31:0] instruction_in,

    output logic [31:0] pc_out,
    output logic [31:0] instruction_out
);

    always_ff @(posedge clk) begin

        // Reset clears the pipeline register
        if (reset) begin
            pc_out          <= 32'd0;
            instruction_out <= 32'h0000_0013; // NOP = ADDI x0, x0, 0
        end

        // Flush removes an incorrect instruction
        else if (flush) begin
            pc_out          <= 32'd0;
            instruction_out <= 32'h0000_0013;
        end

        // Stall holds the current contents
        else if (stall) begin
            pc_out          <= pc_out;
            instruction_out <= instruction_out;
        end

        // Normal pipeline advance
        else begin
            pc_out          <= pc_in;
            instruction_out <= instruction_in;
        end

    end

endmodule