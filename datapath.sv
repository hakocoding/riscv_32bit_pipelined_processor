module datapath(
    input  logic        clk,
    input  logic        reset,
    // Decode signals
    input  logic [1:0]  immSrcD,
    input  logic [2:0]  aluControlD,
    input  logic        aluSrcD,
    input  logic        branchD,
    input  logic        regWriteD,
    input  logic        memWriteD,
    input  logic        resultSrcD,

    // Control Unit'e (Decode aşamasına) giden komut
    output logic [31:0] instrD
);

    // =========================================================================
    // 1. FETCH (F) AŞAMASI
    // =========================================================================
    logic [31:0] pcNextF, pcF, pcPlus4F, instrF;
    logic        pcSrcE;      // Execute'tan geri dönecek
    logic [31:0] pcTargetE;   // Execute'tan geri dönecek

    logic       stallF, stallD, flushD, flushE;
    logic [1:0] forwardAE, forwardBE;

    mux1 a_mux1(
        .pcSrc(pcSrcE),
        .pcPlus4(pcPlus4F),
        .pcTarget(pcTargetE),
        .pcNext(pcNextF)
    );

    programcounter a_programcounter(
        .pcNext(pcNextF),
        .clk(clk),
        .reset(reset),
        .en(!stallF),
        .pc(pcF)
    );

    imem a_instructionMemory(
        .a(pcF),
        .rd(instrF)
    );

    adder1 a_adder1(
        .pc(pcF),
        .pcPlus4(pcPlus4F)
    );

    // --- DUVAR 1: IF / ID ---
    logic [31:0] pcD, pcPlus4D;

    reg_if_id u_if_id(
        .clk(clk), .reset(reset),
        .en(!stallD), .clr(flushD),
        .instrF(instrF), .pcF(pcF), .pcPlus4F(pcPlus4F),
        .instrD(instrD), .pcD(pcD), .pcPlus4D(pcPlus4D)
    );

    // =========================================================================
    // 2. DECODE (D) AŞAMASI
    // =========================================================================
    logic [31:0] rd1D, rd2D, immExtD;
    logic [4:0]  rs1D, rs2D, rdD;

    assign rs1D = instrD[19:15];
    assign rs2D = instrD[24:20];
    assign rdD  = instrD[11:7];

    // Writeback'ten geri dönecek yazma sinyalleri:
    logic        regWriteW;
    logic [4:0]  rdW;
    logic [31:0] resultW;

    register a_register(
        .clk(clk),
        .we(regWriteW),
        .a1(rs1D),
        .a2(rs2D),
        .a3(rdW),
        .wd(resultW),
        .rd1(rd1D),
        .rd2(rd2D)
    );

    extender a_extender(
        .instruction(instrD[31:7]),
        .immSrc(immSrcD),
        .immOut(immExtD)
    );

    // --- DUVAR 2: ID / EX ---
    logic        regWriteE, resultSrcE, memWriteE, branchE, aluSrcE;
    logic [2:0]  aluControlE;
    logic [31:0] rd1E, rd2E, pcE, immExtE, pcPlus4E;
    logic [4:0]  rs1E, rs2E, rdE;

    reg_id_ex u_id_ex(
        .clk(clk), .reset(reset), .clr(flushE),
        .regWriteD(regWriteD), .resultSrcD(resultSrcD), .memWriteD(memWriteD),
        .branchD(branchD), .aluSrcD(aluSrcD), .aluControlD(aluControlD),
        .rd1D(rd1D), .rd2D(rd2D), .pcD(pcD), .immExtD(immExtD), .pcPlus4D(pcPlus4D),
        .rs1D(rs1D), .rs2D(rs2D), .rdD(rdD),
        // Çıkışlar (E odasına)
        .regWriteE(regWriteE), .resultSrcE(resultSrcE), .memWriteE(memWriteE),
        .branchE(branchE), .aluSrcE(aluSrcE), .aluControlE(aluControlE),
        .rd1E(rd1E), .rd2E(rd2E), .pcE(pcE), .immExtE(immExtE), .pcPlus4E(pcPlus4E),
        .rs1E(rs1E), .rs2E(rs2E), .rdE(rdE)
    );

    // =========================================================================
    // 3. EXECUTE (E) AŞAMASI
    // =========================================================================
    logic [31:0] srcAE, srcBE, writeDataE, aluResultE;
    logic        zeroE;
    logic [31:0] aluResultM, writeDataM, pcPlus4M;

    // Forwarding Mux A (ALU 1. Giriş)
    always_comb begin
        case (forwardAE)
            2'b00:   srcAE = rd1E;
            2'b01:   srcAE = resultW;
            2'b10:   srcAE = aluResultM;
            default: srcAE = rd1E;
        endcase
    end

    // Forwarding Mux B (Hem ALU 2. Giriş hem sw verisi buradan çıkar!)
    always_comb begin
        case (forwardBE)
            2'b00:   writeDataE = rd2E;
            2'b01:   writeDataE = resultW;
            2'b10:   writeDataE = aluResultM;
            default: writeDataE = rd2E;
        endcase
    end

    mux2 a_mux2(
        .rd2(writeDataE),
        .immExt(immExtE),
        .aluSrc(aluSrcE),
        .srcB(srcBE)
    );

    alu a_alu(
        .A(srcAE),
        .B(srcBE),
        .cntrl(aluControlE),
        .result(aluResultE),
        .zero(zeroE)
    );

    adder2 a_adder2(
        .pc(pcE),
        .immExt(immExtE),
        .pcTarget(pcTargetE)
    );

    // Control Unit'ten çıkardığımız branch kararını artık burada veriyoruz:
    pcSrcBranch psb(
        .zero(zeroE),
        .branch(branchE),
        .pcSrc(pcSrcE)
    );

    // --- DUVAR 3: EX / MEM ---
    logic        regWriteM, resultSrcM, memWriteM;
    logic [4:0]  rdM;

    reg_ex_mem u_ex_mem(
        .clk(clk), .reset(reset),
        .regWriteE(regWriteE), .resultSrcE(resultSrcE), .memWriteE(memWriteE),
        .aluResultE(aluResultE), .writeDataE(writeDataE), .pcPlus4E(pcPlus4E), .rdE(rdE),
        .regWriteM(regWriteM), .resultSrcM(resultSrcM), .memWriteM(memWriteM),
        .aluResultM(aluResultM), .writeDataM(writeDataM), .pcPlus4M(pcPlus4M), .rdM(rdM)
    );

    // =========================================================================
    // 4. MEMORY (M) AŞAMASI
    // =========================================================================
    logic [31:0] readDataM;

    dmem a_data_memory(
        .clk(clk),
        .we(memWriteM),
        .wd(writeDataM),
        .a(aluResultM),
        .rd(readDataM)
    );

    // --- DUVAR 4: MEM / WB ---
    logic        resultSrcW;
    logic [31:0] aluResultW, readDataW, pcPlus4W;

    reg_mem_wb u_mem_wb(
        .clk(clk), .reset(reset),
        .regWriteM(regWriteM), .resultSrcM(resultSrcM),
        .aluResultM(aluResultM), .readDataM(readDataM), .pcPlus4M(pcPlus4M), .rdM(rdM),
        .regWriteW(regWriteW), .resultSrcW(resultSrcW),
        .aluResultW(aluResultW), .readDataW(readDataW), .pcPlus4W(pcPlus4W), .rdW(rdW)
    );

    // =========================================================================
    // 5. WRITEBACK (W) AŞAMASI
    // =========================================================================
    mux3 a_mux3(
        .aluResult(aluResultW),
        .memoryReadData(readDataW),
        .pcPlus4(pcPlus4W),
        .resultSrc({1'b0, resultSrcW}),
        .result(resultW)
    );


    hazard_unit u_hazard(
        .rs1D(rs1D),
        .rs2D(rs2D),
        .rs1E(rs1E),
        .rs2E(rs2E),
        .rdE(rdE),
        .pcSrcE(pcSrcE),
        .resultSrcE(resultSrcE),
        .rdM(rdM),
        .regWriteM(regWriteM),
        .rdW(rdW),
        .regWriteW(regWriteW),

        .stallF(stallF),
        .stallD(stallD),
        .flushD(flushD),
        .flushE(flushE),
        .forwardAE(forwardAE),
        .forwardBE(forwardBE)
    );

endmodule