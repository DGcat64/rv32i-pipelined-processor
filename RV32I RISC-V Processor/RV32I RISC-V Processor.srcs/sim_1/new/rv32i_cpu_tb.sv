`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 06/30/2026 10:10:35 PM
// Design Name: RV32I Processor Verification Environment
// Module Name: rv32i_cpu_tb
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// System-level testbench for the complete five-stage RV32I processor.
// Executes instruction sequences through the full pipeline and verifies
// interaction between the fetch, decode, execute, memory, and write-back
// stages.
//
// Test programs exercise arithmetic and logical instructions, register
// dependencies, forwarding paths, pipeline stalls, branch behavior, memory
// accesses, and final register write-back results.
//
// Dependencies:
// rv32i_cpu.sv
//
// Revision:
// Revision 0.01 - Initial processor testbench created
//
// Additional Comments:
// Used during final processor integration to verify behavior across multiple
// pipeline stages rather than testing individual modules in isolation.
// Debugging during this phase focused on instruction dependencies, memory
// operations, control-flow changes, and correct architectural state updates.
//
//////////////////////////////////////////////////////////////////////////////////


module rv32i_cpu_tb;

    logic clk;
    logic reset;

    rv32i_cpu dut (
        .clk(clk),
        .reset(reset)
    );

   
    // CLOCK
   

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

   
    // RISC-V INSTRUCTION ENCODERS
   

    function automatic [31:0] encode_r(
        input logic [6:0] funct7,
        input logic [4:0] rs2,
        input logic [4:0] rs1,
        input logic [2:0] funct3,
        input logic [4:0] rd,
        input logic [6:0] opcode
    );
        encode_r = {
            funct7,
            rs2,
            rs1,
            funct3,
            rd,
            opcode
        };
    endfunction


    function automatic [31:0] encode_i(
        input logic signed [31:0] imm,
        input logic [4:0] rs1,
        input logic [2:0] funct3,
        input logic [4:0] rd,
        input logic [6:0] opcode
    );
        encode_i = {
            imm[11:0],
            rs1,
            funct3,
            rd,
            opcode
        };
    endfunction


    function automatic [31:0] encode_s(
        input logic signed [31:0] imm,
        input logic [4:0] rs2,
        input logic [4:0] rs1,
        input logic [2:0] funct3,
        input logic [6:0] opcode
    );
        encode_s = {
            imm[11:5],
            rs2,
            rs1,
            funct3,
            imm[4:0],
            opcode
        };
    endfunction


    function automatic [31:0] encode_b(
        input logic signed [31:0] imm,
        input logic [4:0] rs2,
        input logic [4:0] rs1,
        input logic [2:0] funct3,
        input logic [6:0] opcode
    );
        encode_b = {
            imm[12],
            imm[10:5],
            rs2,
            rs1,
            funct3,
            imm[4:1],
            imm[11],
            opcode
        };
    endfunction


    function automatic [31:0] encode_u(
        input logic [19:0] imm20,
        input logic [4:0] rd,
        input logic [6:0] opcode
    );
        encode_u = {
            imm20,
            rd,
            opcode
        };
    endfunction


    function automatic [31:0] encode_j(
        input logic signed [31:0] imm,
        input logic [4:0] rd,
        input logic [6:0] opcode
    );
        encode_j = {
            imm[20],
            imm[10:1],
            imm[11],
            imm[19:12],
            rd,
            opcode
        };
    endfunction

   
    // REGISTER CHECK
   

    task automatic check_reg(
        input integer reg_num,
        input logic [31:0] expected,
        input string test_name
    );

        logic [31:0] actual;

    begin

        actual = dut.register_file.registers[reg_num];

        if (actual !== expected) begin

            $display(
                "FAIL: %-25s x%0d expected=%h actual=%h",
                test_name,
                reg_num,
                expected,
                actual
            );

            $fatal;

        end

        else begin

            $display(
                "PASS: %-25s x%0d = %h",
                test_name,
                reg_num,
                actual
            );

        end

    end
    endtask

   
    // DATA MEMORY WORD CHECK
   

    task automatic check_mem_word(
        input integer base_address,
        input logic [31:0] expected,
        input string test_name
    );

        logic [31:0] actual;

    begin

        actual = {
            dut.data_memory.memory[base_address + 3],
            dut.data_memory.memory[base_address + 2],
            dut.data_memory.memory[base_address + 1],
            dut.data_memory.memory[base_address]
        };

        if (actual !== expected) begin

            $display(
                "FAIL: %-25s mem[%0d] expected=%h actual=%h",
                test_name,
                base_address,
                expected,
                actual
            );

            $fatal;

        end

        else begin

            $display(
                "PASS: %-25s mem[%0d] = %h",
                test_name,
                base_address,
                actual
            );

        end

    end
    endtask

   
    // TEST PROGRAM
   

    initial begin

        reset = 1'b1;

        // Wait until instruction memory's own initial block finishes.
        #1;

        
        // Address 0x00
        // ADDI x1, x0, 5
        // x1 = 5
        

        dut.instruction_memory.memory[0] =
            encode_i(
                32'sd5,
                5'd0,
                3'b000,
                5'd1,
                7'b0010011
            );

        
        // 0x04
        // ADDI x2, x0, 7
        // x2 = 7
        

        dut.instruction_memory.memory[1] =
            encode_i(
                32'sd7,
                5'd0,
                3'b000,
                5'd2,
                7'b0010011
            );

        
        // 0x08
        // ADD x3, x1, x2
        //
        // Tests forwarding.
        // x3 = 12
        

        dut.instruction_memory.memory[2] =
            encode_r(
                7'b0000000,
                5'd2,
                5'd1,
                3'b000,
                5'd3,
                7'b0110011
            );

        
        // 0x0C
        // SUB x4, x3, x1
        //
        // x4 = 12 - 5 = 7
        

        dut.instruction_memory.memory[3] =
            encode_r(
                7'b0100000,
                5'd1,
                5'd3,
                3'b000,
                5'd4,
                7'b0110011
            );

        
        // 0x10
        // SLLI x5, x4, 1
        //
        // x5 = 14
        

        dut.instruction_memory.memory[4] =
            encode_i(
                32'sd1,
                5'd4,
                3'b001,
                5'd5,
                7'b0010011
            );

        
        // 0x14
        // SW x5, 0(x0)
        //
        // Tests store-data forwarding.
        // memory[0] = 14
        

        dut.instruction_memory.memory[5] =
            encode_s(
                32'sd0,
                5'd5,
                5'd0,
                3'b010,
                7'b0100011
            );

        
        // 0x18
        // LW x6, 0(x0)
        //
        // x6 = 14
        

        dut.instruction_memory.memory[6] =
            encode_i(
                32'sd0,
                5'd0,
                3'b010,
                5'd6,
                7'b0000011
            );

        
        // 0x1C
        // ADD x7, x6, x1
        //
        // This is an intentional LOAD-USE HAZARD.
        //
        // Pipeline must stall one cycle.
        //
        // x7 = 14 + 5 = 19
        

        dut.instruction_memory.memory[7] =
            encode_r(
                7'b0000000,
                5'd1,
                5'd6,
                3'b000,
                5'd7,
                7'b0110011
            );

        
        // 0x20
        // BEQ x7, x0, +8
        //
        // NOT taken.
        

        dut.instruction_memory.memory[8] =
            encode_b(
                32'sd8,
                5'd0,
                5'd7,
                3'b000,
                7'b1100011
            );

        
        // 0x24
        // ADDI x8, x0, 1
        //
        // Must execute because previous branch is not taken.
        

        dut.instruction_memory.memory[9] =
            encode_i(
                32'sd1,
                5'd0,
                3'b000,
                5'd8,
                7'b0010011
            );

        
        // 0x28
        // BEQ x8, x8, +8
        //
        // TAKEN -> target = 0x30
        

        dut.instruction_memory.memory[10] =
            encode_b(
                32'sd8,
                5'd8,
                5'd8,
                3'b000,
                7'b1100011
            );

        
        // 0x2C
        // ADDI x9, x0, 99
        //
        // WRONG PATH. Must be flushed.
        

        dut.instruction_memory.memory[11] =
            encode_i(
                32'sd99,
                5'd0,
                3'b000,
                5'd9,
                7'b0010011
            );

        
        // 0x30
        // ADDI x9, x0, 9
        //
        // Branch target.
        // x9 = 9
        

        dut.instruction_memory.memory[12] =
            encode_i(
                32'sd9,
                5'd0,
                3'b000,
                5'd9,
                7'b0010011
            );

        
        // 0x34
        // LUI x10, 0x12345
        //
        // x10 = 0x12345000
        

        dut.instruction_memory.memory[13] =
            encode_u(
                20'h12345,
                5'd10,
                7'b0110111
            );

        
        // 0x38
        // AUIPC x11, 0x1
        //
        // x11 = 0x38 + 0x1000
        //     = 0x1038
        

        dut.instruction_memory.memory[14] =
            encode_u(
                20'h00001,
                5'd11,
                7'b0010111
            );

        
        // 0x3C
        // JAL x12, +8
        //
        // target = 0x44
        // x12 = PC + 4 = 0x40
        

        dut.instruction_memory.memory[15] =
            encode_j(
                32'sd8,
                5'd12,
                7'b1101111
            );

        
        // 0x40
        // ADDI x13, x0, 99
        //
        // WRONG PATH. Must be flushed by JAL.
        

        dut.instruction_memory.memory[16] =
            encode_i(
                32'sd99,
                5'd0,
                3'b000,
                5'd13,
                7'b0010011
            );

        
        // 0x44
        // ADDI x13, x0, 13
        //
        // x13 = 13
        

        dut.instruction_memory.memory[17] =
            encode_i(
                32'sd13,
                5'd0,
                3'b000,
                5'd13,
                7'b0010011
            );

        
        // 0x48
        // ADDI x14, x0, 0x58
        //
        // Gives JALR its target.
        

        dut.instruction_memory.memory[18] =
            encode_i(
                32'sd88,
                5'd0,
                3'b000,
                5'd14,
                7'b0010011
            );

        
        // 0x4C
        // JALR x15, 0(x14)
        //
        // target = 0x58
        // link   = 0x50
        //
        // Also tests forwarding x14 into JALR.
        

        dut.instruction_memory.memory[19] =
            encode_i(
                32'sd0,
                5'd14,
                3'b000,
                5'd15,
                7'b1100111
            );

        
        // 0x50
        // Wrong path
        

        dut.instruction_memory.memory[20] =
            encode_i(
                32'sd99,
                5'd0,
                3'b000,
                5'd16,
                7'b0010011
            );

        
        // 0x54
        // Wrong path
        

        dut.instruction_memory.memory[21] =
            encode_i(
                32'sd88,
                5'd0,
                3'b000,
                5'd16,
                7'b0010011
            );

        
        // 0x58
        // ADDI x16, x0, 16
        //
        // JALR target.
        

        dut.instruction_memory.memory[22] =
            encode_i(
                32'sd16,
                5'd0,
                3'b000,
                5'd16,
                7'b0010011
            );

        
        // 0x5C
        // SW x7, 4(x0)
        //
        // memory[4] = 19
        

        dut.instruction_memory.memory[23] =
            encode_s(
                32'sd4,
                5'd7,
                5'd0,
                3'b010,
                7'b0100011
            );

        
        // 0x60
        // ADDI x17, x0, 17
        

        dut.instruction_memory.memory[24] =
            encode_i(
                32'sd17,
                5'd0,
                3'b000,
                5'd17,
                7'b0010011
            );

        
        // 0x64
        // JAL x0, 0
        //
        // Infinite loop marking end of program.
        

        dut.instruction_memory.memory[25] =
            encode_j(
                32'sd0,
                5'd0,
                7'b1101111
            );

       
        // RESET PROCESSOR
       

        repeat (3)
            @(posedge clk);

        @(negedge clk);
        reset = 1'b0;

       
        // RUN PROGRAM
        //
        // 70 cycles leaves plenty of room for stalls and flushes.
       

        repeat (70)
            @(posedge clk);

        #1;

        $display("");
        $display("");
        $display(" CHECKING FINAL CPU STATE");
        $display("");

       
        // ARITHMETIC / FORWARDING
       

        check_reg(1,  32'd5,  "ADDI x1");
        check_reg(2,  32'd7,  "ADDI x2");
        check_reg(3,  32'd12, "ADD forwarding");
        check_reg(4,  32'd7,  "SUB forwarding");
        check_reg(5,  32'd14, "SLLI");

       
        // LOAD / STORE / HAZARD
       

        check_reg(6,  32'd14, "LW");
        check_reg(7,  32'd19, "load-use hazard");

        check_mem_word(
            0,
            32'd14,
            "SW result"
        );

        check_mem_word(
            4,
            32'd19,
            "final SW"
        );

       
        // BRANCHES
       

        check_reg(8, 32'd1, "not-taken branch");
        check_reg(9, 32'd9, "taken branch flush");

       
        // U-TYPE
       

        check_reg(
            10,
            32'h1234_5000,
            "LUI"
        );

        check_reg(
            11,
            32'h0000_1038,
            "AUIPC"
        );

       
        // JAL
       

        check_reg(
            12,
            32'h0000_0040,
            "JAL link"
        );

        check_reg(
            13,
            32'd13,
            "JAL flush"
        );

       
        // JALR
       

        check_reg(
            14,
            32'h0000_0058,
            "JALR target register"
        );

        check_reg(
            15,
            32'h0000_0050,
            "JALR link"
        );

        check_reg(
            16,
            32'd16,
            "JALR flush"
        );

        check_reg(
            17,
            32'd17,
            "final instruction"
        );

        $display("");
        $display("");
        $display(" ALL FULL CPU TESTS PASSED");
        $display("");

        $finish;

    end

endmodule
