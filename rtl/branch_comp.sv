module branch_comp (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire        br_un,
    output reg         br_eq,
    output reg         br_lt
);
    always @(*) begin
        // Check equality
        br_eq = (a == b);

        // Check less than (signed vs unsigned based on br_un)
        if (br_un)
            br_lt = (a < b);                 // Unsigned comparison
        else
            br_lt = ($signed(a) < $signed(b)); // Signed comparison
    end
endmodule