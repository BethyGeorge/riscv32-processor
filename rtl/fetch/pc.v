

module pc(
    input wire clk,
    input wire reset,
    input wire [31:0] pc_next,
    output reg [31:0] pc_out,
    output wire [31:0] pc_plus4
);

// PC register update
always @(posedge clk or posedge reset) begin
    if (reset)
        pc_out <= 32'h00000000;
    else
        pc_out <= pc_next;
end

// PC + 4 logic
assign pc_plus4 = pc_out + 32'd4;

endmodule
