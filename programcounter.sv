module programcounter(
    input  logic [31:0] pcNext,
    input  logic        clk,
    input  logic        reset,
    input  logic        en,
    output logic [31:0] pc
);
    always_ff @(posedge clk, posedge reset) begin
        if (reset)
            pc <= 32'b0;
        else if (en)
            pc <= pcNext;
    end
endmodule