// core_top.sv - single-cycle RV32I top level
module core_top (
    input logic clk,
    input logic reset
);

    // PC and instruction
    logic [31:0] pc_out, pc_plus4, pc_next, branch_target, jalr_target, instr;
    // datapath
    logic [31:0] rd1, rd2, imm, alu_a, alu_b, alu_result, dmem_rdata, wb_data;
    // control signals
    logic [1:0]  pc_sel, wb_sel;
    logic [2:0]  imm_sel;
    logic [3:0]  alu_control;
    logic        reg_write, br_un, br_eq, br_lt, a_sel, alu_src, mem_read, mem_write;

    // PC logic
    assign pc_plus4      = pc_out + 32'd4;
    assign branch_target = pc_out + imm;                 // branch and jal
    assign jalr_target   = {alu_result[31:1], 1'b0};     // jalr

    mux3 #(32) u_pc_mux (.d0(pc_plus4), .d1(branch_target), .d2(jalr_target),
                         .sel(pc_sel), .y(pc_next));

    pc u_pc (.clk(clk), .reset(reset), .pc_next(pc_next), .pc_out(pc_out));

    instr_mem u_imem (.addr(pc_out), .instr(instr));

    control u_ctrl (
        .opcode(instr[6:0]), .funct3(instr[14:12]), .funct7_5(instr[30]),
        .br_eq(br_eq), .br_lt(br_lt),
        .pc_sel(pc_sel), .imm_sel(imm_sel), .reg_write(reg_write), .br_un(br_un),
        .a_sel(a_sel), .alu_src(alu_src), .alu_control(alu_control),
        .mem_read(mem_read), .mem_write(mem_write), .wb_sel(wb_sel)
    );

    reg_file u_regs (.clk(clk), .we(reg_write),
                     .rs1(instr[19:15]), .rs2(instr[24:20]), .rd(instr[11:7]),
                     .wd(wb_data), .rd1(rd1), .rd2(rd2));

    imm_gen u_imm (.instr(instr), .imm_sel(imm_sel), .imm(imm));

    branch_comp u_bc (.a(rd1), .b(rd2), .br_un(br_un), .br_eq(br_eq), .br_lt(br_lt));

    mux2 #(32) u_asel (.d0(rd1), .d1(pc_out), .sel(a_sel),   .y(alu_a));
    mux2 #(32) u_bsel (.d0(rd2), .d1(imm),    .sel(alu_src), .y(alu_b));

    alu u_alu (.a(alu_a), .b(alu_b), .alu_control(alu_control),
               .result(alu_result), .zero());

    data_mem u_dmem (.clk(clk), .mem_write(mem_write), .mem_read(mem_read),
                     .funct3(instr[14:12]), .addr(alu_result),
                     .wdata(rd2), .rdata(dmem_rdata));

    mux3 #(32) u_wb_mux (.d0(alu_result), .d1(dmem_rdata), .d2(pc_plus4),
                         .sel(wb_sel), .y(wb_data));

endmodule
