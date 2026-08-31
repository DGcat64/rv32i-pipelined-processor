`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: N/A
// Engineer: DGcat64
//
// Create Date: 06/28/2026 06:45:00 PM
// Design Name: 5-Stage RV32I Pipelined Processor
// Module Name: rv32i_cpu
// Project Name: 5-Stage RV32I RISC-V Processor
// Target Devices: Digilent Nexys A7-100T (XC7A100T-1CSG324C)
// Tool Versions: AMD Vivado 2026.1
//
// Description:
// Integrates the processor datapath and control logic into a complete
// five-stage RV32I pipeline consisting of instruction fetch, instruction
// decode, execute, memory, and write-back stages.
//
// The processor connects the program counter, instruction memory, register
// file, immediate generator, ALU, branch unit, data memory, pipeline
// registers, forwarding logic, and hazard detection logic into a unified
// processor datapath.
//
// Pipeline dependencies are handled through operand forwarding and pipeline
// stalls where required. Control-flow instructions redirect instruction
// fetching when branch conditions are satisfied.
//
// Dependencies:
// rv32i_pc.sv
// rv32i_imem.sv
// if_id_reg.sv
// rv32i_control.sv
// rv32i_imm_gen.sv
// rv32i_regfile.sv
// id_ex_reg.sv
// rv32i_hazard_unit.sv
// rv32i_forwarding_unit.sv
// rv32i_alu.sv
// rv32i_branch_unit.sv
// ex_mem_reg.sv
// rv32i_dmem.sv
// mem_wb_reg.sv
//
// Revision:
// Revision 0.01 - Initial processor integration
//
// Additional Comments:
// Initial integration focused on connecting independently verified processor
// components into the complete pipelined datapath. Subsequent testing was
// used to debug pipeline timing, forwarding, stalls, branch handling, memory
// operations, and register write-back behavior.
//
//////////////////////////////////////////////////////////////////////////////////


module rv32i_cpu (
    input logic clk,
    input logic reset,
    // added for fpga board
    output logic [31:0] debug_pc,
    output logic        debug_wb_we,
    output logic [4:0]  debug_wb_rd,
    output logic [31:0] debug_wb_data
);

   
    // IF STAGE
   

    logic [31:0] pc_if;
    logic [31:0] instruction_if;

    logic        pc_stall;
    logic        redirect_ex;
    logic [31:0] redirect_pc_ex;

    rv32i_pc pc_unit (
        .clk(clk),
        .reset(reset),

        .stall(pc_stall),

        .redirect(redirect_ex),
        .redirect_pc(redirect_pc_ex),

        .pc(pc_if)
    );

    rv32i_imem instruction_memory (
        .address(pc_if),
        .instruction(instruction_if)
    );

   
    // IF/ID PIPELINE REGISTER
   

    logic        if_id_stall;
    logic        if_id_flush;

    logic [31:0] pc_id;
    logic [31:0] instruction_id;

    if_id_reg if_id (
        .clk(clk),
        .reset(reset),

        .stall(if_id_stall),
        .flush(if_id_flush),

        .pc_in(pc_if),
        .instruction_in(instruction_if),

        .pc_out(pc_id),
        .instruction_out(instruction_id)
    );

   
    // ID STAGE - INSTRUCTION FIELDS
   

    logic [6:0] opcode_id;
    logic [2:0] funct3_id;
    logic [6:0] funct7_id;

    logic [4:0] rs1_addr_id;
    logic [4:0] rs2_addr_id;
    logic [4:0] rd_addr_id;

    assign opcode_id   = instruction_id[6:0];
    assign funct3_id   = instruction_id[14:12];
    assign funct7_id   = instruction_id[31:25];

    assign rs1_addr_id = instruction_id[19:15];
    assign rs2_addr_id = instruction_id[24:20];
    assign rd_addr_id  = instruction_id[11:7];

   
    // ID STAGE - CONTROL UNIT
   

    logic       reg_write_id;
    logic       mem_read_id;
    logic       mem_write_id;
    logic       alu_src_id;
    logic       branch_id;
    logic       jump_id;
    logic       jalr_id;

    logic       alu_a_pc_id;
    logic       alu_a_zero_id;

    logic [1:0] result_src_id;
    logic [3:0] alu_control_id;

    logic       illegal_instruction_id;

    rv32i_control control_unit (
        .opcode(opcode_id),
        .funct3(funct3_id),
        .funct7(funct7_id),

        .reg_write(reg_write_id),
        .mem_read(mem_read_id),
        .mem_write(mem_write_id),
        .alu_src(alu_src_id),

        .branch(branch_id),
        .jump(jump_id),
        .jalr(jalr_id),

        .alu_a_pc(alu_a_pc_id),
        .alu_a_zero(alu_a_zero_id),

        .result_src(result_src_id),
        .alu_control(alu_control_id),

        .illegal_instruction(illegal_instruction_id)
    );

   
    // ID STAGE - IMMEDIATE GENERATOR
   

    logic [31:0] immediate_id;

    rv32i_imm_gen immediate_generator (
        .instruction(instruction_id),
        .immediate(immediate_id)
    );

   
    // ID STAGE - REGISTER FILE
   

    logic [31:0] rs1_data_id;
    logic [31:0] rs2_data_id;
    
    logic [31:0] rs1_data_id_bypassed; // these 2 wereadded for tb
    logic [31:0] rs2_data_id_bypassed;

    // These will eventually come from the WB stage.
    logic        reg_write_wb;
    logic [4:0]  rd_addr_wb;
    logic [31:0] writeback_data_wb;

    rv32i_regfile register_file (
        .clk(clk),

        .write_enable(reg_write_wb),

        .rs1_addr(rs1_addr_id),
        .rs2_addr(rs2_addr_id),

        .rd_addr(rd_addr_wb),
        .rd_data(writeback_data_wb),

        .rs1_data(rs1_data_id),
        .rs2_data(rs2_data_id)
    );


// WB -> ID BYPASS
//
// If WB writes a register that ID is reading on the same cycle,
// use the new WB value instead of the old register-file value.


always_comb begin

    rs1_data_id_bypassed = rs1_data_id;
    rs2_data_id_bypassed = rs2_data_id;

    if (
        reg_write_wb &&
        (rd_addr_wb != 5'd0) &&
        (rd_addr_wb == rs1_addr_id)
    )
        rs1_data_id_bypassed = writeback_data_wb;

    if (
        reg_write_wb &&
        (rd_addr_wb != 5'd0) &&
        (rd_addr_wb == rs2_addr_id)
    )
        rs2_data_id_bypassed = writeback_data_wb;

end

   
    // DETERMINE WHETHER ID INSTRUCTION USES RS1 / RS2
    //
    // Needed later by the load-use hazard unit.
   

    logic uses_rs1_id;
    logic uses_rs2_id;

    always_comb begin

        uses_rs1_id = 1'b0;
        uses_rs2_id = 1'b0;

        case (opcode_id)

            // R-type
            7'b0110011: begin
                uses_rs1_id = 1'b1;
                uses_rs2_id = 1'b1;
            end

            // I-type arithmetic
            7'b0010011: begin
                uses_rs1_id = 1'b1;
                uses_rs2_id = 1'b0;
            end

            // Loads
            7'b0000011: begin
                uses_rs1_id = 1'b1;
                uses_rs2_id = 1'b0;
            end

            // Stores
            7'b0100011: begin
                uses_rs1_id = 1'b1;
                uses_rs2_id = 1'b1;
            end

            // Conditional branches
            7'b1100011: begin
                uses_rs1_id = 1'b1;
                uses_rs2_id = 1'b1;
            end

            // JALR
            7'b1100111: begin
                uses_rs1_id = 1'b1;
                uses_rs2_id = 1'b0;
            end

            // LUI, AUIPC, JAL use neither source register
            default: begin
                uses_rs1_id = 1'b0;
                uses_rs2_id = 1'b0;
            end

        endcase

    end

   
    // ID/EX PIPELINE REGISTER
   

    logic id_ex_flush;

    logic [31:0] pc_ex;
    logic [31:0] rs1_data_ex;
    logic [31:0] rs2_data_ex;
    logic [31:0] immediate_ex;

    logic [4:0] rs1_addr_ex;
    logic [4:0] rs2_addr_ex;
    logic [4:0] rd_addr_ex;

    logic [2:0] funct3_ex;

    logic       reg_write_ex;
    logic       mem_read_ex;
    logic       mem_write_ex;
    logic       alu_src_ex;
    logic       branch_ex;
    logic       jump_ex;
    logic       jalr_ex;

    logic       alu_a_pc_ex;
    logic       alu_a_zero_ex;

    logic [1:0] result_src_ex;
    logic [3:0] alu_control_ex;

    id_ex_reg id_ex (
        .clk(clk),
        .reset(reset),
        .flush(id_ex_flush),
        .pc_in(pc_id),
        
        .rs1_data_in(rs1_data_id_bypassed), // added for tb
        .rs2_data_in(rs2_data_id_bypassed),
       // .rs1_data_in(rs1_data_id),
       // .rs2_data_in(rs2_data_id),
        .immediate_in(immediate_id),

        .rs1_addr_in(rs1_addr_id),
        .rs2_addr_in(rs2_addr_id),
        .rd_addr_in(rd_addr_id),

        .funct3_in(funct3_id),

        .reg_write_in(reg_write_id),
        .mem_read_in(mem_read_id),
        .mem_write_in(mem_write_id),
        .alu_src_in(alu_src_id),

        .branch_in(branch_id),
        .jump_in(jump_id),
        .jalr_in(jalr_id),

        .alu_a_pc_in(alu_a_pc_id),
        .alu_a_zero_in(alu_a_zero_id),

        .result_src_in(result_src_id),
        .alu_control_in(alu_control_id),

        .pc_out(pc_ex),
        .rs1_data_out(rs1_data_ex),
        .rs2_data_out(rs2_data_ex),
        .immediate_out(immediate_ex),

        .rs1_addr_out(rs1_addr_ex),
        .rs2_addr_out(rs2_addr_ex),
        .rd_addr_out(rd_addr_ex),

        .funct3_out(funct3_ex),

        .reg_write_out(reg_write_ex),
        .mem_read_out(mem_read_ex),
        .mem_write_out(mem_write_ex),
        .alu_src_out(alu_src_ex),

        .branch_out(branch_ex),
        .jump_out(jump_ex),
        .jalr_out(jalr_ex),

        .alu_a_pc_out(alu_a_pc_ex),
        .alu_a_zero_out(alu_a_zero_ex),

        .result_src_out(result_src_ex),
        .alu_control_out(alu_control_ex)
    );

  
    // TEMPORARY TIE-OFFS
    //
    // These are only here while I built the CPU incrementally.
    // They will be replaced by real hazard, branch, and WB logic.
  

   // assign pc_stall      = 1'b0;
   // assign if_id_stall   = 1'b0;
   // assign if_id_flush   = 1'b0;
   // assign id_ex_flush   = 1'b0;

   // assign redirect_ex    = 1'b0;
   // assign redirect_pc_ex = 32'd0;

    //assign reg_write_wb      = 1'b0;
    //assign rd_addr_wb        = 5'd0;
    // assign writeback_data_wb = 32'd0;
    
       
    // HAZARD DETECTION
   

    logic hazard_id_ex_flush;

    rv32i_hazard_unit hazard_unit (
        .if_id_rs1(rs1_addr_id),
        .if_id_rs2(rs2_addr_id),

        .uses_rs1(uses_rs1_id),
        .uses_rs2(uses_rs2_id),

        .id_ex_rd(rd_addr_ex),
        .id_ex_mem_read(mem_read_ex),

        .pc_stall(pc_stall),
        .if_id_stall(if_id_stall),
        .id_ex_flush(hazard_id_ex_flush)
    );

   
    // EX/MEM SIGNAL DECLARATIONS
    //
    // Declared here because the forwarding unit needs to know
    // what instruction is currently in the MEM stage.
   

    logic [31:0] alu_result_mem;
    logic [31:0] rs2_data_mem;
    logic [31:0] pc_plus4_mem;
    logic [31:0] mem_read_data_mem; // After 2nd RTL Analysis
    logic [4:0]  rd_addr_mem;
    logic [2:0]  funct3_mem;

    logic        reg_write_mem;
    logic        mem_read_mem;
    logic        mem_write_mem;
    logic [1:0]  result_src_mem;

   
    // EX STAGE - FORWARDING UNIT
   

    logic [1:0] forward_a_ex;
    logic [1:0] forward_b_ex;

    rv32i_forwarding_unit forwarding_unit (
        .id_ex_rs1(rs1_addr_ex),
        .id_ex_rs2(rs2_addr_ex),

        .ex_mem_rd(rd_addr_mem),
        .ex_mem_reg_write(reg_write_mem),

        .mem_wb_rd(rd_addr_wb),
        .mem_wb_reg_write(reg_write_wb),

        .forward_a(forward_a_ex),
        .forward_b(forward_b_ex)
    );

   
    // EX STAGE - FORWARDED OPERANDS
   

    logic [31:0] forwarded_rs1_ex;
    logic [31:0] forwarded_rs2_ex;

    logic [31:0] forward_value_mem;

    // Most MEM-stage results come directly from the ALU.
    // JAL/JALR instead write PC+4.
   
   // replaced
    //assign forward_value_mem =
      //  (result_src_mem == 2'b10)
      //  ? pc_plus4_mem
       // : alu_result_mem;
    assign forward_value_mem =
        (result_src_mem == 2'b10) ? pc_plus4_mem :
        (result_src_mem == 2'b01) ? mem_read_data_mem :
                                   alu_result_mem;

    always_comb begin

        case (forward_a_ex)

            2'b00:
                forwarded_rs1_ex = rs1_data_ex;

            2'b01:
                forwarded_rs1_ex = writeback_data_wb;

            2'b10:
                forwarded_rs1_ex = forward_value_mem;

            default:
                forwarded_rs1_ex = rs1_data_ex;

        endcase

        case (forward_b_ex)

            2'b00:
                forwarded_rs2_ex = rs2_data_ex;

            2'b01:
                forwarded_rs2_ex = writeback_data_wb;

            2'b10:
                forwarded_rs2_ex = forward_value_mem;

            default:
                forwarded_rs2_ex = rs2_data_ex;

        endcase

    end

   
    // EX STAGE - ALU OPERAND SELECTION
   

    logic [31:0] alu_operand_a_ex;
    logic [31:0] alu_operand_b_ex;

    always_comb begin

        // Operand A
        if (alu_a_zero_ex)
            alu_operand_a_ex = 32'd0;

        else if (alu_a_pc_ex)
            alu_operand_a_ex = pc_ex;

        else
            alu_operand_a_ex = forwarded_rs1_ex;


        // Operand B
        if (alu_src_ex)
            alu_operand_b_ex = immediate_ex;

        else
            alu_operand_b_ex = forwarded_rs2_ex;

    end

   
    // EX STAGE - ALU
   

    logic [31:0] alu_result_ex;
    logic        alu_zero_ex;

    rv32i_alu alu (
        .a(alu_operand_a_ex),
        .b(alu_operand_b_ex),

        .alu_control(alu_control_ex),

        .result(alu_result_ex),
        .zero(alu_zero_ex)
    );

   
    // EX STAGE - BRANCH COMPARISON
    //
    // Branches must compare the FORWARDED register values.
   

    logic branch_taken_ex;

    rv32i_branch_unit branch_unit (
        .a(forwarded_rs1_ex),
        .b(forwarded_rs2_ex),
        .funct3(funct3_ex),

        .branch_taken(branch_taken_ex)
    );

   
    // EX STAGE - PC REDIRECTION
   

    assign redirect_ex =
        jump_ex ||
        (branch_ex && branch_taken_ex);

    always_comb begin

        // JALR:
        // target = (rs1 + immediate) & ~1
        if (jalr_ex) begin
            redirect_pc_ex =
                (forwarded_rs1_ex + immediate_ex)
                & 32'hFFFF_FFFE;
        end

        // JAL and conditional branches:
        // target = PC + immediate
        else begin
            redirect_pc_ex =
                pc_ex + immediate_ex;
        end

    end

   
    // PIPELINE FLUSH CONTROL
   

    // A redirect means the instructions currently in IF and ID
    // are on the wrong path.
    assign if_id_flush = redirect_ex;

    // ID/EX is flushed either because:
    //
    // 1. A load-use hazard requires a bubble
    // 2. A branch/jump redirects execution
    assign id_ex_flush =
        hazard_id_ex_flush ||
        redirect_ex;

   
    // PC + 4
   

    logic [31:0] pc_plus4_ex;

    assign pc_plus4_ex = pc_ex + 32'd4;

   
    // EX/MEM PIPELINE REGISTER
   

    ex_mem_reg ex_mem (
        .clk(clk),
        .reset(reset),

        // Do NOT flush the branch/jump itself.
        // Only younger instructions are flushed.
        .flush(1'b0),

        .alu_result_in(alu_result_ex),

        // Forwarded rs2 is important for stores.
        .rs2_data_in(forwarded_rs2_ex),

        .pc_plus4_in(pc_plus4_ex),

        .rd_addr_in(rd_addr_ex),
        .funct3_in(funct3_ex),

        .reg_write_in(reg_write_ex),
        .mem_read_in(mem_read_ex),
        .mem_write_in(mem_write_ex),

        .result_src_in(result_src_ex),

        .alu_result_out(alu_result_mem),
        .rs2_data_out(rs2_data_mem),
        .pc_plus4_out(pc_plus4_mem),

        .rd_addr_out(rd_addr_mem),
        .funct3_out(funct3_mem),

        .reg_write_out(reg_write_mem),
        .mem_read_out(mem_read_mem),
        .mem_write_out(mem_write_mem),

        .result_src_out(result_src_mem)
    );

   
    // TEMPORARY WB TIE-OFFS
    //
    // The MEM and WB stages are coming next.
   

    // assign reg_write_wb      = 1'b0;
    // assign rd_addr_wb        = 5'd0;
    // assign writeback_data_wb = 32'd0;
    
    
    
       
    // MEM STAGE - DATA MEMORY
   

    rv32i_dmem data_memory (
        .clk(clk),

        .mem_read(mem_read_mem),
        .mem_write(mem_write_mem),

        .funct3(funct3_mem),

        .address(alu_result_mem),
        .write_data(rs2_data_mem),

        .read_data(mem_read_data_mem)
    );

   
    // MEM/WB SIGNALS
   

    logic [31:0] alu_result_wb;
    logic [31:0] mem_data_wb;
    logic [31:0] pc_plus4_wb;

    logic [1:0] result_src_wb;

   
    // MEM/WB PIPELINE REGISTER
   

    mem_wb_reg mem_wb (
        .clk(clk),
        .reset(reset),

        // Instructions reaching MEM/WB are older, valid
        // instructions and should not be killed by an EX redirect.
        .flush(1'b0),

        .alu_result_in(alu_result_mem),
        .mem_data_in(mem_read_data_mem),
        .pc_plus4_in(pc_plus4_mem),

        .rd_addr_in(rd_addr_mem),

        .reg_write_in(reg_write_mem),
        .result_src_in(result_src_mem),

        .alu_result_out(alu_result_wb),
        .mem_data_out(mem_data_wb),
        .pc_plus4_out(pc_plus4_wb),

        .rd_addr_out(rd_addr_wb),

        .reg_write_out(reg_write_wb),
        .result_src_out(result_src_wb)
    );

   
    // WB STAGE - RESULT SELECTION
   

    always_comb begin

        case (result_src_wb)

            // Normal ALU result
            2'b00:
                writeback_data_wb = alu_result_wb;

            // Load result
            2'b01:
                writeback_data_wb = mem_data_wb;

            // JAL / JALR link address
            2'b10:
                writeback_data_wb = pc_plus4_wb;

            default:
                writeback_data_wb = 32'd0;

        endcase

    end
    
   
    // DEBUG OUTPUTS
    // Used by the FPGA top-level module
   

    assign debug_pc      = pc_if;
    assign debug_wb_we   = reg_write_wb;
    assign debug_wb_rd   = rd_addr_wb;
    assign debug_wb_data = writeback_data_wb;
 // existing rv32i_cpu_tb.sv instance doesn't connect these new outputs.  okay in SystemVerilog because testbench uses named connections
 // ; Vivado may give an unconnected-port warning, but the simulation remains valid.
 
endmodule
