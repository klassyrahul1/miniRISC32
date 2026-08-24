`timescale 1ns / 1ps

// NOT_32.v

module NOT_32 #(parameter N = 32) (input [N-1:0] A1, output [N-1:0] Z1);

    genvar i;
    generate
        for (i = 0; i < N; i = i + 1) begin : not_gate_stage
            not n1 (Z1[i], A1[i]);
        end
    endgenerate

endmodule
