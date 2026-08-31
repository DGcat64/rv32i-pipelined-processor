`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 05/20/2026 11:15:16 PM
// Design Name: RV32I Immediate Generator
// Module Name: rv32i_imm_gen
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Extracts and reconstructs immediate operands from RV32I instructions.
// Generates correctly extended 32-bit immediate values for the supported
// instruction formats used throughout the processor datapath.
//
// Dependencies:
// None
//
// Revision:
// Revision 0.01 - Initial module created
//
// Additional Comments:
// Provides immediate operands for arithmetic, memory access, and control-flow
// instructions during the instruction decode stage.
//
//////////////////////////////////////////////////////////////////////////////////



module rv32i_imm_gen (
    input  logic [31:0] instruction,
    output logic [31:0] immediate
);

    logic [6:0] opcode;

    assign opcode = instruction[6:0];

    always_comb begin
        case (opcode)

            // I-type:
            // ADDI, SLTI, SLTIU, XORI, ORI, ANDI,
            // SLLI, SRLI, SRAI, loads, JALR
            7'b0010011,
            7'b0000011,
            7'b1100111: begin
                immediate = {{20{instruction[31]}},
                             instruction[31:20]};
            end

            // S-type: stores
            7'b0100011: begin
                immediate = {{20{instruction[31]}},
                             instruction[31:25],
                             instruction[11:7]};
            end

            // B-type: conditional branches
            7'b1100011: begin
                immediate = {{19{instruction[31]}},
                             instruction[31],
                             instruction[7],
                             instruction[30:25],
                             instruction[11:8],
                             1'b0};
            end

            // U-type: LUI, AUIPC
            7'b0110111,
            7'b0010111: begin
                immediate = {instruction[31:12],
                             12'b0};
            end

            // J-type: JAL
            7'b1101111: begin
                immediate = {{11{instruction[31]}},
                             instruction[31],
                             instruction[19:12],
                             instruction[20],
                             instruction[30:21],
                             1'b0};
            end

            default: begin
                immediate = 32'd0;
            end

        endcase
    end

endmodule