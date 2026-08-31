`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 06/20/2026 07:55:55 PM
// Design Name: RV32I Forwarding Unit
// Module Name: rv32i_forwarding_unit
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Detects data dependencies between instructions occupying different pipeline
// stages and selects forwarded results when possible. Allows the execute stage
// to use recently generated values without waiting for register write-back.
//
// Dependencies:
// None
//
// Revision:
// Revision 0.01 - Initial module created
//
// Additional Comments:
// Added after basic pipeline construction to resolve common read-after-write
// dependencies without unnecessary processor stalls.
//
//////////////////////////////////////////////////////////////////////////////////


module rv32i_forwarding_unit (
    // Source registers of instruction currently in EX
    input  logic [4:0] id_ex_rs1,
    input  logic [4:0] id_ex_rs2,

    // Destination register of instruction currently in MEM
    input  logic [4:0] ex_mem_rd,
    input  logic       ex_mem_reg_write,

    // Destination register of instruction currently in WB
    input  logic [4:0] mem_wb_rd,
    input  logic       mem_wb_reg_write,

    // Forwarding controls
    output logic [1:0] forward_a,
    output logic [1:0] forward_b
);

    always_comb begin

        // Default: use value already stored in ID/EX
        forward_a = 2'b00;
        forward_b = 2'b00;

        
        // Forward operand A
        

        // EX/MEM has priority because it contains the newer value
        if (
            ex_mem_reg_write &&
            (ex_mem_rd != 5'd0) &&
            (ex_mem_rd == id_ex_rs1)
        ) begin
            forward_a = 2'b10;
        end

        else if (
            mem_wb_reg_write &&
            (mem_wb_rd != 5'd0) &&
            (mem_wb_rd == id_ex_rs1)
        ) begin
            forward_a = 2'b01;
        end

        
        // Forward operand B
        

        if (
            ex_mem_reg_write &&
            (ex_mem_rd != 5'd0) &&
            (ex_mem_rd == id_ex_rs2)
        ) begin
            forward_b = 2'b10;
        end

        else if (
            mem_wb_reg_write &&
            (mem_wb_rd != 5'd0) &&
            (mem_wb_rd == id_ex_rs2)
        ) begin
            forward_b = 2'b01;
        end

    end

endmodule
