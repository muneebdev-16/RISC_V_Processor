module reg_file (
    input  logic        clk,
    input  logic        we,         // write enable (RegWrite)
    input  logic [4:0]  rs1,
    input  logic [4:0]  rs2,
    input  logic [4:0]  rd,
    input  logic [31:0] wd,         // write data
    output logic [31:0] rd1,
    output logic [31:0] rd2
);

    logic [31:0] regs [0:255] = '{default: 32'b0};

  
    // write port (clocked), x0 is never written
    always @(posedge clk) begin
        if (we && (rd != 5'd0))
            regs[rd] <= wd;
    end

    // two read ports, x0 always reads 0
    assign rd1 = (rs1 == 5'd0) ? 32'b0 : regs[rs1];
    assign rd2 = (rs2 == 5'd0) ? 32'b0 : regs[rs2];

endmodule