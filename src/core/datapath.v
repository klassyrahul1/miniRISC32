// The Complete Multi-Cycle Datapath
`timescale 1ns / 1ps

module datapath(
    input clk,
    input reset,
    // Control Signals
    input reg_write_en,
    input [1:0] reg_dst,
    input [1:0] alu_src_a,
    input [1:0] alu_src_b,
    input ext_op,
    input [1:0] mem_to_reg,
    input pc_write_en,
    input [1:0] pc_src,
    input mem_read,
    input mem_write,
    input ir_write,
    input [3:0] alu_opcode,
    // Instruction Input
    input [31:0] instr_in,
    // Data I/O with Memory
    input [31:0] mem_read_data,
    output [31:0] mem_write_data,
    output [31:0] mem_addr,
    // PC Output
    output [31:0] pc_out,
    // Flags
    output zero_flag_out,
    output negative_flag_out,
    // Result register output
    output [31:0] result_reg_out,
    // Instruction Register output 
    output [31:0] ir_out
    );

    // Internal Wires
    wire [4:0] write_reg_addr;
    wire [31:0] sp_val;
    wire [31:0] reg_read_data1, reg_read_data2;
    wire [31:0] extended_immediate;
    wire [31:0] alu_in_a, alu_in_b;
    wire [31:0] alu_result;
    wire [31:0] cmov_result;
    wire [31:0] write_back_data;
    wire [31:0] jump_target;
    wire zero_flag, negative_flag;
    
    // Internal Registers
    reg [31:0] ir_reg;
    reg [31:0] reg_data1_buf;
    reg [31:0] reg_data2_buf;
    reg [31:0] alu_out_buf;

    // --- Instruction Register ---
    always @(posedge clk or posedge reset) begin
        if (reset)
            ir_reg <= 32'h00000000; // Initialize to NOP
        else if (ir_write)
            ir_reg <= instr_in;
    end
    
    // Export IR for control unit
    assign ir_out = ir_reg;
    
    // Deconstruct the instruction
    wire [5:0] opcode = ir_reg[31:26];
    wire [4:0] rs_addr = ir_reg[25:21];
    wire [4:0] rt_addr = ir_reg[20:16];
    wire [4:0] rd_addr = ir_reg[15:11];
    wire [15:0] immediate = ir_reg[15:0];

    // --- PC Unit ---
    pc_unit pc_unit_inst (
        .clk(clk),
        .reset(reset),
        .pc_write_en(pc_write_en),
        .pc_src(pc_src),
        .branch_target(alu_out_buf),
        .jump_target(jump_target),
        .ret_addr(mem_read_data),
        .pc_out(pc_out)
    );

    // --- Register Bank ---
    register_bank reg_file (
        .clk(clk),
        .we(reg_write_en),
        .r_addr1(rs_addr), 
        .r_addr2(rt_addr),      
        .w_addr(write_reg_addr),
        .w_data(write_back_data),
        .r_data1(reg_read_data1), 
        .r_data2(reg_read_data2), 
        .r_addr_out(5'd2),
        .r_data_out(result_reg_out)
    );

    // Stack Pointer read port
    assign sp_val = reg_file.reg_file[16];

    // Buffer register file outputs
    always @(posedge clk) begin
        reg_data1_buf <= reg_read_data1;
        reg_data2_buf <= reg_read_data2;
    end

    // Destination register MUX
    assign write_reg_addr = (reg_dst == 2'b00) ? rt_addr :
                            (reg_dst == 2'b01) ? rd_addr :
                            5'd16; // Stack pointer

    // --- Sign Extension ---
    sign_extend ext_unit (
        .imm_in(immediate),
        .ext_op(ext_op),
        .imm_out(extended_immediate)
    );

    // --- ALU Input MUXes ---
    assign alu_in_a = (alu_src_a == 2'b00) ? reg_data1_buf :
                      (alu_src_a == 2'b01) ? pc_out :
                      sp_val;

    assign alu_in_b = (alu_src_b == 2'b00) ? reg_data2_buf :
                      (alu_src_b == 2'b01) ? 32'd4 :
                      extended_immediate;

    // --- ALU ---
    ALU_32 alu_unit (
        .a(alu_in_a),
        .b(alu_in_b),
        .opcode(alu_opcode),
        .result(alu_result),
        .zero_flag(zero_flag),
        .negative_flag(negative_flag)
    );

    assign zero_flag_out = zero_flag;
    assign negative_flag_out = negative_flag;

    // Buffer ALU output
    always @(posedge clk) begin
        alu_out_buf <= alu_result;
    end

    // --- Memory Interface ---
    assign mem_addr = alu_out_buf;
    assign mem_write_data = reg_data2_buf;

    // --- Write-Back MUXes ---
    assign cmov_result = alu_out_buf[0] ? reg_data1_buf : reg_data2_buf;

    assign write_back_data = (mem_to_reg == 2'b00) ? alu_out_buf :
                             (mem_to_reg == 2'b01) ? mem_read_data :
                             cmov_result;
                             
    // --- Jump Target ---
    assign jump_target = {pc_out[31:28], ir_reg[25:0], 2'b00};

endmodule
