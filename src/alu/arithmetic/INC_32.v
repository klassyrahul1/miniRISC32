`timescale 1ns / 1ps

// INC_32.V

module INC_32 #(parameter N = 32) (input [N-1:0] A, output [N-1:0] Y);

    ADD_32 #(N) add1 (.A1(A), .B1({{(N-1){1'b0}}, 1'b1}), .Z1(Y));

endmodule