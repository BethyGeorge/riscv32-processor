module data_memory #(parameter depth = 256)(

    input  wire        clk,
    input  wire        mem_read,
    input  wire        mem_write,

    input  wire [31:0] address,      // external address
    input  wire [31:0] alu_result,   // address from ALU
    input  wire        addr_sel,     // select which address

    input  wire [31:0] write_data,
    output reg  [31:0] read_data

);

reg [31:0] mem [0:depth-1];

wire [31:0] final_address;

// Select address source
assign final_address = addr_sel ? alu_result : address;

// Initialize memory
initial begin
    $readmemh("data.mem", mem);
end

// Write operation
always @(posedge clk) begin
    if (mem_write)
        mem[final_address[9:2]] <= write_data;
end

// Read operation
always @(*) begin
    if (mem_read)
        read_data = mem[final_address[9:2]];
    else
        read_data = 32'b0;
end

endmodule
