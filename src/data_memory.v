module DataMemory(
    input clk,
    input we,
    input rd,
    input [15:0] addr,
    input [15:0] writeData,
    output reg [15:0] readData
);

reg [7:0] memory [0:65535];

always @(posedge clk) begin
    if (we) begin
        memory[addr] <= writeData[7:0];
        memory[addr + 1] <= writeData[15:8];
    end
    if (rd)
        readData <= {memory[addr + 1], memory[addr]};
end

endmodule
