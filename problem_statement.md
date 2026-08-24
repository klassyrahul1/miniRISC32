# Problem Statement: Design and Synthesize a 32-bit RISC Processor

**Course:** Computer Organization and Architecture Laboratory  
**Department:** Department of Computer Science and Engineering, IIT Kharagpur  
**Authors:** Neeraj Reddy Guduru (23CS10022), Gampa Reshwik (23CS30020)

---

## 1. Objective

Design, implement, and synthesize a 32-bit RISC-like processor in Verilog. The processor must execute programs autonomously from on-chip Block RAM (BRAM), support a custom instruction set, and be demonstrable on a Nexys4 DDR / Nexys A7 FPGA board.

The work is carried out incrementally: ALU design, datapath and control-unit design, FPGA integration of the register file and memory, and finally autonomous execution of complete algorithms from instruction ROM.

---

## 2. Processor Specifications

### 2.1 Register Set

The register file uses a 5-bit address space with the following layout:

| Address (binary) | Name | Description |
|:----------------:|:----:|:------------|
| `00000` | R0 / zero | Hardwired to 0 (read-only) |
| `00001`–`01111` | R1–R15 | Sixteen 32-bit general-purpose registers |
| `10000` | SP | 32-bit Stack Pointer |
| `10001`–`11111` | — | Reserved for future expansion |

In addition, the processor contains:
- A 32-bit **Program Counter (PC)**.
- A 32-bit **Stack Pointer (SP)** mapped into the register file at address `10000`.

### 2.2 Memory Model

- Byte-addressable 32-bit address space.
- All accesses are 32-bit words and must be word-aligned.
- **Instruction memory** and **data memory** are implemented with FPGA Block RAM (BRAM). Register arrays are not permitted for memory.
- Instruction memory is read-only ROM initialized from a `.coe` file.
- Data memory is read/write RAM, also BRAM-based.

### 2.3 Addressing Modes

- Register addressing
- Immediate addressing
- Base + offset addressing (`offset(Rbase)`) for LD/ST
- PC-relative addressing for branches
- Indirect addressing (via CALL/RET using the stack)

---

## 3. Instruction Set Architecture (ISA)

All instructions are 32 bits wide and use one of four formats: **R-Type**, **I-Type**, **J-Type**, or **Program Control**.

### 3.1 Instruction Formats

#### R-Type (Register)

| 31:26 | 25:21 | 20:16 | 15:11 | 10:6 | 5:0 |
|:-----:|:-----:|:-----:|:-----:|:----:|:---:|
| opcode (6) | rs (5) | rt (5) | rd (5) | don’t care (5) | funct (6) |

#### I-Type (Immediate)

| 31:26 | 25:21 | 20:16 | 15:0 |
|:-----:|:-----:|:-----:|:----:|
| opcode (6) | rs (5) | rt (5) | immediate (16) |

#### J-Type (Jump)

| 31:26 | 25:0 |
|:-----:|:----:|
| opcode (6) | target (26) |

#### Program Control

| 31:26 | 25:0 |
|:-----:|:----:|
| opcode (6) | don’t care (26) |

### 3.2 R-Type ALU Instructions

All R-Type ALU instructions share opcode `000000`; the operation is selected by the `funct` field.

