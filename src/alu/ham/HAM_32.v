`timescale 1ns / 1ps

module HAM_32 #(parameter N = 32) (input [31:0] A, output [31:0] H);

    // let us calculate them like a binary tree adding up

    // for base level (should be store upto value 2)
    wire [1:0] t1,t2,t3,t4,t5,t6,t7,t8,t9,t10,t11,t12,t13,t14,t15,t16;

    // for second level(should be able to store upto value 4)
    wire [2:0] t17,t18,t19,t20,t21,t22,t23,t24;

    // for third level (should be able to store upto value 8)
    wire [3:0] t25,t26,t27,t28;

    // for fourth level (should be able to store upto value 16)
    wire [4:0] t29,t30;

    // fifth level : H[5: 0] => output

    // there will be only 6 bits atmost, so remaining are 0s (first 26 bits)
    assign H[31:6] = {(26){1'b0}};
    
    // level 1
    full_adder FA1(.S1(t1[0]),.Cout(t1[1]),.A1(A[0]),.B1(A[1]),.Cin(1'b0));
    full_adder FA2(.S1(t2[0]),.Cout(t2[1]),.A1(A[2]),.B1(A[3]),.Cin(1'b0));
    full_adder FA3(.S1(t3[0]),.Cout(t3[1]),.A1(A[4]),.B1(A[5]),.Cin(1'b0));
    full_adder FA4(.S1(t4[0]),.Cout(t4[1]),.A1(A[6]),.B1(A[7]),.Cin(1'b0));
    full_adder FA5(.S1(t5[0]),.Cout(t5[1]),.A1(A[8]),.B1(A[9]),.Cin(1'b0));
    full_adder FA6(.S1(t6[0]),.Cout(t6[1]),.A1(A[10]),.B1(A[11]),.Cin(1'b0));
    full_adder FA7(.S1(t7[0]),.Cout(t7[1]),.A1(A[12]),.B1(A[13]),.Cin(1'b0));
    full_adder FA8(.S1(t8[0]),.Cout(t8[1]),.A1(A[14]),.B1(A[15]),.Cin(1'b0));
    full_adder FA9(.S1(t9[0]),.Cout(t9[1]),.A1(A[16]),.B1(A[17]),.Cin(1'b0));
    full_adder FA10(.S1(t10[0]),.Cout(t10[1]),.A1(A[18]),.B1(A[19]),.Cin(1'b0));
    full_adder FA11(.S1(t11[0]),.Cout(t11[1]),.A1(A[20]),.B1(A[21]),.Cin(1'b0));
    full_adder FA12(.S1(t12[0]),.Cout(t12[1]),.A1(A[22]),.B1(A[23]),.Cin(1'b0));
    full_adder FA13(.S1(t13[0]),.Cout(t13[1]),.A1(A[24]),.B1(A[25]),.Cin(1'b0));
    full_adder FA14(.S1(t14[0]),.Cout(t14[1]),.A1(A[26]),.B1(A[27]),.Cin(1'b0));
    full_adder FA15(.S1(t15[0]),.Cout(t15[1]),.A1(A[28]),.B1(A[29]),.Cin(1'b0));
    full_adder FA16(.S1(t16[0]),.Cout(t16[1]),.A1(A[30]),.B1(A[31]),.Cin(1'b0));

    // level 2
    ADD_32 #(.N(2)) ADD1(.A1(t1), .B1(t2), .Z1(t17[1:0]), .Cout(t17[2]));
    ADD_32 #(.N(2)) ADD2(.A1(t3), .B1(t4), .Z1(t18[1:0]), .Cout(t18[2]));
    ADD_32 #(.N(2)) ADD3(.A1(t5), .B1(t6), .Z1(t19[1:0]), .Cout(t19[2]));
    ADD_32 #(.N(2)) ADD4(.A1(t7), .B1(t8), .Z1(t20[1:0]), .Cout(t20[2]));
    ADD_32 #(.N(2)) ADD5(.A1(t9), .B1(t10), .Z1(t21[1:0]), .Cout(t21[2]));
    ADD_32 #(.N(2)) ADD6(.A1(t11), .B1(t12), .Z1(t22[1:0]), .Cout(t22[2]));
    ADD_32 #(.N(2)) ADD7(.A1(t13), .B1(t14), .Z1(t23[1:0]), .Cout(t23[2]));
    ADD_32 #(.N(2)) ADD8(.A1(t15), .B1(t16), .Z1(t24[1:0]), .Cout(t24[2]));

    // level 3
    ADD_32 #(.N(3)) ADD9(.A1(t17), .B1(t18), .Z1(t25[2:0]), .Cout(t25[3]));
    ADD_32 #(.N(3)) ADD10(.A1(t19), .B1(t20), .Z1(t26[2:0]), .Cout(t26[3]));
    ADD_32 #(.N(3)) ADD11(.A1(t21), .B1(t22), .Z1(t27[2:0]), .Cout(t27[3]));
    ADD_32 #(.N(3)) ADD12(.A1(t23), .B1(t24), .Z1(t28[2:0]), .Cout(t28[3]));

    // level 4
    ADD_32 #(.N(4)) ADD13(.A1(t25), .B1(t26), .Z1(t29[3:0]), .Cout(t29[4]));
    ADD_32 #(.N(4)) ADD14(.A1(t27), .B1(t28), .Z1(t30[3:0]), .Cout(t30[4]));

    // level 5
    ADD_32 #(.N(5)) ADD15(.A1(t29), .B1(t30), .Z1(H[4:0]), .Cout(H[5]));

endmodule
