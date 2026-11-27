`timescale 1ns/1ps
module tb_alu;

    logic [31:0] a, b, result;
    logic [3:0]  alu_control;
    logic        zero;

    alu dut (.a(a), .b(b), .alu_control(alu_control), .result(result), .zero(zero));

    task check(input string name, input [3:0] ctrl,
               input [31:0] x, input [31:0] y, input [31:0] expected);
        begin
            alu_control = ctrl; a = x; b = y;
            #10;
            if (result === expected) $display("PASS: %s", name);
            else $display("FAIL: %s  got %h expected %h", name, result, expected);
        end
    endtask

    initial begin
        check("ADD",  4'b0000, 32'd5,        32'd3,    32'd8);
        check("SUB",  4'b0001, 32'd5,        32'd3,    32'd2);
        check("AND",  4'b0010, 32'hF0F0,     32'hFF00, 32'hF000);
        check("OR",   4'b0011, 32'hF0F0,     32'h0F0F, 32'hFFFF);
        check("XOR",  4'b0100, 32'hFF,       32'h0F,   32'hF0);
        check("SLL",  4'b0101, 32'd1,        32'd4,    32'd16);
        check("SRL",  4'b0110, 32'h80000000, 32'd4,    32'h08000000);
        check("SRA",  4'b0111, 32'h80000000, 32'd4,    32'hF8000000);
        check("SLT",  4'b1000, 32'hFFFFFFFF, 32'd1,    32'd1);
        check("SLTU", 4'b1001, 32'hFFFFFFFF, 32'd1,    32'd0);
        check("COPY B", 4'b1010, 32'd1,      32'hABCD, 32'hABCD);

        check("SUB zero", 4'b0001, 32'd7, 32'd7, 32'd0);
        if (zero === 1'b1) $display("PASS: zero flag");
        else               $display("FAIL: zero flag");

        $finish;
    end

endmodule
