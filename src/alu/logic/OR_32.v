`timescale 1ns / 1ps

// OR_32.v

module OR_32 #(parameter N = 32) (input [N-1:0] A1, input [N-1:0] B1, output [N-1:0] Z1);

    genvar i;
    generate 
        for(i = 0; i < N; i = i + 1) begin : or_gate_stage
            or g1 (Z1[i], A1[i], B1[i]);
        end
    endgenerate

endmodule
