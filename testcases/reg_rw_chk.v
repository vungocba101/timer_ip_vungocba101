task run_test;
    reg [31:0] rdata;
    reg [31:0] pat [0:4];
    reg [31:0] exp_tcr [0:4];
    reg [31:0] exp_val;
    integer i;
    integer err_cnt;
    begin
        err_cnt = 0;
        pat[0] = 32'h0000_0000;
        pat[1] = 32'hFFFF_FFFF;
        pat[2] = 32'h5555_5555;
        pat[3] = 32'hAAAA_AAAA;
        pat[4] = 32'h5AA5_A55A;

        exp_tcr[0] = 32'h0000_0000;
        exp_tcr[1] = 32'h0000_0000;
        exp_tcr[2] = 32'h0000_0501;
        exp_tcr[3] = 32'h0000_0501;
        exp_tcr[4] = 32'h0000_0501;

        $display("========================================================");
        $display("START TEST: reg_rw_chk");
        $display("========================================================");

        //TCR
        for(i=0; i<5; i=i+1) begin
            write(ADDR_TCR, pat[i], 4'hF);
            read(ADDR_TCR, rdata);
            if(rdata !== exp_tcr[i]) begin
                $display("[FAIL] TCR pat[%0d]=%08h: exp=%08h, act=%08h",i, pat[i], exp_tcr[i], rdata);
                err_cnt = err_cnt + 1;
            end
            else begin
                $display("[PASS] TCR pat[%0d]=%08h -> %08h", i, pat[i], rdata);
            end
        end
        //Tat timer_en truoc khi test TDR0/TDR1
        write(ADDR_TCR, 32'h0000_0500, 4'hF);
        write(ADDR_TCR, 32'h0000_0000, 4'hF);

        //TDR0
        for(i=0; i<5; i=i+1) begin
            write(ADDR_TDR0, pat[i], 4'hF);
            read(ADDR_TDR0, rdata);
            if(rdata !== pat[i]) begin
                $display("[FAIL] TDR0 pat[%0d]=%08h: exp=%08h, act=%08h",i, pat[i], pat[i], rdata);
                err_cnt = err_cnt + 1;
            end
            else begin
                $display("[PASS] TDR0 pat[%0d]=%08h -> %08h", i, pat[i], rdata);
            end
        end

        //TDR1
        for(i=0; i<5; i=i+1) begin
            write(ADDR_TDR1, pat[i], 4'hF);
            read(ADDR_TDR1, rdata);
            if(rdata !== pat[i]) begin
                $display("[FAIL] TDR1 pat[%0d]=%08h: exp=%08h, act=%08h",i, pat[i], pat[i], rdata);
                err_cnt = err_cnt + 1;
            end
            else begin
                $display("[PASS] TDR1 pat[%0d]=%08h -> %08h", i, pat[i], rdata);
            end
        end

        //TCMP0
        for(i=0; i<5; i=i+1) begin
            write(ADDR_TCMP0, pat[i], 4'hF);
            read(ADDR_TCMP0, rdata);
            if(rdata !== pat[i]) begin
                $display("[FAIL] TCMP0 pat[%0d]=%08h: exp=%08h, act=%08h",i, pat[i], pat[i], rdata);
                err_cnt = err_cnt + 1;
            end
            else begin
                $display("[PASS] TCMP0 pat[%0d]=%08h -> %08h", i, pat[i], rdata);
            end
        end

        //TCMP1
        for(i=0; i<5; i=i+1) begin
            write(ADDR_TCMP1, pat[i], 4'hF);
            read(ADDR_TCMP1, rdata);
            if(rdata !== pat[i]) begin
                $display("[FAIL] TCMP1 pat[%0d]=%08h: exp=%08h, act=%08h",i, pat[i], pat[i], rdata);
                err_cnt = err_cnt + 1;
            end
            else begin
                $display("[PASS] TCMP1 pat[%0d]=%08h -> %08h", i, pat[i], rdata);
            end
        end

        //TIER
        for(i=0; i<5; i=i+1) begin
            exp_val = pat[i] & 32'h0000_0001;
            write(ADDR_TIER, pat[i], 4'hF);
            read(ADDR_TIER, rdata);
            if(rdata !== exp_val) begin
                $display("[FAIL] TIER pat[%0d]=%08h: exp=%08h, act=%08h",i, pat[i], exp_val, rdata);
                err_cnt = err_cnt + 1;
            end
            else begin
                $display("[PASS] TIER pat[%0d]=%08h -> %08h", i, pat[i], rdata);
            end
        end

        //TISR
        //Dam bao {TDR1, TDR0} != {TCMP1, TCMP0} truoc khi clear TISR
        write(ADDR_TDR0, 32'h0000_0001, 4'hF);
        write(ADDR_TISR, 32'h0000_0001, 4'hF);
        read(ADDR_TISR, rdata);
        if(rdata !== 32'h0) begin
            $display("[FAIL] TISR clear: exp=00000000, act=%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        else begin
            $display("[PASS] TISR clear -> %08h",rdata);
        end

        //THCSR
        for(i=0; i<5; i=i+1) begin
            exp_val = pat[i] & 32'h0000_0001;
            write(ADDR_THCSR, pat[i], 4'hF);
            read(ADDR_THCSR, rdata);
            if(rdata !== exp_val) begin
                $display("[FAIL] THCSR pat[%0d]=%08h: exp=%08h, act=%08h",i, pat[i], exp_val, rdata);
                err_cnt = err_cnt + 1;
            end
            else begin
                $display("[PASS] THCSR pat[%0d]=%08h -> %08h", i, pat[i], rdata);
            end
        end

        //Reste check sau khi timer hoat dong binh thuong
        write(ADDR_TCMP0, 32'h0000_00FF, 4'hF);
        write(ADDR_TIER, 32'h0000_0001, 4'hF);
        write(ADDR_THCSR, 32'h0000_0001, 4'hF);
        write(ADDR_TCR, 32'h0000_0201, 4'hF); //timer_en = 1, div_val = 2
        repeat(10) @(posedge sys_clk);

        reset;

        read(ADDR_TCR, rdata);
        if(rdata !== 32'h0000_0100) begin
            $display("[FAIL] TCR after reset: %08h",rdata);
            err_cnt = err_cnt + 1;
        end
        read(ADDR_TDR0, rdata);
        if(rdata !== 32'h0000_0000) begin
            $display("[FAIL] TDR0 after reset: %08h",rdata);
            err_cnt = err_cnt + 1;
        end
        read(ADDR_TDR1, rdata);
        if(rdata !== 32'h0000_0000) begin
            $display("[FAIL] TDR1 after reset: %08h",rdata);
            err_cnt = err_cnt + 1;
        end
        read(ADDR_TCMP0, rdata);
        if(rdata !== 32'hFFFF_FFFF) begin
            $display("[FAIL] TCMP0 after reset: %08h",rdata);
            err_cnt = err_cnt + 1;
        end
        read(ADDR_TCMP1, rdata);
        if(rdata !== 32'hFFFF_FFFF) begin
            $display("[FAIL] TCMP1 after reset: %08h",rdata);
            err_cnt = err_cnt + 1;
        end
        read(ADDR_TIER, rdata);
        if(rdata !== 32'h0000_0000) begin
            $display("[FAIL] TIER after reset: %08h",rdata);
            err_cnt = err_cnt + 1;
        end
        read(ADDR_TISR, rdata);
        if(rdata !== 32'h0000_0000) begin
            $display("[FAIL] TISR after reset: %08h",rdata);
            err_cnt = err_cnt + 1;
        end
        read(ADDR_THCSR, rdata);
        if(rdata !== 32'h0000_0000) begin
            $display("[FAIL] TDR1 after reset: %08h",rdata);
            err_cnt = err_cnt + 1;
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
