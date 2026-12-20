module processor(
    input logic clk,
    input logic reset
);
    logic [31:0] instrD;
    logic [1:0]  immSrcD;
    logic [2:0]  aluControlD;
    logic        aluSrcD;
    logic        branchD;
    logic        regWriteD;
    logic        memWriteD;
    logic        resultSrcD;

    controlunit cu (
        .op(instrD[6:0]),
        .funct3(instrD[14:12]),
        .op5(instrD[5]),
        .funct7(instrD[30]),

        .branch(branchD),
        .resultSrc(resultSrcD),
        .memWrite(memWriteD),
        .aluControl(aluControlD),
        .aluSrc(aluSrcD),
        .immSrc(immSrcD),
        .regWrite(regWriteD)
    );

    datapath dp (
        .clk(clk),
        .reset(reset),
        .immSrcD(immSrcD),
        .aluControlD(aluControlD),
        .aluSrcD(aluSrcD),
        .branchD(branchD),
        .regWriteD(regWriteD),
        .memWriteD(memWriteD),
        .resultSrcD(resultSrcD),
        .instrD(instrD)
    );
endmodule