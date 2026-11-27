`timescale 1ns/1ps
module tb_imm_gen;

    logic [31:0] instr, imm;
    logic [2:0]  imm_sel;

    imm_gen dut (.instr(instr), .imm_sel(imm_sel), .imm(imm));

    task check(input string name, input [31:0] i, input [2:0] sel, input [31:0] expected);
        begin
            instr = i; imm_sel = sel;
            #10;
            if (imm === expected) $display("PASS: %s", name);
            else $display("FAIL: %s got %h expected %h", name, imm, expected);
        end
    endtask

    initial begin
        check("I-type addi x1,x0,-5", 32'hFFB00093, 3'b000, 32'hFFFFFFFB);
        check("S-type sw x3,8(x0)",   32'h00302423, 3'b001, 32'h00000008);
        check("B-type beq +8",        32'h00000463, 3'b010, 32'h00000008);
        check("B-type beq -8",        32'hFE000CE3, 3'b010, 32'hFFFFFFF8);
        check("U-type lui 0x12345",   32'h123450B7, 3'b100, 32'h12345000);
        check("J-type jal +8",        32'h0080006F, 3'b011, 32'h00000008);
        check("J-type jal -8",        32'hFF9FF06F, 3'b011, 32'hFFFFFFF8);
        $finish;
    end

endmodule
