module GeneralPurposeRegisters(
    input clk,
    input resetR0,
    input writeR7,
    input writeEnable,
    input [2:0] readAddr1,
    input [2:0] readAddr2,
    input [2:0] writeAddr,
    input [15:0] writeData,
    output reg [15:0] readData1,
    output reg [15:0] readData2
);

reg [15:0] registers [0:7];

initial begin
    integer i;
    for (i = 0; i < 8; i = i + 1) begin
        registers[i] = 16'b0;
    end
    registers[2] = 16'd84; // Register 010 = 84
    registers[3] = 16'd36; // Register 011 = 36
end

always @(posedge clk) begin
    if (writeEnable && writeAddr != 0 && writeAddr != 7)
        registers[writeAddr] <= writeData;

    if (writeR7) begin
        registers[7] <= writeData;
        readData1 <= registers[7];
    end
    if (resetR0)
        readData1 <= registers[0];
    else
        readData1 <= registers[readAddr1];

    readData2 <= registers[readAddr2];
end

endmodule
