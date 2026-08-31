`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 05/31/2026 07:20:32 PM
// Design Name: RV32I Branch Comparison Unit
// Module Name: rv32i_branch_unit
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Evaluates RV32I conditional branch operations using two source operands.
// Implements equality, signed comparison, and unsigned comparison conditions
// required by the supported branch instructions.
//
// Dependencies:
// None
//
// Revision:
// Revision 0.01 - Initial module created
//
// Additional Comments:
// Provides branch condition results used by processor control-flow logic.
//
//////////////////////////////////////////////////////////////////////////////////


module rv32i_branch_unit (
    input  logic [31:0] a,
    input  logic [31:0] b,
    input  logic [2:0]  funct3,

    output logic        branch_taken
);

    always_comb begin

        case (funct3)

            // BEQ
            3'b000:
                branch_taken = (a == b);

            // BNE
            3'b001:
                branch_taken = (a != b);

            // BLT
            3'b100:
                branch_taken = ($signed(a) < $signed(b));

            // BGE
            3'b101:
                branch_taken = ($signed(a) >= $signed(b));

            // BLTU
            3'b110:
                branch_taken = (a < b);

            // BGEU
            3'b111:
                branch_taken = (a >= b);

            default:
                branch_taken = 1'b0;

        endcase

    end

endmodule