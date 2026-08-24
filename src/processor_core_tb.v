module ProcessorCore_tb;

  // Inputs
  reg reset;
  reg clk;
  reg [15:0] data_out;
  reg [15:0] instruction;

  // Outputs
  wire [15:0] data_in;
  wire [15:0] AluResult;
  wire [15:0] programCounter;
  wire MemRead;
  wire MemWrite;
  wire [1:0] instructionType;
  wire [2:0] currentState;

  // Instantiate the Unit Under Test (UUT)
  ProcessorCore uut (
    .reset(reset),
    .clk(clk),
    .data_out(data_out),
    .instruction(instruction),
    .data_in(data_in),
    .AluResult(AluResult),
    .programCounter(programCounter),
    .MemRead(MemRead),
    .MemWrite(MemWrite),
    .instructionType(instructionType),
    .currentState(currentState)
  );

  // Generate clock signal
  always begin
    #5 clk = ~clk; // Toggle clock every 5 time units
  end

  initial begin
    // Monitor the signals
    $monitor("Time: %0d, reset: %b, instruction: %h, data_out: %h, data_in: %h, AluResult: %h, programCounter: %h, MemRead: %b, MemWrite: %b, instructionType: %b, currentState: %b",
             $time, reset, instruction, data_out, data_in, AluResult, programCounter, MemRead, MemWrite, instructionType, currentState);

    // Initialize Inputs
    clk = 0;
    reset = 1;
    data_out = 16'b1;
    instruction = 16'b0;

    // Wait for global reset to finish
    #10;
    reset = 0;
    #10;
    reset = 1;

    // Test sequence
    instruction = 16'b1111001010001000;
    #100;

    // End of test
    $stop;
  end

endmodule
