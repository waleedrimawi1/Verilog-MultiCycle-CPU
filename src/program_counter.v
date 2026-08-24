module ProgramCounter(
    input clk,
    input reset,
    input [15:0] in,
    input load,
    output reg [15:0] out
);

    reg [2:0] cycleCounter; // 3-bit counter to count up to 5

    always @(posedge clk or negedge reset) begin
        if (!reset) begin
            out <= 16'b0;
            cycleCounter <= 3'b0; // Reset the counter
        end else if (load) begin
            out <= in;
            cycleCounter <= 3'b0; // Reset the counter when load is triggered
        end else begin
            if (cycleCounter == 3'b100) begin // When counter reaches 5
                out <= out + 16'b10;
                cycleCounter <= 3'b0; // Reset the counter
            end else begin
                cycleCounter <= cycleCounter + 3'b1; // Increment the counter
            end
        end
    end

endmodule
