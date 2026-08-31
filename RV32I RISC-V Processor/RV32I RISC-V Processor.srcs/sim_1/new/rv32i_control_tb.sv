`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 05/28/2026 08:25:00 AM
// Design Name: RV32I Control Unit Verification Environment
// Module Name: rv32i_control_tb
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Verifies instruction decoding and control signal generation for the
// supported RV32I instruction classes. Confirms that representative opcodes
// produce the expected datapath and write-back control settings.
//
// Dependencies:
// rv32i_control.sv
//
// Revision:
// Revision 0.01 - Initial testbench created
//
// Additional Comments:
// Control signals are verified independently before being propagated through
// the processor pipeline registers.
//
//////////////////////////////////////////////////////////////////////////////////


module rv32i_control_tb;

    logic [6:0] opcode;
    logic [2:0] funct3;
    logic [6:0] funct7;

    logic       reg_write;
    logic       mem_read;
    logic       mem_write;
    logic       alu_src;
    logic       branch;
    logic       jump;
    logic       jalr;
    logic       alu_a_pc;
    logic       alu_a_zero;
    logic [1:0] result_src;
    logic [3:0] alu_control;
    logic       illegal_instruction;

   
    // ALU control values
   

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

    localparam RESULT_ALU = 2'b00;
    localparam RESULT_MEM = 2'b01;
    localparam RESULT_PC4 = 2'b10;

   
    // DUT
   

    rv32i_control dut (
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),

        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .alu_src(alu_src),
        .branch(branch),
        .jump(jump),
        .jalr(jalr),

        .alu_a_pc(alu_a_pc),
        .alu_a_zero(alu_a_zero),

        .result_src(result_src),
        .alu_control(alu_control),

        .illegal_instruction(illegal_instruction)
    );

   
    // Test helper
   

    task automatic check_control(
        input logic [6:0] test_opcode,
        input logic [2:0] test_funct3,
        input logic [6:0] test_funct7,

        input logic       exp_reg_write,
        input logic       exp_mem_read,
        input logic       exp_mem_write,
        input logic       exp_alu_src,
        input logic       exp_branch,
        input logic       exp_jump,
        input logic       exp_jalr,
        input logic       exp_alu_a_pc,
        input logic       exp_alu_a_zero,
        input logic [1:0] exp_result_src,
        input logic [3:0] exp_alu_control,
        input logic       exp_illegal,

        input string      test_name
    );
    begin

        opcode = test_opcode;
        funct3 = test_funct3;
        funct7 = test_funct7;

        #10;

        if (
            reg_write           !== exp_reg_write     ||
            mem_read            !== exp_mem_read      ||
            mem_write           !== exp_mem_write     ||
            alu_src             !== exp_alu_src       ||
            branch              !== exp_branch        ||
            jump                !== exp_jump          ||
            jalr                !== exp_jalr           ||
            alu_a_pc            !== exp_alu_a_pc       ||
            alu_a_zero          !== exp_alu_a_zero     ||
            result_src          !== exp_result_src     ||
            alu_control         !== exp_alu_control    ||
            illegal_instruction !== exp_illegal
        ) begin

            $display("FAIL: %s", test_name);

            $display(
                " reg_write: expected=%b actual=%b",
                exp_reg_write, reg_write
            );

            $display(
                " mem_read:  expected=%b actual=%b",
                exp_mem_read, mem_read
            );

            $display(
                " mem_write: expected=%b actual=%b",
                exp_mem_write, mem_write
            );

            $display(
                " alu_src:   expected=%b actual=%b",
                exp_alu_src, alu_src
            );

            $display(
                " branch:    expected=%b actual=%b",
                exp_branch, branch
            );

            $display(
                " jump:      expected=%b actual=%b",
                exp_jump, jump
            );

            $display(
                " jalr:      expected=%b actual=%b",
                exp_jalr, jalr
            );

            $display(
                " alu_a_pc:  expected=%b actual=%b",
                exp_alu_a_pc, alu_a_pc
            );

            $display(
                " alu_a_zero: expected=%b actual=%b",
                exp_alu_a_zero, alu_a_zero
            );

            $display(
                " result_src: expected=%b actual=%b",
                exp_result_src, result_src
            );

            $display(
                " alu_control: expected=%b actual=%b",
                exp_alu_control, alu_control
            );

            $display(
                " illegal: expected=%b actual=%b",
                exp_illegal, illegal_instruction
            );

            $fatal;
        end

        else begin
            $display(
                "PASS: %-10s alu_control=%b",
                test_name,
                alu_control
            );
        end

    end
    endtask

    initial begin

       
        // R-type instructions
       

        check_control(
            7'b0110011, 3'b000, 7'b0000000,
            1,0,0,0,0,0,0,0,0,
            RESULT_ALU, ALU_ADD, 0,
            "ADD"
        );

        check_control(
            7'b0110011, 3'b000, 7'b0100000,
            1,0,0,0,0,0,0,0,0,
            RESULT_ALU, ALU_SUB, 0,
            "SUB"
        );

        check_control(
            7'b0110011, 3'b001, 7'b0000000,
            1,0,0,0,0,0,0,0,0,
            RESULT_ALU, ALU_SLL, 0,
            "SLL"
        );

        check_control(
            7'b0110011, 3'b010, 7'b0000000,
            1,0,0,0,0,0,0,0,0,
            RESULT_ALU, ALU_SLT, 0,
            "SLT"
        );

        check_control(
            7'b0110011, 3'b011, 7'b0000000,
            1,0,0,0,0,0,0,0,0,
            RESULT_ALU, ALU_SLTU, 0,
            "SLTU"
        );

        check_control(
            7'b0110011, 3'b100, 7'b0000000,
            1,0,0,0,0,0,0,0,0,
            RESULT_ALU, ALU_XOR, 0,
            "XOR"
        );

        check_control(
            7'b0110011, 3'b101, 7'b0000000,
            1,0,0,0,0,0,0,0,0,
            RESULT_ALU, ALU_SRL, 0,
            "SRL"
        );

        check_control(
            7'b0110011, 3'b101, 7'b0100000,
            1,0,0,0,0,0,0,0,0,
            RESULT_ALU, ALU_SRA, 0,
            "SRA"
        );

        check_control(
            7'b0110011, 3'b110, 7'b0000000,
            1,0,0,0,0,0,0,0,0,
            RESULT_ALU, ALU_OR, 0,
            "OR"
        );

        check_control(
            7'b0110011, 3'b111, 7'b0000000,
            1,0,0,0,0,0,0,0,0,
            RESULT_ALU, ALU_AND, 0,
            "AND"
        );

       
        // I-type arithmetic
       

        check_control(
            7'b0010011, 3'b000, 7'b0000000,
            1,0,0,1,0,0,0,0,0,
            RESULT_ALU, ALU_ADD, 0,
            "ADDI"
        );

        check_control(
            7'b0010011, 3'b010, 7'b0000000,
            1,0,0,1,0,0,0,0,0,
            RESULT_ALU, ALU_SLT, 0,
            "SLTI"
        );

        check_control(
            7'b0010011, 3'b011, 7'b0000000,
            1,0,0,1,0,0,0,0,0,
            RESULT_ALU, ALU_SLTU, 0,
            "SLTIU"
        );

        check_control(
            7'b0010011, 3'b100, 7'b0000000,
            1,0,0,1,0,0,0,0,0,
            RESULT_ALU, ALU_XOR, 0,
            "XORI"
        );

        check_control(
            7'b0010011, 3'b110, 7'b0000000,
            1,0,0,1,0,0,0,0,0,
            RESULT_ALU, ALU_OR, 0,
            "ORI"
        );

        check_control(
            7'b0010011, 3'b111, 7'b0000000,
            1,0,0,1,0,0,0,0,0,
            RESULT_ALU, ALU_AND, 0,
            "ANDI"
        );

        check_control(
            7'b0010011, 3'b001, 7'b0000000,
            1,0,0,1,0,0,0,0,0,
            RESULT_ALU, ALU_SLL, 0,
            "SLLI"
        );

        check_control(
            7'b0010011, 3'b101, 7'b0000000,
            1,0,0,1,0,0,0,0,0,
            RESULT_ALU, ALU_SRL, 0,
            "SRLI"
        );

        check_control(
            7'b0010011, 3'b101, 7'b0100000,
            1,0,0,1,0,0,0,0,0,
            RESULT_ALU, ALU_SRA, 0,
            "SRAI"
        );

       
        // Load
       

        check_control(
            7'b0000011, 3'b010, 7'b0000000,
            1,1,0,1,0,0,0,0,0,
            RESULT_MEM, ALU_ADD, 0,
            "LW"
        );

       
        // Store
       

        check_control(
            7'b0100011, 3'b010, 7'b0000000,
            0,0,1,1,0,0,0,0,0,
            RESULT_ALU, ALU_ADD, 0,
            "SW"
        );

       
        // Branch
       

        check_control(
            7'b1100011, 3'b000, 7'b0000000,
            0,0,0,0,1,0,0,0,0,
            RESULT_ALU, ALU_SUB, 0,
            "BEQ"
        );

       
        // JAL
       

        check_control(
            7'b1101111, 3'b000, 7'b0000000,
            1,0,0,0,0,1,0,0,0,
            RESULT_PC4, ALU_ADD, 0,
            "JAL"
        );

       
        // JALR
       

        check_control(
            7'b1100111, 3'b000, 7'b0000000,
            1,0,0,1,0,1,1,0,0,
            RESULT_PC4, ALU_ADD, 0,
            "JALR"
        );

       
        // LUI
       

        check_control(
            7'b0110111, 3'b000, 7'b0000000,
            1,0,0,1,0,0,0,0,1,
            RESULT_ALU, ALU_ADD, 0,
            "LUI"
        );

       
        // AUIPC
       

        check_control(
            7'b0010111, 3'b000, 7'b0000000,
            1,0,0,1,0,0,0,1,0,
            RESULT_ALU, ALU_ADD, 0,
            "AUIPC"
        );

       
        // Invalid opcode
       

        check_control(
            7'b1111111, 3'b000, 7'b0000000,
            0,0,0,0,0,0,0,0,0,
            RESULT_ALU, ALU_ADD, 1,
            "ILLEGAL"
        );

        $display("");
        $display("");
        $display(" ALL CONTROL UNIT TESTS PASSED");
        $display("");

        $finish;
    end

endmodule