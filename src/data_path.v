module DataPath(
    input AluSrc, MemR, MemW, RegWr, RegDes, WrB, ExtOp, R0, R7, load, clk, reset,
    input [1:0] AluOp, PcSrc, instType,
    input [15:0] instruction, data_out,
    output reg m, z, n, o, c,
    output reg [15:0] data_in, pc_out, WBData,
    output reg [15:0] AluRes
);

    wire [2:0] Rs1, Rs2, Rd, regDestination;
    wire [15:0] pc_in, BusA, BusB, BusW, A, B, extImm, AluSrc2, AluResult, resBuff, jumpTarget, data, immExt, immExtBuff, npc, BranchPc, NBPC;
    wire [7:0] immS;
    wire [4:0] immI;
    wire [11:0] immJ;
    
    InstructionBuffer insBuff(.clk(clk), .inst(instruction), .instType(instType), .m(m), .immI(immI), .immJ(immJ), .immS(immS), .Rs1(Rs1), .Rs2(Rs2), .Rd(Rd));
    assign jumpTarget = {pc_out[15:12], immJ};
    ProgramCounter Pc(.clk(clk), .reset(reset), .in(pc_in), .load(load), .out(pc_out));
    DFlipFlop AB(.clk(clk), .reset(reset), .data_in(BusA), .data_out(A));
    DFlipFlop BB(.clk(clk), .reset(reset), .data_in(BusB), .data_out(B));
    DFlipFlop AluBuff(.clk(clk), .reset(reset), .data_in(AluResult), .data_out(resBuff));
    DFlipFlop Data(.clk(clk), .reset(reset), .data_in(data_out), .data_out(data));
    DFlipFlop immIBuff(.clk(clk), .reset(reset), .data_in(immExt), .data_out(immExtBuff));
    DFlipFlop DataIn(.clk(clk), .reset(reset), .data_in(AluSrc2), .data_out(data_in));
    DFlipFlop NPC (.clk(clk), .reset(reset), .data_in(pc_out), .data_out(npc));
    DFlipFlop BPC (.clk(clk), .reset(reset), .data_in(BranchPc), .data_out(NBPC));
    assign AluRes = resBuff;
    assign BranchPc = npc + immExt;

    ImmediateExtender extender(.immI(immI), .immS(immS), .extendOp(ExtOp), .instType(instType), .immOutput(immExt));

    GeneralPurposeRegisters regfile(.clk(clk), .resetR0(R0), .writeR7(R7), .writeEnable(RegWr), .readAddr1(Rs1), .readAddr2(regDestination), .writeAddr(Rd), .writeData(BusW), .readData1(BusA), .readData2(BusB));

    ArithmeticLogicUnit executionEngine(.AluOp(AluOp), .operandA(A), .operandB(AluSrc2), .result(AluResult), .carryFlag(c), .zeroFlag(z), .overflowFlag(o), .negativeFlag(n));

    Mux4x1 pcSrc(.a(pc_out), .b(jumpTarget), .c(BusA), .d(NBPC), .sel(PcSrc), .out(pc_in));
    Mux2x1 #(3) regDest(.a(Rs2), .b(Rd), .sel(RegDes), .out(regDestination));
    Mux2x1 BusWrite(.a(data_out), .b(pc_out), .sel(R7), .out(BusW));
    Mux2x1 AluSource(.a(B), .b(immExt), .sel(AluSrc), .out(AluSrc2));
    Mux2x1 writeBack(.a(resBuff), .b(data), .sel(WrB), .out(WBData));
    
endmodule
