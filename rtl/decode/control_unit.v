// control_unit.v
// RV32I Single Cycle Processor Control Unit
// Generates all control signals based on instruction opcode, funct3, and funct7

module control_unit (
    input  wire [6:0] opcode,      // instruction[6:0]
    input  wire [2:0] funct3,      // instruction[14:12]
    input  wire [6:0] funct7,      // instruction[31:25]
    
    // Control outputs
    output reg        reg_write,   // Register file write enable
    output reg        alu_src,     // ALU second operand select (0: rs2, 1: immediate)
    output reg        mem_read,    // Data memory read enable
    output reg        mem_write,   // Data memory write enable
    output reg        mem_to_reg,  // Writeback source select (0: ALU result, 1: memory data)
    output reg [4:0]  alu_op,      // ALU operation code
    output reg [2:0]  branch_type, // Branch condition type
    output reg        jump,        // JAL instruction
    output reg        jalr         // JALR instruction
);

    // ALU operation codes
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
    localparam ALU_LUI   = 5'b01010;
    localparam ALU_AUIPC = 5'b01011;
    
    // Branch type codes
    localparam BR_BEQ  = 3'b000;
    localparam BR_BNE  = 3'b001;
    localparam BR_BLT  = 3'b100;
    localparam BR_BGE  = 3'b101;
    localparam BR_BLTU = 3'b110;
    localparam BR_BGEU = 3'b111;
    
    // R-type opcode
    localparam OP_R_TYPE = 7'b0110011;
    
    // I-type opcodes
    localparam OP_JALR   = 7'b1100111;
    localparam OP_LOAD   = 7'b0000011;
    localparam OP_I_TYPE = 7'b0010011;  // ADDI, SLTI, etc.
    
    // S-type opcode
    localparam OP_STORE  = 7'b0100011;
    
    // B-type opcode
    localparam OP_BRANCH = 7'b1100011;
    
    // U-type opcodes
    localparam OP_LUI    = 7'b0110111;
    localparam OP_AUIPC  = 7'b0010111;
    
    // J-type opcode
    localparam OP_JAL    = 7'b1101111;
    
    always @(*) begin
        // Default values (no control signals asserted)
        reg_write   = 1'b0;
        alu_src     = 1'b0;
        mem_read    = 1'b0;
        mem_write   = 1'b0;
        mem_to_reg  = 1'b0;
        alu_op      = ALU_ADD;
        branch_type = 3'b000;
        jump        = 1'b0;
        jalr        = 1'b0;
        
        case (opcode)
            // R-type instructions: ADD, SUB, SLL, SLT, SLTU, XOR, SRL, SRA, OR, AND
            OP_R_TYPE: begin
                reg_write = 1'b1;
                alu_src   = 1'b0;  // Use register rs2
                mem_read  = 1'b0;
                mem_write = 1'b0;
                mem_to_reg = 1'b0; // Write ALU result
                jump      = 1'b0;
                jalr      = 1'b0;
                
                // Select ALU operation based on funct3 and funct7
                case ({funct7, funct3})
                    // ADD (funct7=7'b0000000, funct3=3'b000)
                    {7'b0000000, 3'b000}: alu_op = ALU_ADD;
                    
                    // SUB (funct7=7'b0100000, funct3=3'b000)
                    {7'b0100000, 3'b000}: alu_op = ALU_SUB;
                    
                    // SLL (funct7=7'b0000000, funct3=3'b001)
                    {7'b0000000, 3'b001}: alu_op = ALU_SLL;
                    
                    // SLT (funct7=7'b0000000, funct3=3'b010)
                    {7'b0000000, 3'b010}: alu_op = ALU_SLT;
                    
                    // SLTU (funct7=7'b0000000, funct3=3'b011)
                    {7'b0000000, 3'b011}: alu_op = ALU_SLTU;
                    
                    // XOR (funct7=7'b0000000, funct3=3'b100)
                    {7'b0000000, 3'b100}: alu_op = ALU_XOR;
                    
                    // SRL (funct7=7'b0000000, funct3=3'b101)
                    {7'b0000000, 3'b101}: alu_op = ALU_SRL;
                    
                    // SRA (funct7=7'b0100000, funct3=3'b101)
                    {7'b0100000, 3'b101}: alu_op = ALU_SRA;
                    
                    // OR (funct7=7'b0000000, funct3=3'b110)
                    {7'b0000000, 3'b110}: alu_op = ALU_OR;
                    
                    // AND (funct7=7'b0000000, funct3=3'b111)
                    {7'b0000000, 3'b111}: alu_op = ALU_AND;
                    
                    default: alu_op = ALU_ADD;
                endcase
            end
            
            // I-type arithmetic/logic: ADDI, SLTI, SLTUI, XORI, ORI, ANDI, SLLI, SRLI, SRAI
            OP_I_TYPE: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;  // Use immediate
                mem_read  = 1'b0;
                mem_write = 1'b0;
                mem_to_reg = 1'b0; // Write ALU result
                jump      = 1'b0;
                jalr      = 1'b0;
                
                case (funct3)
                    3'b000: alu_op = ALU_ADD;  // ADDI
                    3'b010: alu_op = ALU_SLT;  // SLTI
                    3'b011: alu_op = ALU_SLTU; // SLTUI
                    3'b100: alu_op = ALU_XOR;  // XORI
                    3'b110: alu_op = ALU_OR;   // ORI
                    3'b111: alu_op = ALU_AND;  // ANDI
                    3'b001: alu_op = ALU_SLL;  // SLLI
                    3'b101: begin               // SRLI / SRAI
                        if (funct7[5] == 1'b1)  // SRAI has funct7[5]=1
                            alu_op = ALU_SRA;
                        else                     // SRLI has funct7[5]=0
                            alu_op = ALU_SRL;
                    end
                    default: alu_op = ALU_ADD;
                endcase
            end
            
            // Load instructions: LB, LH, LW, LBU, LHU
            OP_LOAD: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;  // Use immediate for address calculation
                mem_read  = 1'b1;
                mem_write = 1'b0;
                mem_to_reg = 1'b1; // Write memory data
                jump      = 1'b0;
                jalr      = 1'b0;
                alu_op    = ALU_ADD; // Address = base + offset
            end
            
            // Store instructions: SB, SH, SW
            OP_STORE: begin
                reg_write = 1'b0;
                alu_src   = 1'b1;  // Use immediate for address calculation
                mem_read  = 1'b0;
                mem_write = 1'b1;
                mem_to_reg = 1'b0;
                jump      = 1'b0;
                jalr      = 1'b0;
                alu_op    = ALU_ADD; // Address = base + offset
            end
            
            // Branch instructions: BEQ, BNE, BLT, BGE, BLTU, BGEU
            OP_BRANCH: begin
                reg_write = 1'b0;
                alu_src   = 1'b0;  // Compare rs1 and rs2
                mem_read  = 1'b0;
                mem_write = 1'b0;
                mem_to_reg = 1'b0;
                jump      = 1'b0;
                jalr      = 1'b0;
                alu_op    = ALU_ADD; // Not used for branches
                branch_type = funct3; // Pass funct3 directly as branch type
            end
            
            // JAL instruction
            OP_JAL: begin
                reg_write = 1'b1;   // Write return address to rd
                alu_src   = 1'b1;   // Use immediate for jump target
                mem_read  = 1'b0;
                mem_write = 1'b0;
                mem_to_reg = 1'b0;  // Write PC+4 (handled by PC logic)
                jump      = 1'b1;
                jalr      = 1'b0;
                alu_op    = ALU_ADD; // PC + immediate
            end
            
            // JALR instruction
            OP_JALR: begin
                reg_write = 1'b1;   // Write return address to rd
                alu_src   = 1'b1;   // Use immediate
                mem_read  = 1'b0;
                mem_write = 1'b0;
                mem_to_reg = 1'b0;  // Write PC+4
                jump      = 1'b0;    // Jump handled separately
                jalr      = 1'b1;
                alu_op    = ALU_ADD; // rs1 + immediate
            end
            
            // LUI instruction
            OP_LUI: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;  // Use immediate
                mem_read  = 1'b0;
                mem_write = 1'b0;
                mem_to_reg = 1'b0;
                jump      = 1'b0;
                jalr      = 1'b0;
                alu_op    = ALU_LUI; // Special handling for LUI
            end
            
            // AUIPC instruction
            OP_AUIPC: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;  // Use immediate
                mem_read  = 1'b0;
                mem_write = 1'b0;
                mem_to_reg = 1'b0;
                jump      = 1'b0;
                jalr      = 1'b0;
                alu_op    = ALU_AUIPC; // PC + immediate << 12
            end
            
            default: begin
                // Default to no operation
                reg_write   = 1'b0;
                alu_src     = 1'b0;
                mem_read    = 1'b0;
                mem_write   = 1'b0;
                mem_to_reg  = 1'b0;
                alu_op      = ALU_ADD;
                branch_type = 3'b000;
                jump        = 1'b0;
                jalr        = 1'b0;
            end
        endcase
    end

endmodule
