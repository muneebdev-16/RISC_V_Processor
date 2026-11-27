// data_mem.sv - Data memory (byte, half, word)

module data_mem (
    input  logic        clk,
    input  logic        mem_write,
    input  logic        mem_read,
    input  logic [2:0]  funct3,   // 000 byte, 001 half, 010 word, 100/101 unsigned load
    input  logic [31:0] addr,
    input  logic [31:0] wdata,
    output logic [31:0] rdata
);

    logic [31:0] mem [0:255] = '{default: 32'b0};
    logic [7:0]  idx;
    logic [31:0] old_word, new_word;
    logic [7:0]  b;
    logic [15:0] h;

    assign idx      = addr[9:2];
    assign old_word = mem[idx];

    // build the word to write (sb, sh, sw)
    always_comb begin
        new_word = old_word;
        case (funct3[1:0])
            2'b00: begin
                case (addr[1:0])
                    2'd0:    new_word[7:0]   = wdata[7:0];
                    2'd1:    new_word[15:8]  = wdata[7:0];
                    2'd2:    new_word[23:16] = wdata[7:0];
                    default: new_word[31:24] = wdata[7:0];
                endcase
            end

            2'b01: begin
                if (addr[1]) new_word[31:16] = wdata[15:0];
                else         new_word[15:0]  = wdata[15:0];
            end

            2'b10: new_word = wdata;
            default: new_word = old_word;
        endcase
    end

    always @(posedge clk) begin
        if (mem_write)
            mem[idx] <= new_word;
    end

    // read (lb, lh, lw, lbu, lhu)
    always_comb begin
        case (addr[1:0])
            2'd0:    b = old_word[7:0];
            2'd1:    b = old_word[15:8];
            2'd2:    b = old_word[23:16];
            default: b = old_word[31:24];
        endcase

        h = addr[1] ? old_word[31:16] : old_word[15:0];

        rdata = 32'b0;

        if (mem_read) begin
            case (funct3)
                3'b000: rdata = {{24{b[7]}}, b};
                3'b001: rdata = {{16{h[15]}}, h};
                3'b010: rdata = old_word;
                3'b100: rdata = {24'b0, b};
                3'b101: rdata = {16'b0, h};
                default: rdata = 32'b0;
            endcase
        end
    end

endmodule


