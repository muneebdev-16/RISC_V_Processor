`timescale 1ns/1ps
module tb_pc;

    logic        clk = 0;
    logic        reset;
    logic [31:0] pc_next;
    logic [31:0] pc_out;

    assign pc_next = pc_out + 32'd4;

    pc dut (.clk(clk), .reset(reset), .pc_next(pc_next), .pc_out(pc_out));

    always #5 clk = ~clk;

    initial begin
        reset = 0; #1 reset = 1;
        #4;
        if (pc_out === 32'd0) $display("PASS: reset");
        else                  $display("FAIL: reset");

        #8 reset = 0;
        #20;
        if (pc_out === 32'd8) $display("PASS: counting");
        else                  $display("FAIL: counting");

        $finish;
    end

endmodule
