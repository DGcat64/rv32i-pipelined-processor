`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 05/16/2026 06:45:10 PM
// Design Name: RV32I Instruction Memory
// Module Name: rv32i_imem
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Implements the processor instruction memory used during the fetch stage.
// Converts the program counter address into a word-aligned memory index and
// returns the corresponding 32-bit RV32I instruction.
//
// Dependencies:
// None
//
// Revision:
// Revision 0.01 - Initial module created
//
// Additional Comments:
// Designed for simulation and FPGA implementation of small RV32I test
// programs used during processor development.
//
//////////////////////////////////////////////////////////////////////////////////


module rv32i_imem #(
    parameter DEPTH = 256
)(
    input  logic [31:0] address,
    output logic [31:0] instruction
);

    // 256 words × 32 bits by default
    logic [31:0] memory [0:DEPTH-1];

    integer i;

    // Initialize unused instruction memory to RISC-V NOPs (replaced for fpga)
    //initial begin
    //    for (i = 0; i < DEPTH; i = i + 1)
    //        memory[i] = 32'h0000_0013;
    //end
    
    initial begin
    
    // Fill unused instruction memory with RISC-V NOPs
        for (i = 0; i < DEPTH; i = i + 1)
            memory[i] = 32'h0000_0013;

    // Load the FPGA demonstration program
     $readmemh("demo_program.mem", memory, 0, 25);

end
    
    always_comb begin

        // RV32I instructions must be 4-byte aligned.
        // For now, invalid/missaligned addresses return a NOP.
        if (
            (address[1:0] != 2'b00) ||
            ((address >> 2) >= DEPTH)
        )
            instruction = 32'h0000_0013;

        else
            instruction = memory[address >> 2];

    end

endmodule