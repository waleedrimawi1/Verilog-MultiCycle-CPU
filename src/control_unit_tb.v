module ControlUnit_tb;

    // Inputs
    reg [3:0] opcode;
    reg m;
    reg clk;
    reg reset;

    // Outputs
    wire AluSrc;
    wire MemR;
    wire MemW;
    wire RegWr;
    wire RegDes;
    wire WrB;
    wire ExtOp;
    wire R0;
    wire R7;
    wire [1:0] AluOp;
    wire [1:0] PcSrc;
    wire [1:0] instType; 
    wire [2:0] state;

    // Instantiate the Unit Under Test (UUT)
    ControlUnit uut (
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
        .PcSrc(PcSrc),
        .instType(instType),
        .state(state)
    );

    // Generate clock signal
    always begin
        #5 clk = ~clk; // Toggle clock every 5 time units
    end

    initial begin
        // Monitor the signals
        $monitor("Time: %0d, reset: %b, opcode: %b, m: %b, AluSrc: %b, MemR: %b, MemW: %b, RegWr: %b, RegDes: %b, WrB: %b, ExtOp: %b, R0: %b, R7: %b, AluOp: %b, PcSrc: %b, instType: %b, state: %b",
            $time, reset, opcode, m, AluSrc, MemR, MemW, RegWr, RegDes, WrB, ExtOp, R0, R7, AluOp, PcSrc, instType, state);

        // Initialize Inputs
        clk = 0;
        reset = 0;
        opcode = 4'b0000;
        m = 0;

        // Wait for global reset to finish
        #10;
        reset = 1;

        // Test sequence
        // Fetch
        opcode = 4'b0110; // AND
        #100 $stop;

        // End of test
    end

endmodule
