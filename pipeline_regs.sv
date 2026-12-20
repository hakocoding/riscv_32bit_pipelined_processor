module reg_if_id (
    input  logic        clk, reset, en, clr,
    input  logic [31:0] instrF, pcF, pcPlus4F,
    output logic [31:0] instrD, pcD, pcPlus4D
);
    always_ff @(posedge clk or posedge reset) begin
        if (reset || clr) begin
            instrD   <= 32'b0; // NOP gibi davranması için sıfırlanır
            pcD      <= 32'b0;
            pcPlus4D <= 32'b0;
        end else if (en) begin
            instrD   <= instrF;
            pcD      <= pcF;
            pcPlus4D <= pcPlus4F;
        end
    end
endmodule

module reg_id_ex (
    input  logic        clk, reset, clr,
    // Control
    input  logic        regWriteD, resultSrcD, memWriteD, branchD, aluSrcD,
    input  logic [2:0]  aluControlD,
    // Data
    input  logic [31:0] rd1D, rd2D, pcD, immExtD, pcPlus4D,
    input  logic [4:0]  rs1D, rs2D, rdD,
    // Outputs
    output logic        regWriteE, resultSrcE, memWriteE, branchE, aluSrcE,
    output logic [2:0]  aluControlE,
    output logic [31:0] rd1E, rd2E, pcE, immExtE, pcPlus4E,
    output logic [4:0]  rs1E, rs2E, rdE
);
    always_ff @(posedge clk or posedge reset) begin
        if (reset || clr) begin
            {regWriteE, resultSrcE, memWriteE, branchE, aluSrcE} <= 5'b0;
            aluControlE <= 3'b0;
            {rd1E, rd2E, pcE, immExtE, pcPlus4E} <= '0;
            {rs1E, rs2E, rdE} <= '0;
        end else begin
            regWriteE   <= regWriteD;
            resultSrcE  <= resultSrcD;
            memWriteE   <= memWriteD;
            branchE     <= branchD;
            aluSrcE     <= aluSrcD;
            aluControlE <= aluControlD;
            rd1E        <= rd1D;
            rd2E        <= rd2D;
            pcE         <= pcD;
            immExtE     <= immExtD;
            pcPlus4E    <= pcPlus4D;
            rs1E        <= rs1D;
            rs2E        <= rs2D;
            rdE         <= rdD;
        end
    end
endmodule

module reg_ex_mem (
    input  logic        clk, reset,
    input  logic        regWriteE, resultSrcE, memWriteE,
    input  logic [31:0] aluResultE, writeDataE, pcPlus4E,
    input  logic [4:0]  rdE,
    output logic        regWriteM, resultSrcM, memWriteM,
    output logic [31:0] aluResultM, writeDataM, pcPlus4M,
    output logic [4:0]  rdM
);
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            {regWriteM, resultSrcM, memWriteM} <= 3'b0;
            {aluResultM, writeDataM, pcPlus4M} <= '0;
            rdM <= 5'b0;
        end else begin
            regWriteM  <= regWriteE;
            resultSrcM <= resultSrcE;
            memWriteM  <= memWriteE;
            aluResultM <= aluResultE;
            writeDataM <= writeDataE;
            pcPlus4M   <= pcPlus4E;
            rdM        <= rdE;
        end
    end
endmodule

module reg_mem_wb (
    input  logic        clk, reset,
    input  logic        regWriteM, resultSrcM,
    input  logic [31:0] aluResultM, readDataM, pcPlus4M,
    input  logic [4:0]  rdM,
    output logic        regWriteW, resultSrcW,
    output logic [31:0] aluResultW, readDataW, pcPlus4W,
    output logic [4:0]  rdW
);
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            {regWriteW, resultSrcW} <= 2'b0;
            {aluResultW, readDataW, pcPlus4W} <= '0;
            rdW <= 5'b0;
        end else begin
            regWriteW  <= regWriteM;
            resultSrcW <= resultSrcM;
            aluResultW <= aluResultM;
            readDataW  <= readDataM;
            pcPlus4W   <= pcPlus4M;
            rdW        <= rdM;
        end
    end
endmodule