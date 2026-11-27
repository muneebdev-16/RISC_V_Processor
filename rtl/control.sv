// Control unit = main decoder + ALU decoder + branch logic (all in one file)
 
module main_decoder (
    input  wire [6:0] op,
    output reg        RegWrite,
    output reg        MemWrite,
    output reg        MemRead,
    output reg  [1:0] ResultSrc,   // 00 ALU, 01 memory, 10 PC+4
    output reg        ALUSrc,      // 0 = rs2, 1 = imm
    output reg        ASel,        // 0 = rs1, 1 = PC
    output reg  [2:0] ImmSrc,      // 000 I, 001 S, 010 B, 011 J, 100 U
    output reg  [1:0] ALUOp,       // 00 add, 01 sub, 10 use funct, 11 copy B
    output reg        Branch,
    output reg        Jump,        // jal
    output reg        JumpReg      // jalr
);
 
    always @(*) begin
        // Default values to prevent latches
        RegWrite  = 1'b0;
        MemWrite  = 1'b0;
        MemRead   = 1'b0;
        ResultSrc = 2'b00;
        ALUSrc    = 1'b0;
        ASel      = 1'b0;
        ImmSrc    = 3'b000;
        ALUOp     = 2'b00;
        Branch    = 1'b0;
        Jump      = 1'b0;
        JumpReg   = 1'b0;
 
        case (op)
            // R-type (add, sub, sll, slt, sltu, xor, srl, sra, or, and)
            7'b0110011: begin
                RegWrite  = 1'b1;
                ALUSrc    = 1'b0;
                ALUOp     = 2'b10;
            end
 
            // I-type ALU (addi, slti, sltiu, xori, ori, andi, slli, srli, srai)
            7'b0010011: begin
                RegWrite  = 1'b1;
                ImmSrc    = 3'b000;
                ALUSrc    = 1'b1;
                ALUOp     = 2'b10;
            end
 
            // Loads (lb, lh, lw, lbu, lhu)
            7'b0000011: begin
                RegWrite  = 1'b1;
                ImmSrc    = 3'b000;
                ALUSrc    = 1'b1;
                MemRead   = 1'b1;
                ResultSrc = 2'b01;
                ALUOp     = 2'b00;
            end
 
            // Stores (sb, sh, sw)
            7'b0100011: begin
                ImmSrc    = 3'b001;
                ALUSrc    = 1'b1;
                MemWrite  = 1'b1;
                ALUOp     = 2'b00;
            end
 
            // Branches (beq, bne, blt, bge, bltu, bgeu)
            7'b1100011: begin
                ImmSrc    = 3'b010;
                ALUSrc    = 1'b0;
                Branch    = 1'b1;
                ALUOp     = 2'b01;
            end
 
            // jal
            7'b1101111: begin
                RegWrite  = 1'b1;
                ImmSrc    = 3'b011;
                ResultSrc = 2'b10;      // write PC+4
                Jump      = 1'b1;
            end
 
            // jalr
            7'b1100111: begin
                RegWrite  = 1'b1;
                ImmSrc    = 3'b000;
                ALUSrc    = 1'b1;
                ResultSrc = 2'b10;      // write PC+4
                ALUOp     = 2'b00;      // target = rs1 + imm
                JumpReg   = 1'b1;
            end
 
            // lui
            7'b0110111: begin
                RegWrite  = 1'b1;
                ImmSrc    = 3'b100;
                ALUSrc    = 1'b1;
                ALUOp     = 2'b11;      // copy B (the immediate)
            end
 
            // auipc
            7'b0010111: begin
                RegWrite  = 1'b1;
                ImmSrc    = 3'b100;
                ASel      = 1'b1;       // PC as input A
                ALUSrc    = 1'b1;
                ALUOp     = 2'b00;
            end
 
            default: ;
        endcase
    end
 
endmodule
 
 
module alu_decoder (
    input  wire       op5,
    input  wire [2:0] funct3,
    input  wire       funct7_5,
    input  wire [1:0] ALUOp,
    output reg  [3:0] ALUControl
);
 
    always @(*) begin
        ALUControl = 4'b0000;            // default, so no latch
 
        case (ALUOp)
            2'b00: ALUControl = 4'b0000; // ADD (lw, sw, auipc, jalr)
            2'b01: ALUControl = 4'b0001; // SUB (branch)
            2'b11: ALUControl = 4'b1010; // COPY B (lui)
 
            2'b10: begin
                // R-type or I-type arithmetic/logic
                case (funct3)
                    3'b000: begin
                        // SUB only for R-type (op5 = 1) with funct7 bit 5 = 1
                        if (op5 && funct7_5)
                            ALUControl = 4'b0001; // SUB
                        else
                            ALUControl = 4'b0000; // ADD / ADDI
                    end
 
                    3'b001: ALUControl = 4'b0101; // SLL / SLLI
                    3'b010: ALUControl = 4'b1000; // SLT / SLTI
                    3'b011: ALUControl = 4'b1001; // SLTU / SLTIU
                    3'b100: ALUControl = 4'b0100; // XOR / XORI
 
                    3'b101: begin
                        if (funct7_5)
                            ALUControl = 4'b0111; // SRA / SRAI
                        else
                            ALUControl = 4'b0110; // SRL / SRLI
                    end
 
                    3'b110: ALUControl = 4'b0011; // OR / ORI
                    3'b111: ALUControl = 4'b0010; // AND / ANDI
                    default: ALUControl = 4'b0000;
                endcase
            end
 
            default: ALUControl = 4'b0000;
        endcase
    end
 
endmodule
 
 
module control (
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic       funct7_5,     // instruction bit 30
    input  logic       br_eq,
    input  logic       br_lt,
 
    output logic [1:0] pc_sel,       // 0 = PC+4, 1 = PC+imm, 2 = ALU result (jalr)
    output logic [2:0] imm_sel,
    output logic       reg_write,
    output logic       br_un,
    output logic       a_sel,
    output logic       alu_src,
    output logic [3:0] alu_control,
    output logic       mem_read,
    output logic       mem_write,
    output logic [1:0] wb_sel
);
 
    logic       Branch, Jump, JumpReg;
    logic [1:0] ALUOp;
    logic       take_branch;
 
    main_decoder u_main (
        .op(opcode),
        .RegWrite(reg_write), .MemWrite(mem_write), .MemRead(mem_read),
        .ResultSrc(wb_sel), .ALUSrc(alu_src), .ASel(a_sel), .ImmSrc(imm_sel),
        .ALUOp(ALUOp), .Branch(Branch), .Jump(Jump), .JumpReg(JumpReg)
    );
 
    alu_decoder u_alu (
        .op5(opcode[5]), .funct3(funct3), .funct7_5(funct7_5),
        .ALUOp(ALUOp), .ALUControl(alu_control)
    );
 
    // branch condition from funct3
    always_comb begin
        take_branch = 1'b0;
        case (funct3)
            3'b000:  take_branch = br_eq;     // beq
            3'b001:  take_branch = ~br_eq;    // bne
            3'b100:  take_branch = br_lt;     // blt
            3'b101:  take_branch = ~br_lt;    // bge
            3'b110:  take_branch = br_lt;     // bltu
            3'b111:  take_branch = ~br_lt;    // bgeu
            default: take_branch = 1'b0;
        endcase
    end
 
    assign br_un = Branch & funct3[1];        // unsigned compare for bltu, bgeu
 
    // next PC select
    always_comb begin
        if (JumpReg)
            pc_sel = 2'b10;
        else if (Jump | (Branch & take_branch))
            pc_sel = 2'b01;
        else
            pc_sel = 2'b00;
    end
 
endmodule