module ArithmeticLogicUnit(
    input [1:0] AluOp,
    input [15:0] operandA,
    input [15:0] operandB,
    output reg [15:0] result,
    output reg zeroFlag,
    output reg carryFlag,
    output reg overflowFlag,
    output reg negativeFlag
);
    
    always @(*) begin
        zeroFlag = 0;
        carryFlag = 0;
        overflowFlag = 0;
        negativeFlag = 0;

        case (AluOp)
            2'b00: begin
                result = operandA & operandB;
            end
            
            2'b01: begin
                {carryFlag, result} = operandA + operandB;
                overflowFlag = (operandA[15] & operandB[15] & ~result[15]) | (~operandA[15] & ~operandB[15] & result[15]);
            end
            
            2'b10: begin
                result = operandA - operandB;
                overflowFlag = (operandA[15] & ~operandB[15] & ~result[15]) | (~operandA[15] & operandB[15] & result[15]);
            end
            
            2'b11: begin
                result = operandA;
            end

            default: begin
                result = 16'b0; // Default case for other operations
            end
        endcase
        
        if (result == 0) begin
            zeroFlag = 1;
        end
        
        if (result[15] == 1) begin
            negativeFlag = 1;
        end
    end
endmodule
