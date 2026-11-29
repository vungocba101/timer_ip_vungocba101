task run_test;
    reg[31:0] rdata0, rdata1;
    integer err_cnt;
    begin
        err_cnt = 0;

        $display("========================================================");
        $display("START TEST: apb_multiple_access");
        $display("========================================================");

        //W1: write TDR0=32'hAAAA_1111
        @(posedge sys_clk); #1;
        tim_psel = 1;
        tim_penable = 0;
        tim_pwrite = 1;
        tim_paddr = ADDR_TDR0;
        tim_pwdata = 32'haaaa_1111;
        tim_pstrb = 4'hf;
        @(posedge sys_clk); #1;
        tim_penable = 1;
        @(posedge sys_clk);
        while (!tim_pready) @(posedge sys_clk);

        //W2: write TDR1 = 32'hbbbb_2222 (khong ha tim_psel)
        #1;
        tim_penable = 0;
        tim_pwrite = 1;
        tim_paddr = ADDR_TDR1;
        tim_pwdata = 32'hbbbb_2222;
        tim_pstrb = 4'hf;
        @(posedge sys_clk); #1;
        tim_penable = 1;
        @(posedge sys_clk);
        while (!tim_pready) @(posedge sys_clk);

        //R1: read TDR0 (khong ha tim_psel)
        #1;
        tim_penable = 0;
        tim_pwrite = 0;
        tim_paddr = ADDR_TDR0;
        @(posedge sys_clk); #1;
        tim_penable = 1;
        @(posedge sys_clk);
        while (!tim_pready) @(posedge sys_clk);
        rdata0 = tim_prdata;

        //R2: read TDR1 (khong ha tim_psel)
        #1;
        tim_penable = 0;
        tim_pwrite = 0;
        tim_paddr = ADDR_TDR1;
        @(posedge sys_clk); #1;
        tim_penable = 1;
        @(posedge sys_clk);
        while (!tim_pready) @(posedge sys_clk);
        rdata1 = tim_prdata;

        #1;
        tim_psel = 0;
        tim_penable = 0;

        if(rdata0 !== 32'haaaa_1111) begin
            $display("[FAIL] WW-RR TDR0: exp=32'haaaa_1111, act=32'h%08h",rdata0);
            err_cnt=err_cnt+1;
        end else
            $display("[PASS] WW-RR TDR0 -> 32'h%08h",rdata0);

        if(rdata1 !== 32'hbbbb_2222) begin
            $display("[FAIL] WW-RR TDR1: exp=32'hbbbb_2222, act=32'h%08h",rdata1);
            err_cnt=err_cnt+1;
        end else
            $display("[PASS] WW-RR TDR1 -> 32'h%08h",rdata1);

        //W1: write TDR0=32'h5555_3333
        @(posedge sys_clk); #1;
        tim_psel = 1;
        tim_penable = 0;
        tim_pwrite = 1;
        tim_paddr = ADDR_TDR0;
        tim_pwdata = 32'h5555_3333;
        tim_pstrb = 4'hf;
        @(posedge sys_clk); #1;
        tim_penable = 1;
        @(posedge sys_clk);
        while (!tim_pready) @(posedge sys_clk);

        //R1: read TDR0 (khong ha tim_psel)
        #1;
        tim_penable = 0;
        tim_pwrite = 0;
        tim_paddr = ADDR_TDR0;
        @(posedge sys_clk); #1;
        tim_penable = 1;
        @(posedge sys_clk);
        while (!tim_pready) @(posedge sys_clk);
        rdata0 = tim_prdata;

        //W2: write TDR1 = 32'hcccc_4444 (khong ha tim_psel)
        #1;
        tim_penable = 0;
        tim_pwrite = 1;
        tim_paddr = ADDR_TDR1;
        tim_pwdata = 32'hcccc_4444;
        tim_pstrb = 4'hf;
        @(posedge sys_clk); #1;
        tim_penable = 1;
        @(posedge sys_clk);
        while (!tim_pready) @(posedge sys_clk);

        //R2: read TDR1 (khong ha tim_psel)
        #1;
        tim_penable = 0;
        tim_pwrite = 0;
        tim_paddr = ADDR_TDR1;
        @(posedge sys_clk); #1;
        tim_penable = 1;
        @(posedge sys_clk);
        while (!tim_pready) @(posedge sys_clk);
        rdata1 = tim_prdata;

        #1;
        tim_psel = 0;
        tim_penable = 0;

        if(rdata0 !== 32'h5555_3333) begin
            $display("[FAIL] WR-WR TDR0: exp=32''5555_3333, act=32'h%08h",rdata0);
            err_cnt=err_cnt+1;
        end else
            $display("[PASS] WR-WR TDR0 -> 32'h%08h",rdata0);

        if(rdata1 !== 32'hcccc_4444) begin
            $display("[FAIL] WR-WR TDR1: exp=32'hcccc_4444, act=32'h%08h",rdata1);
            err_cnt=err_cnt+1;
        end else
            $display("[PASS] WR-WR TDR1 -> 32'h%08h",rdata1);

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
