module instruction_memory ( 
    input  wire [31:0] pc_out, 
    output wire [31:0] instruction 
); 

    reg [31:0] inst_memory [0:255]; 

    // Load instructions from file
    initial begin 
        $readmemh("instruct.mem", inst_memory); 
    end 

    // Fetch instruction
    assign instruction = inst_memory[pc_out[9:2]]; 

endmodule
