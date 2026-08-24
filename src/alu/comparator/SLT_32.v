`timescale 1ns / 1ps

// SLT_32.v

module SLT_32 #(parameter N = 32) (input [N-1:0] A, input [N-1:0] B, output [N-1:0] Y);

    wire borrow_out;

    SUB_32 #(N) comparator (.A1(A), .B1(B), .Z1(), .Bor(borrow_out));
    assign Y = {{(N-1){1'b0}}, borrow_out};

endmodule