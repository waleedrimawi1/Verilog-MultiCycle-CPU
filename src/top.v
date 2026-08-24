module TopLevelModule(
    input clk, reset,
    output [15:0] programCounterState, ALUResultState,
    output [1:0] instructionType,
    output [15:0] instruction,
    output [2:0] currentState
);

    wire [15:0] instructionMemoryOut;
    wire [3:0] opcode;
    wire MemR, MemW;
    wire [15:0] data_in, ALUResult, data_out, pc_out;

    InstructionMemory instructionMem (
        .addr(pc_out),
        .instruction(instructionMemoryOut),
        .opCode(opcode)
    );

    assign instruction = instructionMemoryOut;

    ProcessorCore core (
        .clk(clk),
        .reset(reset),
        .data_out(data_out),
        .instruction(instructionMemoryOut),
        .data_in(data_in),
        .AluResult(ALUResult),
        .programCounter(pc_out),
        .MemRead(MemR),
        .MemWrite(MemW),
        .instructionType(instructionType),
        .currentState(currentState)
    );

    assign programCounterState = pc_out;
    assign ALUResultState = ALUResult;

    DataMemory dataMem (
        .clk(clk),
        .we(MemW),
        .rd(MemR),
        .addr(ALUResult),
        .writeData(data_in),
        .readData(data_out)
    );

endmodule
