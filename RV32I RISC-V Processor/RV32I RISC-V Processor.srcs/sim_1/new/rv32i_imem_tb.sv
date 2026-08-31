`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 05/16/2026 08:05:32 PM
// Design Name: RV32I Instruction Memory Verification Environment
// Module Name: rv32i_imem_tb
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Verifies instruction memory addressing and instruction retrieval. Exercises
// multiple program counter values to confirm that the expected 32-bit
// instruction is returned from each initialized memory location.
//
// Dependencies:
// rv32i_imem.sv
//
// Revision:
// Revision 0.01 - Initial testbench created
//
// Additional Comments:
// Used to verify instruction fetch behavior independently before connecting
// instruction memory to the program counter and processor datapath.
//
//////////////////////////////////////////////////////////////////////////////////

module rv32i_imem_tb;

    logic [31:0] address;
    logic [31:0] instruction;

    localparam NOP = 32'h0000_0013;

    rv32i_imem dut (
        .address(address),
        .instruction(instruction)
    );

    task automatic check_instruction(
        input logic [31:0] test_address,
        input logic [31:0] expected,
        input string       test_name
    );
    begin

        address = test_address;
        #10;

        if (instruction !== expected) begin
            $display("FAIL: %s", test_name);
            $display(" address=%h", address);
            $display(
                " expected instruction=%h actual=%h",
                expected,
                instruction
            );
            $fatal;
        end
        else begin
            $display(
                "PASS: %-30s address=%h instruction=%h",
                test_name,
                address,
                instruction
            );
        end

    end
    endtask

    initial begin

        // Default memory should contain NOPs

        check_instruction(
            32'h0000_0000,
            NOP,
            "default word 0"
        );

        check_instruction(
            32'h0000_0004,
            NOP,
            "default word 1"
        );

        // Manually load some test instructions
        

        dut.memory[0] = 32'h0050_0293;
        dut.memory[1] = 32'h00A0_0313;
        dut.memory[2] = 32'h0062_83B3;
        dut.memory[3] = 32'h0070_2023;

        // Address 0 -> memory[0]hhh
        check_instruction(
            32'h0000_0000,
            32'h0050_0293,
            "address 0"
        );

        // Address 4 -> memory[1]
        check_instruction(
            32'h0000_0004,
            32'h00A0_0313,
            "address 4"
        );

        // Address 8 -> memory[2]
        check_instruction(
            32'h0000_0008,
            32'h0062_83B3,
            "address 8"
        );

        // Address 12 -> memory[3]
        check_instruction(
            32'h0000_000C,
            32'h0070_2023,
            "address 12"
        );

        
        // Misaligned accesses should return NOP
        

        check_instruction(
            32'h0000_0001,
            NOP,
            "misaligned address 1"
        );

        check_instruction(
            32'h0000_0002,
            NOP,
            "misaligned address 2"
        );

        check_instruction(
            32'h0000_0003,
            NOP,
            "misaligned address 3"
        );

        
        // Out-of-range address should return NOP
        //
        // DEPTH = 256 words = 1024 bytes
        // Valid byte addresses are 0x000 through 0x3FC.
        

        check_instruction(
            32'h0000_0400,
            NOP,
            "out of range"
        );

        $display("");
        $display("");
        $display(" ALL INSTRUCTION MEMORY TESTS PASSED");
        $display("");

        $finish;
    end

endmodule
