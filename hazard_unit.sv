module hazard_unit (
    // Decode aşamasından gelen okuma adresleri (Stall tespiti için)
    input  logic [4:0] rs1D,
    input  logic [4:0] rs2D,

    // Execute aşamasından gelen sinyaller (Forwarding, Stall ve Flush için)
    input  logic [4:0] rs1E,
    input  logic [4:0] rs2E,
    input  logic [4:0] rdE,
    input  logic       pcSrcE,
    input  logic       resultSrcE, // 1 ise EX aşamasında lw var demektir

    // Memory ve Writeback aşamalarından gelen yazma bilgileri (Forwarding için)
    input  logic [4:0] rdM,
    input  logic       regWriteM,
    input  logic [4:0] rdW,
    input  logic       regWriteW,

    // Çıkışlar (Trafik polisi komutları)
    output logic       stallF,
    output logic       stallD,
    output logic       flushD,
    output logic       flushE,
    output logic [1:0] forwardAE,
    output logic [1:0] forwardBE
);

    // 1. DATA FORWARDING (M aşaması W aşamasından daha güncel olduğu için önce bakılır)
    always_comb begin
        // ALU A girişi (rs1E)
        if ((rs1E == rdM) && regWriteM && (rs1E != 5'b0))
            forwardAE = 2'b10; // EX/MEM -> EX
        else if ((rs1E == rdW) && regWriteW && (rs1E != 5'b0))
            forwardAE = 2'b01; // MEM/WB -> EX
        else
            forwardAE = 2'b00; // Normal (Register File'dan gelen)

        // ALU B girişi ve sw verisi (rs2E)
        if ((rs2E == rdM) && regWriteM && (rs2E != 5'b0))
            forwardBE = 2'b10; // EX/MEM -> EX
        else if ((rs2E == rdW) && regWriteW && (rs2E != 5'b0))
            forwardBE = 2'b01; // MEM/WB -> EX
        else
            forwardBE = 2'b00; // Normal
    end

    // 2. LOAD-USE STALL
    logic lwStall;
    assign lwStall = resultSrcE && (rdE != 5'b0) && ((rs1D == rdE) || (rs2D == rdE));

    assign stallF = lwStall;
    assign stallD = lwStall;

    // 3. CONTROL & STALL FLUSH
    assign flushD = pcSrcE;
    assign flushE = lwStall || pcSrcE;

endmodule


