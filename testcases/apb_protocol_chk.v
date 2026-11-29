task run_test;
    reg[31:0] rdata;
    integer err_cnt;
    begin
        err_cnt = 0;

        $display("========================================================");
        $display("START TEST: apb_protocol_chk");
        $display("========================================================");

        //Normal APB - ghi roi doc lai TDR0
        write(ADDR_TDR0, 32'h1234_5678, 4'hf);
        read(ADDR_TDR0, rdata);
        if(rdata !== 32'h1234_5678) begin
            $display("[FAIL] Normal APB: exp = 32'h1234_5678, act = 32'h%08h",rdata);
            err_cnt = err_cnt+1;
        end else
            $display("[PASS] Normal APB -> 32'h%08h",rdata);

        //Wrong protocol - khong assert Psel, chi assert Penable
        @(posedge sys_clk); #1;
        tim_psel = 1'b0;
        tim_penable = 1'b1;
        tim_pwrite = 1'b1;
        tim_paddr = ADDR_TDR0;
        tim_pwdata = 32'hdead_beef;
        tim_pstrb = 4'hf;
        repeat(2) @(posedge sys_clk); #1;
        tim_penable = 1'b0;
        tim_pwrite = 1'b0;

        read(ADDR_TDR0, rdata);
        if(rdata !== 32'h1234_5678) begin
            $display("[FAIL] Only Penable: TDR0 bi doi! exp = 32'h1234_5678, act = 32'h%08h",rdata);
            err_cnt = err_cnt+1;
        end else
            $display("[PASS] Only Penable: TDR0 giu nguyen 32'h%08h",rdata);

        //Wrong protocol - Read chi assert Penalbe, khong assert Psel
        @(posedge sys_clk); #1;
        tim_psel = 0;
        tim_penable = 1;
        tim_pwrite = 0;
        tim_paddr = ADDR_TDR0;
        @(posedge sys_clk); #1;
        tim_penable = 0;

        //Wrong protocol - khong assert Penable, chi assert Psel
        @(posedge sys_clk); #1;
        tim_psel = 1'b1;
        tim_penable = 1'b0;
        tim_pwrite = 1'b1;
        tim_paddr = ADDR_TDR0;
        tim_pwdata = 32'hcafe_babe;
        tim_pstrb = 4'hf;
        repeat(2) @(posedge sys_clk); #1;
        tim_penable = 1'b0;
        tim_pwrite = 1'b0;

        read(ADDR_TDR0, rdata);
        if(rdata !== 32'h1234_5678) begin
            $display("[FAIL] Only Psel: TDR0 bi doi! exp = 32'h1234_5678, act = 32'h%08h",rdata);
            err_cnt = err_cnt+1;
        end else
            $display("[PASS] Only Psel: TDR0 giu nguyen 32'h%08h",rdata);

        //Pready check - Pready phai la 0 o chu ky dau khi Penable=1
        //(1 wait-state)
        @(posedge sys_clk); #1;
        tim_psel = 1'b1;
        tim_pwrite = 0;
        tim_paddr = ADDR_TDR0;
        tim_penable = 0;

        @(posedge sys_clk); #1;
        tim_penable = 1;
        #1;
        if(tim_pready !== 0) begin
            $display("[FAIL] Pready wait-state: exp pready=0 khi penable vua len 1, act=%b",tim_pready);
            err_cnt = err_cnt+1;
        end else
            $display("[PASS] Pready wait-state: pready=0 o chu ky access dau tien");

        @(posedge sys_clk); #1;
        if(tim_pready !== 1) begin
            $display("[FAIL] Pready ready-cycle: exp pready=1 o chu ky ke tiep, act=%b",tim_pready);
            err_cnt = err_cnt+1;
        end else
            $display("[PASS] Pready ready-cycle: pready=1 va prdata=32'h%08h",tim_prdata);

        @(posedge sys_clk); #1;
        tim_psel = 0;
        tim_penable = 0;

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
