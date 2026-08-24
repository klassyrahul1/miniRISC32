`timescale 1ns / 1ps

// DEC_32.v

module DEC_32 #(parameter N = 32) (input [N-1:0] A, output [N-1:0] Y);

    wire borr;
    SUB_32 #(N) sub1 (.A1(A), .B1({{(N-1){1'b0}}, 1'b1}), .Z1(Y), .Bor(borr));

endmodule