`timescale 1ns / 1ps

module LUI_32 #(parameter N = 32) (input [N-1:0] A, output [N-1:0] Y);

    SLL_32 #(N) shifter (.A (A), .shamt (5'b10000), .Y(Y));

endmodule