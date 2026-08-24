module ControlUnit (
    input [3:0] opcode,
    input m, clk, reset,
    output reg AluSrc, MemR, MemW, RegWr, RegDes, WrB, ExtOp, R0, R7,
    output reg [1:0] AluOp, PcSrc,
    output reg [1:0] instType,
    output reg [2:0] state
);

    // State definitions
    parameter FETCH = 3'b000, DECODE = 3'b001, EXECUTE = 3'b010, MEMACCESS = 3'b011, WRITEBACK = 3'b100;

    // Opcode definitions
    parameter OP_AND = 4'b0000, OP_ADD = 4'b0001, OP_SUB = 4'b0010, OP_ADDI = 4'b0011,
              OP_ANDI = 4'b0100, OP_LW = 4'b0101, OP_LBU_LBS = 4'b0110, OP_SW = 4'b0111,
              OP_BGT = 4'b1000, OP_BLT = 4'b1001, OP_BEQ = 4'b1010, OP_BNE = 4'b1011,
              OP_JMP = 4'b1100, OP_CALL = 4'b1101, OP_RET = 4'b1110, OP_SV = 4'b1111;

    // Sequential state transition
    always @(posedge clk or negedge reset) begin
        if (!reset)
            state <= FETCH;
        else begin
            case (state)
                FETCH: state <= DECODE;
                DECODE: begin
                    case (opcode)
                        OP_AND, OP_ADD, OP_SUB,
                        OP_LW, OP_LBU_LBS, OP_SW,
                        OP_BEQ, OP_BNE, OP_BGT, OP_BLT, OP_RET, OP_SV: state <= EXECUTE;
                        OP_JMP, OP_CALL: state <= FETCH;
                        OP_ADDI, OP_ANDI: state <= EXECUTE;
                    endcase
                end
                EXECUTE: begin
                    case(opcode)
                        OP_AND, OP_ADD, OP_SUB, OP_ADDI, OP_ANDI: state <= WRITEBACK;
                        OP_BEQ, OP_BNE, OP_BGT, OP_BLT, OP_RET, OP_SV: state <= FETCH;
                        OP_LW, OP_LBU_LBS, OP_SW: state <= MEMACCESS;
                    endcase
                end
                MEMACCESS: state <= WRITEBACK;
                WRITEBACK: state <= FETCH;
            endcase
        end
    end

    // Output and control signals logic
    always @(posedge clk) begin
        // Default values
        AluSrc = 0;
        AluOp = 2'b00;
        RegDes = 0;
        RegWr = 0;
        MemR = 0;
        MemW = 0;
        PcSrc = 2'b00;
        WrB = 0;
        ExtOp = 0;
        R0 = 0;
        R7 = 0;

        case (opcode)
            OP_AND, OP_ADD, OP_SUB: instType = 2'b00;
            OP_ADDI, OP_ANDI, OP_LW, OP_SW, OP_BGT, OP_BLT, OP_BEQ, OP_BNE: instType = 2'b01;
            OP_JMP, OP_CALL, OP_RET: instType = 2'b10;
            OP_SV: instType = 2'b11;
        endcase

        case (state)
            FETCH: begin
                PcSrc = 2'b00;
            end

            DECODE: begin
                case (opcode)
                    OP_AND, OP_ADD, OP_SUB: begin
                        instType = 2'b00; // R-Type
                        RegDes = 0; // Destination register from instruction
                    end
                    OP_ADDI, OP_ANDI, OP_LW, OP_SW, OP_BGT, OP_BLT, OP_BEQ, OP_BNE: begin
                        instType = 2'b01; // I-Type
                        R0 = ((opcode == OP_BGT || opcode == OP_BLT || opcode == OP_BEQ || opcode == OP_BNE) && m) ? 1 : 0;
                        AluSrc = 1; // Use immediate value for ALU second operand
                    end
                    OP_LBU_LBS: begin
                        instType = 2'b01; // I-Type
                        AluSrc = 1; // Use immediate value for ALU second operand
                        ExtOp = m; // Use m for sign extension
                    end
                    OP_JMP, OP_CALL, OP_RET: begin
                        instType = 2'b10; // J-Type
                        PcSrc = (opcode == OP_RET) ? 2'b11 : 2'b01; // Set PC source
                    end
                    OP_SV: begin
                        instType = 2'b11; // S-Type
                        MemW = 1; // Memory write
                    end
                endcase
            end

            EXECUTE: begin
                case (opcode)
                    OP_AND: begin
                        AluOp = 2'b00;
                        RegWr = 1;
                        instType = 2'b00;
                    end
                    OP_ADD: begin
                        AluOp = 2'b01;
                        RegWr = 1;
                        instType = 2'b00;
                    end
                    OP_SUB: begin
                        AluOp = 2'b10;
                        RegWr = 1;
                        instType = 2'b00;
                    end
                    OP_ADDI: begin
                        AluSrc = 1;
                        AluOp = 2'b01;
                        RegWr = 1;
                        instType = 2'b01;
                    end
                    OP_ANDI: begin
                        AluSrc = 1;
                        RegWr = 1;
                        instType = 2'b01;
                    end
                    OP_LW: begin
                        AluSrc = 1;
                        AluOp = 2'b01;
                        instType = 2'b01;
                    end
                    OP_LBU_LBS: begin
                        AluSrc = 1;
                        AluOp = 2'b01;
                        instType = 2'b01;
                    end
                    OP_SW: begin
                        AluSrc = 1;
                        AluOp = 2'b01;
                        instType = 2'b01;
                    end
                    OP_BGT, OP_BLT, OP_BEQ, OP_BNE: begin
                        AluOp = 2'b10;
                        RegDes = 1;
                        ExtOp = 1;
                        instType = 2'b01;
                    end
                    OP_JMP: begin
                        PcSrc = 2'b01;
                        instType = 2'b10;
                    end
                    OP_CALL: begin
                        PcSrc = 2'b01;
                        R7 = 1;
                        instType = 2'b10;
                    end
                    OP_RET: begin
                        PcSrc = 2'b11;
                        R7 = 1;
                        instType = 2'b10;
                    end
                    OP_SV: begin
                        AluSrc = 1;
                        AluOp = 2'b11;
                        MemW = 1;
                        instType = 2'b11;
                    end
                endcase
            end

            MEMACCESS: begin
                case (opcode)
                    OP_LW: begin
                        MemR = 1;
                        WrB = 1;
                    end
                    OP_LBU_LBS: begin
                        MemR = 1;
                        WrB = 1;
                        ExtOp = m;
                    end
                    OP_SW: begin
                        MemW = 1;
                    end
                endcase
            end

            WRITEBACK: begin
                case (opcode)
                    OP_LW, OP_LBU_LBS: begin
                        RegWr = 1;
                        WrB = 1;
                    end
                    OP_ADD, OP_AND, OP_SUB, OP_ADDI, OP_ANDI: begin
                        RegWr = 1;
                    end
                endcase
            end
        endcase
    end
endmodule
