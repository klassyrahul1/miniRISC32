// Sign/Zero Extension Unit
// Extends a 16-bit immediate to 32 bits based on the ExtOp control signal.
`timescale 1ns / 1ps

module sign_extend(
    input [15:0] imm_in,
    input ext_op,            // 0: sign-extend, 1: zero-extend
    output [31:0] imm_out
    );

    assign imm_out = ext_op ? {16'b0, imm_in} : {{16{imm_in[15]}}, imm_in};

endmodule