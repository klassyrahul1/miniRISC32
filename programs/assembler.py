# assembler_to_coe.py - COMPLETE VERSION WITH MOV SUPPORT

import re

# === ISA definition - Complete with all opcodes and functs ===
OPCODES = {
    # R-Type
    'ADD':   '000000', 'SUB':   '000000', 'AND':   '000000', 'OR':    '000000',
    'XOR':   '000000', 'NOR':   '000000', 'NOT':   '000000', 'SLT':   '000000',
    'SGT':   '000000', 'SL':   '000000', 'SRL':   '000000', 'SRA':   '000000',
    'INC':   '000000', 'DEC':   '000000', 'HAM':   '000000', 'CMOV':  '000000',
    'MOV':   '000000',
    
    # I-Type ALU
    'ADDI':  '010000', 'SUBI':  '010001', 'ANDI':  '010010', 'ORI':   '010011',
    'XORI':  '010100', 'NORI':  '010101', 'SLTI':  '010110', 'SLAI':  '011000',
    'SRLI':  '011001', 'SRAI':  '011010', 'INCI':  '011100', 'DECI':  '011101',
    'NOTI':  '011110', 'HAMI':  '011111',
    
    # Memory
    'LD':    '101000', 'ST':    '101001',
    
    # Branches
    'BZ':    '110000', 'BMI':   '110001', 'BPL':   '110010', 'BR':    '110011',
    
    # Special
    'JUMP':  '111000', 'CALL':  '111001', 'RET':   '111010',
}

FUNCTS = {
    # R-Type functs
    'ADD':   '000001', 'SUB':   '000010', 'AND':   '000011', 'OR':    '000100',
    'XOR':   '000101', 'NOR':   '000110', 'NOT':   '000111', 'SLT':   '001000',
    'SGT':   '001001', 'SL':   '001010', 'SRL':   '001011', 'SRA':   '001100',
    'INC':   '001101', 'DEC':   '001110', 'HAM':   '001111', 'MOV':  '010000',
    'CMOV':  '010001',
}

HALT = '1' * 32
NOP = '0' * 32

def reg_num(r):
    """Extract register number from R2, R10, etc."""
    match = re.search(r'\d+', r)
    if match:
        return int(match.group())
    raise ValueError(f"Invalid register: {r}")

def to_bin(val, bits):
    """Convert int to two's complement binary of given width."""
    if val < 0:
        val = (1 << bits) + val
    else:
        val = val & ((1 << bits) - 1)
    return format(val, f'0{bits}b')