| Instruction | Funct | Operation |
|:------------|:-----:|:----------|
| ADD  | `000001` | `Rd ← Rs + Rt` |
| SUB  | `000010` | `Rd ← Rs − Rt` |
| AND  | `000011` | `Rd ← Rs & Rt` |
| OR   | `000100` | `Rd ← Rs \| Rt` |
| XOR  | `000101` | `Rd ← Rs ⊕ Rt` |
| NOR  | `000110` | `Rd ← ~(Rs \| Rt)` |
| NOT  | `000111` | `Rd ← ~Rs` |
| SLT  | `001000` | `Rd ← (Rs < Rt) ? 1 : 0` |
| SGT  | `001001` | `Rd ← (Rs > Rt) ? 1 : 0` |
| SL   | `001010` | `Rd ← Rs << Rt[4:0]` |
| SRL  | `001011` | `Rd ← Rs >> Rt[4:0]` (logical) |
| SRA  | `001100` | `Rd ← Rs >>> Rt[4:0]` (arithmetic) |
| INC  | `001101` | `Rd ← Rs + 1` |
| DEC  | `001110` | `Rd ← Rs − 1` |
| HAM  | `001111` | `Rd ← popcount(Rs)` |
| MOVE | `010000` | `Rd ← Rs` |
| CMOV | `010001` | `Rd ← (Rs < Rt) ? Rs : Rt` |

### 3.3 I-Type Instructions

Arithmetic immediates are sign-extended; logical immediates (`ANDI`, `ORI`, `XORI`, `NORI`) are zero-extended. Shift immediates use the low 5 bits.

| Instruction | Opcode | Operation |
|:------------|:------:|:----------|
| ADDI | `010000` | `Rt ← Rs + sign_ext(imm)` |
| SUBI | `010001` | `Rt ← Rs − sign_ext(imm)` |
| ANDI | `010010` | `Rt ← Rs & zero_ext(imm)` |
| ORI  | `010011` | `Rt ← Rs \| zero_ext(imm)` |
| XORI | `010100` | `Rt ← Rs ⊕ zero_ext(imm)` |
| NORI | `010101` | `Rt ← ~(Rs \| zero_ext(imm))` |
| SLTI | `010110` | `Rt ← (Rs < sign_ext(imm)) ? 1 : 0` |
| SGTI | `010111` | `Rt ← (Rs > sign_ext(imm)) ? 1 : 0` |
| SLAI | `011000` | `Rt ← Rs << imm[4:0]` |
| SRLI | `011001` | `Rt ← Rs >> imm[4:0]` (logical) |
| SRAI | `011010` | `Rt ← Rs >>> imm[4:0]` (arithmetic) |
| INCI | `011100` | `Rt ← sign_ext(imm) + 1` |
| DECI | `011101` | `Rt ← sign_ext(imm) − 1` |
| NOTI | `011110` | `Rt ← ~sign_ext(imm)` |
| HAMI | `011111` | `Rt ← popcount(sign_ext(imm))` |
| LUI  | `100000` | `Rt ← {imm[15:0], 16'b0}` |
| LD   | `101000` | `Rt ← Mem[Rs + sign_ext(imm)]` |
| ST   | `101001` | `Mem[Rs + sign_ext(imm)] ← Rt` |

### 3.4 Branches

All branches use PC-relative addressing.

| Instruction | Opcode | Condition |
|:------------|:------:|:----------|
| BZ  | `110000` | Branch if `Rs == 0` |
| BMI | `110001` | Branch if `Rs < 0` |
| BPL | `110010` | Branch if `Rs >= 0` |
| BR  | `110011` | Unconditional branch (`PC ← PC + sign_ext(imm)`) |

### 3.5 Jump, Call, and Return

| Instruction | Opcode | Operation |
|:------------|:------:|:----------|
| JUMP | `111000` | `PC ← {PC[31:28], target[25:0], 2'b00}` |
| CALL | `111001` | Push `PC+4` onto stack; jump to target |
| RET  | `111010` | Pop return address from stack into PC |

### 3.6 Program Control

| Instruction | Opcode | Operation |
|:------------|:------:|:----------|
| NOP  | `111110` | No operation |
| HALT | `111111` | Stall PC until an external interrupt (`INT`) is asserted |

### 3.7 Main Control Signals

The control unit drives the following key signals:

