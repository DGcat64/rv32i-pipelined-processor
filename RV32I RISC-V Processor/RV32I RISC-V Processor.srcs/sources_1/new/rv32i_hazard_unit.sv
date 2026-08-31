`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 06/24/2026 07:19:05 PM
// Design Name: RV32I Hazard Detection Unit
// Module Name: rv32i_hazard_unit
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Detects pipeline data dependencies that cannot be resolved immediately by
// operand forwarding. Generates control behavior required to stall dependent
// instructions until the required source value becomes available.
//
// Dependencies:
// None
//
// Revision:
// Revision 0.01 - Initial module created
//
// Additional Comments:
// Added after the forwarding logic to handle remaining pipeline dependencies
// requiring a temporary stall.
//
//////////////////////////////////////////////////////////////////////////////////


module rv32i_hazard_unit (
    // Instruction currently in ID
    input  logic [4:0] if_id_rs1,
    input  logic [4:0] if_id_rs2,

    // Tells us whether the ID-stage instruction actually uses
    // rs1 and/or rs2
    input  logic       uses_rs1,
    input  logic       uses_rs2,

    // Instruction currently in EX
    input  logic [4:0] id_ex_rd,
    input  logic       id_ex_mem_read,

    // Pipeline controls
    output logic       pc_stall,
    output logic       if_id_stall,
    output logic       id_ex_flush
);

    logic load_use_hazard;

    always_comb begin

        load_use_hazard =
            id_ex_mem_read &&
            (id_ex_rd != 5'd0) &&
            (
                (uses_rs1 && (id_ex_rd == if_id_rs1)) ||
                (uses_rs2 && (id_ex_rd == if_id_rs2))
            );

        if (load_use_hazard) begin
            // Freeze fetch and decode
            pc_stall   = 1'b1;
            if_id_stall = 1'b1;

            // Insert a bubble into EX
            id_ex_flush = 1'b1;
        end
        else begin
            pc_stall    = 1'b0;
            if_id_stall = 1'b0;
            id_ex_flush = 1'b0;
        end

    end

endmodule
