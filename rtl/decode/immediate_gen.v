// rtl/decode/immediate_gen.v
// RV32I Immediate Generator
// Generates sign-extended immediate for all instruction formats

module immediate_gen (
    input  wire [31:0] instr,      // Instruction from fetch
    output reg  [31:0] imm_out     // Sign-extended immediate
);
    
    wire [6:0] opcode = instr[6:0];
    
    always @(*) begin
        case (opcode)
            // I-type: ADDI, SLTI, XORI, ORI, ANDI, SLLI, SRLI, SRAI
            7'b0010011,
            // Load instructions: LB, LH, LW, LBU, LHU
            7'b0000011,
            // JALR
            7'b1100111: begin
                // I-type: imm = { {20{instr[31]}}, instr[31:20] }
                imm_out = {{20{instr[31]}}, instr[31:20]};
            end
            
            // S-type: SB, SH, SW
            7'b0100011: begin
                // S-type: imm = { {20{instr[31]}}, instr[31:25], instr[11:7] }
                imm_out = {{20{instr[31]}}, instr[31:25], instr[11:7]};
            end
            
            // B-type: BEQ, BNE, BLT, BGE, BLTU, BGEU
            7'b1100011: begin
                // B-type: imm = { {19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0 }
                imm_out = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
            end
            
            // U-type: LUI, AUIPC
            7'b0110111,
            7'b0010111: begin
                // U-type: imm = { instr[31:12], 12'b0 }
                imm_out = {instr[31:12], 12'b0};
            end
            
            // J-type: JAL
            7'b1101111: begin
                // J-type: imm = { {11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0 }
                imm_out = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};
            end
            
            // R-type instructions have no immediate
            default: imm_out = 32'b0;
        endcase
    end
    
endmodule