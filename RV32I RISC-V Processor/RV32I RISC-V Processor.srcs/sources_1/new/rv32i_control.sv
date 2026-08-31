`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 05/27/2026 07:05:23 PM
// Design Name: RV32I Main Control Unit
// Module Name: rv32i_control
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Decodes RV32I instruction fields and generates the control signals required
// by the processor datapath. Controls operand selection, ALU operation,
// memory access, register write-back, and control-flow behavior.
//
// Dependencies:
// None
//
// Revision:
// Revision 0.01 - Initial module created
//
// Additional Comments:
// Central instruction decoding logic used to distribute control information
// through the processor pipeline.
//
//////////////////////////////////////////////////////////////////////////////////


module rv32i_control (
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,

    output logic       reg_write,
    output logic       mem_read,
    output logic       mem_write,
    output logic       alu_src,
    output logic       branch,
    output logic       jump,
    output logic       jalr,

    output logic       alu_a_pc,
    output logic       alu_a_zero,

    output logic [1:0] result_src,
    output logic [3:0] alu_control,

    output logic       illegal_instruction
);

   
    // ALU control codes
    // Must match rv32i_alu.sv
   

    localparam ALU_ADD  = 4'b0000;
    localparam ALU_SUB  = 4'b0001;
    localparam ALU_AND  = 4'b0010;
    localparam ALU_OR   = 4'b0011;
    localparam ALU_XOR  = 4'b0100;
    localparam ALU_SLL  = 4'b0101;
    localparam ALU_SRL  = 4'b0110;
    localparam ALU_SRA  = 4'b0111;
    localparam ALU_SLT  = 4'b1000;
    localparam ALU_SLTU = 4'b1001;

   
    // Writeback result source
   

    localparam RESULT_ALU = 2'b00;
    localparam RESULT_MEM = 2'b01;
    localparam RESULT_PC4 = 2'b10;

   
    // Opcode values
   

    localparam OPCODE_OP      = 7'b0110011;
    localparam OPCODE_OP_IMM  = 7'b0010011;
    localparam OPCODE_LOAD    = 7'b0000011;
    localparam OPCODE_STORE   = 7'b0100011;
    localparam OPCODE_BRANCH  = 7'b1100011;
    localparam OPCODE_JAL     = 7'b1101111;
    localparam OPCODE_JALR    = 7'b1100111;
    localparam OPCODE_LUI     = 7'b0110111;
    localparam OPCODE_AUIPC   = 7'b0010111;

    always_comb begin

        
        // Default control values
        

        reg_write           = 1'b0;
        mem_read            = 1'b0;
        mem_write           = 1'b0;
        alu_src             = 1'b0;
        branch              = 1'b0;
        jump                = 1'b0;
        jalr                = 1'b0;

        alu_a_pc            = 1'b0;
        alu_a_zero          = 1'b0;

        result_src          = RESULT_ALU;
        alu_control         = ALU_ADD;

        illegal_instruction = 1'b0;

        case (opcode)

            
            // R-type register-register instructions
            

            OPCODE_OP: begin
                reg_write = 1'b1;
                alu_src   = 1'b0;

                case (funct3)

                    3'b000: begin
                        if (funct7 == 7'b0000000)
                            alu_control = ALU_ADD;
                        else if (funct7 == 7'b0100000)
                            alu_control = ALU_SUB;
                        else
                            illegal_instruction = 1'b1;
                    end

                    3'b001:
                        alu_control = ALU_SLL;

                    3'b010:
                        alu_control = ALU_SLT;

                    3'b011:
                        alu_control = ALU_SLTU;

                    3'b100:
                        alu_control = ALU_XOR;

                    3'b101: begin
                        if (funct7 == 7'b0000000)
                            alu_control = ALU_SRL;
                        else if (funct7 == 7'b0100000)
                            alu_control = ALU_SRA;
                        else
                            illegal_instruction = 1'b1;
                    end

                    3'b110:
                        alu_control = ALU_OR;

                    3'b111:
                        alu_control = ALU_AND;

                    default:
                        illegal_instruction = 1'b1;

                endcase
            end

            
            // I-type arithmetic instructions
            

            OPCODE_OP_IMM: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;

                case (funct3)

                    3'b000:
                        alu_control = ALU_ADD;   // ADDI

                    3'b010:
                        alu_control = ALU_SLT;   // SLTI

                    3'b011:
                        alu_control = ALU_SLTU;  // SLTIU

                    3'b100:
                        alu_control = ALU_XOR;   // XORI

                    3'b110:
                        alu_control = ALU_OR;    // ORI

                    3'b111:
                        alu_control = ALU_AND;   // ANDI

                    3'b001: begin               // SLLI
                        if (funct7 == 7'b0000000)
                            alu_control = ALU_SLL;
                        else
                            illegal_instruction = 1'b1;
                    end

                    3'b101: begin
                        if (funct7 == 7'b0000000)
                            alu_control = ALU_SRL; // SRLI
                        else if (funct7 == 7'b0100000)
                            alu_control = ALU_SRA; // SRAI
                        else
                            illegal_instruction = 1'b1;
                    end

                    default:
                        illegal_instruction = 1'b1;

                endcase
            end

            
            // Loads
            // Address = rs1 + immediate
            

            OPCODE_LOAD: begin
                reg_write   = 1'b1;
                mem_read    = 1'b1;
                alu_src     = 1'b1;
                alu_control = ALU_ADD;
                result_src  = RESULT_MEM;
            end

            
            // Stores
            // Address = rs1 + immediate
            

            OPCODE_STORE: begin
                mem_write   = 1'b1;
                alu_src     = 1'b1;
                alu_control = ALU_ADD;
            end

            
            // Conditional branches
            

            OPCODE_BRANCH: begin
                branch      = 1'b1;
                alu_src     = 1'b0;
                alu_control = ALU_SUB;
            end

            
            // JAL
            // rd = PC + 4
            

            OPCODE_JAL: begin
                reg_write  = 1'b1;
                jump       = 1'b1;
                result_src = RESULT_PC4;
            end

            
            // JALR
            // target = rs1 + immediate
            // rd = PC + 4
            

            OPCODE_JALR: begin
                reg_write   = 1'b1;
                jump        = 1'b1;
                jalr        = 1'b1;
                alu_src     = 1'b1;
                alu_control = ALU_ADD;
                result_src  = RESULT_PC4;
            end

            
            // LUI
            // rd = immediate
            //
            // We accomplish this as:
            // 0 + immediate
            

            OPCODE_LUI: begin
                reg_write   = 1'b1;
                alu_src     = 1'b1;
                alu_a_zero  = 1'b1;
                alu_control = ALU_ADD;
            end

            
            // AUIPC
            // rd = PC + immediate
            

            OPCODE_AUIPC: begin
                reg_write   = 1'b1;
                alu_src     = 1'b1;
                alu_a_pc    = 1'b1;
                alu_control = ALU_ADD;
            end

            
            // Unknown opcode
            

            default: begin
                illegal_instruction = 1'b1;
            end

        endcase
    end

endmodule
