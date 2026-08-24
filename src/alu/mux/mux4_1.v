`timescale 1ns / 1ps

// mux4_1.v

module mux4_1(input [3:0] a, input [1:0] sel, output Z);

    wire t1, t2;
    mux2_1 m1(.a(a[0]), .b(a[1]), .sel(sel[0]), .Z(t1));
    mux2_1 m2(.a(a[2]), .b(a[3]), .sel(sel[0]), .Z(t2));
    mux2_1 m3(.a(t1), .b(t2), .sel(sel[1]), .Z(Z));

endmodule