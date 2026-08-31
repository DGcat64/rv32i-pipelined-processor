`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 05/18/2026 07:04:32 PM
// Design Name: RV32I Integer Register File
// Module Name: rv32i_regfile
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Implements the 32-entry RV32I integer register file with two asynchronous
// read ports and one synchronous write port. Register x0 is maintained at
// zero in accordance with the RISC-V architecture.
//
// Dependencies:
// None
//
// Revision:
// Revision 0.01 - Initial module created
//
// Additional Comments:
// Provides source operands to the decode stage and accepts completed results
// from the processor write-back stage.
//
//////////////////////////////////////////////////////////////////////////////////


module rv32i_regfile (
    input  logic        clk,
    input  logic        write_enable,

    input  logic [4:0]  rs1_addr,
    input  logic [4:0]  rs2_addr,
    input  logic [4:0]  rd_addr,

    input  logic [31:0] rd_data,

    output logic [31:0] rs1_data,
    output logic [31:0] rs2_data
);

    // 32 general-purpose 32-bit registers
    logic [31:0] registers [0:31];

    // Asynchronous reads
    // x0 must always return zero
    always_comb begin
        if (rs1_addr == 5'd0)
            rs1_data = 32'd0;
        else
            rs1_data = registers[rs1_addr];

        if (rs2_addr == 5'd0)
            rs2_data = 32'd0;
        else
            rs2_data = registers[rs2_addr];
    end

    // Synchronous write
    // Writes to x0 are ignored
    always_ff @(posedge clk) begin
        if (write_enable && (rd_addr != 5'd0))
            registers[rd_addr] <= rd_data;
    end

endmodule
