module ProgramCounterControl(
    input [3:0] opcode,
    input z, n, v,
    output reg [1:0] PcSrc
);

    parameter BGT = 4'b1000, BLT = 4'b1001, BEQ = 4'b1010, BNE = 4'b1011;

    wire branchEnable;

    assign branchEnable =  ((opcode == BNE) && !z) || ((opcode == BEQ) && z) || 
                           ((opcode == BGT) && (!z && !(n ^ v))) || ((opcode == BLT) && (n ^ v));

    always @(*) begin
        if ((opcode == BNE || opcode == BEQ || opcode == BGT || opcode == BLT) && branchEnable) begin
            PcSrc = 2'b10;
        end else begin
            PcSrc = 2'b00;
        end
    end

endmodule
