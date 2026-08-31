`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 06/04/2026 07:00:51 AM
// Design Name: RV32I Data Memory
// Module Name: rv32i_dmem
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Implements byte-addressable data memory for RV32I load and store
// instructions. Supports byte, halfword, and word accesses along with
// signed and unsigned extension behavior for load operations.
//
// Dependencies:
// None
//
// Revision:
// Revision 0.01 - Initial module created
//
// Additional Comments:
// Provides the memory interface used by the processor MEM stage.
//
//////////////////////////////////////////////////////////////////////////////////


module rv32i_dmem #(
    parameter DEPTH_BYTES = 64 // changed from 1024 because implementation was taking too long 
)(
    input  logic        clk,

    input  logic        mem_read,
    input  logic        mem_write,

    input  logic [2:0]  funct3,

    input  logic [31:0] address,
    input  logic [31:0] write_data,

    output logic [31:0] read_data
);

    // Byte-addressable data memory
    logic [7:0] memory [0:DEPTH_BYTES-1];

    integer i;

    // Initialize memory to zero for simulation
    initial begin
        for (i = 0; i < DEPTH_BYTES; i = i + 1)
            memory[i] = 8'd0;
    end

   
    // LOADS
   

    always_comb begin

        read_data = 32'd0;

        if (mem_read) begin

            case (funct3)

                //--------------------------------------------
                // LB - signed byte
                //--------------------------------------------
                3'b000: begin
                    if (address < DEPTH_BYTES) begin
                        read_data = {
                            {24{memory[address][7]}},
                            memory[address]
                        };
                    end
                end

                //--------------------------------------------
                // LH - signed halfword
                //--------------------------------------------
                3'b001: begin
                    if (
                        (address[0] == 1'b0) &&
                        ((address + 1) < DEPTH_BYTES)
                    ) begin

                        read_data = {
                            {16{memory[address + 1][7]}},
                            memory[address + 1],
                            memory[address]
                        };

                    end
                end

                //--------------------------------------------
                // LW - 32-bit word
                //--------------------------------------------
                3'b010: begin
                    if (
                        (address[1:0] == 2'b00) &&
                        ((address + 3) < DEPTH_BYTES)
                    ) begin

                        read_data = {
                            memory[address + 3],
                            memory[address + 2],
                            memory[address + 1],
                            memory[address]
                        };

                    end
                end

                //--------------------------------------------
                // LBU - unsigned byte
                //--------------------------------------------
                3'b100: begin
                    if (address < DEPTH_BYTES) begin
                        read_data = {
                            24'd0,
                            memory[address]
                        };
                    end
                end

                //--------------------------------------------
                // LHU - unsigned halfword
                //--------------------------------------------
                3'b101: begin
                    if (
                        (address[0] == 1'b0) &&
                        ((address + 1) < DEPTH_BYTES)
                    ) begin

                        read_data = {
                            16'd0,
                            memory[address + 1],
                            memory[address]
                        };

                    end
                end

                default: begin
                    read_data = 32'd0;
                end

            endcase
        end

    end

   
    // STORES
   

    always_ff @(posedge clk) begin

        if (mem_write) begin

            case (funct3)

                //--------------------------------------------
                // SB - store byte
                //--------------------------------------------
                3'b000: begin
                    if (address < DEPTH_BYTES)
                        memory[address] <= write_data[7:0];
                end

                //--------------------------------------------
                // SH - store halfword
                //--------------------------------------------
                3'b001: begin
                    if (
                        (address[0] == 1'b0) &&
                        ((address + 1) < DEPTH_BYTES)
                    ) begin

                        memory[address]     <= write_data[7:0];
                        memory[address + 1] <= write_data[15:8];

                    end
                end

                //--------------------------------------------
                // SW - store word
                //--------------------------------------------
                3'b010: begin
                    if (
                        (address[1:0] == 2'b00) &&
                        ((address + 3) < DEPTH_BYTES)
                    ) begin

                        memory[address]     <= write_data[7:0];
                        memory[address + 1] <= write_data[15:8];
                        memory[address + 2] <= write_data[23:16];
                        memory[address + 3] <= write_data[31:24];

                    end
                end

                default: begin
                    // Unsupported store type: do nothing
                end

            endcase
        end

    end

endmodule