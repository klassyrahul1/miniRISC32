`timescale 1ns / 1ps

// mux16_1.v

module mux16_1(input [15:0] a, input [3:0] sel, output Z);

    wire t1, t2;
    mux8_1 m1(.a(a[7:0]), .sel(sel[2:0]), .Z(t1));
    mux8_1 m2(.a(a[15:8]), .sel(sel[2:0]), .Z(t2));
    mux2_1 m3(.a(t1), .b(t2), .sel(sel[3]), .Z(Z));

endmodule