`timescale 1ns / 1ps

// use 2-1 mux instead of if-else

module SLL_32 #(parameter N = 32) (input [N-1:0] A, input[4:0] shamt, output reg [N-1:0] Y);
    integer i;
    always @(*) begin
        for (i = 0; i < N; i = i + 1) begin
            if (i >= shamt)
                Y[i] = A[i - shamt];
            else
                Y[i] = 1'b0;
        end
    end

endmodule