def parse_instruction(inst):
    parts = re.split(r'[ ,\t]+', inst.strip())
    parts = [p for p in parts if p]
    
    if not parts:
        return None

    op = parts[0].upper()
    
    if op == 'HALT':
        return HALT

    if op == 'NOP':
        return NOP

    # ===== MOV INSTRUCTION (Special 2-operand R-type) =====
    # MOV Rd, Rs - Format: opcode(6) + 00000(5) + rs(5) + rd(5) + 00000(5) + funct(6)
    if op == 'MOV':
        if len(parts) < 3:
            raise ValueError(f"Invalid MOV instruction: {inst}")
        rd = reg_num(parts[1])
        rs = reg_num(parts[2])
        # MOV uses rs in rt position and rd in rd position, rs in rs position is 0
        return OPCODES[op] + '00000' + to_bin(rs, 5) + to_bin(rd, 5) + '00000' + FUNCTS[op]

    # ===== R-TYPE INSTRUCTIONS =====
    # Format: opcode(6) + rs(5) + rt(5) + rd(5) + 00000(5) + funct(6)
    elif op in FUNCTS.keys():
        if len(parts) < 4:
            raise ValueError(f"Invalid {op} instruction: {inst}")
        rd = reg_num(parts[1])
        rs = reg_num(parts[2])
        rt = reg_num(parts[3])
        return OPCODES[op] + to_bin(rs,5) + to_bin(rt,5) + to_bin(rd,5) + '00000' + FUNCTS[op]

    # ===== I-TYPE ALU INSTRUCTIONS =====
    # Format: opcode(6) + rs(5) + rt(5) + immediate(16)
    elif op in ['ADDI', 'SUBI', 'ANDI', 'ORI', 'XORI', 'NORI', 'SLTI', 
                'SLAI', 'SRLI', 'SRAI', 'INCI', 'DECI', 'NOTI', 'HAMI']:
        if len(parts) < 4:
            raise ValueError(f"Invalid {op} instruction: {inst}")
        rt = reg_num(parts[1])
        rs = reg_num(parts[2])
        imm = int(parts[3].replace('#', ''))
        return OPCODES[op] + to_bin(rs, 5) + to_bin(rt, 5) + to_bin(imm, 16)

    # ===== MEMORY INSTRUCTIONS =====
    # LD/ST: LD Rt, offset(Rs) or ST Rt, offset(Rs)
    # Format: opcode(6) + rs(5) + rt(5) + offset(16)
    elif op in ['LD', 'ST']:
        if len(parts) < 3:
            raise ValueError(f"Invalid {op} instruction: {inst}")
        
        # Parse "Rt, offset(Rs)"
        rt = reg_num(parts[1])
        
        # Extract offset and register from "offset(Rs)"
        offset_reg = parts[2]
        match = re.match(r'(-?\d+)\(R(\d+)\)', offset_reg)
        if not match:
            raise ValueError(f"Invalid memory addressing format: {offset_reg}")
        
        offset = int(match.group(1))
        rs = int(match.group(2))
        
        return OPCODES[op] + to_bin(rs, 5) + to_bin(rt, 5) + to_bin(offset, 16)

    # ===== CONDITIONAL BRANCH INSTRUCTIONS =====
    # BZ/BMI/BPL: BZ Rs, #offset
    # Format: opcode(6) + rs(5) + 00000(5) + offset(16)
    elif op in ['BZ', 'BMI', 'BPL']:
        if len(parts) < 3:
            raise ValueError(f"Invalid {op} instruction: {inst}")
        rs = reg_num(parts[1])
        offset = int(parts[2].replace('#', ''))
        
        return OPCODES[op] + to_bin(rs, 5) + '00000' + to_bin(offset, 16)

    # ===== UNCONDITIONAL BRANCH =====
    # BR: BR #offset
    # Format: opcode(6) + offset(26)
    elif op == 'BR':
        if len(parts) < 2:
            raise ValueError(f"Invalid BR instruction: {inst}")
        offset = int(parts[1].replace('#', ''))
        
        return OPCODES[op] + to_bin(offset, 26)

    # ===== JUMP AND CALL INSTRUCTIONS =====
    # JUMP: JUMP Rs
    # Format: opcode(6) + rs(5) + 21'b0
    elif op == 'JUMP':
        if len(parts) < 2:
            raise ValueError(f"Invalid JUMP instruction: {inst}")
        rs = reg_num(parts[1])
        return OPCODES[op] + to_bin(rs, 5) + '0' * 21

    # CALL: CALL #offset
    # Format: opcode(6) + offset(26)
    elif op == 'CALL':
        if len(parts) < 2:
            raise ValueError(f"Invalid CALL instruction: {inst}")
        offset = int(parts[1].replace('#', ''))
        return OPCODES[op] + to_bin(offset, 26)

    # RET: RET (return from subroutine)
    # Format: opcode(6) + 26'b0
    elif op == 'RET':
        return OPCODES[op] + '0' * 26
    elif op == 'NOP':
        return '0' * 32
    else:
        raise ValueError(f"Unknown instruction: {op}")

def assemble_to_coe(asm_file, coe_file):
    with open(asm_file, 'r') as f:
        lines = f.readlines()

    machine_codes = []
    for line_num, line in enumerate(lines, 1):
        # Remove comments
        line = line.split(';')[0].split('--')[0].strip()
        if not line:
            continue
        
        try:
            code = parse_instruction(line)
            if code:
                machine_codes.append(code)
                print(f"Line {line_num}: {line.ljust(40)} -> {code}")
        except Exception as e:
            print(f"❌ Error on line {line_num}: {line}")
            print(f"   {str(e)}")
            raise

    with open(coe_file, 'w') as f:
        f.write("memory_initialization_radix=2;\n")
        f.write("memory_initialization_vector=\n")
        for i, code in enumerate(machine_codes):
            if i == len(machine_codes) - 1:
                f.write(code + ";\n")
            else:
                f.write(code + ",\n")

    print(f"\n✅ COE file generated: {coe_file}")
    print(f"   Total instructions: {len(machine_codes)}")

if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser(description="Assemble RISC32 assembly to .coe")
    parser.add_argument("input", help="Input assembly file")
    parser.add_argument("output", help="Output .coe file")
    args = parser.parse_args()
    assemble_to_coe(args.input, args.output)
