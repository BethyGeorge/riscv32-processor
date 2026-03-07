module branch_unit(

input [31:0] rs1,
input [31:0] rs2,
input [31:0] pc,
input [31:0] imm,
input [2:0] funct3,

output reg branch_taken,
output reg [31:0] branch_target

);

always @(*) begin

    // Default values
    branch_taken = 0;
    branch_target = pc + imm;

    case(funct3)

        // BEQ
        3'b000: begin
            if(rs1 == rs2)
                branch_taken = 1;
        end

        // BNE
        3'b001: begin
            if(rs1 != rs2)
                branch_taken = 1;
        end

        // BLT
        3'b100: begin
            if($signed(rs1) < $signed(rs2))
                branch_taken = 1;
        end

        // BGE
        3'b101: begin
            if($signed(rs1) >= $signed(rs2))
                branch_taken = 1;
        end

        default: begin
            branch_taken = 0;
        end

    endcase

end

endmodule