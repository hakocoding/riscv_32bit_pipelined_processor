module tb_processor();

    logic clk;
    logic rst;
    int   stall_count = 0;

    always begin
        clk = 1; #5;
        clk = 0; #5;
    end

    processor dut(
        .clk(clk),
        .reset(rst)
    );

    // Load-Use stall'ın gerçekten tetiklendiğini say
    always @(posedge clk) begin
        if (!rst && dut.dp.u_hazard.lwStall)
            stall_count++;
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_processor);

        rst = 1;
        @(posedge clk);
        #1;
        rst = 0;

        // 19 komut + stall + branch flush + pipeline dolumu için yeterli süre
        #350;

        // --- ESKİ TESTLER ---
        if (dut.dp.a_register.registerFile[1] !== 32'd5)
            $display("BASARISIZ: x1 = %0d, beklenen 5", dut.dp.a_register.registerFile[1]);
        else
            $display("GECTI: x1 = %0d", dut.dp.a_register.registerFile[1]);

        if (dut.dp.a_register.registerFile[2] !== 32'd3)
            $display("BASARISIZ: x2 = %0d, beklenen 3", dut.dp.a_register.registerFile[2]);
        else
            $display("GECTI: x2 = %0d", dut.dp.a_register.registerFile[2]);

        if (dut.dp.a_register.registerFile[3] !== 32'd8)
            $display("BASARISIZ: x3 = %0d, beklenen 8 (add)", dut.dp.a_register.registerFile[3]);
        else
            $display("GECTI: x3 = %0d (add)", dut.dp.a_register.registerFile[3]);

        if (dut.dp.a_register.registerFile[4] !== 32'd2)
            $display("BASARISIZ: x4 = %0d, beklenen 2 (sub)", dut.dp.a_register.registerFile[4]);
        else
            $display("GECTI: x4 = %0d (sub)", dut.dp.a_register.registerFile[4]);

        if (dut.dp.a_register.registerFile[5] !== 32'd8)
            $display("BASARISIZ: x5 = %0d, beklenen 8 (lw geri okuma)", dut.dp.a_register.registerFile[5]);
        else
            $display("GECTI: x5 = %0d (sw+lw)", dut.dp.a_register.registerFile[5]);

        if (dut.dp.a_register.registerFile[6] !== 32'd0)
            $display("BASARISIZ: x6 = %0d, beklenen 0 (beq atlamasi calismadi!)", dut.dp.a_register.registerFile[6]);
        else
            $display("GECTI: x6 = 0 (beq dogru atladi)");

        if (dut.dp.a_register.registerFile[7] !== 32'd42)
            $display("BASARISIZ: x7 = %0d, beklenen 42 (beq sonrasi devam)", dut.dp.a_register.registerFile[7]);
        else
            $display("GECTI: x7 = %0d", dut.dp.a_register.registerFile[7]);

        // --- YENİ STRESS TESTLERİ ---
        if (dut.dp.a_register.registerFile[9] !== 32'd11 || stall_count < 1)
            $display("BASARISIZ: Load-Use Stall (x9 = %0d, beklenen 11 | stall_count = %0d)", dut.dp.a_register.registerFile[9], stall_count);
        else
            $display("GECTI: Load-Use Stall (x9 = %0d, stall_count = %0d)", dut.dp.a_register.registerFile[9], stall_count);

        if (dut.dp.a_register.registerFile[11] !== 32'd40)
            $display("BASARISIZ: Double Hazard (x11 = %0d, beklenen 40)", dut.dp.a_register.registerFile[11]);
        else
            $display("GECTI: Double Hazard (x11 = %0d)", dut.dp.a_register.registerFile[11]);

        if (dut.dp.a_register.registerFile[12] !== 32'd3)
            $display("BASARISIZ: x0 Korumasi (x12 = %0d, beklenen 3)", dut.dp.a_register.registerFile[12]);
        else
            $display("GECTI: x0 Korumasi (x12 = %0d)", dut.dp.a_register.registerFile[12]);

        if (dut.dp.a_register.registerFile[13] !== 32'd7)
            $display("BASARISIZ: OR (x13 = %0d, beklenen 7)", dut.dp.a_register.registerFile[13]);
        else
            $display("GECTI: OR (x13 = %0d)", dut.dp.a_register.registerFile[13]);

        if (dut.dp.a_register.registerFile[14] !== 32'd1)
            $display("BASARISIZ: AND (x14 = %0d, beklenen 1)", dut.dp.a_register.registerFile[14]);
        else
            $display("GECTI: AND (x14 = %0d)", dut.dp.a_register.registerFile[14]);

        if (dut.dp.a_register.registerFile[15] !== 32'd1)
            $display("BASARISIZ: SLT (x15 = %0d, beklenen 1)", dut.dp.a_register.registerFile[15]);
        else
            $display("GECTI: SLT (x15 = %0d)", dut.dp.a_register.registerFile[15]);

        $finish;
    end

endmodule