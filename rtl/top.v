// testbench/evaluation_tb.v
`timescale 1ns/1ps

module evaluation_tb();
    reg clk;
    reg reset;
    wire [31:0] x1, x2, x3, x4, x5, x6, x7, x8, x9, x10;
    wire [31:0] pc;
    
    // Instantiate top module
    top uut (
        .clk(clk),
        .reset(reset),
        .debug_x1(x1),
        .debug_x2(x2),
        .debug_x3(x3),
        .debug_x4(x4),
        .debug_x5(x5),
        .debug_x6(x6),
        .debug_x7(x7),
        .debug_x8(x8),
        .debug_x9(x9),
        .debug_x10(x10),
        .debug_pc(pc)
    );
    
    // Clock generation
    always #5 clk = ~clk;
    
    initial begin
        $display("========================================");
        $display("LEVEL 1 EVALUATION - REGISTER OUTPUTS");
        $display("========================================\n");
        
        // Initialize
        clk = 0;
        reset = 1;
        #20 reset = 0;
        
        // Run program (adjust time based on number of instructions)
        #200;
        
        // DISPLAY REGISTER OUTPUTS TO EVALUATORS
        $display("\n--- FINAL REGISTER VALUES ---");
        $display("PC  = 0x%h", pc);
        $display("x1  = 0x%h", x1);
        $display("x2  = 0x%h", x2);
        $display("x3  = 0x%h", x3);
        $display("x4  = 0x%h", x4);
        $display("x5  = 0x%h", x5);
        $display("x6  = 0x%h", x6);
        $display("x7  = 0x%h", x7);
        $display("x8  = 0x%h", x8);
        $display("x9  = 0x%h", x9);
        $display("x10 = 0x%h", x10);
        
        // Check expected values (for your test program)
        $display("\n--- EXPECTED VALUES (for your test) ---");
        $display("x1  = 0xA (10)");
        $display("x2  = 0x14 (20)");
        $display("x3  = 0xF (15)");
        $display("x4  = 0xC (12)");
        $display("x5  = 0x1E (30)");
        $display("x9  = 0xF (15)");
        $display("x10 = 0xFF (255)");
        
        $display("\n========================================");
        $finish;
    end
    
endmodule
