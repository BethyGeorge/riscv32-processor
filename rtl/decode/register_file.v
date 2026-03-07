// rtl/decode/register_file.v
// 32 x 32-bit Register File for RV32I
// x0 is hardwired to zero - writes to x0 have no effect

module register_file (
    input  wire        clk,           // Clock
    input  wire        rst,           // Reset (active high)
    input  wire        reg_write,     // Register write enable
    input  wire [4:0]  rs1_addr,      // Source register 1 address
    input  wire [4:0]  rs2_addr,      // Source register 2 address
    input  wire [4:0]  rd_addr,       // Destination register address
    input  wire [31:0] rd_data,       // Data to write to rd_addr
    output reg  [31:0] rs1_data,      // Read data 1
    output reg  [31:0] rs2_data       // Read data 2
);
    
    // 32 registers, each 32-bit wide
    reg [31:0] registers [0:31];
    
    // Initialize all registers to 0 on reset
    integer i;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // Reset all registers to 0
            for (i = 0; i < 32; i = i + 1)
                registers[i] <= 32'h00000000;
        end else if (reg_write && (rd_addr != 5'b00000)) begin
            // Write to register (x0 is ignored - always 0)
            registers[rd_addr] <= rd_data;
        end
    end
    
    // Read operations (asynchronous - outputs change immediately)
    always @(*) begin
        // x0 is always 0
        if (rs1_addr == 5'b00000)
            rs1_data = 32'h00000000;
        else
            rs1_data = registers[rs1_addr];
    end
    
    always @(*) begin
        if (rs2_addr == 5'b00000)
            rs2_data = 32'h00000000;
        else
            rs2_data = registers[rs2_addr];
    end
    
endmodule