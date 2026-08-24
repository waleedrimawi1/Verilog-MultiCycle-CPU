module InstructionMemory(
    input [15:0] addr,
    output reg [15:0] instruction,
    output reg [3:0] opCode
);

reg [7:0] memory [0:65535];

initial begin
    integer i;
    memory[0] = 8'b01011000; // Second byte of ADD R1, R2, R3 (R-type)
    memory[1] = 8'b00010010; // First byte of ADD R1, R2, R3 (R-type)
    memory[2] = 8'b01000011; // Second byte of ADDI R1, R2, #3 (I-type)
    memory[3] = 8'b00110001; // First byte of ADDI R1, R2, #3 (I-type)
    memory[4] = 8'b01000000; // Second byte of LW R1, 0(R2) (I-type)
    memory[5] = 8'b01010001; // First byte of LW R1, 0(R2) (I-type)
    memory[6] = 8'b01000000; // Second byte of SW R1, 0(R2) (I-type)
    memory[7] = 8'b01110001; // First byte of SW R1, 0(R2) (I-type)
    memory[8] = 8'b01000000; // Second byte of BGT R1, R2, label (I-type)
    memory[9] = 8'b10010001; // First byte of BGT R1, R2, label (I-type)
    memory[10] = 8'b11000000; // Second byte of JMP label (J-type)
    memory[11] = 8'b10110011; // First byte of JMP label (J-type)
    for (i = 12; i <= 255; i = i + 1)
        memory[i] = 8'b0;
end

always @(*) begin
    instruction <= {memory[addr + 1], memory[addr]};
    opCode <= instruction[15:12];
end

endmodule
