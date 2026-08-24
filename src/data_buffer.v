module DataRegister(
    input clk,
    input [15:0] inputData,
    output reg [15:0] outputData
);

always @(posedge clk)
    outputData <= inputData;

endmodule
