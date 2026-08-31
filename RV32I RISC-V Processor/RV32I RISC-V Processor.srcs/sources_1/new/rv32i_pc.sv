`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 05/14/2026 07:10:00 PM
// Design Name: RV32I Program Counter
// Module Name: rv32i_pc
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Implements the program counter used by the instruction fetch stage.
// Maintains the current instruction address and updates the PC using either
// the normal sequential address or a control-flow target supplied by the CPU.
//
// Dependencies:
// None
//
// Revision:
// Revision 0.01 - Initial module created
//
// Additional Comments:
// Developed as the first component of the processor fetch stage and later
// integrated with instruction memory and control-flow logic.
//
//////////////////////////////////////////////////////////////////////////////////


module rv32i_pc (
    input  logic        clk,
    input  logic        reset,

    input  logic        stall,

    input  logic        redirect,
    input  logic [31:0] redirect_pc,

    output logic [31:0] pc
);

    always_ff @(posedge clk) begin

        // Highest priority: reset processor to address 0
        if (reset) begin
            pc <= 32'd0;
        end

        // Branch/JAL/JALR changes the instruction stream
        else if (redirect) begin
            pc <= redirect_pc;
        end

        // Hazard stall freezes instruction fetch
        else if (stall) begin
            pc <= pc;
        end

        // Normal sequential execution
        else begin
            pc <= pc + 32'd4;
        end

    end

endmodule