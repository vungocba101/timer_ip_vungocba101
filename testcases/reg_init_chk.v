task run_test;
    reg [31:0] rdata;
    integer err_cnt;
    begin
        err_cnt = 0;
        $display("========================================================");
        $display("START TEST: reg_init_chk");
        $display("========================================================");

        //TCR
        read(ADDR_TCR, rdata);
        if(rdata !== 32'h0000_0100) begin
            $display("[FAIL] TCR reset value: exp = 32'h0000_0100, act = 32'h%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        else begin
            $display("[PASS] TCR reset value: 32'h%08h",rdata);
        end

        //TDR0
        read(ADDR_TDR0, rdata);
        if(rdata !== 32'h0000_0000) begin
            $display("[FAIL] TDR0 reset value: exp = 32'h0000_0000, act = 32'h%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        else begin
            $display("[PASS] TDR0 reset value: 32'h%08h",rdata);
        end

        //TDR1
        read(ADDR_TDR1, rdata);
        if(rdata !== 32'h0000_0000) begin
            $display("[FAIL] TDR1 reset value: exp = 32'h0000_0000, act = 32'h%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        else begin
            $display("[PASS] TDR1 reset value: 32'h%08h",rdata);
        end

        //TCMP0
        read(ADDR_TCMP0, rdata);
        if(rdata !== 32'hFFFF_FFFF) begin
            $display("[FAIL] TCMP0 reset value: exp = 32'hFFFF_FFFF, act = 32'h%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        else begin
            $display("[PASS] TCMP0 reset value: 32'h%08h",rdata);
        end

        //TCMP1
        read(ADDR_TCMP1, rdata);
        if(rdata !== 32'hFFFF_FFFF) begin
            $display("[FAIL] TCMP1 reset value: exp = 32'hFFFF_FFFF, act = 32'h%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        else begin
            $display("[PASS] TCMP1 reset value: 32'h%08h",rdata);
        end

        //TIER
        read(ADDR_TIER, rdata);
        if(rdata !== 32'h0000_0000) begin
            $display("[FAIL] TIER reset value: exp = 32'h0000_0000, act = 32'h%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        else begin
            $display("[PASS] TIER reset value: 32'h%08h",rdata);
        end

        //TISR
        read(ADDR_TISR, rdata);
        if(rdata !== 32'h0000_0000) begin
            $display("[FAIL] TISR reset value: exp = 32'h0000_0000, act = 32'h%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        else begin
            $display("[PASS] TISR reset value: 32'h%08h",rdata);
        end

        //THCSR
        read(ADDR_THCSR, rdata);
        if(rdata !== 32'h0000_0000) begin
            $display("[FAIL] THCSR reset value: exp = 32'h0000_0000, act = 32'h%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        else begin
            $display("[PASS] THCSR reset value: 32'h%08h",rdata);
        end

        $display("========================================================");
        if(err_cnt == 0)
            $display("Test_result PASSED");
        else begin
            $display("Total errors = %0d",err_cnt);
            $display("Test_result FAILED");
        end
        $display("========================================================");
    end
endtask
