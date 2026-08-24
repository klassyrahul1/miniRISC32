LD R1, 0(R0)
LD R2, 4(R0)
MOV R3, R0
MOV R4, R0
ADDI R5, R0, #16
BZ R5, #80             
ANDI R6, R2, #1
BPL R6, #12              
BZ R6, #24       
BR #32         
BZ R4, #8               
BR #24          
SUB R3, R3, R1
BR #16             
BPL R4, #8             
BR #8      
ADD R3, R3, R1
MOV R4, R6
ANDI R7, R3, #1
SRLI R2, R2, #1
SLAI R7, R7, #15
OR R2, R2, R7
SRAI R3, R3, #1
SUBI R5, R5, #1
BR #-76 
MOV R1, R0
SLAI R3, R3, #16
OR R1, R1, R3
ADDI R8, R0, #-1
AND R2, R2, R8
OR R1, R1, R2
MOV R2, R1
HALT