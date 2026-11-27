`timescale 1ns/1ps
module tb_reg_file;

    logic        clk = 0;
    logic        we;
    logic [4:0]  rs1, rs2, rd;
    logic [31:0] wd, rd1, rd2;

    reg_file dut (
        .clk(clk),
        .we(we),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .wd(wd),
        .rd1(rd1),
        .rd2(rd2)
    );

    always #5 clk = ~clk;

    initial begin

        // write 25 into x5
        we = 1;
        rd = 5'd5;
        wd = 32'd25;
        rs1 = 5'd0;
        rs2 = 5'd0;

        @(posedge clk);
        #1;

        // write 100 into x10
        rd = 5'd10;
        wd = 32'd100;

        @(posedge clk);
        #1;

        // read both
        we = 0;
        rs1 = 5'd5;
        rs2 = 5'd10;
        #1;

        if (rd1 === 32'd25)
            $display("PASS: read x5");
        else
            $display("FAIL: read x5, got %0d", rd1);

        if (rd2 === 32'd100)
            $display("PASS: read x10");
        else
            $display("FAIL: read x10, got %0d", rd2);

        // try to write into x0
        we = 1;
        rd = 5'd0;
        wd = 32'd77;
        rs1 = 5'd0;

        @(posedge clk);
        #1;

        if (rd1 === 32'd0)
            $display("PASS: x0 stays 0");
        else
            $display("FAIL: x0 changed, got %0d", rd1);

        // write enable off, so nothing changes
        we = 0;
        rd = 5'd5;
        wd = 32'd999;
        rs1 = 5'd5;

        @(posedge clk);
        #1;

        if (rd1 === 32'd25)
            $display("PASS: no write when we=0");
        else
            $display("FAIL: wrote with we=0, got %0d", rd1);

        $finish;

    end

endmodule