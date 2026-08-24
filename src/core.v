module ProcessorCore (
    input reset, clk,
    input [15:0] data_out, instruction,
    output [15:0] data_in, AluResult, programCounter,
    output MemRead, MemWrite,
    output [1:0] instructionType,
    output [2:0] currentState
);

    parameter BGT = 4'b1000, BLT = 4'b1001, BEQ = 4'b1010, BNE = 4'b1011;

    wire AluSrc, MemR, MemW, RegWr, RegDes, WrB, ExtOp, R0, R7, load, m, z, n, o, c;
    wire [1:0] PcSrcPC, PcSrcCon, AluOp;
    wire [3:0] opcode;
    reg [1:0] PcSrc;

    wire [15:0] WBData;
    wire [1:0] inType;

    assign m = instruction[11];
    assign opcode = instruction[15:12];

    DataPath dp (
        .AluSrc(AluSrc), .MemR(MemR), .MemW(MemW),
        .RegWr(RegWr), .RegDes(RegDes), .WrB(WrB),
        .ExtOp(ExtOp), .R0(R0), .R7(R7), .load(load),
        .clk(clk), .reset(reset), .AluOp(AluOp), .PcSrc(PcSrc),
        .instType(inType), .instruction(instruction), .data_out(data_out), 
        .m(m), .z(z), .n(n), .o(o), .c(c),
        .data_in(data_in), .pc_out(programCounter), .WBData(WBData), .AluRes(AluResult)
    );

    ControlUnit CU (
        .opcode(opcode),
        .m(m),
        .clk(clk),
        .reset(reset),
        .AluSrc(AluSrc),
        .MemR(MemR),
        .MemW(MemW),
        .RegWr(RegWr),
        .RegDes(RegDes),
        .WrB(WrB),
        .ExtOp(ExtOp),
        .R0(R0),
        .R7(R7),
        .AluOp(AluOp),
        .PcSrc(PcSrcCon),
        .instType(inType),
        .state(currentState)
    );

    assign instructionType = inType;
    assign MemRead = MemR;
    assign MemWrite = MemW;

    ProgramCounterControl PCC (
        .opcode(opcode), .z(z), .n(n), .v(o), .PcSrc(PcSrcPC)
    );

    always @(opcode) begin
        if ((opcode == BNE || opcode == BEQ || opcode == BGT || opcode == BLT))
            PcSrc = PcSrcPC;
        else
            PcSrc = PcSrcCon;
    end

endmodule
