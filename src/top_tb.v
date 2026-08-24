module TopLevelModule_tb;

  // Inputs
  reg clk;
  reg reset;

  // Outputs
  wire [15:0] programCounterState;
  wire [15:0] ALUResultState;
  wire [1:0] instructionType;
  wire [15:0] instruction;
  wire [2:0] currentState;

  // Instantiate the top module
  TopLevelModule uut (
    .clk(clk),
    .reset(reset),
    .programCounterState(programCounterState),
    .ALUResultState(ALUResultState),
    .instructionType(instructionType),
    .instruction(instruction),
    .currentState(currentState)
  );

  // Clock generation
  always #5 clk = ~clk; // 10ns clock period

  initial begin
    // Initialize Inputs
    clk = 0;
    reset = 1;

    #10;
    reset = 0;
    #10;
    reset = 1;

    // Wait for some time to observe the behavior
    #700;

    // Stop the simulation
    $stop;
  end

  // Monitor outputs
  initial begin
    $monitor("Time = %0d, programCounterState = %h, ALUResultState = %d, instructionType = %b, instruction = %h, currentState = %b", 
             $time, programCounterState, ALUResultState, instructionType, instruction, currentState);
  end

endmodule
