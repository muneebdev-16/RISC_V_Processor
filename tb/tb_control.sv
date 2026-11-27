`timescale 1ns/1ps
module tb_control;

    logic [6:0] opcode;
    logic [2:0] funct3;
    logic       funct7_5, br_eq, br_lt;
    logic [1:0] pc_sel, wb_sel;
    logic [2:0] imm_sel;
    logic [3:0] alu_control;
    logic       reg_write, br_un, a_sel, alu_src, mem_read, mem_write;

    control dut (.opcode(opcode), .funct3(funct3), .funct7_5(funct7_5),
                 .br_eq(br_eq), .br_lt(br_lt), .pc_sel(pc_sel), .imm_sel(imm_sel),
                 .reg_write(reg_write), .br_un(br_un), .a_sel(a_sel), .alu_src(alu_src),
                 .alu_control(alu_control), .mem_read(mem_read), .mem_write(mem_write),
                 .wb_sel(wb_sel));

    task check(input string name, input [6:0] op, input [2:0] f3, input f75,
               input eq, input lt,
               input [1:0] e_pc, input [3:0] e_alu, input e_rw, input e_mw,
               input [1:0] e_wb, input e_asel);
        begin
            opcode = op; funct3 = f3; funct7_5 = f75; br_eq = eq; br_lt = lt;
            #10;
            if (pc_sel === e_pc && alu_control === e_alu && reg_write === e_rw &&
                mem_write === e_mw && wb_sel === e_wb && a_sel === e_asel)
                $display("PASS: %s", name);
            else
                $display("FAIL: %s pc_sel=%b alu=%b rw=%b mw=%b wb=%b asel=%b",
                         name, pc_sel, alu_control, reg_write, mem_write, wb_sel, a_sel);
        end
    endtask

    //     name        opcode      f3     f75 eq lt  pc    alu     rw mw wb    asel
    initial begin
        check("add",       7'b0110011, 3'b000, 0, 0, 0, 2'b00, 4'b0000, 1, 0, 2'b00, 0);
        check("sub",       7'b0110011, 3'b000, 1, 0, 0, 2'b00, 4'b0001, 1, 0, 2'b00, 0);
        check("xor",       7'b0110011, 3'b100, 0, 0, 0, 2'b00, 4'b0100, 1, 0, 2'b00, 0);
        check("srl",       7'b0110011, 3'b101, 0, 0, 0, 2'b00, 4'b0110, 1, 0, 2'b00, 0);
        check("sra",       7'b0110011, 3'b101, 1, 0, 0, 2'b00, 4'b0111, 1, 0, 2'b00, 0);
        check("addi neg",  7'b0010011, 3'b000, 1, 0, 0, 2'b00, 4'b0000, 1, 0, 2'b00, 0);
        check("lw",        7'b0000011, 3'b010, 0, 0, 0, 2'b00, 4'b0000, 1, 0, 2'b01, 0);
        check("sw",        7'b0100011, 3'b010, 0, 0, 0, 2'b00, 4'b0000, 0, 1, 2'b00, 0);
        check("beq taken", 7'b1100011, 3'b000, 0, 1, 0, 2'b01, 4'b0001, 0, 0, 2'b00, 0);
        check("beq not",   7'b1100011, 3'b000, 0, 0, 0, 2'b00, 4'b0001, 0, 0, 2'b00, 0);
        check("bne taken", 7'b1100011, 3'b001, 0, 0, 0, 2'b01, 4'b0001, 0, 0, 2'b00, 0);
        check("bne not",   7'b1100011, 3'b001, 0, 1, 0, 2'b00, 4'b0001, 0, 0, 2'b00, 0);
        check("blt taken", 7'b1100011, 3'b100, 0, 0, 1, 2'b01, 4'b0001, 0, 0, 2'b00, 0);
        check("bge not",   7'b1100011, 3'b101, 0, 0, 1, 2'b00, 4'b0001, 0, 0, 2'b00, 0);
        check("bgeu taken",7'b1100011, 3'b111, 0, 0, 0, 2'b01, 4'b0001, 0, 0, 2'b00, 0);
        check("jal",       7'b1101111, 3'b000, 0, 0, 0, 2'b01, 4'b0000, 1, 0, 2'b10, 0);
        check("jalr",      7'b1100111, 3'b000, 0, 0, 0, 2'b10, 4'b0000, 1, 0, 2'b10, 0);
        check("lui",       7'b0110111, 3'b000, 0, 0, 0, 2'b00, 4'b1010, 1, 0, 2'b00, 0);
        check("auipc",     7'b0010111, 3'b000, 0, 0, 0, 2'b00, 4'b0000, 1, 0, 2'b00, 1);
        $finish;
    end

endmodule
