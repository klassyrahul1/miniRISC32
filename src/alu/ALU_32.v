`timescale 1ns / 1ps

module ALU_32 (input [31:0] a, input [31:0] b, input [3:0]  opcode, output reg [31:0] result, output reg zero_flag, output reg negative_flag);

    // wires
    wire [31:0] add_res, sub_res, and_res, or_res, xor_res, nor_res;
    wire [31:0] not_res, slt_res, sgt_res;
    wire [31:0] sll_res, srl_res, sra_res;
    wire [31:0] inc_res, dec_res, lui_res, ham_res;
    
    // Arithmetic Modules
    ADD_32 #(32) add_unit (.A1(a), .B1(b), .Z1(add_res), .Cout(carry_out));
    SUB_32 #(32) sub_unit (.A1(a), .B1(b), .Z1(sub_res), .Bor(borrow_out));
    INC_32 #(32) inc_unit (.A(a), .Y(inc_res));
    DEC_32 #(32) dec_unit (.A(a), .Y(dec_res));

    // Logic Modules
    AND_32 #(32) and_unit (.A1(a), .B1(b), .Z1(and_res));
    OR_32  #(32) or_unit  (.A1(a), .B1(b), .Z1(or_res));
    XOR_32 #(32) xor_unit (.A1(a), .B1(b), .Z1(xor_res));
    NOR_32 #(32) nor_unit (.A1(a), .B1(b), .Z1(nor_res));
    NOT_32 #(32) not_unit (.A1(a), .Z1(not_res));

    // Shift Modules
    SLL_32 #(32) sll_unit (.A(a), .shamt(b[4:0]), .Y(sll_res));
    SRL_32 #(32) srl_unit (.A(a), .shamt(b[4:0]), .Y(srl_res));
    SRA_32 #(32) sra_unit (.A(a), .shamt(b[4:0]), .Y(sra_res));
    LUI_32 #(32) lui_unit (.A(a), .Y(lui_res));
    
    // Comparator Modules
    SLT_32 #(32) slt_unit (.A(a), .B(b), .Y(slt_res));
    SGT_32 #(32) sgt_unit (.A(a), .B(b), .Y(sgt_res));

    // HAM Module
    HAM_32 #(32) ham_unit (.A(a), .H(ham_res));

    // Opcode mapping
    always @(*) begin
        case (opcode)
            4'h0: result = add_res; // ADD
            4'h1: result = sub_res; // SUB
            4'h2: result = and_res; // AND
            4'h3: result = or_res;  // OR
            4'h4: result = xor_res; // XOR
            4'h5: result = nor_res; // NOR
            4'h6: result = not_res; // NOT (on 'a')
            4'h7: result = slt_res; // Set on Less Than
            4'h8: result = sgt_res; // Set on Greater Than
            4'h9: result = sll_res; // Shift Left Logical
            4'hA: result = srl_res; // Shift Right Logical
            4'hB: result = sra_res; // Shift Right Arithmetic
            4'hC: result = inc_res; // Increment 'a'
            4'hD: result = dec_res; // Decrement 'a'
            4'hE: result = lui_res; // Load Upper Immediate (from 'a')
            4'hF: result = ham_res; // Hamming Weight (of 'a')
            default: result = 32'b0; // Default to 0
        endcase

        if (result == 32'b0) begin
            zero_flag = 1'b1;
        end else begin
            zero_flag = 1'b0;
        end

        negative_flag = result[31];
    end

endmodule