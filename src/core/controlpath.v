// The Complete Multi-Cycle Control Path (Finite State Machine)
// Modified for BRAM with 1-cycle read latency
// FIXED: Branch delay slot issue AND IR latch timing
`timescale 1ns / 1ps

module controlpath(
    input clk,
    input reset,

    // Instruction fields from Datapath's Instruction Register
    input [5:0] opcode,
    input [5:0] funct,

    // Status flags from ALU
    input zero_flag,
    input negative_flag,
    
    // Control Signals (Outputs)
    output reg pc_write_en,
    output reg [1:0] pc_src,
    output reg ir_write,
    output reg reg_write_en,
    output reg [1:0] reg_dst,
    output reg [1:0] mem_to_reg,
    output reg [1:0] alu_src_a,
    output reg [1:0] alu_src_b,
    output reg ext_op,
    output reg mem_read,
    output reg mem_write,
    output reg [3:0] alu_opcode,
    output halted
    );

    // --- FSM State Definitions ---
    parameter [4:0]
        S_FETCH           = 5'd0,
        S_DECODE          = 5'd1,
        S_EXEC_R          = 5'd2,
        S_EXEC_I          = 5'd3,
        S_EXEC_CMOV       = 5'd4,
        S_MEM_ADDR        = 5'd5,
        S_LD_READ         = 5'd6,
        S_ST_WRITE        = 5'd7,
        S_WB_ALU          = 5'd8,
        S_WB_LD           = 5'd9,
        S_WB_CMOV         = 5'd10,
        S_BRANCH          = 5'd11,
        S_JUMP            = 5'd12,
        S_CALL_SP_DEC     = 5'd13,
        S_CALL_WRITE      = 5'd14,
        S_CALL_JUMP       = 5'd15,
        S_RET_READ        = 5'd16,
        S_RET_SP_INC      = 5'd17,
        S_RET_JUMP        = 5'd18,
        S_IDLE            = 5'd19,
        S_IF_WAIT         = 5'd20,  // Wait for BRAM read
        S_LD_WAIT         = 5'd21,  // Wait for LD data
        S_IR_LATCH        = 5'd22;  // NEW: Latch IR after BRAM read

    reg [4:0] state, next_state;
    
    // HALT status
    assign halted = (state == S_IDLE);

    // --- State Register Logic ---
    always @(posedge clk or posedge reset) begin
        if (reset)
            state <= S_FETCH;
        else
            state <= next_state;
    end

    // --- Next State Logic (Combinational) ---
    always @(*) begin
        case (state)
            S_FETCH:    next_state = S_IF_WAIT;   // Wait for BRAM
            S_IF_WAIT:  next_state = S_IR_LATCH;  // CHANGED: Go to IR_LATCH first
            S_IR_LATCH: next_state = S_DECODE;    // NEW: Then decode
            
            S_DECODE: begin
                case (opcode)
                    6'b000000: // R-Type
                        next_state = (funct == 6'b010001) ? S_EXEC_CMOV : S_EXEC_R;
                    
                    // I-Type ALU
                    6'b010000, 6'b010001, 6'b010010, 6'b010011,
                    6'b010100, 6'b010101, 6'b010110, 6'b011000,
                    6'b011001, 6'b011010, 6'b011100, 6'b011101,
                    6'b011110, 6'b011111:
                        next_state = S_EXEC_I;
                    
                    6'b101000: next_state = S_MEM_ADDR; // LD
                    6'b101001: next_state = S_MEM_ADDR; // ST

                    // Branches
                    6'b110000, 6'b110001, 6'b110010, 6'b110011:
                        next_state = S_BRANCH;

                    6'b111000: next_state = S_JUMP;
                    6'b111001: next_state = S_CALL_SP_DEC;
                    6'b111010: next_state = S_RET_READ;
                    6'b111111: next_state = S_IDLE;

                    default:   next_state = S_FETCH;
                endcase
            end
            
            S_EXEC_R:       next_state = S_WB_ALU;
            S_EXEC_I:       next_state = S_WB_ALU;
            S_EXEC_CMOV:    next_state = S_WB_CMOV;
            S_MEM_ADDR:     next_state = (opcode == 6'b101000) ? S_LD_READ : S_ST_WRITE;
            S_LD_READ:      next_state = S_LD_WAIT;
            S_LD_WAIT:      next_state = S_WB_LD; 
            S_CALL_SP_DEC:  next_state = S_CALL_WRITE;
            S_CALL_WRITE:   next_state = S_CALL_JUMP;
            S_RET_READ:     next_state = S_RET_SP_INC;
            S_RET_SP_INC:   next_state = S_RET_JUMP;
            S_IDLE:         next_state = S_IDLE;
            
            // After writeback/store, go back to FETCH
            S_WB_ALU, S_WB_LD, S_WB_CMOV, S_ST_WRITE:
                next_state = S_FETCH;
            
            // After branch/jump, go to FETCH to start new instruction cycle
            S_BRANCH, S_JUMP, S_CALL_JUMP, S_RET_JUMP:
                next_state = S_FETCH;

            default: next_state = S_FETCH;
        endcase
    end

    // --- Output Logic (Combinational) ---
    always @(*) begin
        // Default values
        pc_write_en = 1'b0;  pc_src = 2'b00;       ir_write = 1'b0;
        reg_write_en = 1'b0; reg_dst = 2'b00;      mem_to_reg = 2'b00;
        alu_src_a = 2'b00;   alu_src_b = 2'b00;    ext_op = 1'b0;
        mem_read = 1'b0;     mem_write = 1'b0;     alu_opcode = 4'h0;

        case (state)
            S_FETCH: begin
                // Just start BRAM read cycle
                // PC stays at current value
                pc_write_en = 1'b0;
            end

            S_IF_WAIT: begin
                // Wait for BRAM to output valid data
                // Don't latch IR yet
                ir_write = 1'b0;
            end

            S_IR_LATCH: begin
                // NEW STATE: Now latch the instruction into IR
                // BRAM output is stable from previous cycle
                ir_write = 1'b1;
            end

            S_DECODE: begin
                // Calculate branch target (needed for branches)
                alu_src_a = 2'b01;    // PC
                alu_src_b = 2'b10;    // Extended Immediate
                alu_opcode = 4'h0;    // ADD for branch target

                // Increment PC ONLY for non-branch/jump instructions
                if (opcode != 6'b110000 && opcode != 6'b110001 && 
                    opcode != 6'b110010 && opcode != 6'b110011 &&
                    opcode != 6'b111000 && opcode != 6'b111001 && 
                    opcode != 6'b111010) begin
                    pc_write_en = 1'b1;
                    pc_src = 2'b00;  // PC + 4
                end
            end

            S_EXEC_R: begin
                alu_src_a = 2'b00;
                alu_src_b = 2'b00;
                case (funct)
                    6'b000001: alu_opcode = 4'h0; // ADD
                    6'b000010: alu_opcode = 4'h1; // SUB
                    6'b000011: alu_opcode = 4'h2; // AND
                    6'b000100: alu_opcode = 4'h3; // OR
                    6'b000101: alu_opcode = 4'h4; // XOR
                    6'b000110: alu_opcode = 4'h5; // NOR
                    6'b000111: alu_opcode = 4'h6; // NOT
                    6'b001000: alu_opcode = 4'h7; // SLT
                    6'b001001: alu_opcode = 4'h8; // SGT
                    6'b001010: alu_opcode = 4'h9; // SLL
                    6'b001011: alu_opcode = 4'hA; // SRL
                    6'b001100: alu_opcode = 4'hB; // SRA
                    6'b001101: alu_opcode = 4'hC; // INC
                    6'b001110: alu_opcode = 4'hD; // DEC
                    6'b001111: alu_opcode = 4'hF; // HAM
                    6'b010000: alu_opcode = 4'h0; // MOVE
                    default:   alu_opcode = 4'h0;
                endcase
            end
            
            S_EXEC_I: begin
                alu_src_a = 2'b00;
                alu_src_b = 2'b10;
                ext_op = (opcode == 6'b010010) || (opcode == 6'b010011) ||
                         (opcode == 6'b010100) || (opcode == 6'b010101);
                case (opcode)
                    6'b010000: alu_opcode = 4'h0; // ADDI
                    6'b010001: alu_opcode = 4'h1; // SUBI
                    6'b010010: alu_opcode = 4'h2; // ANDI
                    6'b010011: alu_opcode = 4'h3; // ORI
                    6'b010100: alu_opcode = 4'h4; // XORI
                    6'b010101: alu_opcode = 4'h5; // NORI
                    6'b010110: alu_opcode = 4'h7; // SLTI
                    6'b011000: alu_opcode = 4'h9; // SLAI
                    6'b011001: alu_opcode = 4'hA; // SRLI
                    6'b011010: alu_opcode = 4'hB; // SRAI
                    6'b011100: alu_opcode = 4'hC; // INCI
                    6'b011101: alu_opcode = 4'hD; // DECI
                    6'b011110: alu_opcode = 4'h6; // NOTI
                    6'b011111: alu_opcode = 4'hF; // HAMI
                    default:   alu_opcode = 4'h0;
                endcase
            end

            S_EXEC_CMOV: begin
                alu_src_a = 2'b00;
                alu_src_b = 2'b00;
                alu_opcode = 4'h7;
            end

            S_WB_ALU: begin
                reg_write_en = 1'b1;
                mem_to_reg = 2'b00;
                reg_dst = (opcode == 6'b000000) ? 2'b01 : 2'b00;
            end

            S_WB_CMOV: begin
                reg_write_en = 1'b1;
                mem_to_reg = 2'b10;
                reg_dst = 2'b01;
            end

            S_MEM_ADDR: begin
                alu_src_a = 2'b00;
                alu_src_b = 2'b10;
                alu_opcode = 4'h0;
            end

            S_LD_READ: begin
                mem_read = 1'b1;
            end

            S_LD_WAIT: begin
                // Wait one cycle for synchronous memory
                mem_read = 1'b0;
            end

            S_ST_WRITE: begin
                mem_write = 1'b1;
            end

            S_WB_LD: begin
                reg_write_en = 1'b1;
                mem_to_reg = 2'b01;
                reg_dst = 2'b00;
            end

            S_BRANCH: begin
                // PC is updated HERE based on branch condition
                if ((opcode == 6'b110011) ||                              // BR (always)
                    (opcode == 6'b110000 && zero_flag) ||                 // BZ (if zero)
                    (opcode == 6'b110001 && negative_flag) ||             // BMI (if negative)
                    (opcode == 6'b110010 && !negative_flag && !zero_flag)) begin        // BPL (if NOT negative)
                    pc_write_en = 1'b1;
                    pc_src = 2'b01;  // Use branch target from ALU
                end else begin
                    // Branch not taken - update PC to next instruction
                    pc_write_en = 1'b1;
                    pc_src = 2'b00;  // PC + 4
                end
            end

            S_JUMP: begin
                pc_write_en = 1'b1;
                pc_src = 2'b10;
            end
            
            S_CALL_SP_DEC: begin
                alu_src_a = 2'b10;
                alu_src_b = 2'b01;
                alu_opcode = 4'h1;
                reg_write_en = 1'b1;
                reg_dst = 2'b10;
            end
            
            S_CALL_WRITE: begin
                mem_write = 1'b1;
            end
            
            S_CALL_JUMP: begin
                pc_write_en = 1'b1;
                pc_src = 2'b10;
            end
            
            S_RET_READ: begin
                mem_read = 1'b1;
            end
            
            S_RET_SP_INC: begin
                alu_src_a = 2'b10;
                alu_src_b = 2'b01;
                alu_opcode = 4'h0;
                reg_write_en = 1'b1;
                reg_dst = 2'b10;
            end
            
            S_RET_JUMP: begin
                pc_write_en = 1'b1;
                pc_src = 2'b11;
            end

            S_IDLE: begin
                // All control signals stay at default (inactive)
                pc_write_en = 1'b0;
            end
        endcase
    end

endmodule