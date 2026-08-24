`timescale 1ns / 1ps

module SRA_32 #(parameter N = 32) (input [N-1:0] A, input [4:0] shamt, output reg [N-1:0] Y);
    integer i;
    always @(*) begin
        for (i = 0; i < N; i = i + 1) begin
            if ((i + shamt) < N)
                Y[i] = A[i + shamt];
            else
                Y[i] = A[N-1];
        end
    end

endmodule