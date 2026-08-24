`timescale 1ns / 1ps

// SUB_32.V

module SUB_32 #(parameter N = 32) (input [N-1:0] A1, input [N-1:0] B1, output [N-1:0] Z1, output Bor );

    wire [N:0]   C;
    wire [N-1:0] S;
    wire [N-1:0] B1_inv;

    // let us implement using 2's complement
    NOT_32 #(.N(N)) not1 (.A1 (B1), .Z1 (B1_inv)); // take negation of B1
    assign C[0] = 1'b1; // input carry

    genvar i;
    generate
        for (i = 0; i < N; i = i + 1) begin : subtractor_stage
            full_adder fa (.A1(A1[i]), .B1(B1_inv[i]), .Cin(C[i]), .S1(S[i]), .Cout(C[i+1]));
        end
    endgenerate

    // output
    assign Z1 = S;
    not BorCalc(Bor, C[N]);

endmodule