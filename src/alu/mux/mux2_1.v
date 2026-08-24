`timescale 1ns / 1ps

// mux2_1.v

module mux2_1(input a, input b, input sel, output Z);

    wire not_sel, and1_out, and2_out;

    not (not_sel, sel);
    and (and1_out, a, not_sel);
    and (and2_out, b, sel);
    or (Z, and1_out, and2_out);

endmodule