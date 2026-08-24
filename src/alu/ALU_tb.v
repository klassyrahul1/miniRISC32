`timescale 1ns / 1ps

module ALU_tb;

    reg [31:0] tb_a;
    reg [31:0] tb_b;
    reg [3:0] tb_opcode;

    wire [31:0] tb_result;
    wire tb_zero_flag;

    ALU_32 dut (.a(tb_a), .b(tb_b), .opcode(tb_opcode), .result(tb_result), .zero_flag(tb_zero_flag));

    // Simulation display
    initial begin
        // waveform dumping
        $dumpfile("alu_tb.vcd");
        $dumpvars(0, ALU_tb);

        tb_a = 32'd100;
        tb_b = 32'd5;

        $display("Time | Op |     A      |     B      |        Result        | Zero");
        $display("-----------------------------------------------------------------------");
        $monitor("%4dns | %h  | %10d | %10d | %20d |  %b",  $time, tb_opcode, tb_a, tb_b, tb_result, tb_zero_flag);

        // all 16 opcodes
        tb_opcode = 4'h0; #10; // ADD
        tb_opcode = 4'h1; #10; // SUB
        tb_opcode = 4'h2; #10; // AND
        tb_opcode = 4'h3; #10; // OR
        tb_opcode = 4'h4; #10; // XOR
        tb_opcode = 4'h5; #10; // NOR
        tb_opcode = 4'h6; #10; // NOT
        tb_opcode = 4'h7; #10; // SLT
        tb_opcode = 4'h8; #10; // SGT
        tb_opcode = 4'h9; #10; // SLL
        tb_opcode = 4'hA; #10; // SRL
        tb_opcode = 4'hB; #10; // SRA
        tb_opcode = 4'hC; #10; // INC
        tb_opcode = 4'hD; #10; // DEC
        tb_opcode = 4'hE; #10; // LUI
        tb_opcode = 4'hF; #10; // HAM

        #10;
        
        $finish;
    end

endmodule