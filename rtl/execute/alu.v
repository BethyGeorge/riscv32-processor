// riscv32-processor/rtl/execute/alu.v
// 32-bit Arithmetic Logic Unit for RV32I
// Supports: ADD, SUB, AND, OR, XOR, SLL, SRL, SLT, SLTU, SRA

module alu (
    input  wire [31:0] a,           // First operand (rs1 or PC)
    input  wire [31:0] b,           // Second operand (rs2 or immediate)
    input  wire [4:0]  alu_op,      // ALU operation code from control unit
    output reg  [31:0] result,      // ALU result
    output wire        zero,        // Result is zero flag
    output wire        less_than     // For SLT/SLTU (used by branch comparator)
);
    
    // ALU operation codes (matching control_unit.v)
    localparam ALU_ADD   = 5'b00000;
    localparam ALU_SUB   = 5'b00001;
    localparam ALU_SLL   = 5'b00010;
    localparam ALU_SLT   = 5'b00011;
    localparam ALU_SLTU  = 5'b00100;
    localparam ALU_XOR   = 5'b00101;
    localparam ALU_SRL   = 5'b00110;
    localparam ALU_SRA   = 5'b00111;
    localparam ALU_OR    = 5'b01000;
    localparam ALU_AND   = 5'b01001;
    localparam ALU_LUI   = 5'b01010;  // For LUI instruction
    localparam ALU_AUIPC = 5'b01011;  // For AUIPC instruction
    
    // Temporary signals for shift operations
    wire [31:0] sll_result;
    wire [31:0] srl_result;
    wire [31:0] sra_result;
    
    // Shift operations
    assign sll_result = a << b[4:0];   // Logical left shift
    assign srl_result = a >> b[4:0];   // Logical right shift
    assign sra_result = $signed(a) >>> b[4:0]; // Arithmetic right shift
    
    // Main ALU logic
    always @(*) begin
        case (alu_op)
            ALU_ADD:   result = a + b;                    // ADD, ADDI, LW, SW, JALR
            ALU_SUB:   result = a - b;                    // SUB
            ALU_SLL:   result = sll_result;               // SLL, SLLI
            ALU_SLT:   result = ($signed(a) < $signed(b)) ? 32'b1 : 32'b0;  // SLT, SLTI
            ALU_SLTU:  result = (a < b) ? 32'b1 : 32'b0;  // SLTU, SLTUI
            ALU_XOR:   result = a ^ b;                    // XOR, XORI
            ALU_SRL:   result = srl_result;               // SRL, SRLI
            ALU_SRA:   result = sra_result;               // SRA, SRAI
            ALU_OR:    result = a | b;                     // OR, ORI
            ALU_AND:   result = a & b;                     // AND, ANDI
            ALU_LUI:   result = b;                          // LUI (b contains immediate)
            ALU_AUIPC: result = a + b;                      // AUIPC (a = PC, b = immediate)
            default:   result = 32'b0;
        endcase
    end
    
    // Zero flag (for branches)
    assign zero = (result == 32'b0);
    
    // Less than flag (for SLT/SLTU - used by branch comparator)
    // This is a separate flag that doesn't depend on result
    assign less_than = (alu_op == ALU_SLT) ? ($signed(a) < $signed(b)) :
                       (alu_op == ALU_SLTU) ? (a < b) : 1'b0;
    
endmodule
