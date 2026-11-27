`timescale 1ns/1ps
module tb_core;

    logic clk = 0;
    logic reset;
	 
    int   errors = 0;

    core_top dut (.clk(clk), .reset(reset));

    always #5 clk = ~clk;

    task check_reg(input int n, input [31:0] expected);
        begin
            if (dut.u_regs.regs[n] === expected)
                $display("PASS: x%0d = %h", n, expected);
            else begin
                $display("FAIL: x%0d = %h, expected %h", n, dut.u_regs.regs[n], expected);
                errors = errors + 1;
            end
        end
    endtask

    task check_mem(input int word, input [31:0] expected);
        begin
            if (dut.u_dmem.mem[word] === expected)
                $display("PASS: mem[%0d] = %h", word, expected);
            else begin
                $display("FAIL: mem[%0d] = %h, expected %h", word, dut.u_dmem.mem[word], expected);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        reset = 1;
        #12 reset = 0;

        repeat (150) @(posedge clk);     // the program ends in an endless loop
        #1;

        check_reg(0,  32'h00000000);
        check_reg(1,  32'h00000005);
        check_reg(2,  32'h00000003);
        check_reg(3,  32'h00000008);
        check_reg(4,  32'h00000002);
        check_reg(5,  32'h00000001);
        check_reg(6,  32'h00000007);
        check_reg(7,  32'h00000006);
        check_reg(8,  32'h00000008);
        check_reg(9,  32'h00000001);
        check_reg(10, 32'h00000014);
        check_reg(11, 32'h0000000A);
        check_reg(12, 32'hFFFFFFF8);
        check_reg(13, 32'hFFFFFFFC);
        check_reg(14, 32'h00000001);
        check_reg(15, 32'h00000000);
        check_reg(16, 32'h12345000);
        check_reg(17, 32'h00001050);
        check_reg(18, 32'h0000000F);
        check_reg(19, 32'h00000000);
        check_reg(20, 32'h0000006C);
        check_reg(21, 32'h00000007);
        check_reg(22, 32'h00000084);
        check_reg(23, 32'h00000080);
        check_reg(24, 32'h00000009);
        check_reg(25, 32'hFFFFFFFF);
        check_reg(26, 32'h000000FF);
        check_reg(27, 32'hFFFFFFFF);
        check_reg(28, 32'h0000FFFF);
        check_reg(29, 32'hFFFFFFFF);
        check_reg(30, 32'h00000002);
        check_reg(31, 32'h00000003);

        check_mem(0, 32'h00000008);
        check_mem(1, 32'h000000FF);
        check_mem(2, 32'h0000FFFF);

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);

        $stop;
    end

endmodule