| Signal | Function when asserted |
|:-------|:-----------------------|
| `PCSrc` | PC is loaded with branch/jump target (else `PC+4`) |
| `RegDst` | Destination register is `rd` (else `rt`) |
| `RegWrite` | Enable register-file write |
| `ALUSrc` | Second ALU operand comes from immediate (else `rt`) |
| `ALUOp` | Selects the ALU operation |
| `MemRead` | Enable memory read |
| `MemWrite` | Enable memory write |
| `MemtoReg` / `RegInSrc` | Write-back value comes from memory (else ALU) |
| `Br&Jump` | Asserted for branches, jumps, and calls |

---

## 4. Implementation Milestones

1. **ALU Design** — Implement and verify a 32-bit ALU covering all arithmetic, logic, shift, compare, and Hamming-weight operations required by the ISA.
2. **ISA Encoding and Datapath** — Finalize instruction encodings, draw the datapath schematic, and design the hardwired control unit. Provide RTL micro-operation tables for representative instructions.
3. **Register File and Memory Integration** — Integrate the register file with the ALU and implement BRAM-based data memory. Demonstrate register-to-register ALU operations and LD/ST on the FPGA using pre-loaded values and switch-based control.
4. **Autonomous Execution** — Add instruction memory (BRAM ROM loaded from a `.coe` file), a Run/Idle control FSM, and a single-button reset/start scheme. The processor runs from the system clock until it encounters `HALT`.

---

## 5. Test Programs

The processor must run the following programs, assembled into machine code and loaded into instruction ROM. Data RAM is initialized from a `.coe` file.

### 5.1 Sum of Integers 5 to 1

A basic integration test that computes `5 + 4 + 3 + 2 + 1 = 15` and stores the result in R2.

```asm
ADDI R1, R0, 5     ; counter = 5
ADDI R2, R0, 0     ; accumulator = 0
LOOP:
ADD  R2, R2, R1    ; acc += counter
SUBI R1, R1, 1     ; counter--
BPL  R1, LOOP      ; repeat while counter > 0
ST   R2, 0(R0)     ; store result
HALT
```

### 5.2 Booth’s Multiplication

Multiply two 16-bit signed integers from data memory, producing a 32-bit signed product in R2.

```text
M = multiplicand, R = multiplier
A = 0, Q_minus_1 = 0, Count = 16
while Count > 0:
    if {R[0], Q_minus_1} == 10: A = A - M
    if {R[0], Q_minus_1} == 01: A = A + M
    arithmetic right-shift {A, R, Q_minus_1}
    Count = Count - 1
Final product = {A, R}
```

### 5.3 Total Hamming Weight

Compute the total Hamming weight of a 5-word array in data memory using the custom `HAM` instruction. The final sum is stored in R3.

```asm
ADDI R3, R0, 0     ; total = 0
ADDI R4, R0, 5     ; counter = 5
ADDI R5, R0, 24    ; current address = 24
LOOP:
LD   R6, 0(R5)     ; load word
HAM  R7, R6        ; popcount
ADD  R3, R3, R7    ; total += popcount
ADDI R5, R5, 8     ; address += 8
SUBI R4, R4, 1     ; counter--
BPL  R4, LOOP      ; repeat while counter > 0
HALT
```

---

## 6. Target Hardware and FPGA I/O

- **Board:** Digilent Nexys4 DDR / Nexys A7-100T
- **FPGA:** Xilinx Artix-7 (XC7A100T)
- **Clock:** 100 MHz
- **Toolchain:** Xilinx Vivado Design Suite

For FPGA demonstrations:
- A **single reset button** resets the PC to 0 and starts autonomous execution.
- A **slide switch** selects whether the 16 LEDs show the upper 16 bits or lower 16 bits of the result register.
- Earlier milestones use switches to encode instruction fields (opcode, register addresses, offset) and a separate execute button for single-stepping.

---

## 7. Deliverables

- Complete, synthesizable Verilog source code for the processor core, ALU, memories, and FPGA wrappers.
- Testbenches for the ALU and full processor.
- Assembly source and generated `.coe` files for all test programs.
- FPGA demonstration showing autonomous execution and correct LED output for each program.
