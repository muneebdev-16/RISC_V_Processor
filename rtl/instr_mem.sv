// instr_mem.sv - Instruction memory 
module instr_mem (
    input  logic [31:0] addr,
    output logic [31:0] instr
);
    logic [31:0] mem [0:255];

    initial begin
        for (int i = 0; i < 256; i++)
            mem[i] = 32'h00000013;           // nop (addi x0, x0, 0)
        $readmemh("program.hex", mem);       // load the machine code
    end

    assign instr = mem[addr[9:2]];           // word aligned read
endmodule