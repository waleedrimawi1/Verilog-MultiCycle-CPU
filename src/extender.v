module ImmediateExtender(
    input [4:0] immI,
    input [7:0] immS,
    input extendOp, 
    input [1:0] instType,
    output reg [15:0] immOutput
);
    
always @(*) begin 
    if (extendOp) begin
        case(instType)
            2'b01: immOutput = {{11{immI[4]}}, immI};
            2'b11: immOutput = {{8{immS[7]}}, immS};
            default: immOutput = 16'b0; // Default case for other types
        endcase
    end else begin
        case(instType)
            2'b01: immOutput = {{11{1'b0}}, immI};
            2'b11: immOutput = {{8{1'b0}}, immS};
            default: immOutput = 16'b0; // Default case for other types
        endcase
    end
end

endmodule
