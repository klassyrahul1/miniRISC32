`timescale 1ns / 1ps

// ADD_32.v

module ADD_32 #(parameter N = 32) (input [N-1: 0] A1, input [N-1: 0] B1, output [N-1: 0] Z1, output Cout);

    wire [N:0] C;
    wire [N-1:0] S;
    assign C[0] = 1'b0; 
    // let us use ripple carry adder for this and instantianate a full adder module for this N times
    genvar i;
    generate
        for (i = 0; i < N; i = i + 1) begin : adder_stage
            full_adder fa (.A1(A1[i]), .B1(B1[i]), .Cin(C[i]), .S1(S[i]), .Cout(C[i+1]));
        end
    endgenerate

    assign Z1 = S;
    assign Cout = C[N];

endmodule
