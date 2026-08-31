`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 07/06/2026 10:39:01 AM
// Design Name: Nexys A7 RV32I Processor Top Level
// Module Name: nexys_a7_top
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Provides the board-level wrapper used to implement the RV32I processor on
// the Digilent Nexys A7-100T. Connects the processor to the board clock and
// reset interface and provides the logic required for FPGA operation.
//
// Dependencies:
// rv32i_cpu.sv
//
// Revision:
// Revision 0.01 - Initial FPGA top-level integration
//
// Additional Comments:
// Added after processor simulation was functional to begin synthesis,
// implementation, timing analysis, and hardware testing on the Nexys A7.
//
//////////////////////////////////////////////////////////////////////////////////


module nexys_a7_top (
    input  logic        CLK100MHZ,
    input  logic        BTNC,
    output logic [15:0] LED
);

    logic [31:0] debug_pc;
    logic        debug_wb_we;
    logic [4:0]  debug_wb_rd;
    logic [31:0] debug_wb_data;

    logic [15:0] display_value;

    logic clk_div2;
    logic clk50;

    // Divide the 100 MHz board clock down to 50 MHz
    always_ff @(posedge CLK100MHZ) begin
        if (BTNC)
            clk_div2 <= 1'b0;
        else
            clk_div2 <= ~clk_div2;
    end

    // Put the divided clock onto the FPGA global clock network
    BUFG cpu_clk_buf (
        .I(clk_div2),
        .O(clk50)
    );

    // RV32I processor
    rv32i_cpu cpu (
        .clk(clk50),
        .reset(BTNC),

        .debug_pc(debug_pc),
        .debug_wb_we(debug_wb_we),
        .debug_wb_rd(debug_wb_rd),
        .debug_wb_data(debug_wb_data)
    );

    // Capture x17 when it is written
    always_ff @(posedge clk50) begin
        if (BTNC)
            display_value <= 16'd0;
        else if (debug_wb_we && (debug_wb_rd == 5'd17))
            display_value <= debug_wb_data[15:0];
    end

    // Display result on Nexys A7 LEDs
    assign LED = display_value;

endmodule