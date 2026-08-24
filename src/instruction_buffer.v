module InstructionBuffer(
    input clk,
    input [15:0] inst,
    input [1:0] instType,
    output reg m,
    output reg [4:0] immI,
    output reg [11:0] immJ,
    output reg [7:0] immS,
    output reg [2:0] Rs1,
    output reg [2:0] Rs2,
    output reg [2:0] Rd
);

always @(posedge clk) begin
    case (instType)
        2'b00: begin
            Rd = inst[11:9];
            Rs1 = inst[8:6];
            Rs2 = inst[5:3];
        end
        2'b01: begin
            m = inst[11];
            Rd = inst[10:8];
            Rs1 = inst[7:5];
            immI = inst[4:0];
        end
        2'b10: begin
            immJ = inst[11:0];
        end
        2'b11: begin
            Rs1 = inst[11:9];
            immS = inst[8:1];
        end
        default: begin
            m = 0;
            immI = 0;
            immJ = 0;
            immS = 0;
            Rs1 = 0;
            Rs2 = 0;
            Rd = 0;
        end
    endcase
end

endmodule
