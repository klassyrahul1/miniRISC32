// Top-Level Module for the RISC32 Processor with BRAM
`timescale 1ns / 1ps

module risc32_top(
    input clk,
    input reset,
    output [31:0] result_reg_out,
    output halted
);

    // Control Signals
    wire reg_write_en, ext_op;
    wire [1:0] reg_dst;
    wire [1:0] alu_src_a, alu_src_b, mem_to_reg, pc_src;
    wire pc_write_en, mem_read, mem_write, ir_write;
    wire [3:0] alu_opcode;

    // Datapath signals
    wire [31:0] pc_out;
    wire [31:0] instr_out;
    wire [31:0] mem_read_data;
    wire [31:0] mem_write_data;
    wire [31:0] mem_addr;
    wire zero_flag;
    wire negative_flag;
    
    // Instruction register output from datapath
    wire [31:0] ir_out;

    // Instruction fields for control unit
    wire [5:0] opcode = ir_out[31:26];
    wire [5:0] funct = ir_out[5:0];

    // Address for memories (word-aligned)
    wire [7:0] imem_addr = pc_out[9:2];
    wire [7:0] dmem_addr = mem_addr[9:2];

    // Instantiate Instruction Memory BRAM (ROM)
    // gen_3: Hamming and gen_4: Booth
    blk_mem_gen_booth instruction_bram (
        .clka(clk),
        .ena(1'b1),
        .addra(imem_addr),
        .douta(instr_out)
    );

    // Instantiate Data Memory BRAM (RAM)
    blk_mem_gen_mem data_bram (
        .clka(clk),
        .ena(1'b1),
        .wea(mem_write ? 4'b1111 : 4'b0000),
        .addra(dmem_addr),  // Already [7:0] from mem_addr[9:2]
        .dina(mem_write_data),
        .douta(mem_read_data)
    );
    

    /*data_memory data_mem (
        .clk(clk),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .address(mem_addr),
        .w_data(mem_write_data),
        .r_data(mem_read_data)
    );*/

    // Instantiate Control Path (FSM)
    controlpath control_unit (
        .clk(clk), 
        .reset(reset), 
        .opcode(opcode), 
        .funct(funct), 
        .zero_flag(zero_flag), 
        .negative_flag(negative_flag), 
        .reg_write_en(reg_write_en), 
        .reg_dst(reg_dst),
        .alu_src_a(alu_src_a), 
        .alu_src_b(alu_src_b), 
        .ext_op(ext_op), 
        .mem_to_reg(mem_to_reg),
        .pc_write_en(pc_write_en), 
        .pc_src(pc_src), 
        .mem_read(mem_read),
        .mem_write(mem_write), 
        .ir_write(ir_write), 
        .alu_opcode(alu_opcode),
        .halted(halted)
    );

    // Instantiate Datapath
    datapath datapath_unit (
        .clk(clk), 
        .reset(reset), 
        .reg_write_en(reg_write_en),
        .reg_dst(reg_dst), 
        .alu_src_a(alu_src_a), 
        .alu_src_b(alu_src_b),
        .ext_op(ext_op), 
        .mem_to_reg(mem_to_reg), 
        .pc_write_en(pc_write_en),
        .pc_src(pc_src), 
        .mem_read(mem_read), 
        .mem_write(mem_write),
        .ir_write(ir_write), 
        .alu_opcode(alu_opcode),
        .instr_in(instr_out), 
        .mem_read_data(mem_read_data),
        .mem_write_data(mem_write_data), 
        .mem_addr(mem_addr),
        .pc_out(pc_out), 
        .zero_flag_out(zero_flag),
        .result_reg_out(result_reg_out),
        .negative_flag_out(negative_flag),
        .ir_out(ir_out)
    );

endmodule
