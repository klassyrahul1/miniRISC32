`timescale 1ns / 1ps

// full_adder.v

module full_adder(input A1, input B1, input Cin, output S1, output Cout);

    wire S2, C1, C2;
    xor g1 (S2, A1, B1);
    xor g2 (S1, S2, Cin);
    and g3 (C1, A1, B1);
    and g4 (C2, S2, Cin);
    or  g5 (Cout, C1, C2);

endmodule
