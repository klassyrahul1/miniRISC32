// PC Unit: Manages the Program Counter and its update logic.
`timescale 1ns / 1ps

module pc_unit(
    input clk,
    input reset,
    input pc_write_en,        // Master PC write enable
    input [1:0] pc_src,       // MUX to select next PC source
    input [31:0] branch_target, // From ALU (for branches)
    input [31:0] jump_target,   // From instruction (for JMP/CALL)
    input [31:0] ret_addr,      // From data memory (for RET)
    output [31:0] pc_out
    );

    reg [31:0] pc_reg;
    wire [31:0] pc_plus_4;
    wire [31:0] next_pc;

    // Output the current PC value
    assign pc_out = pc_reg;

    // Adder to calculate PC + 4
    assign pc_plus_4 = pc_reg + 4;

    // MUX to select the source for the next PC value
    assign next_pc = (pc_src == 2'b00) ? pc_plus_4 : (pc_src == 2'b01) ? branch_target : (pc_src == 2'b10) ? jump_target : ret_addr; // pc_src == 2'b11 for RET

    // PC register logic
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            pc_reg <= 32'b0;
        end else if (pc_write_en) begin
            pc_reg <= next_pc;
        end
    end

endmodule