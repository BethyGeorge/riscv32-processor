// riscv32-processor/rtl/execute/alu.v
// 32-bit Arithmetic Logic Unit for RV32I
// Level 1 Tests: ADD, SUB, AND, OR, XOR, SLL, SRL, SLT, ADDI
// ADHI uses same ALU_ADD operation

module alu (
    input  wire [31:0] a,           // First operand (rs1)
    input  wire [31:0] b,           // Second operand (rs2 or immediate)
    input  wire [4:0]  alu_op,      // ALU operation code from control unit
    output reg  [31:0] result,      // ALU result
    output wire        zero         // Result is zero flag (for branches)
);
    
    // ALU operation codes for Level 1 Tests
    localparam ALU_ADD   = 5'b00000;  // ADD, ADDI
    localparam ALU_SUB   = 5'b00001;  // SUB
    localparam ALU_SLL   = 5'b00010;  // SLL
    localparam ALU_SLT   = 5'b00011;  // SLT
    localparam ALU_XOR   = 5'b00101;  // XOR
    localparam ALU_SRL   = 5'b00110;  // SRL
    localparam ALU_OR    = 5'b01000;  // OR
    localparam ALU_AND   = 5'b01001;  // AND
    
    // Temporary signals for shift operations
    wire [31:0] sll_result;
    wire [31:0] srl_result;
    
    // Shift operations (only lower 5 bits of b used for shift amount)
    assign sll_result = a << b[4:0];   // Logical left shift
    assign srl_result = a >> b[4:0];   // Logical right shift
    
    // Main ALU logic
    always @(*) begin
        case (alu_op)
            ALU_ADD:   result = a + b;                    // ADD and ADDI
            ALU_SUB:   result = a - b;                    // SUB
            ALU_SLL:   result = sll_result;               // SLL
            ALU_SLT:   result = ($signed(a) < $signed(b)) ? 32'b1 : 32'b0;  // SLT
            ALU_XOR:   result = a ^ b;                    // XOR
            ALU_SRL:   result = srl_result;               // SRL
            ALU_OR:    result = a | b;                     // OR
            ALU_AND:   result = a & b;                     // AND
            default:   result = 32'b0;
        endcase
    end
    
    // Zero flag (for branches)
    assign zero = (result == 32'b0);
    
endmodule