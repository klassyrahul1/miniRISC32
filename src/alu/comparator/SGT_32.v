`timescale 1ns / 1ps

// SGT_32.v

module SGT_32 #(parameter N = 32) (input [N-1:0] A, input [N-1:0] B, output [N-1:0] Y);

    wire borrow_out;

    SUB_32 #(N) comparator (.A1(B), .B1(A), .Z1(), .Bor(borrow_out));
    assign Y = {{(N-1){1'b0}}, borrow_out};

endmodule
