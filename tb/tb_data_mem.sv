`timescale 1ns/1ps
module tb_data_mem;

    logic        clk = 0;
    logic        mem_write, mem_read;
    logic [2:0]  funct3;
    logic [31:0] addr, wdata, rdata;

    data_mem dut (.clk(clk), .mem_write(mem_write), .mem_read(mem_read),
                  .funct3(funct3), .addr(addr), .wdata(wdata), .rdata(rdata));

    always #5 clk = ~clk;

    task write(input [2:0] f3, input [31:0] a, input [31:0] d);
        begin
            mem_write = 1; mem_read = 0; funct3 = f3; addr = a; wdata = d;
            @(posedge clk); #1;
            mem_write = 0;
        end
    endtask

    task check(input string name, input [2:0] f3, input [31:0] a, input [31:0] expected);
        begin
            mem_read = 1; funct3 = f3; addr = a;
            #2;
            if (rdata === expected) $display("PASS: %s", name);
            else $display("FAIL: %s got %h expected %h", name, rdata, expected);
        end
    endtask

    initial begin
        mem_write = 0; mem_read = 0; funct3 = 3'b010; addr = 0; wdata = 0;
        #12;
        write(3'b010, 32'd0, 32'h12345678);                 // sw
        check("lw",          3'b010, 32'd0, 32'h12345678);
        check("lb (byte 1)", 3'b000, 32'd1, 32'h00000056);
        write(3'b000, 32'd3, 32'h000000AA);                 // sb at byte 3
        check("lb (negative)", 3'b000, 32'd3, 32'hFFFFFFAA);
        check("lbu",           3'b100, 32'd3, 32'h000000AA);
        write(3'b001, 32'd2, 32'h0000BEEF);                 // sh at upper half
        check("lh (negative)", 3'b001, 32'd2, 32'hFFFFBEEF);
        check("lhu",           3'b101, 32'd2, 32'h0000BEEF);
        check("lw after sb/sh", 3'b010, 32'd0, 32'hBEEF5678);
        $finish;
    end

endmodule
