`timescale 1ns / 1ps

// mux8_1.v

module mux8_1(input [7:0] a, input [2:0] sel, output Z);

    wire t1, t2;
    mux4_1 m1(.a(a[1:0]), .b(a[3:2]), .sel(sel[1:0]), .Z(t1));
    mux4_1 m2(.a(a[5:4]), .b(a[7:6]), .sel(sel[1:0]), .Z(t2));
    mux2_1 m3(.a(t1), .b(t2), .sel(sel[2]), .Z(Z));

endmodule